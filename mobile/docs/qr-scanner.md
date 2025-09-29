# QR Scanner Integration for CorFA

## Overview

CorFA includes a built-in QR code scanner that allows users to quickly add server connections by scanning QR codes. This feature is particularly useful for banking system integration and other enterprise authentication scenarios.

## Features

### 🔍 **QR Code Scanning**
- **Camera Integration** - Uses device camera for real-time scanning
- **Flash Toggle** - Built-in flashlight for low-light conditions
- **Visual Feedback** - Clear scanning animation and success states
- **Error Handling** - Comprehensive error messages for invalid codes
- **Haptic Feedback** - Vibration when QR code is successfully detected

### 📱 **User Interface**
- **App Bar Integration** - QR scanner icon in Connections page header
- **Empty State Support** - "Scan QR Code" button when no servers exist
- **Full-Screen Scanner** - Dedicated scanning interface
- **Instructions** - Clear guidance for optimal scanning

### 🔒 **Security Features**
- **Data Validation** - Validates required fields in QR codes
- **Safe Parsing** - Handles malformed data gracefully
- **Server Verification** - Tests connection after adding server
- **Audit Trail** - Logs all QR code scanning activities

## QR Code Format

### Supported Format
CorFA supports QR codes with query string format containing server configuration data:

```
name=Server%20Name&baseUrl=https://api.example.com&apiKey=key123&webhookUrl=https://corfa.app/webhooks/server&webhookSecret=secret456
```

### Required Parameters
- `name` - Display name for the server
- `baseUrl` or `url` - Server API endpoint URL

### Optional Parameters
- `apiKey` - Authentication key for the server
- `webhookUrl` - Webhook endpoint for receiving requests
- `webhookSecret` - Secret for webhook validation

### Example QR Codes

#### Basic Server
```
name=Production%20API&baseUrl=https://api.company.com
```

#### Full Configuration
```
name=Core%20Banking%20System&baseUrl=https://banking-api.com&apiKey=user123&webhookUrl=https://corfa.app/webhooks/banking&webhookSecret=secret456
```

## Usage

### Quick Access Guide

```
CorFA App
├── Dashboard Tab
├── History Tab  
└── Settings Tab
    ├── Profile Section
    ├── Security Section
    ├── Notifications Section
    └── Advanced Section
        └── Connections >  ← Tap here
            ├── [QR Scanner Icon] ← In app bar
            ├── [Add Server Icon] ← In app bar
            └── [Scan QR Code Button] ← If no servers
```

### For End Users

#### 1. Access QR Scanner
**Method 1: Via App Bar**
- Open CorFA app
- Go to **Settings** tab (bottom navigation)
- Tap **"Connections >"** in Advanced Settings
- Tap the **QR scanner icon** (📱) in the top-right corner of the app bar

**Method 2: Via Empty State**
- Open CorFA app
- Go to **Settings** tab (bottom navigation)
- Tap **"Connections >"** in Advanced Settings
- If no servers are configured, tap **"Scan QR Code"** button

**Method 3: Direct Navigation**
- From any screen, tap the **Settings** tab
- Scroll down to **Advanced** section
- Tap **"Connections >"**
- Use QR scanner from there

#### 2. Scan QR Code
- Point camera at QR code
- Ensure code is clearly visible and well-lit
- Use flash if needed (tap flash icon)
- Wait for success confirmation

#### 3. Server Added
- Server automatically appears in connections list
- Connection is tested automatically
- Ready for authentication requests

### For Banking System Integration

#### 1. Generate QR Code
```javascript
// Example: Generate QR code for user registration
const qrData = {
  name: 'Core Banking System',
  baseUrl: 'https://banking-api.com',
  apiKey: 'user_' + userId,
  webhookUrl: 'https://corfa.app/webhooks/banking/' + userId,
  webhookSecret: generateSecureSecret()
};

const qrCodeString = new URLSearchParams(qrData).toString();
// Generate QR code with qrCodeString
```

#### 2. User Registration Flow
1. **Banking system** displays QR code to user
2. **User scans** QR code with CorFA
3. **CorFA validates** and adds server
4. **Server appears** in connections list
5. **Ready for 2FA** - banking system can send requests

## Technical Implementation

### Dependencies
```yaml
dependencies:
  mobile_scanner: ^5.0.0  # QR code scanning
```

### Core Components

#### QRScannerWidget
```dart
class QRScannerWidget extends StatefulWidget {
  final Function(String) onQRCodeScanned;
  final String? title;
  final String? subtitle;
}
```

#### Key Methods
- `_onDetect()` - Handles QR code detection
- `_toggleFlash()` - Controls camera flash
- `_resumeScanning()` - Restarts scanning after success

### Integration Points

#### Connections Page
- **App Bar Icon** - QR scanner button
- **Empty State** - Dual buttons for scanning and manual entry
- **Server Management** - Automatic server addition after scanning

#### Server Management Service
- **Automatic Addition** - Servers added via QR scanning
- **Validation** - Connection testing after addition
- **Storage** - Persistent server configuration

## Security Considerations

### QR Code Security
- **Short Expiration** - QR codes should expire quickly (5-10 minutes)
- **One-time Use** - Codes should be invalidated after scanning
- **Encrypted Data** - Sensitive information should be encrypted
- **Rate Limiting** - Prevent brute force scanning attempts

### Data Validation
- **Required Fields** - Server URL must be present
- **URL Validation** - Ensures valid URL format
- **Error Handling** - Clear error messages for invalid codes
- **Safe Parsing** - Handles malformed data gracefully

### Integration Security
- **HTTPS Only** - All server communications encrypted
- **Webhook Secrets** - Individual secrets per server
- **Signature Validation** - Verify webhook authenticity
- **Audit Logging** - Track all scanning activities

## Error Handling

### Common Errors
- **Invalid QR Code** - Malformed or missing data
- **Missing URL** - Required baseUrl parameter missing
- **Connection Failed** - Server not reachable
- **Permission Denied** - Camera access not granted

### Error Messages
- Clear, user-friendly error descriptions
- Suggestions for resolving issues
- Fallback to manual server entry

## Best Practices

### For Developers
- **Test QR Codes** - Validate with various formats
- **Handle Edge Cases** - Malformed data, network issues
- **User Experience** - Clear instructions and feedback
- **Security** - Validate all input data

### For Banking Integration
- **Generate Secure Codes** - Use proper encryption
- **Time-Limited Codes** - Short expiration times
- **User Verification** - Confirm user identity
- **Audit Trail** - Log all registration attempts

## Troubleshooting

### Common Issues

#### Finding the QR Scanner
1. **"I can't find the QR scanner"**
   - Make sure you're in the **Settings** tab (not Dashboard or History)
   - Scroll down to the **Advanced** section
   - Tap **"Connections >"** (not just "Connections")
   - Look for the QR scanner icon (📱) in the top-right corner

2. **"QR scanner icon is not visible"**
   - Ensure you're on the Connections page (not the main Settings page)
   - The icon appears in the app bar next to the "+" (Add Server) icon
   - If you don't see it, try refreshing the page

3. **"I only see 'Add Server' button"**
   - This means you're in the empty state (no servers configured)
   - Look for the **"Scan QR Code"** button next to **"Add Server"**
   - Both buttons should be visible in the center of the screen

#### Technical Issues
1. **Camera Not Working** - Check permissions
2. **QR Code Not Detected** - Ensure good lighting
3. **Invalid Format** - Check QR code data format
4. **Connection Failed** - Verify server URL

### Solutions
- **Navigation**: Settings → Advanced → Connections >
- **Permissions**: Grant camera permissions when prompted
- **Lighting**: Use flash in low light conditions
- **Format**: Validate QR code data format matches requirements
- **Network**: Check internet connectivity

## Future Enhancements

### Planned Features
- **Batch Scanning** - Multiple servers at once
- **Custom Formats** - Support for additional data formats
- **Offline Mode** - Cache scanned data
- **Advanced Validation** - More sophisticated data validation

### Integration Improvements
- **Biometric Verification** - Additional security layer
- **Device Binding** - Associate with specific devices
- **Push Notifications** - Real-time server updates
- **Analytics** - Usage tracking and insights

## Support

For technical support or questions about QR scanner integration:
- Check error messages in the app
- Verify QR code format matches requirements
- Ensure camera permissions are granted
- Contact development team for advanced issues

---

*Last updated: September 2024*
*Version: 1.0.0*
