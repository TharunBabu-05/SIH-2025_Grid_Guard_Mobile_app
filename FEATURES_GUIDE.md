# Grid Guard App - Features & Instructions

## 🎯 New Features Added

### 1. **Remote Relay Control** 🔌
- Control relays for all three phases (R, Y, B) remotely from the app
- GPIO Pins controlled: Pin 25 (R), Pin 26 (Y), Pin 27 (B)
- Visual relay control panel in dashboard with color-coded buttons
- HTTP communication with ESP32 Access Point at `192.168.4.1`
- Real-time feedback on successful/failed operations

### 2. **Local Data Storage** 💾
- All sensor data automatically saved to local database (Hive)
- Stores: Voltage, Current, Power, and Status for all 3 phases
- Auto-pruning: Maintains maximum 10,000 records (oldest deleted first)
- Runs completely offline - no internet required
- Data persists even after app restart

### 3. **History & Download** 📊
- View all stored sensor readings with timestamps
- Filter data by date range (start date to end date)
- Export filtered data to Excel (.xlsx) format
- Statistics display: Total records count, filtered records count
- Excel file saved to device storage for external analysis
- Clear all data option with confirmation dialog

---

## 📱 App Features Overview

### Dashboard Screen
- **Real-time Monitoring**: Live voltage, current, and power readings
- **Phase Gauges**: Circular gauges showing R/Y/B phase values
- **Relay Control Panel**: Toggle relays for each phase remotely
- **Fault Log Panel**: Recent fault detections with timestamps
- **Power Analysis**: Total power, energy consumption, load factor

### Phase Graphs Screen
- **Phase Selection**: Switch between R, Y, B phases
- **Voltage vs Current Graphs**: Real-time comparison charts
- **Compact View**: 300px height graphs optimized for mobile
- **Live Values**: Current readings displayed above graphs

### History & Download Screen
- **Date Range Picker**: Select start and end dates for filtering
- **Data List**: Scrollable list of all recorded sensor data
- **Export to Excel**: Download filtered data as .xlsx file
- **Clear Data**: Remove all stored records with confirmation

---

## 🚀 How to Use

### Initial Setup
1. **Connect to ESP32 Access Point**
   - WiFi SSID: `ESP32-HUB`
   - Password: `12345678`
   - IP Address: `192.168.4.1` (auto-configured)

2. **Launch App**
   - App will automatically connect to WebSocket on port 81
   - Real-time data streaming starts immediately

### Using Relay Control
1. Open **Dashboard Screen**
2. Find **Relay Control Panel** below the phase meters
3. Tap the phase button (R/Y/B) to toggle the relay
4. Wait for confirmation message:
   - ✅ Green snackbar = Success
   - ❌ Red snackbar = Failed
5. Relay state updates sent to ESP32 via HTTP

### Viewing & Exporting Data
1. Open side menu (hamburger icon)
2. Select **"History & Download"**
3. **To View All Data**: Scroll through the list
4. **To Filter Data**:
   - Tap "Select Range" button
   - Choose start date and end date
   - Filtered results appear instantly
5. **To Export**:
   - Tap download icon in app bar
   - Wait for "Exported to: [path]" message
   - File saved in device storage
6. **To Clear**:
   - Tap delete icon in app bar
   - Confirm deletion in dialog

---

## 🔧 Technical Details

### Data Storage (Hive)
- **Location**: Local device storage (NoSQL database)
- **Model**: SensorLog with 13 fields
  - timestamp (DateTime)
  - voltageR, currentR, powerR, statusR
  - voltageY, currentY, powerY, statusY
  - voltageB, currentB, powerB, statusB
- **Storage Limit**: 10,000 records (auto-pruned)
- **Initialization**: Automatic on app startup

### Relay Control (HTTP)
- **Protocol**: HTTP GET
- **Endpoint**: `http://192.168.4.1/cmd?pin=X&state=Y`
- **Timeout**: 5 seconds
- **Pins**: 25 (R), 26 (Y), 27 (B)
- **Communication Flow**:
  1. Flutter App → HTTP GET → ESP32 Receiver (192.168.4.1)
  2. ESP32 Receiver → ESP-NOW → ESP32 Sender
  3. ESP32 Sender → GPIO Control → Relay Switch

### Excel Export
- **Format**: .xlsx (Excel 2007+)
- **Headers**: Timestamp, 3-phase V/I/P/Status (13 columns)
- **File Name**: `sensor_data_YYYYMMDD_HHmmss.xlsx`
- **Location**: `/storage/emulated/0/Android/data/com.example.app_sih/files/`
- **Permission**: Automatic storage permission request

---

## 📂 File Structure

### New Files Created:
```
lib/
├── models/
│   ├── sensor_log.dart           # Hive model for data storage
│   └── sensor_log.g.dart          # Generated Hive adapter
├── services/
│   ├── storage_service.dart       # Hive database operations
│   └── relay_service.dart         # HTTP relay control
├── screens/
│   └── history_download_screen.dart  # History & export UI
└── widgets/
    └── relay_control_panel.dart   # Relay control widget
```

### Modified Files:
- `lib/main.dart` - Added Hive initialization
- `lib/providers/phase_data_provider.dart` - Added data saving & relay methods
- `lib/screens/dashboard_screen.dart` - Added relay panel & history navigation

---

## 🎨 UI Components

### Relay Control Panel
- **Location**: Dashboard (below phase meters)
- **Layout**: 3 buttons (R/Y/B) in a row
- **Colors**: Red (R), Yellow (Y), Blue (B)
- **States**: Normal / Loading (spinner)
- **Feedback**: SnackBar messages

### History List Item
- **Timestamp**: Format: "MMM dd, yyyy - HH:mm:ss"
- **Phase Data**: 3 lines (R/Y/B) with V/I/P values
- **Color**: Phase color-coded (red/yellow/blue)
- **Sorting**: Newest first (reversed order)

### Statistics Cards
- **Total Records**: All stored data count
- **Filtered**: Current filter result count
- **Style**: Card with large number + label

---

## 📊 Data Flow

### Real-time Data Storage:
```
ESP32 Sender (Sensors)
    ↓ ESP-NOW (2-10ms)
ESP32 Receiver (AP + WebSocket)
    ↓ WebSocket (200ms interval)
Flutter App (WebSocketService)
    ↓ State Update
PhaseDataProvider
    ↓ Auto-save
StorageService.saveLog()
    ↓ Persist
Hive Database (Local Storage)
```

### Relay Control Flow:
```
User Tap (Relay Button)
    ↓
RelayControlPanel Widget
    ↓ async call
PhaseDataProvider.toggleRelayX()
    ↓
RelayService.toggleRelayX()
    ↓ HTTP GET
ESP32 Receiver (192.168.4.1/cmd)
    ↓ ESP-NOW
ESP32 Sender (GPIO Control)
    ↓ Digital Write
Relay Module (Pin 25/26/27)
```

---

## 🛠️ Building & Running

### Generate Hive Adapters (if models change):
```bash
cd c:\Users\tharu\app_sih
flutter pub run build_runner build --delete-conflicting-outputs
```

### Build APK:
```bash
flutter build apk --release
```

### Install on Device:
```bash
flutter install
```

### Run in Debug Mode:
```bash
flutter run
```

---

## 📝 Notes

1. **Storage Limit**: App keeps only last 10,000 records to prevent storage issues
2. **Network**: Must be connected to ESP32-HUB WiFi for relay control
3. **Excel Files**: Check device file manager → Android/data/com.example.app_sih/files/
4. **Permissions**: Storage permission requested automatically on first export
5. **Error Handling**: All services include try-catch blocks with console logging

---

## 🎯 Testing Checklist

### Relay Control:
- [ ] Tap Phase R relay button → Check GPIO Pin 25 state
- [ ] Tap Phase Y relay button → Check GPIO Pin 26 state
- [ ] Tap Phase B relay button → Check GPIO Pin 27 state
- [ ] Verify loading spinner appears during operation
- [ ] Verify success/failure messages display

### Data Storage:
- [ ] Run app for 5 minutes → Check data saved in Hive
- [ ] Close and reopen app → Verify data persists
- [ ] Add 100+ records → Verify auto-pruning works

### History & Export:
- [ ] Open History screen → Verify all records display
- [ ] Select date range → Verify filtering works
- [ ] Export to Excel → Check file in device storage
- [ ] Open Excel file → Verify all columns present
- [ ] Clear all data → Verify confirmation dialog

---

## 🚨 Troubleshooting

### Relay Control Not Working:
1. Verify ESP32 WiFi connection (ESP32-HUB)
2. Check ESP32 serial monitor for `/cmd` endpoint hits
3. Verify pins 25/26/27 configured in ESP32_Sender.ino
4. Test HTTP endpoint manually: `http://192.168.4.1/cmd?pin=25&state=1`

### Data Not Saving:
1. Check console for Hive initialization errors
2. Verify `StorageService.init()` called in main.dart
3. Check device storage available space
4. Verify WebSocket receiving data (check console logs)

### Excel Export Failed:
1. Check storage permission granted
2. Verify external storage directory accessible
3. Check console for error messages
4. Try clearing app data and re-install

---

## 📌 Version Info
- **App Name**: Grid Guard
- **Package**: com.example.app_sih
- **Flutter Version**: 3.8.1
- **Dart SDK**: >=3.5.4 <4.0.0
- **Database**: Hive 2.2.3
- **Excel**: excel 4.0.2
- **HTTP**: http 1.1.2

---

## 👨‍💻 Developer Notes

### Key Dependencies:
- `hive: ^2.2.3` - NoSQL database
- `hive_flutter: ^1.1.0` - Flutter integration
- `excel: ^4.0.2` - Excel file generation
- `http: ^1.1.2` - HTTP requests
- `path_provider: ^2.1.1` - File system access
- `permission_handler: ^11.1.0` - Storage permissions

### State Management:
- Provider pattern for real-time data
- Hive for persistent storage
- HTTP for one-time commands

### Error Handling:
- All async operations wrapped in try-catch
- User-friendly error messages via SnackBar
- Console logging for debugging

---

**🎉 All features implemented and ready for testing!**
