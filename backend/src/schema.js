// One portable relational schema for PostgreSQL and local SQLite.
export function schema(postgres) {
  const id = postgres
    ? "SERIAL PRIMARY KEY"
    : "INTEGER PRIMARY KEY AUTOINCREMENT";
  return `
    CREATE TABLE IF NOT EXISTS users (
      id ${id}, username TEXT NOT NULL UNIQUE, email TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL, first_name TEXT NOT NULL DEFAULT '', last_name TEXT NOT NULL DEFAULT '',
      phone TEXT NOT NULL DEFAULT '', role TEXT NOT NULL CHECK(role IN ('customer','professional')),
      is_staff INTEGER NOT NULL DEFAULT 0,
      admin_role TEXT CHECK(admin_role IN ('super_admin','admin','finance','content')) DEFAULT NULL,
      is_active INTEGER NOT NULL DEFAULT 1,
      email_verified INTEGER NOT NULL DEFAULT 0, session_version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL
    );
    CREATE UNIQUE INDEX IF NOT EXISTS unique_email_lower ON users(LOWER(email));
    CREATE TABLE IF NOT EXISTS categories (id ${id}, name TEXT NOT NULL UNIQUE, icon TEXT NOT NULL, active INTEGER NOT NULL DEFAULT 1);
    CREATE TABLE IF NOT EXISTS areas (id ${id}, name TEXT NOT NULL UNIQUE, city TEXT NOT NULL, latitude REAL NOT NULL, longitude REAL NOT NULL);
    CREATE TABLE IF NOT EXISTS professionals (
      id ${id}, user_id INTEGER NOT NULL UNIQUE REFERENCES users(id), business_name TEXT NOT NULL,
      business_address TEXT NOT NULL DEFAULT '',
      bio TEXT NOT NULL DEFAULT '', skills TEXT NOT NULL DEFAULT '', experience_years INTEGER NOT NULL DEFAULT 0,
      available INTEGER NOT NULL DEFAULT 1, schedule_enabled INTEGER NOT NULL DEFAULT 0,
      verified INTEGER NOT NULL DEFAULT 0, starting_price TEXT NOT NULL DEFAULT '0.00', commission_due_date TEXT,
      latitude REAL, longitude REAL, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS professional_categories (
      professional_id INTEGER NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
      category_id INTEGER NOT NULL REFERENCES categories(id),
      starting_price TEXT, description TEXT NOT NULL DEFAULT '', duration_minutes INTEGER NOT NULL DEFAULT 60,
      PRIMARY KEY(professional_id, category_id)
    );
    CREATE TABLE IF NOT EXISTS professional_areas (
      professional_id INTEGER NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
      area_id INTEGER NOT NULL REFERENCES areas(id), PRIMARY KEY(professional_id, area_id)
    );
    CREATE TABLE IF NOT EXISTS portfolio (
      id ${id}, professional_id INTEGER NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
      title TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', image TEXT NOT NULL DEFAULT '',
      category_id INTEGER REFERENCES categories(id)
    );
    CREATE TABLE IF NOT EXISTS slots (
      id ${id}, professional_id INTEGER NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
      starts_at TEXT NOT NULL, ends_at TEXT NOT NULL, category_id INTEGER REFERENCES categories(id),
      CHECK(ends_at > starts_at)
    );
    CREATE TABLE IF NOT EXISTS quotes (
      id ${id}, customer_id INTEGER NOT NULL REFERENCES users(id), professional_id INTEGER NOT NULL REFERENCES professionals(id),
      category_id INTEGER NOT NULL REFERENCES categories(id), area_id INTEGER NOT NULL REFERENCES areas(id),
      details TEXT NOT NULL, amount TEXT, response TEXT NOT NULL DEFAULT '', revision INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS bookings (
      id ${id}, customer_id INTEGER NOT NULL REFERENCES users(id), professional_id INTEGER NOT NULL REFERENCES professionals(id),
      category_id INTEGER NOT NULL REFERENCES categories(id), area_id INTEGER NOT NULL REFERENCES areas(id),
      scheduled_at TEXT NOT NULL, duration_minutes INTEGER NOT NULL CHECK(duration_minutes BETWEEN 30 AND 480),
      slot_id INTEGER REFERENCES slots(id), quote_id INTEGER UNIQUE REFERENCES quotes(id), agreed_price TEXT, agreed_terms TEXT NOT NULL DEFAULT '',
      address TEXT NOT NULL, details TEXT NOT NULL,
      status TEXT NOT NULL CHECK(status IN ('pending','accepted','rejected','completed','cancelled')), created_at TEXT NOT NULL, updated_at TEXT NOT NULL
    );
    CREATE INDEX IF NOT EXISTS booking_schedule ON bookings(professional_id, status, scheduled_at);
    CREATE TABLE IF NOT EXISTS booking_reschedule_requests (
      id ${id}, booking_id INTEGER NOT NULL REFERENCES bookings(id),
      requested_by INTEGER NOT NULL REFERENCES users(id), scheduled_at TEXT NOT NULL,
      slot_id INTEGER REFERENCES slots(id),
      status TEXT NOT NULL CHECK(status IN ('pending','accepted','declined','cancelled')),
      created_at TEXT NOT NULL, responded_at TEXT
    );
    CREATE INDEX IF NOT EXISTS booking_reschedule_pending ON booking_reschedule_requests(booking_id,status,id);
    CREATE TABLE IF NOT EXISTS booking_reminders (
      id ${id}, booking_id INTEGER NOT NULL REFERENCES bookings(id), scheduled_at TEXT NOT NULL,
      reminder_type TEXT NOT NULL CHECK(reminder_type IN ('day','hour')), created_at TEXT NOT NULL,
      UNIQUE(booking_id,scheduled_at,reminder_type)
    );
    CREATE TABLE IF NOT EXISTS reviews (
      id ${id}, booking_id INTEGER NOT NULL UNIQUE REFERENCES bookings(id), rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 5),
      comment TEXT NOT NULL, visible INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS packages (id ${id}, name TEXT NOT NULL, days INTEGER NOT NULL CHECK(days BETWEEN 1 AND 365), price TEXT NOT NULL, active INTEGER NOT NULL DEFAULT 1);
    CREATE TABLE IF NOT EXISTS promotions (
      id ${id}, professional_id INTEGER NOT NULL REFERENCES professionals(id), package_id INTEGER NOT NULL REFERENCES packages(id),
      category_id INTEGER NOT NULL REFERENCES categories(id), area_id INTEGER NOT NULL REFERENCES areas(id), price_paid TEXT NOT NULL,
      duration_days INTEGER NOT NULL, status TEXT NOT NULL CHECK(status IN ('pending','paid','cancelled')), starts_at TEXT, expires_at TEXT, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS notifications (
      id ${id}, user_id INTEGER NOT NULL REFERENCES users(id), message TEXT NOT NULL,
      read INTEGER NOT NULL DEFAULT 0, push_sent INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS reports (
      id ${id}, reporter_id INTEGER NOT NULL REFERENCES users(id), professional_id INTEGER NOT NULL REFERENCES professionals(id),
      reason TEXT NOT NULL, resolved INTEGER NOT NULL DEFAULT 0, resolution TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS devices (id ${id}, user_id INTEGER NOT NULL REFERENCES users(id), token TEXT NOT NULL UNIQUE, created_at TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS challenges (
      id ${id}, user_id INTEGER NOT NULL REFERENCES users(id), purpose TEXT NOT NULL, email TEXT NOT NULL,
      code_hash TEXT NOT NULL, expires_at TEXT NOT NULL, attempts INTEGER NOT NULL DEFAULT 0, used INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS refresh_sessions (jti TEXT PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id), expires_at TEXT NOT NULL, revoked INTEGER NOT NULL DEFAULT 0);
    CREATE TABLE IF NOT EXISTS messages (
      id ${id}, booking_id INTEGER REFERENCES bookings(id), quote_id INTEGER REFERENCES quotes(id),
      sender_id INTEGER NOT NULL REFERENCES users(id), body TEXT NOT NULL, read_at TEXT, created_at TEXT NOT NULL,
      CHECK((booking_id IS NULL AND quote_id IS NOT NULL) OR (booking_id IS NOT NULL AND quote_id IS NULL))
    );
    CREATE TABLE IF NOT EXISTS payments (
      id ${id}, promotion_id INTEGER NOT NULL REFERENCES promotions(id), transaction_id TEXT NOT NULL UNIQUE,
      amount TEXT NOT NULL, status TEXT NOT NULL CHECK(status IN ('initiating','pending','paid','failed','review')),
      gateway_url TEXT NOT NULL DEFAULT '', session_key TEXT NOT NULL DEFAULT '', validation_id TEXT NOT NULL DEFAULT '', sandbox INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS commission_settings (
      id INTEGER PRIMARY KEY CHECK(id=1), rate_percent REAL NOT NULL DEFAULT 10 CHECK(rate_percent BETWEEN 0 AND 100),
      daily_deadline TEXT NOT NULL DEFAULT '17:00', timezone TEXT NOT NULL DEFAULT 'Asia/Dhaka'
    );
    INSERT INTO commission_settings (id,rate_percent,daily_deadline,timezone) VALUES (1,10,'17:00','Asia/Dhaka') ON CONFLICT(id) DO NOTHING;
    CREATE TABLE IF NOT EXISTS commission_entries (
      id ${id}, booking_id INTEGER NOT NULL UNIQUE REFERENCES bookings(id), professional_id INTEGER NOT NULL REFERENCES professionals(id),
      service_amount TEXT NOT NULL, rate_percent REAL NOT NULL, commission_amount TEXT NOT NULL, due_at TEXT NOT NULL,
      reminder_sent INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL
    );
    CREATE INDEX IF NOT EXISTS commission_entries_professional ON commission_entries(professional_id,due_at);
    CREATE TABLE IF NOT EXISTS commission_payments (
      id ${id}, professional_id INTEGER NOT NULL REFERENCES professionals(id), amount TEXT NOT NULL,
      reference TEXT NOT NULL, recorded_by INTEGER NOT NULL REFERENCES users(id), approved_at TEXT NOT NULL, created_at TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS commission_reminders (
      id ${id}, professional_id INTEGER NOT NULL REFERENCES professionals(id), deadline_at TEXT NOT NULL,
      created_at TEXT NOT NULL, UNIQUE(professional_id,deadline_at)
    );
    CREATE TABLE IF NOT EXISTS push_deliveries (
      id ${id}, notification_id INTEGER NOT NULL REFERENCES notifications(id), device_id INTEGER NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
      sent_at TEXT, attempts INTEGER NOT NULL DEFAULT 0, retry_at TEXT NOT NULL, UNIQUE(notification_id,device_id)
    );
    CREATE TABLE IF NOT EXISTS rate_limits (key TEXT PRIMARY KEY, window_at TEXT NOT NULL, count INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS schema_migrations (version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL);
    INSERT INTO schema_migrations (version,applied_at) VALUES (1,'${new Date().toISOString()}') ON CONFLICT(version) DO NOTHING;
  `;
}
