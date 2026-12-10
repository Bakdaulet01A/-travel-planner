# Signed release APK (R39, R40, R43, R44)

All commands run in PowerShell from `C:\Users\huawei\hello\lab2`.
The keystore password is typed by you and never written into git, chat or docs.

## 1. Create the keystore (once)

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore android\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep a copy of `upload-keystore.jks` and the password outside the project
(for example in a password manager). If it is lost, the app cannot be updated.

## 2. Create `android/key.properties`

Copy the template and put your passwords in the copy:

```powershell
Copy-Item android\key.properties.example android\key.properties
notepad android\key.properties
```

`storeFile` is relative to `android/app/`. Check that git ignores both files:

```powershell
git check-ignore -v android/key.properties android/upload-keystore.jks
```

Both lines must be printed. `android/app/build.gradle.kts` already reads
`key.properties`; without it the release falls back to the debug key, so the
file must exist before step 4.

## 3. Version

First release: `version: 1.0.0+1` (current). For the second release change
`pubspec.yaml` to `version: 1.0.1+2`, add a CHANGELOG entry, and repeat steps 4–7.

## 4. Build

```powershell
flutter clean
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0 --dart-define-from-file=env/prod.json
```

Output: `build\app\outputs\flutter-apk\app-arm64-v8a-release.apk` (plus armeabi-v7a, x86_64).
For v1.0.1 use `symbols/1.0.1`. `symbols/` is gitignored: zip `symbols\<version>` and attach it to the GitHub Release
(or keep it next to the keystore backup).

## 5. Prove the signature

`keytool -printcert -jarfile` says "Not a signed jar file" for these APKs
(they use APK Signature Scheme v2), so use `apksigner` from the Android SDK:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
& "$env:LOCALAPPDATA\Android\sdk\build-tools\37.0.0\apksigner.bat" verify --print-certs build\app\outputs\flutter-apk\app-arm64-v8a-release.apk 2>$null | Out-File -Encoding utf8 docs\printcert.txt
Get-Content docs\printcert.txt
```

The `certificate DN` line must be your certificate, not `CN=Android Debug`.
Gradle also prints a warning
`android/key.properties not found: release builds use the DEBUG key` when the file is missing.

Trial build on 2026-12-11 without `key.properties`: `assembleRelease` passed
(arm64 APK 17.5 MB) and was signed `CN=Android Debug`, as expected; it was deleted.

## 6. Install on a real phone

Copy `app-arm64-v8a-release.apk` to the phone (cable, Telegram to yourself, Drive),
allow installing from that source, install it, turn Wi-Fi **off**, and check
over mobile data: login, catalogue, creating a trip, About shows
`1.0.0 (1)`, `release`, `prod`, the MockAPI host.

## 7. GitHub Release

After the repository is on GitHub: Releases → Draft a new release → tag `v1.0.0`
→ attach `app-arm64-v8a-release.apk` (and the symbols zip) → copy the CHANGELOG
entry into the description. The second release is `v1.0.1`.

## 8. Before each release

```powershell
git log --all --oneline -- "*.jks" android/key.properties
```

must print nothing. Then tick the 14-box checklist in the README.

## Local archive

`release_archive/` (gitignored) keeps a copy of each published build:
`v1.0.0/` — the four APKs of the first release (its symbols were not kept);
`v1.0.1/` — three split APKs and `symbols-1.0.1.zip` (built 2026-12-11,
signature in `docs/printcert_v1.0.1.txt`).
