# Facebook Authentication Setup Guide

This guide will help you set up Facebook authentication for your Flutter app.

## Prerequisites

1. **Facebook Developer Account**: You need a Facebook Developer account
2. **Facebook App**: Create a Facebook app in the Facebook Developer Console

## Step 1: Create Facebook App

1. Go to [Facebook Developers](https://developers.facebook.com/)
2. Click "My Apps" → "Create App"
3. Choose "Consumer" as the app type
4. Fill in the required information:
   - App Name: `Kuikwit` (or your preferred name)
   - App Contact Email: Your email address
   - App Purpose: Choose appropriate purpose

## Step 2: Configure Facebook App

### 2.1 Add Facebook Login Product
1. In your app dashboard, click "Add Product"
2. Find "Facebook Login" and click "Set Up"
3. Choose "Android" and "iOS" platforms

### 2.2 Configure Android
1. Click "Android" under Facebook Login
2. Add your Android package name: `com.example.kuikwit` (or your actual package name)
3. Add your key hash:
   ```bash
   # For debug key
   keytool -exportcert -alias androiddebugkey -keystore ~/.android/debug.keystore | openssl sha1 -binary | openssl base64
   
   # For release key (replace with your keystore path)
   keytool -exportcert -alias YOUR_ALIAS -keystore YOUR_KEYSTORE_PATH | openssl sha1 -binary | openssl base64
   ```
4. Add your class name: `com.example.kuikwit.MainActivity`

### 2.3 Configure iOS
1. Click "iOS" under Facebook Login
2. Add your iOS bundle ID: `com.example.kuikwit` (or your actual bundle ID)
3. Add your App Store ID (if available)

## Step 3: Get App Credentials

From your Facebook app dashboard:
1. Go to "Settings" → "Basic"
2. Copy your **App ID** and **App Secret**
3. Copy your **Client Token** (from "Settings" → "Advanced")

## Step 4: Update App Configuration

### 4.1 Update Android Configuration

Edit `android/app/src/main/res/values/strings.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Kuikwit</string>
    
    <!-- Replace with your actual Facebook credentials -->
    <string name="facebook_app_id">YOUR_ACTUAL_FACEBOOK_APP_ID</string>
    <string name="facebook_client_token">YOUR_ACTUAL_FACEBOOK_CLIENT_TOKEN</string>
    <string name="fb_login_protocol_scheme">fbYOUR_ACTUAL_FACEBOOK_APP_ID</string>
</resources>
```

### 4.2 Update iOS Configuration

Edit `ios/Runner/Info.plist` and replace the placeholder values:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>FacebookAuth</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>fbYOUR_ACTUAL_FACEBOOK_APP_ID</string>
        </array>
    </dict>
</array>
<key>FacebookAppID</key>
<string>YOUR_ACTUAL_FACEBOOK_APP_ID</string>
<key>FacebookClientToken</key>
<string>YOUR_ACTUAL_FACEBOOK_CLIENT_TOKEN</string>
```

## Step 5: Configure App Permissions

In your Facebook app dashboard:
1. Go to "Products" → "Facebook Login" → "Settings"
2. Add the following permissions:
   - `email`
   - `public_profile`
   - `pages_manage_metadata`
   - `pages_read_engagement`

## Step 6: Test the Integration

1. Run your Flutter app
2. Navigate to the Facebook integration screen
3. Click "Connect to Facebook"
4. You should see the Facebook login dialog
5. After successful login, you should see your Facebook pages

## Troubleshooting

### Common Issues

1. **"Invalid Key Hash" Error**:
   - Make sure you've added the correct key hash to your Facebook app
   - Use the debug key hash for development, release key hash for production

2. **"App Not Setup" Error**:
   - Make sure your Facebook app is properly configured
   - Check that all required permissions are granted

3. **"Invalid App ID" Error**:
   - Verify that your App ID is correct in the configuration files
   - Make sure there are no extra spaces or characters

4. **iOS Build Issues**:
   - Make sure you've run `pod install` in the `ios` directory
   - Check that the Facebook SDK is properly linked

### Debug Steps

1. Check Facebook app status in the developer console
2. Verify all configuration files are updated
3. Test with a different Facebook account
4. Check device logs for detailed error messages

## Security Notes

1. **Never commit your App Secret to version control**
2. **Use different Facebook apps for development and production**
3. **Regularly rotate your App Secret**
4. **Monitor your app's usage in Facebook Analytics**

## Additional Resources

- [Facebook Login for Android](https://developers.facebook.com/docs/facebook-login/android)
- [Facebook Login for iOS](https://developers.facebook.com/docs/facebook-login/ios)
- [Flutter Facebook Auth Plugin](https://pub.dev/packages/flutter_facebook_auth)

## Support

If you encounter issues:
1. Check the Facebook Developer Console for error logs
2. Review the Flutter Facebook Auth plugin documentation
3. Check device logs for detailed error messages
4. Ensure your Facebook app is approved for production use (if needed)
