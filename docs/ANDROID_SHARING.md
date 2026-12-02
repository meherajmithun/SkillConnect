# Install SkillConnect on Android

The APKs already in `dist/` were built for earlier project deployments. Build a
new APK after your own backend is online. The welcome screen in the new build
has a **Server connection** button, so you can also change its HTTPS API address
before creating an account.

## Build for your own hosted API

From the repository root, use the public HTTPS URL of your own backend:

```sh
cd mobile
flutter pub get
flutter build apk --release --build-name=2.1.5 --build-number=15 \
  --dart-define=DEMO_AVAILABLE=false \
  --dart-define=DEMO_MODE=false \
  --dart-define=RESET_SAVED_SERVER=true \
  --dart-define=API_URL=https://YOUR-API-HOST/api/
```

The result is `mobile/build/app/outputs/flutter-apk/app-release.apk`. Install it
on the phone. If Android rejects it as an update, the previous APK used a
different signing key. Sign the new APK with that same key, or uninstall the old
APK first; uninstalling removes saved settings and locally stored credentials.
The project currently signs test APKs with a development key. Configure your own
release key before distributing a final version.

The first launch of a build made with `RESET_SAVED_SERVER=true` replaces a saved
server address and clears tokens issued by the previous backend. It does not
copy accounts or bookings from the old database. Create new accounts on your own
backend, or plan a separate database migration with the previous owner.

## Connect manually

On the welcome screen, tap the link icon in the top right. Enter
`https://YOUR-API-HOST/api/`, then tap **Test connection & save**. The address
must be HTTPS in a normal release APK. Open
`https://YOUR-API-HOST/api/health/` in the phone browser if the test fails.

The [own-account deployment guide](OWN_ACCOUNT_DEPLOYMENT.md) covers the backend,
database, and account setup.
