# Quick Start Guide - KSEBL Monitoring App

## 🚀 Get Started in 5 Minutes!

### Step 1: Run the App
```bash
cd c:\Users\tharu\app_sih
flutter run
```

### Step 2: Navigate to Dashboard
- On the login screen, click **"Go to Dashboard"** button
- (Firebase is not configured yet, so use the bypass button)

### Step 3: Configure ESP32 Connection
1. Click the **Settings (⚙️)** icon in the app bar
2. Enter your ESP32 IP address (default: `10.189.10.133`)
3. Click **Connect**
4. Watch the connection status indicator turn **Green (Live)**

### Step 4: Monitor Real-Time Data
- **Phase Tabs**: Switch between R, Y, B phases
- **Gauges**: View voltage (0-15V) and current (0-1.6A)
- **Chart**: See historical data (last 12 points)
- **Fault Panel**: Monitor detected faults on the right
- **Power Section**: Track energy consumption below

---

## 📱 Main Features At a Glance

| Feature | Location | Description |
|---------|----------|-------------|
| **Connection Status** | Top-right (green/red dot) | Shows Live/Offline |
| **Phase Selector** | Top of meter box | R / Y / B tabs |
| **Voltage Gauge** | Left gauge | 0-15V range |
| **Current Gauge** | Right gauge | 0-1.6A range |
| **Live Chart** | Bottom of meter box | Last 12 data points |
| **Fault Logs** | Right panel (top) | Recent 10 faults |
| **Fault Status** | Right panel (bottom) | Resolution tracking |
| **Power Cards** | Bottom section | Real-time, Energy, Cost, Load |

---

## 🔧 Testing Without ESP32

The app works in **offline mode** for testing:

1. Launch the app
2. Go to dashboard
3. UI elements are visible
4. State management is functional
5. Navigation works
6. No data will be displayed (waiting for ESP32)

---

## 🌐 Testing With ESP32

### Prerequisites
- ESP32 running with WebSocket server on port 81
- Both devices on same WiFi network
- ESP32 broadcasting sensor data

### Steps
1. Find ESP32 IP from serial monitor
2. Enter IP in app settings
3. Click reconnect/refresh
4. Watch data flow in real-time!

### Expected Behavior
- Connection status: **Green (Live)**
- Gauges animate with real values
- Chart updates every 250ms
- Faults appear instantly when detected
- Power metrics calculate automatically

---

## 🎯 Key Interactions

### Change Phase View
- Tap **R Phase**, **Y Phase**, or **B Phase** tab
- Gauges and chart update for selected phase

### Resolve Faults
- Scroll to "Fault Status" section (right panel)
- Check the checkbox next to resolved fault
- Counter updates: "X/Y Resolved"

### Reset Energy Counter
- Scroll to "System Status Monitor" card (bottom-right)
- Click **"Reset Energy"** button
- Total energy resets to 0 Wh

### Refresh Connection
- Click **refresh icon** in top-right
- Forces WebSocket reconnection
- Useful if connection drops

---

## 📊 Understanding the Dashboard

### Phase Status Colors
| Status | Color | Meaning |
|--------|-------|---------|
| NORMAL | 🟢 Green | All systems operational |
| WARNING | 🟡 Yellow | Current drop detected |
| CRITICAL | 🔴 Red | Phase cut / Major fault |

### Fault Types
| Type | Description |
|------|-------------|
| PHASE_CUT | Complete phase disconnection (0A) |
| LOAD_DROP | Significant current drop below baseline |

### Power Metrics
| Metric | Formula | Unit |
|--------|---------|------|
| Real-time Power | V × I (all phases) | W |
| Total Energy | ∫ Power × time | Wh |
| Cost | Energy × ₹7.50/kWh | ₹ |
| Load Factor | (Power / 15000) × 100 | % |

---

## 🐛 Troubleshooting

### "Offline" Status Persists
- ✓ Check ESP32 IP address
- ✓ Verify ESP32 is on and connected to WiFi
- ✓ Ensure both devices on same network
- ✓ Try manual reconnect (refresh button)

### No Data Displaying
- ✓ Connection status should be green
- ✓ Check ESP32 serial monitor for broadcasts
- ✓ Verify WebSocket port 81 is open
- ✓ Restart app

### Gauges Not Animating
- ✓ Check if data is being received
- ✓ Look for voltage/current values
- ✓ Verify values are within range (0-15V, 0-1.6A)

### Chart is Empty
- ✓ Wait for at least 1 data point (250ms)
- ✓ Check historical data buffer
- ✓ Ensure phase data is updating

---

## 🔐 Firebase Setup (Optional)

To enable full authentication:

1. **Create Firebase Project**
   - Go to https://console.firebase.google.com/
   - Create new project: "KSEBL Monitoring"

2. **Add Android App**
   - Package: `com.ksebl.ksebl_monitoring`
   - Download `google-services.json`
   - Place in: `app_sih/android/app/`

3. **Enable Authentication**
   - Firebase Console → Authentication
   - Enable "Email/Password" sign-in

4. **Create User**
   - Add test user in Firebase Console
   - Set custom claim: `isEngineer: true`

5. **Update main.dart**
   ```dart
   // Uncomment line 11 in main.dart:
   await Firebase.initializeApp();
   ```

6. **Run App**
   - Now login screen will use Firebase
   - Authentication fully functional

---

## 📦 Building APK

### Debug Build (for testing)
```bash
flutter build apk --debug
```
Location: `build/app/outputs/flutter-apk/app-debug.apk`

### Release Build (for distribution)
```bash
flutter build apk --release
```
Location: `build/app/outputs/flutter-apk/app-release.apk`

Transfer APK to Android device and install!

---

## 📁 Project Structure Quick Reference

```
lib/
├── main.dart                  # App entry
├── config/
│   └── app_config.dart        # Colors, constants
├── models/                    # Data structures
├── providers/                 # State management
├── screens/
│   ├── login_screen.dart      # Authentication
│   └── dashboard_screen.dart  # Main monitor
├── services/
│   ├── websocket_service.dart # ESP32 connection
│   └── auth_service.dart      # Firebase auth
└── widgets/                   # Reusable UI components
```

---

## 🎨 Customization

### Change ESP32 Default IP
File: `lib/config/app_config.dart`
```dart
static const String defaultIp = '10.189.10.133'; // Change this
```

### Change Energy Rate
File: `lib/config/app_config.dart`
```dart
static const double energyRate = 7.50; // ₹/kWh
```

### Change Theme Colors
File: `lib/config/app_config.dart`
```dart
class AppColors {
  static const Color rPhase = Color(0xFFff6b6b); // Red
  static const Color yPhase = Color(0xFFffd93d); // Yellow
  static const Color bPhase = Color(0xFF6bcbff); // Blue
  // ... modify as needed
}
```

---

## ✅ Checklist Before First Run

- [ ] Flutter SDK installed (flutter --version)
- [ ] Dependencies installed (flutter pub get)
- [ ] Android device connected OR emulator running
- [ ] ESP32 IP address known (optional for first test)
- [ ] USB debugging enabled on Android device

---

## 🎓 Learn More

- **Complete Guide**: See `FLUTTER_APP_DEVELOPMENT_GUIDE.md`
- **Development Summary**: See `DEVELOPMENT_SUMMARY.md`
- **Flutter Docs**: https://docs.flutter.dev/
- **Provider State Management**: https://pub.dev/packages/provider
- **FL Chart**: https://pub.dev/packages/fl_chart

---

## 🆘 Need Help?

1. Check error messages in terminal
2. Run `flutter doctor` to verify setup
3. Review `DEVELOPMENT_SUMMARY.md` for architecture
4. Check ESP32 serial monitor for debugging
5. Verify WebSocket messages with browser tools

---

**You're all set! 🎉**

Start the app, connect your ESP32, and monitor your 3-phase system in real-time!
