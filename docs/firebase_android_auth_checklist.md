# Firebase Auth on Android – Checklist

**Android-only setup:** If you removed the web app from the Firebase project (so only the Android app remains), that avoids config mix-ups. Wait for "1 app pending deletion" to finish in Project settings, then use the steps below.

## 1. Add your app’s SHA-1 (and SHA-256) in Firebase

Firebase uses your app’s signing fingerprint to verify the app. If it’s missing, Auth can hang or use reCAPTCHA with an empty token.

**Get SHA-1 (debug):**
```bash
cd android
./gradlew signingReport
```
Or on Windows:
```bash
cd android
gradlew.bat signingReport
```
Under **Variant: debug**, copy the **SHA-1** (and optionally **SHA-256**).

**Add in Firebase Console:**
1. Open [Firebase Console](https://console.firebase.google.com) → your project **hr-assistant-e8c7b**.
2. Project settings (gear) → **Your apps**.
3. Select the **Android** app (`com.example.hr_helper`).
4. Click **Add fingerprint** and paste the SHA-1 (and SHA-256 if you have it).
5. Download the updated **google-services.json** and replace `android/app/google-services.json`.
6. Rebuild the app: `flutter clean && flutter run`.

## 2. Enable Email/Password sign-in

1. Firebase Console → **Authentication** → **Sign-in method**.
2. Open **Email/Password** and turn **Enable** on → Save.

## 3. Confirm request flow with logs

After rebuilding, run the app and try **Login** or **Register**. In the terminal or Android Studio **Logcat**, filter by `FirebaseAuthService` or your app tag. You should see:

- `FirebaseAuthService: loginuser() called for your@email.com`
- `FirebaseAuthService: calling signInWithEmailAndPassword...`

If you see the first line but **never** the second, or the second but no “succeeded” / error, the call is hanging (often due to missing SHA-1 or reCAPTCHA/Play Integrity). After adding SHA-1 and updating `google-services.json`, try again.

## 4. Network / firewall

Ensure the device/emulator can reach Firebase:

- No corporate firewall blocking `*.googleapis.com` or `*.firebase*.com`.
- Emulator: use a network that allows outbound HTTPS to Google.

Once SHA-1 is added, Email/Password is enabled, and logs show the request being sent, you should either get a clear error or a successful sign-in.

---

## After removing web (Android-only)

1. In Firebase Console → Project settings, ensure only the **Android** app is active (web app can be deleted/pending deletion).
2. Click **Download google-services.json** and replace `android/app/google-services.json` in the project.
3. Run:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```
4. Try login again. If you still see `empty reCAPTCHA token` in logs but no error in the app, the 25s timeout will at least clear the loading and show "Request timed out"; adding SHA-1 (see above) and using the new `google-services.json` usually fixes the hang.
