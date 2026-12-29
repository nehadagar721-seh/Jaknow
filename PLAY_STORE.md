# Getting JaKnow ready for Google Play

## Step 4: your signing key (do this ONCE, on your own PC)

Google Play only accepts apps signed with your own private key. The key is a
file that proves an update really comes from you.

**Keep it safe and secret:**
- Never put it in the `jaknow` folder, never commit it, never send it to anyone
  (not even in chat).
- Back it up (e.g. a pen drive + your Google Drive) together with its
  password. Google keeps its own copy of the final key ("Play App Signing"),
  and if you lose this one you can ask Google to reset it, but that takes days.

### 4.1 Make a folder for the key, outside the project

```powershell
mkdir C:\Users\Neha\jaknow-keys
```

### 4.2 Make the key

`keytool` comes with Android Studio. Run this in PowerShell (one line):

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore C:\Users\Neha\jaknow-keys\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

It asks:
1. **A password**, twice. Choose a strong one and write it down safely.
   (The letters don't show while you type: that's normal.)
2. **Your name, organisation, city, state, country code.** Type your name,
   "JaKnow", your city and state, and `IN`. Then type `yes` to confirm.

If PowerShell says it can't find keytool, run `flutter doctor -v`, look for
the "Java binary at:" line, and use that folder's `keytool.exe` instead.

### 4.3 Tell the app where the key is

Create the file `C:\Users\Neha\Documents\jaknow\android\key.properties`
(in Notepad: File → Save As, "All files", name `key.properties`) with:

```
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=C:/Users/Neha/jaknow-keys/upload-keystore.jks
```

Use your real password, and forward slashes `/` in the path. Git ignores this
file, so it is never uploaded. Check with `git status`: it must NOT be listed.

### 4.4 Build the file for Google Play

```powershell
flutter build appbundle --release --dart-define-from-file=env.json
```

The result is `build\app\outputs\bundle\release\app-release.aab`. This `.aab`
file is what you upload to the Play Console. (Test APKs from
`flutter build apk --release` are now signed with your key too.)

### Each new version

Before building an update, raise the number in `pubspec.yaml`:
`version: 1.0.0+1` → `1.0.1+2` (the number after `+` must go up every time
you upload).
