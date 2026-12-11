# Deploy SkillConnect under your own account

This guide uses a new Railway project for the Node.js API and PostgreSQL, then
builds an Android APK that connects directly to that API. Sign in to Railway
with **your own email address**. You do not need access to the group member's
old deployment. A new database starts without their accounts or bookings.

## 1. Prepare repository ownership

Use a GitHub repository you control or have permission to deploy. If the
existing repository belongs to a group member, fork it to your GitHub account
or ask the owner to grant you access. Confirm the latest code is pushed there.
Never copy the old deployment's database password or JWT secret into this repo.

## 2. Create the API and database in Railway

1. Create a Railway account with your own email and create a new project.
2. Add a service from your GitHub repository. Use the repository root as the
   service root. The root `package.json` runs the backend with `npm start`.
   Use Node.js 22 or newer. If Railway asks for commands, use
   `npm ci --omit=dev` for build and `npm start` for start.
3. Add a PostgreSQL service to the same project. In the API service's Variables
   tab, set `DATABASE_URL` to a reference to that database's `DATABASE_URL`
   (for a service named `Postgres`, `${{Postgres.DATABASE_URL}}`). Do not paste
   the database password into GitHub.
4. In the API service's Settings → Networking → Public Networking, generate
   a public domain. Copy its exact hostname, such as
   `your-api.up.railway.app`.
5. Set these API service variables and deploy the staged changes:

   | Variable | Value |
   | --- | --- |
   | `NODE_ENV` | `production` |
   | `JWT_SECRET` | A new random secret with at least 32 characters |
   | `DATABASE_URL` | Reference to your new PostgreSQL service |
   | `ALLOWED_HOSTS` | The exact public API hostname, without `https://` |
   | `PUBLIC_ORIGIN` | `https://` followed by that hostname |
   | `TRUST_PROXY` | `1` |
   | `DATABASE_SSL` | `false` for Railway's private PostgreSQL connection |
   | `DEMO_PAYMENTS` | `false` |

   Generate a JWT secret on your computer with `openssl rand -base64 48` and
   paste it only into Railway Variables. The API binds to Railway's assigned
   `PORT`; do not hardcode a port.

Railway's [public domain](https://docs.railway.com/networking/public-networking),
[PostgreSQL](https://docs.railway.com/databases/postgresql), and
[variables](https://docs.railway.com/variables) guides show the dashboard steps.

## 3. Check the backend before building the APK

Open `https://YOUR-API-HOST/api/health/` in a browser. It must return JSON with
`"status":"ok"`. Then open `/api/categories/` on the same host. The backend
creates its tables and initial catalogue during startup. If health fails, read
the API service's deployment logs and check the hostname, database reference,
and JWT secret. A `400 Invalid host` means `ALLOWED_HOSTS` is wrong.

For portfolio photos that must survive redeployments, add a Railway volume to
the API service and set `MEDIA_DIR` to a directory on its mount path, for
example `/data/media` for a volume mounted at `/data`. Set this before users
upload photos. See [Railway volumes](https://docs.railway.com/volumes).

## 4. Build and install the Android APK

The production URL is set in `mobile/lib/api.dart`. Confirm it is the URL of
the backend you control before building. From the `mobile` directory:

```sh
flutter pub get
flutter build apk --release \
  --dart-define=DEMO_AVAILABLE=false \
  --dart-define=DEMO_MODE=false
```

Install `mobile/build/app/outputs/flutter-apk/app-release.apk` on your phone.
The new build clears tokens and saved server settings from the previous
deployment. If the APK's signing key differs from the installed one,
Android will refuse to update it; sign with the same key or uninstall the old
APK first. Uninstalling deletes the app's local settings. The current Gradle
configuration uses a development key, so configure a team-owned signing key
for a final release.

Open the app, create a customer account, then create a professional account
with a different email. Release builds connect automatically and hide server
settings; debug builds retain the server connection screen. An installed APK
does not use a web frontend.

## 5. Optional administration and email

To create a staff administrator, connect to the deployed API service with
[Railway SSH](https://docs.railway.com/cli/ssh) and run the existing `npm run
admin` command with `ADMIN_USERNAME`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD` set
privately for that command. Do not put the password in GitHub or screenshots.

For setup without a terminal, set `ADMIN_USERNAME`, `ADMIN_EMAIL`, and
`ADMIN_PASSWORD` in the API service's Railway Variables page. Set
`ADMIN_RECOVERY_ON_START=true` and deploy the service. Startup creates the
staff account if it is missing, or updates the existing staff account's
password, role, and active status. Sign in at `/admin/`, then remove
`ADMIN_RECOVERY_ON_START` (or set it to `false`) so later restarts do not
reset that account. This recovery setting cannot convert a customer account
into staff; use a different `ADMIN_USERNAME` and `ADMIN_EMAIL` if needed.

Account signup does not require SMTP, but password reset and email verification
do. To send mail from a team-owned mailbox, add `EMAIL_MODE=smtp`,
`EMAIL_HOST`, `EMAIL_PORT`, `EMAIL_HOST_USER`, `EMAIL_HOST_PASSWORD`,
`DEFAULT_FROM_EMAIL`, and the TLS settings from `.env.example` to Railway
Variables. Use credentials issued by your mail provider, test delivery, and
keep those credentials out of the repository. Leave payments disabled until
real payment credentials and callbacks are configured.

## 6. Group access and maintenance

Invite your teammates to the new project with the access they need. Keep the
Railway account, GitHub repository, database backups, mail account, and Android
signing key under team control. The old deployment remains separate until its
owner removes it; this repository change cannot delete resources in their
account.
