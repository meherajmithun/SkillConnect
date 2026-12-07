# SkillConnect app icon

The current icon uses the user-supplied glossy handshake and shop artwork.
The source is `mobile/assets/icon/skillconnect-icon-v3.png`. Flutter uses it
for the in-app brand image, and `flutter_launcher_icons` generates Android,
iOS, and web icon sizes from it.

To regenerate the platform icons after replacing the source:

```sh
cd mobile
dart run flutter_launcher_icons
```

The configuration is in `mobile/flutter_launcher_icons.yaml`. Earlier icon
sources remain in `mobile/assets/icon/` for reference.
