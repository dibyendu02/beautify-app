# Social Authentication Setup Guide

This guide walks you through setting up social authentication for the Beautify Flutter app.

## Prerequisites

1. Flutter app with the required dependencies installed
2. Firebase project (for Google Sign-In)
3. Facebook Developer account
4. Apple Developer account (for Apple Sign-In on iOS)

## 1. Google Sign-In Setup

### Firebase Console Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project or create a new one
3. Navigate to **Authentication** > **Sign-in method**
4. Enable **Google** sign-in provider
5. Download the configuration files:
   - For Android: `google-services.json` → Place in `android/app/`
   - For iOS: `GoogleService-Info.plist` → Place in `ios/Runner/`

### Android Configuration

1. Update `android/app/src/main/res/values/strings.xml`:
   ```xml
   <string name="default_web_client_id">YOUR_ACTUAL_GOOGLE_CLIENT_ID</string>
   ```
   
2. The Google Client ID can be found in your `google-services.json` file under `oauth_client` > `client_id`

### iOS Configuration

1. Update `ios/Runner/Info.plist`:
   ```xml
   <string>com.googleusercontent.apps.YOUR_ACTUAL_GOOGLE_CLIENT_ID</string>
   ```
   
2. The reversed client ID can be found in your `GoogleService-Info.plist` file under `REVERSED_CLIENT_ID`

## 2. Facebook Login Setup

### Facebook Developer Console

1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Create a new app or select existing one
3. Add **Facebook Login** product
4. Configure the following:
   - Valid OAuth Redirect URIs
   - App Domains
   - Platform settings (iOS/Android)

### Android Configuration

1. Update `android/app/src/main/res/values/strings.xml`:
   ```xml
   <string name="facebook_app_id">YOUR_ACTUAL_FACEBOOK_APP_ID</string>
   ```

2. Generate Key Hash for Android:
   ```bash
   keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore | openssl sha1 -binary | openssl base64
   ```
   Add this hash to your Facebook app settings under Android platform.

### iOS Configuration

1. Update `ios/Runner/Info.plist`:
   ```xml
   <key>FacebookAppID</key>
   <string>YOUR_ACTUAL_FACEBOOK_APP_ID</string>
   <key>FacebookClientToken</key>
   <string>YOUR_ACTUAL_FACEBOOK_CLIENT_TOKEN</string>
   ```

2. In Facebook App settings, add your iOS Bundle ID

## 3. Apple Sign-In Setup (iOS Only)

### Apple Developer Console

1. Go to [Apple Developer Console](https://developer.apple.com/)
2. Navigate to **Certificates, Identifiers & Profiles**
3. Select your App ID
4. Enable **Sign In with Apple** capability
5. Configure your app's bundle identifier

### Xcode Configuration

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the Runner target
3. Go to **Signing & Capabilities**
4. Add **Sign In with Apple** capability

### Backend Configuration

Your backend needs to verify Apple ID tokens. The app sends the following data to your backend:

```json
{
  "identity_token": "JWT_TOKEN",
  "authorization_code": "AUTH_CODE",
  "user_identifier": "USER_ID",
  "given_name": "FIRST_NAME",
  "family_name": "LAST_NAME",
  "email": "USER_EMAIL",
  "nonce": "RANDOM_NONCE"
}
```

## 4. Backend Integration

Ensure your backend handles these endpoints:

### Google Sign-In
```
POST /auth/social/google
Body: { "access_token": "...", "id_token": "..." }
```

### Facebook Login
```
POST /auth/social/facebook
Body: { "access_token": "..." }
```

### Apple Sign-In
```
POST /auth/social/apple
Body: { "identity_token": "...", "authorization_code": "...", ... }
```

### Provider Status Check
```
GET /auth/social/status
Response: { "google": true, "facebook": true, "apple": true }
```

All endpoints should return:
```json
{
  "user": { /* User object */ },
  "access_token": "JWT_TOKEN",
  "refresh_token": "REFRESH_TOKEN"
}
```

## 5. Testing

1. **Android Testing:**
   - Use debug keystore for development
   - Test on physical device for best results

2. **iOS Testing:**
   - Apple Sign-In only works on physical devices
   - Simulator testing is limited

3. **Development vs Production:**
   - Use different Firebase projects for dev/prod
   - Configure separate Facebook apps for environments
   - Update configuration files accordingly

## Security Considerations

1. **Nonce Validation:** Apple Sign-In implements nonce validation for security
2. **Token Verification:** Backend should verify all social tokens
3. **HTTPS Only:** All redirect URIs must use HTTPS in production
4. **Bundle ID/Package Name:** Must match exactly in all configurations

## Troubleshooting

### Common Issues

1. **Google Sign-In fails:**
   - Check SHA-1 fingerprint in Firebase
   - Verify google-services.json is correctly placed
   - Ensure reversed client ID is correct

2. **Facebook Login fails:**
   - Verify Facebook App ID and client token
   - Check key hash for Android
   - Ensure app is not in development mode for production

3. **Apple Sign-In unavailable:**
   - Only works on iOS 13+
   - Requires physical device for testing
   - Check Apple Developer account settings

### Debug Commands

```bash
# Check Android SHA-1 fingerprint
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# Generate Facebook key hash
keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore | openssl sha1 -binary | openssl base64
```

## Support

For issues related to social authentication setup, check:
1. Platform-specific documentation (Google, Facebook, Apple)
2. Flutter plugin documentation
3. Backend API implementation