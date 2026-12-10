# Release

## 1. Keystore (once, by the owner of the release)

Run in PowerShell from `lab2/android/` (keytool ships with Android Studio):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (gitignored, never committed):

```
storePassword=<your password>
keyPassword=<your password>
keyAlias=upload
storeFile=../upload-keystore.jks
```

Save the certificate for R40:

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\flutter-apk\app-arm64-v8a-release.apk > docs\printcert.txt
```

## 2. Build (R43)

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0 --dart-define-from-file=env/prod.json
```

Archive `symbols/<version>` outside git (for example, attach it to the GitHub
Release as a zip). Check that `git log --all -- "*.jks" android/key.properties`
prints nothing.
