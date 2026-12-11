import { DatabaseSync } from "node:sqlite";
import { mkdirSync } from "node:fs";
import path from "node:path";
import pg from "pg";
import { schema } from "./schema.js";

function connection(run, postgres) {
  const execute = async (sql, params = []) => {
    let index = 0;
    return run(
      postgres ? sql.replaceAll("?", () => `$${++index}`) : sql,
      params,
    );
  };
  return {
    postgres,
    query: execute,
    all: async (sql, params) => (await execute(sql, params)).rows,
    one: async (sql, params) => (await execute(sql, params)).rows[0],
    insert: async (table, values) => {
      const keys = Object.keys(values);
      return (
        await execute(
          `INSERT INTO ${table} (${keys.join(",")}) VALUES (${keys.map(() => "?").join(",")}) RETURNING *`,
          Object.values(values),
        )
      ).rows[0];
    },
    update: async (table, id, values) => {
      const keys = Object.keys(values);
      if (!keys.length)
        return (await execute(`SELECT * FROM ${table} WHERE id=?`, [id]))
          .rows[0];
      return (
        await execute(
          `UPDATE ${table} SET ${keys.map((k) => `${k}=?`).join(",")} WHERE id=? RETURNING *`,
          [...Object.values(values), id],
        )
      ).rows[0];
    },
  };
}

export async function openDatabase(config) {
  const postgres = Boolean(config.databaseUrl || config.postgres);
  const pool = postgres
    ? new pg.Pool({
        ...(config.databaseUrl
          ? { connectionString: config.databaseUrl }
          : config.postgres),
        ...(config.databaseSsl ? { ssl: { rejectUnauthorized: true } } : {}),
      })
    : null;
  if (!postgres && config.sqlitePath !== ":memory:")
    mkdirSync(path.dirname(config.sqlitePath), { recursive: true });
  const sqlite = postgres ? null : new DatabaseSync(config.sqlitePath);
  sqlite?.exec(
    "PRAGMA foreign_keys=ON; PRAGMA journal_mode=WAL; PRAGMA busy_timeout=5000;",
  );
  const runSqlite = async (sql, params = []) => {
    const statement = sqlite.prepare(sql);
    if (/^\s*(SELECT|WITH)|RETURNING\s/i.test(sql))
      return { rows: statement.all(...params) };
    const result = statement.run(...params);
    return { rows: [], rowCount: Number(result.changes) };
  };
  const base = connection(
    postgres ? (sql, params) => pool.query(sql, params) : runSqlite,
    postgres,
  );
  let tail = Promise.resolve();
  const enqueue = (task) => {
    const result = tail.then(task);
    tail = result.catch(() => {});
    return result;
  };
  return {
    ...base,
    migrate: async () => {
      if (postgres) await pool.query(schema(true));
      else sqlite.exec(schema(false));
      // Incremental migrations — safe to run on existing databases.
      // Migration 3: add admin_role column for hardcoded RBAC.
      // (Version 2 is reserved by catalogue.js for initial reference data seeding.)
      const migration3 = async (tx) => {
        const applied = await tx.one(
          "SELECT version FROM schema_migrations WHERE version=3",
        );
        if (applied) return;
        if (postgres) {
          // PostgreSQL leaves a transaction unusable after any statement
          // error, even when JavaScript catches it. Avoid triggering a
          // duplicate-column error for databases created from the latest
          // schema.
          await tx.query(
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS admin_role TEXT CHECK(admin_role IN ('super_admin','admin','finance','content')) DEFAULT NULL",
          );
        } else {
          try {
            await tx.query(
              "ALTER TABLE users ADD COLUMN admin_role TEXT CHECK(admin_role IN ('super_admin','admin','finance','content')) DEFAULT NULL",
            );
          } catch {
            // Column already exists on a fresh SQLite schema — ignore.
          }
        }
        await tx.query(
          "INSERT INTO schema_migrations (version, applied_at) VALUES (3, ?) ON CONFLICT(version) DO NOTHING",
          [new Date().toISOString()],
        );
        console.log("Migration 3 applied: admin_role column added to users.");
      };
      if (postgres) {
        const client = await pool.connect();
        try {
          await client.query("BEGIN");
          await migration3(
            connection((sql, params) => client.query(sql, params), true),
          );
          await client.query("COMMIT");
        } catch (err) {
          await client.query("ROLLBACK");
          throw err;
        } finally {
          client.release();
        }
      } else {
        sqlite.exec("BEGIN IMMEDIATE");
        try {
          await migration3(base);
          sqlite.exec("COMMIT");
        } catch (err) {
          sqlite.exec("ROLLBACK");
          throw err;
        }
      }
      // Migration 4: allow staff to set a business-specific commission due date.
      const migration4 = async (tx) => {
        const applied = await tx.one(
          "SELECT version FROM schema_migrations WHERE version=4",
        );
        if (applied) return;
        if (postgres) {
          await tx.query(
            "ALTER TABLE professionals ADD COLUMN IF NOT EXISTS commission_due_date TEXT",
          );
        } else {
          try {
            await tx.query(
              "ALTER TABLE professionals ADD COLUMN commission_due_date TEXT",
            );
          } catch {
            // Column already exists on a fresh SQLite schema — ignore.
          }
        }
        await tx.query(
          "INSERT INTO schema_migrations (version, applied_at) VALUES (4, ?) ON CONFLICT(version) DO NOTHING",
          [new Date().toISOString()],
        );
        console.log(
          "Migration 4 applied: business commission due dates added.",
        );
      };
      if (postgres) {
        const client = await pool.connect();
        try {
          await client.query("BEGIN");
          await migration4(
            connection((sql, params) => client.query(sql, params), true),
          );
          await client.query("COMMIT");
        } catch (err) {
          await client.query("ROLLBACK");
          throw err;
        } finally {
          client.release();
        }
      } else {
        sqlite.exec("BEGIN IMMEDIATE");
        try {
          await migration4(base);
          sqlite.exec("COMMIT");
        } catch (err) {
          sqlite.exec("ROLLBACK");
          throw err;
        }
      }
      // Migration 5: details and appointments for each company service.
      const migration5 = async (tx) => {
        if (
          await tx.one("SELECT version FROM schema_migrations WHERE version=5")
        )
          return;
        for (const [table, column, definition] of [
          ["professional_categories", "starting_price", "TEXT"],
          [
            "professional_categories",
            "description",
            "TEXT NOT NULL DEFAULT ''",
          ],
          [
            "professional_categories",
            "duration_minutes",
            "INTEGER NOT NULL DEFAULT 60",
          ],
          ["portfolio", "category_id", "INTEGER REFERENCES categories(id)"],
          ["slots", "category_id", "INTEGER REFERENCES categories(id)"],
        ]) {
          if (postgres) {
            await tx.query(
              `ALTER TABLE ${table} ADD COLUMN IF NOT EXISTS ${column} ${definition}`,
            );
          } else {
            const columns = await tx.all(
              `SELECT name FROM pragma_table_info('${table}')`,
            );
            if (!columns.some((item) => item.name === column))
              await tx.query(
                `ALTER TABLE ${table} ADD COLUMN ${column} ${definition}`,
              );
          }
        }
        await tx.query(
          "INSERT INTO schema_migrations (version,applied_at) VALUES (5,?) ON CONFLICT(version) DO NOTHING",
          [new Date().toISOString()],
        );
      };
      if (postgres) {
        const client = await pool.connect();
        try {
          await client.query("BEGIN");
          await migration5(
            connection((sql, params) => client.query(sql, params), true),
          );
          await client.query("COMMIT");
        } catch (err) {
          await client.query("ROLLBACK");
          throw err;
        } finally {
          client.release();
        }
      } else {
        sqlite.exec("BEGIN IMMEDIATE");
        try {
          await migration5(base);
          sqlite.exec("COMMIT");
        } catch (err) {
          sqlite.exec("ROLLBACK");
          throw err;
        }
      }
      // Migration 6: a public business address for map and location details.
      const migration6 = async (tx) => {
        if (
          await tx.one("SELECT version FROM schema_migrations WHERE version=6")
        )
          return;
        if (postgres) {
          await tx.query(
            "ALTER TABLE professionals ADD COLUMN IF NOT EXISTS business_address TEXT NOT NULL DEFAULT ''",
          );
        } else {
          const columns = await tx.all(
            "SELECT name FROM pragma_table_info('professionals')",
          );
          if (!columns.some((item) => item.name === "business_address"))
            await tx.query(
              "ALTER TABLE professionals ADD COLUMN business_address TEXT NOT NULL DEFAULT ''",
            );
        }
        await tx.query(
          "INSERT INTO schema_migrations (version,applied_at) VALUES (6,?) ON CONFLICT(version) DO NOTHING",
          [new Date().toISOString()],
        );
      };
      if (postgres) {
        const client = await pool.connect();
        try {
          await client.query("BEGIN");
          await migration6(
            connection((sql, params) => client.query(sql, params), true),
          );
          await client.query("COMMIT");
        } catch (err) {
          await client.query("ROLLBACK");
          throw err;
        } finally {
          client.release();
        }
      } else {
        sqlite.exec("BEGIN IMMEDIATE");
        try {
          await migration6(base);
          sqlite.exec("COMMIT");
        } catch (err) {
          sqlite.exec("ROLLBACK");
          throw err;
        }
      }
    },
    read: (task) => (postgres ? task(base) : enqueue(() => task(base))),
    transaction: (task) => {
      const perform = async () => {
        const client = postgres ? await pool.connect() : null;
        const tx = postgres
          ? connection((sql, params) => client.query(sql, params), true)
          : base;
        try {
          await tx.query(postgres ? "BEGIN" : "BEGIN IMMEDIATE");
          // Serialize marketplace writes across processes for overlap/idempotency checks.
          // A single short transaction lock is appropriate for this small marketplace.
          if (postgres) await tx.query("SELECT pg_advisory_xact_lock(824927)");
          const value = await task(tx);
          await tx.query("COMMIT");
          return value;
        } catch (error) {
          await tx.query("ROLLBACK");
          throw error;
        } finally {
          client?.release();
        }
      };
      return postgres ? perform() : enqueue(perform);
    },
    close: async () => {
      await tail;
      if (pool) await pool.end();
      else sqlite.close();
    },
  };
}
