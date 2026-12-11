import {
  reject,
  text,
  email,
  integer,
  bool,
  amount,
  find,
  publicUser,
  timestamp,
} from "./validation.js";
import { hashPassword, validatePassword } from "./auth.js";
import {
  activatePromotion,
  presentedPromotion,
  presentedRequest,
  validBusinessLocation,
} from "./marketplace.js";
import {
  commissionBalance,
  notification,
  localDeadline,
} from "./marketplace.js";

const resources = [
  "users",
  "professionals",
  "categories",
  "areas",
  "bookings",
  "quotes",
  "reviews",
  "promotions",
  "packages",
  "reports",
];

function values(resource, body) {
  const result = {};
  if (resource === "users") {
    if ("is_active" in body)
      result.is_active = bool(body.is_active, "account active");
  }
  if (resource === "professionals") {
    if ("verified" in body)
      result.verified = bool(body.verified, "verification");
  }
  if (resource === "reviews") {
    if ("visible" in body)
      result.visible = bool(body.visible, "review visibility");
  }
  if (resource === "reports") {
    if ("resolved" in body)
      result.resolved = bool(body.resolved, "report resolution");
    if ("resolution" in body)
      result.resolution = text(body.resolution, "resolution", 2000, true);
  }
  if (["categories", "areas", "packages"].includes(resource)) {
    if ("name" in body) result.name = text(body.name, "name", 80);
    if ("active" in body && resource !== "areas")
      result.active = bool(body.active, "active");
  }
  if (resource === "categories" && "icon" in body)
    result.icon = text(body.icon, "icon", 40);
  if (resource === "packages") {
    if ("price" in body) result.price = amount(body.price, 1);
    if ("days" in body)
      result.days = integer(body.days, "duration days", 1, 365);
  }
  if (resource === "areas") {
    if ("city" in body) result.city = text(body.city, "city", 80);
    for (const [key, max] of [
      ["latitude", 90],
      ["longitude", 180],
    ])
      if (key in body) {
        if (
          typeof body[key] !== "number" ||
          !Number.isFinite(body[key]) ||
          Math.abs(body[key]) > max
        )
          reject(`Use a valid ${key}.`);
        result[key] = body[key];
      }
  }
  return result;
}

export function adminRoutes(app, db, config, auth) {
  const {
    authenticate,
    staff,
    adminOrAbove,
    financeOrAbove,
    contentOrAbove,
    superAdmin,
  } = auth;

  // Hardcoded role-to-endpoint access map:
  //
  //  GET  any resource              — any admin role (super_admin/admin/finance/content)
  //  PATCH users / professionals    — admin | super_admin
  //  PATCH reviews / reports        — content | super_admin
  //  PATCH categories / areas / pkg — super_admin only (reference data)
  //  POST  categories / areas / pkg — super_admin only
  //  POST  promotions confirm        — finance | super_admin
  //  POST  promotions cancel         — finance | super_admin

  const anyAdmin = [authenticate, staff];

  app.post("/api/admin/staff/", authenticate, superAdmin, async (req, res) => {
    const username = text(req.body.username, "username", 150);
    if (!/^[\w.@+-]+$/.test(username))
      reject("Use letters, numbers and . @ + - _ for your username.");
    const address = email(req.body.email);
    const adminRole = text(req.body.admin_role, "admin role", 20);
    if (!["super_admin", "admin", "finance", "content"].includes(adminRole))
      reject("Choose a valid admin role.");
    const password = validatePassword(req.body.password, {
      username,
      email: address,
    });
    const hashedPassword = await hashPassword(password);
    const user = await db.transaction(async (tx) => {
      if (
        await tx.one(
          "SELECT id FROM users WHERE username=? OR LOWER(email)=?",
          [username, address],
        )
      )
        reject("Username or email is already registered.");
      return tx.insert("users", {
        username,
        email: address,
        password: hashedPassword,
        role: "customer",
        is_staff: 1,
        admin_role: adminRole,
        is_active: 1,
        created_at: timestamp(),
      });
    });
    res.status(201).json(publicUser(user));
  });

  app.get("/api/admin/commission/settings/", ...anyAdmin, async (req, res) => {
    res.json(
      await db.read((tx) =>
        tx.one("SELECT * FROM commission_settings WHERE id=1"),
      ),
    );
  });
  app.patch(
    "/api/admin/commission/settings/",
    authenticate,
    financeOrAbove,
    async (req, res) => {
      const changes = {};
      if ("rate_percent" in req.body) {
        const rate = Number(req.body.rate_percent);
        if (!Number.isFinite(rate) || rate < 0 || rate > 100)
          reject("Commission rate must be between 0 and 100.");
        changes.rate_percent = rate;
      }
      if ("daily_deadline" in req.body) {
        const deadline = text(req.body.daily_deadline, "daily deadline", 5);
        if (!/^([01]\d|2[0-3]):[0-5]\d$/.test(deadline))
          reject("Use a 24-hour deadline such as 17:00.");
        changes.daily_deadline = deadline;
      }
      if ("timezone" in req.body) {
        const timezone = text(req.body.timezone, "time zone", 80);
        try {
          new Intl.DateTimeFormat("en", { timeZone: timezone });
        } catch {
          reject("Enter a valid IANA time zone.");
        }
        changes.timezone = timezone;
      }
      if (!Object.keys(changes).length) reject("Supply a commission setting.");
      res.json(
        await db.transaction(async (tx) => {
          await tx.query(
            `UPDATE commission_settings SET ${Object.keys(changes)
              .map((k) => `${k}=?`)
              .join(",")} WHERE id=1`,
            Object.values(changes),
          );
          return tx.one("SELECT * FROM commission_settings WHERE id=1");
        }),
      );
    },
  );
  app.get("/api/admin/commissions/", ...anyAdmin, async (req, res) => {
    const results = await db.read(async (tx) => {
      const settings = await tx.one(
        "SELECT daily_deadline,timezone FROM commission_settings WHERE id=1",
      );
      const professionals = await tx.all(
        "SELECT p.id,p.business_name,p.user_id,p.commission_due_date,u.username,u.email FROM professionals p JOIN users u ON u.id=p.user_id ORDER BY p.id DESC",
      );
      return Promise.all(
        professionals.map(async (p) => {
          const balance = await commissionBalance(tx, p.id);
          return {
            professional_id: p.id,
            business_name: p.business_name,
            username: p.username,
            email: p.email,
            balance: balance.toFixed(2),
            commission_due_date: p.commission_due_date ?? "",
            due_at:
              balance > 0.009
                ? localDeadline(
                    new Date(),
                    settings.daily_deadline,
                    settings.timezone,
                    p.commission_due_date,
                  )
                : null,
            entries: await tx.all(
              "SELECT id,booking_id,service_amount,rate_percent,commission_amount,due_at FROM commission_entries WHERE professional_id=? ORDER BY id DESC",
              [p.id],
            ),
            payments: await tx.all(
              "SELECT id,amount,reference,approved_at,recorded_by FROM commission_payments WHERE professional_id=? ORDER BY id DESC",
              [p.id],
            ),
          };
        }),
      );
    });
    res.json({ results });
  });
  app.patch(
    "/api/admin/commissions/:professionalId/due-date/",
    authenticate,
    financeOrAbove,
    async (req, res) => {
      const dueDate = req.body.due_date;
      if (dueDate !== null && dueDate !== "") {
        const parsedDate =
          typeof dueDate === "string" && /^\d{4}-\d{2}-\d{2}$/.test(dueDate)
            ? Date.parse(`${dueDate}T00:00:00.000Z`)
            : NaN;
        if (
          !Number.isFinite(parsedDate) ||
          new Date(parsedDate).toISOString().slice(0, 10) !== dueDate
        )
          reject("Choose a valid due date.");
      }
      const result = await db.transaction(async (tx) => {
        const professional = await find(
          tx,
          "professionals",
          req.params.professionalId,
        );
        await tx.update("professionals", professional.id, {
          commission_due_date: dueDate || null,
        });
        const user = await find(tx, "users", professional.user_id);
        await notification(
          tx,
          user.id,
          dueDate
            ? `Your SkillConnect commission due date was set to ${dueDate}.`
            : "Your SkillConnect commission due date is back to the standard daily deadline.",
        );
        return {
          professional_id: professional.id,
          commission_due_date: dueDate || null,
        };
      });
      res.json(result);
    },
  );
  app.post(
    "/api/admin/commissions/:professionalId/payments/",
    authenticate,
    financeOrAbove,
    async (req, res) => {
      if (req.body.confirm !== true)
        reject(
          "Confirm that the external commission payment was received and approved.",
        );
      const result = await db.transaction(async (tx) => {
        const professional = await find(
          tx,
          "professionals",
          req.params.professionalId,
        );
        const amountPaid = Number(amount(req.body.amount, 0.01));
        const balance = await commissionBalance(tx, professional.id);
        if (amountPaid > balance + 0.009)
          reject("Payment exceeds the outstanding commission balance.");
        const payment = await tx.insert("commission_payments", {
          professional_id: professional.id,
          amount: amountPaid.toFixed(2),
          reference: text(req.body.reference, "payment reference", 120),
          recorded_by: req.user.id,
          approved_at: timestamp(),
          created_at: timestamp(),
        });
        await notification(
          tx,
          professional.user_id,
          `Your SkillConnect commission payment of BDT ${amountPaid.toFixed(2)} was recorded and approved.`,
        );
        return {
          payment,
          balance: (await commissionBalance(tx, professional.id)).toFixed(2),
        };
      });
      res.status(201).json(result);
    },
  );

  // ── READ ──────────────────────────────────────────────────────────────────
  app.get("/api/admin/:resource/", ...anyAdmin, async (req, res) => {
    const resource = req.params.resource;
    if (!resources.includes(resource)) reject("Not found.", 404);
    const rows = await db.read(async (tx) => {
      const list = await tx.all(`SELECT * FROM ${resource} ORDER BY id DESC`);
      if (resource === "users")
        return list.map((row) => ({
          ...publicUser(row),
          is_active: Boolean(row.is_active),
        }));
      if (resource === "bookings" || resource === "quotes")
        return Promise.all(
          list.map((row) => presentedRequest(tx, resource, row)),
        );
      if (resource === "promotions")
        return Promise.all(list.map((row) => presentedPromotion(tx, row)));
      return list;
    });
    res.json({ count: rows.length, results: rows, next: null, previous: null });
  });

  // ── UPDATE ────────────────────────────────────────────────────────────────
  app.patch(
    "/api/admin/:resource/:id/",
    authenticate,
    staff,
    async (req, res) => {
      const resource = req.params.resource;

      // Fine-grained role check per resource type.
      if (["users", "professionals"].includes(resource))
        adminOrAbove(req, res, () => {});
      else if (["reviews", "reports"].includes(resource))
        contentOrAbove(req, res, () => {});
      else if (["categories", "areas", "packages"].includes(resource))
        superAdmin(req, res, () => {});

      if (
        !resources.includes(resource) ||
        ["bookings", "quotes", "promotions"].includes(resource)
      )
        reject("This resource is read-only.");

      const data = values(resource, req.body);
      if (!Object.keys(data).length) reject("Supply an editable field.");

      const result = await db.transaction(async (tx) => {
        const existing = await find(tx, resource, req.params.id);
        if (
          resource === "areas" &&
          ("latitude" in data || "longitude" in data) &&
          !validBusinessLocation(
            data.latitude ?? existing.latitude,
            data.longitude ?? existing.longitude,
          )
        )
          reject("Choose an area center in Bangladesh.");
        const row = await tx.update(
          resource,
          integer(req.params.id, "ID"),
          data,
        );
        if (resource === "users" && data.is_active === 0) {
          await tx.update("users", row.id, {
            session_version: row.session_version + 1,
          });
          await tx.query(
            "UPDATE refresh_sessions SET revoked=1 WHERE user_id=?",
            [row.id],
          );
        }
        return resource === "users" ? publicUser(row) : row;
      });
      res.json(result);
    },
  );

  // ── CREATE (reference data only) ──────────────────────────────────────────
  app.post(
    "/api/admin/:resource/",
    authenticate,
    superAdmin,
    async (req, res) => {
      const resource = req.params.resource;
      if (!["categories", "areas", "packages"].includes(resource))
        reject("This resource cannot be created here.");
      const data = values(resource, req.body);
      if (
        !data.name ||
        (resource === "areas" &&
          (data.latitude == null || data.longitude == null)) ||
        (resource === "packages" && (data.days == null || data.price == null))
      )
        reject("Complete the required fields.");
      if (resource === "categories") data.icon ??= "handyman";
      if (resource === "areas") {
        if (!validBusinessLocation(data.latitude, data.longitude))
          reject("Choose an area center in Bangladesh.");
        data.city ??= "Dhaka";
      }
      res
        .status(201)
        .json(await db.transaction((tx) => tx.insert(resource, data)));
    },
  );

  // ── PROMOTIONS (finance actions) ──────────────────────────────────────────
  app.post(
    "/api/admin/promotions/:id/confirm/",
    authenticate,
    financeOrAbove,
    async (req, res) => {
      if (req.body.confirm !== true)
        reject("Confirm that payment was received and independently verified.");
      res.json(
        await db.transaction(async (tx) =>
          presentedPromotion(
            tx,
            await activatePromotion(tx, integer(req.params.id, "promotion ID")),
          ),
        ),
      );
    },
  );

  app.post(
    "/api/admin/promotions/:id/cancel/",
    authenticate,
    financeOrAbove,
    async (req, res) => {
      res.json(
        await db.transaction(async (tx) => {
          await find(tx, "promotions", req.params.id);
          return presentedPromotion(
            tx,
            await tx.update(
              "promotions",
              integer(req.params.id, "promotion ID"),
              { status: "cancelled" },
            ),
          );
        }),
      );
    },
  );
}
