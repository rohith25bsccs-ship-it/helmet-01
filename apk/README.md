# apk/

The release APK is `helmet_check-1.0.0.apk`. GitHub Actions builds it from
`Source-Code/`, stores it here, and publishes a downloadable workflow artifact.

```powershell
Set-Location ..\Source-Code
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\helmet_check-1.0.0.apk
```

Install on a connected phone with `adb install -r ..\apk\helmet_check-1.0.0.apk`,
or with `flutter install` from `Source-Code/`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
