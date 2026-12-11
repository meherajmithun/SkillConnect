# Install SkillConnect on Android

The production APK connects automatically to
`https://skillconnectbackend-production-ad02a376.up.railway.app/api/`.
The server connection screen is available only in debug builds.

## Build the production APK

From the repository root:

```sh
cd mobile
flutter pub get
flutter build apk --release \
  --dart-define=DEMO_AVAILABLE=false \
  --dart-define=DEMO_MODE=false
```

The result is `mobile/build/app/outputs/flutter-apk/app-release.apk`. The current
build is also saved as `dist/SkillConnect-v2.2.0-production.apk`. Install it
on the phone. If Android rejects it as an update, the previous APK used a
different signing key. Sign the new APK with that same key, or uninstall the old
APK first; uninstalling removes saved settings and locally stored credentials.
The project currently signs test APKs with a development key. Configure your own
release key before distributing a final version.

The first launch replaces saved server addresses and clears tokens issued by
the previous backend. It does not
copy accounts or bookings from the old database. Create new accounts on your own
backend, or plan a separate database migration with the previous owner.

## Check connectivity

Open
`https://skillconnectbackend-production-ad02a376.up.railway.app/api/health/`
in the phone browser. The app checks this endpoint when it starts. If the
backend is unavailable, the welcome screen shows an error and **Try again**.
Discovery and booking screens also show retry actions for failed requests.

The [own-account deployment guide](OWN_ACCOUNT_DEPLOYMENT.md) covers the backend,
database, and account setup.
