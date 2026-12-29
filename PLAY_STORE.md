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

## Step 6e: developer account, upload, closed test

### A. Make the developer account (once)
1. Make the **support email** first (for example a new Gmail such as
   `jaknow.help@gmail.com`). Use it as the account's contact email, and
   send it to Claude so the app and web pages show it.
2. Go to **play.google.com/console** and sign in with your Google account.
3. Choose **"Yourself"** (a personal account). Developer name: **JaKnow**.
4. Pay the one-time **$25** fee (about ₹2,100) by card.
5. Verify who you are: Google asks for a government ID (Aadhaar, PAN or
   passport), and checks your phone and email. This can take 1–3 days.
6. Google also asks you to install the **Play Console** app on your Android
   phone, to show you own a real Android device.

### B. Create the app
1. **Create app** → name `JaKnow: Daily GK & Quiz`, language English
   (India), **App**, **Free**, then tick the declarations.
2. Fill in the store listing (`PLAY_LISTING.md`), the pictures (`store/`)
   and every App content form (`PLAY_FORMS.md`).

### C. Upload and start the closed test
1. Pull the newest code, then build:
   `flutter build appbundle --release --dart-define-from-file=env.json`
2. **Testing → Closed testing → Create track** (or use "Alpha") →
   **Create new release** → upload
   `build\app\outputs\bundle\release\app-release.aab`.
   The first time, accept **Play App Signing** (Google keeps the final key;
   yours stays the "upload key").
3. **Testers**: add at least **12 people's Gmail addresses** (an email list
   or a Google Group). Countries: India.
4. **Send for review**. When it's approved, copy the **"Join on the web"**
   link and send it to the testers on WhatsApp. Each tester opens it, taps
   **"Become a tester"**, then installs JaKnow from the Play Store.

### D. 14 days of testing
- At least **12 testers must stay opted in for 14 days in a row**. Ask a
  few more than 12 (say 15), in case someone leaves.
- Ask them to open the app on most days and send feedback (bugs, ideas).
- To send a fixed version: raise the number after `+` in `pubspec.yaml`
  (`1.0.0+1` → `1.0.1+2`), build again, and upload a new release to the
  same closed track.

### E. Go live
After 14 days, **Dashboard → Apply for production**. Google asks a few
questions about the test; then the app goes to review (usually a few days)
and appears on the Play Store.
