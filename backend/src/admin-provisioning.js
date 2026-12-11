import { checkPassword, hashPassword, validatePassword } from "./auth.js";
import { email, reject, text, timestamp } from "./validation.js";

// Enable only for one deployment to create or recover a known staff account.
export async function recoverAdminFromEnvironment(db, env = process.env) {
  // Accept the accidental trailing backtick shown in the existing Railway variable.
  if (
    env.ADMIN_RECOVERY_ON_START !== "true" &&
    env["ADMIN_RECOVERY_ON_START`"] !== "true"
  )
    return false;
  const username = text(env.ADMIN_USERNAME || "admin", "admin username", 150);
  if (!/^[\w.@+-]+$/.test(username))
    reject("Use letters, numbers and . @ + - _ for the admin username.");
  const address = email(env.ADMIN_EMAIL || `${username}@example.com`);
  const role = env.ADMIN_ROLE || "super_admin";
  if (!["super_admin", "admin", "finance", "content"].includes(role))
    reject("Choose a valid ADMIN_ROLE.");
  const password = validatePassword(env.ADMIN_PASSWORD, {
    username,
    email: address,
  });
  const existing = await db.one("SELECT * FROM users WHERE username=?", [
    username,
  ]);
  if (existing && !existing.is_staff)
    reject(
      "ADMIN_USERNAME belongs to a non-staff account. Choose another username.",
    );
  const conflict = await db.one("SELECT id FROM users WHERE LOWER(email)=?", [
    address,
  ]);
  if (conflict && conflict.id !== existing?.id)
    reject("ADMIN_EMAIL belongs to another account. Choose another email.");
  const passwordMatches =
    existing && (await checkPassword(password, existing.password));
  if (
    existing &&
    passwordMatches &&
    existing.email.toLowerCase() === address &&
    existing.is_active &&
    existing.admin_role === role
  ) {
    console.log(
      `Administrator account ready for ${username}. Remove ADMIN_RECOVERY_ON_START after signing in.`,
    );
    return true;
  }
  const hashedPassword = passwordMatches
    ? existing.password
    : await hashPassword(password);
  await db.transaction(async (tx) => {
    if (existing) {
      await tx.update("users", existing.id, {
        email: address,
        password: hashedPassword,
        is_staff: 1,
        admin_role: role,
        is_active: 1,
        session_version: existing.session_version + 1,
      });
      await tx.query("UPDATE refresh_sessions SET revoked=1 WHERE user_id=?", [
        existing.id,
      ]);
    } else {
      await tx.insert("users", {
        username,
        email: address,
        password: hashedPassword,
        role: "customer",
        is_staff: 1,
        admin_role: role,
        is_active: 1,
        created_at: timestamp(),
      });
    }
  });
  console.log(
    `Administrator account ready for ${username}. Remove ADMIN_RECOVERY_ON_START after signing in.`,
  );
  return true;
}
