# 🔌 Grid Guard - 3-Phase Fault Detection & Monitoring System

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-02569B?logo=flutter)
![ESP32](https://img.shields.io/badge/ESP32-Microcontroller-E7352C?logo=espressif)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase)
![License](https://img.shields.io/badge/License-MIT-green)

**A real-time electrical fault detection and monitoring system for 3-phase power distribution networks**

[Features](#-features) • [Architecture](#-system-architecture) • [Hardware Setup](#-hardware-setup) • [Installation](#-installation--setup) • [Usage](#-usage)

</div>

---

## 📋 Table of Contents

1. [Project Overview](#-project-overview)
2. [System Architecture](#-system-architecture)
3. [Hardware Components](#-hardware-components)
4. [Communication Flow](#-communication-flow)
5. [ESP-NOW Protocol](#-esp-now-protocol-explained)
6. [Fault Detection Mechanism](#-fault-detection-mechanism)
7. [Flutter Mobile App](#-flutter-mobile-app)
8. [Installation & Setup](#-installation--setup)
9. [API Reference](#-api-reference)
10. [Features](#-features)
11. [Troubleshooting](#-troubleshooting)

---

## 🎯 Project Overview

**Grid Guard** (KSEBL Monitoring) is a comprehensive IoT-based power distribution monitoring system designed for Kerala State Electricity Board Limited (KSEBL). The system provides:

- **Real-time monitoring** of voltage, current, and power across 3 phases (R, Y, B)
- **Automatic fault detection** with precise location identification
- **RC timing-based distance calculation** to pinpoint fault location (pole number)
- **Mobile app dashboard** for remote monitoring and relay control
- **Bidirectional communication** between hardware and mobile app

### Key Innovation

The system uses **ESP-NOW protocol** for ultra-low latency (2-10ms) wireless communication between sensor nodes and the gateway, combined with **WebSocket** for real-time mobile app connectivity.

---

## 🏗 System Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          GRID GUARD SYSTEM ARCHITECTURE                      │
└─────────────────────────────────────────────────────────────────────────────┘

┌──────────────────┐         ESP-NOW          ┌──────────────────┐
│   ESP32 #1       │      (2-10ms latency)    │   ESP32 #2       │
│  SENSOR NODE     │ ========================>│  GATEWAY/HUB     │
│                  │                          │                  │
│  • ADS1115 ADC   │     MAC: E8:6B:EA:CF:    │  • WiFi AP Mode  │
│  • Current Sense │          3A:84           │  • WebSocket:81  │
│  • RC Circuit    │<======================== │  • HTTP Server   │
│  • 3 Relays      │    GPIO Control Commands │                  │
│  • LoRa Module   │                          │                  │
└──────────────────┘                          └────────┬─────────┘
        │                                              │
        │                                              │ WiFi Connection
        │                                              │ (SSID: ESP32-HUB)
        │                                              │
        ▼                                              ▼
┌──────────────────┐                          ┌──────────────────┐
│  POWER LINES     │                          │  FLUTTER APP     │
│  (3-Phase R/Y/B) │                          │                  │
│                  │                          │  • Dashboard     │
│  Pole 1 ──────── │                          │  • Gauges/Charts │
│  Pole 2 ──────── │                          │  • Fault Logs    │
│  Pole 3 ──────── │                          │  • Relay Control │
│  Pole 4 ──────── │                          │  • Power Analysis│
│  Pole 5 ──────── │                          │                  │
└──────────────────┘                          └──────────────────┘
```

---

## 🔧 Hardware Components

### ESP32 #1 - Sensor Node

| Component | Purpose | Pin Configuration |
|-----------|---------|-------------------|
| **ADS1115** | 16-bit ADC for current sensing | I2C (SDA: 21, SCL: 22) |
| **Current Sensors** | ACS712/SCT-013 for 3-phase | ADC Channels 0, 2, 3 |
| **Relay Module** | 3-channel for phase isolation | GPIO 25, 26, 27 |
| **RC Circuit (P1)** | Distance measurement Phase 1 | OUT: 32, ADC: 34 |
| **RC Circuit (P2)** | Distance measurement Phase 2 | OUT: 33, ADC: 35 |
| **LoRa SX1278** | Long-range backup (optional) | SPI (CS:5, RST:14, IRQ:4) |

### ESP32 #2 - Gateway/Hub

| Component | Purpose | Configuration |
|-----------|---------|---------------|
| **WiFi AP** | Creates hotspot for app | SSID: `ESP32-HUB`, Password: `12345678` |
| **WebSocket Server** | Real-time data streaming | Port 81 |
| **HTTP Server** | Relay control API | Port 80 |
| **ESP-NOW** | Receive sensor data | Auto MAC detection |

---

## 📡 Communication Flow

### Complete Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              DATA FLOW SEQUENCE                              │
└─────────────────────────────────────────────────────────────────────────────┘

  PHASE 1: SENSOR DATA COLLECTION (ESP32 #1)
  ───────────────────────────────────────────

  [Current Sensors] ──► [ADS1115 ADC] ──► [Current Calculation (RMS)]
         │                                        │
         ▼                                        ▼
  [Voltage Simulation] ──────────────────► [Data Structure Assembly]
         │                                        │
         ▼                                        ▼
  [Fault Detection Logic] ◄────────────── [Threshold Comparison]
         │
         ├── Phase Cut Detection (I < 0.05A)
         │
         └── Load Drop Detection (ΔI > 0.1A from baseline)
                    │
                    ▼
  [RC Distance Measurement] ──► [Pole Location Calculation]


  PHASE 2: ESP-NOW TRANSMISSION
  ──────────────────────────────

  ┌─────────────────────────────────────────────────────────────────┐
  │  struct_message {                                                │
  │    voltageR, currentR, voltageY, currentY, voltageB, currentB   │
  │    cutP1, cutP2, baseP1, baseP2                                 │
  │    relay1, relay2, relay3                                       │
  │    rcTimeP1, rcTimeP2, poleP1, poleP2, distanceP1, distanceP2   │
  │    faultTypeP1[32], faultTypeP2[32], debugMessage[128]          │
  │    timestamp                                                     │
  │  }                                                               │
  └─────────────────────────────────────────────────────────────────┘
                    │
                    │  ESP-NOW Protocol (250 bytes max)
                    │  Target MAC: E8:6B:EA:CF:3A:84
                    │  Latency: 2-10ms
                    │
                    ▼

  PHASE 3: GATEWAY PROCESSING (ESP32 #2)
  ───────────────────────────────────────

  [ESP-NOW Receive Callback] ──► [Store Sender MAC] ──► [Add as Peer]
         │
         ▼
  [Data Processing] ──► [Power Calculation: P = V × I]
         │
         ▼
  [JSON Serialization] ──► [WebSocket Broadcast]
         │
         │  Every 200ms
         │
         ▼

  PHASE 4: MOBILE APP (Flutter)
  ─────────────────────────────

  [WebSocket Client] ──► [Stream Controller] ──► [PhaseDataProvider]
         │                                              │
         ▼                                              ▼
  [JSON Deserialization] ◄─────────────────── [State Management]
         │                                              │
         ▼                                              ▼
  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
  │  Dashboard UI    │  │  Fault Log Panel │  │  Power Analysis  │
  │  • Gauges        │  │  • FIFO Queue    │  │  • Energy (Wh)   │
  │  • Charts        │  │  • Resolution    │  │  • Cost (₹)      │
  │  • Phase Tabs    │  │  • Timestamps    │  │  • Load Factor   │
  └──────────────────┘  └──────────────────┘  └──────────────────┘
```

---

## 📻 ESP-NOW Protocol Explained

### What is ESP-NOW?

ESP-NOW is a connectionless wireless communication protocol developed by Espressif. Unlike WiFi which requires connection establishment, ESP-NOW allows direct device-to-device communication using MAC addresses.

### Why ESP-NOW for this Project?

| Feature | ESP-NOW | Traditional WiFi |
|---------|---------|------------------|
| **Latency** | 2-10ms | 50-200ms |
| **Connection** | Connectionless | Requires handshake |
| **Power** | Very low | Higher |
| **Range** | ~200m (open) | ~100m |
| **Reliability** | High | Network dependent |

### MAC Address Configuration

#### ESP32 #2 (Receiver/Gateway) MAC Address
```cpp
// The receiver's MAC address must be known by the sender
// This MAC is printed on ESP32 #2 startup
uint8_t receiverMac[] = {0xE8, 0x6B, 0xEA, 0xCF, 0x3A, 0x84};
```

#### Finding Your ESP32 MAC Address
```cpp
// Add this to setup() to print MAC address
Serial.print("MAC Address: ");
Serial.println(WiFi.macAddress());
```

### ESP-NOW Initialization (Sender - ESP32 #1)

```cpp
// 1. Set WiFi to Station Mode
WiFi.mode(WIFI_STA);

// 2. Initialize ESP-NOW
if (esp_now_init() != ESP_OK) {
    Serial.println("ESP-NOW init failed");
    return;
}

// 3. Register send callback
esp_now_register_send_cb(OnDataSent);

// 4. Register receive callback (for bidirectional)
esp_now_register_recv_cb(OnCommandRecv);

// 5. Add peer (ESP32 #2)
esp_now_peer_info_t peerInfo;
memcpy(peerInfo.peer_addr, receiverMac, 6);
peerInfo.channel = 0;
peerInfo.encrypt = false;
esp_now_add_peer(&peerInfo);
```

### ESP-NOW Initialization (Receiver - ESP32 #2)

```cpp
// 1. Set WiFi to AP+STA Mode (crucial!)
WiFi.mode(WIFI_AP_STA);

// 2. Start Access Point
WiFi.softAP("ESP32-HUB", "12345678");

// 3. Initialize ESP-NOW
esp_now_init();

// 4. Register receive callback
esp_now_register_recv_cb(OnDataRecv);

// 5. Auto-detect and add sender as peer (for bidirectional)
void OnDataRecv(const esp_now_recv_info *recv_info, const uint8_t *data, int len) {
    if (!senderMacKnown) {
        memcpy(senderMac, recv_info->src_addr, 6);
        senderMacKnown = true;
        // Add sender as peer for commands
        esp_now_add_peer(...);
    }
}
```

### Bidirectional Communication

```
┌──────────────┐                              ┌──────────────┐
│   ESP32 #1   │  ── Sensor Data ─────────►  │   ESP32 #2   │
│   (Sender)   │                              │  (Receiver)  │
│              │  ◄── GPIO Commands ───────  │              │
└──────────────┘                              └──────────────┘
```

**Command Structure:**
```cpp
typedef struct command_message {
    int pin;    // GPIO pin (25, 26, or 27)
    int state;  // HIGH (1) or LOW (0)
} command_message;
```

---

## ⚡ Fault Detection Mechanism

### Phase 1 - Advanced Logic (New Algorithm)

```cpp
// Constants
#define CUT_CURRENT_THRESHOLD 0.05   // Amps
#define DROP_THRESHOLD_NEW    0.1    // Amps
const float SECTION_LEN = 0.5333f;   // meters per section

// Detection Logic
if (current < CUT_CURRENT_THRESHOLD) {
    // PHASE CUT - No current flowing
    cutP1 = true;
    runRCDistance_P1();  // Measure distance
}

if (|current - baseline| > DROP_THRESHOLD_NEW) {
    // LOAD DROP - Significant current change
    cutP1 = true;
    runRCDistance_P1();
}
```

### RC Timing Distance Measurement

The system uses **RC (Resistor-Capacitor) timing** to determine fault location based on cable capacitance.

```
                    FAULT LOCATION DETECTION
    ┌────────────────────────────────────────────────────────┐
    │                                                        │
    │   Pole 1    Pole 2    Pole 3    Pole 4    Pole 5       │
    │     │         │         │         │         │          │
    │  ───●─────────●─────────●─────────●─────────●───       │
    │     │         │         │         │         │          │
    │   0.53m    1.07m     1.60m     2.13m     2.67m         │
    │                                                        │
    │   RC Time Thresholds (milliseconds):                   │
    │   ─────────────────────────────────                    │
    │   < 2.05ms  → Pole 3 (Main Cut)                       │
    │   < 3.05ms  → Pole 4 (Branch OFF)                     │
    │   < 5.00ms  → Pole 5 (Branch Open)                    │
    │   < 7.50ms  → Branch Cut at B1                        │
    │   < 8.90ms  → Pole 4 (Branch Active)                  │
    │                                                        │
    └────────────────────────────────────────────────────────┘
```

### RC Measurement Algorithm

```cpp
unsigned long measureTimeToThreshold_P1() {
    // 1. Discharge capacitor
    digitalWrite(P1_OUT, LOW);
    delay(20);

    // 2. Start timing and charge
    unsigned long startTime = micros();
    digitalWrite(P1_OUT, HIGH);

    // 3. Wait for ADC to reach threshold (50% of Vcc)
    while (analogRead(P1_ADC) < 2048) {
        if (micros() - startTime > 1000000UL) break;  // Timeout 1s
    }

    return micros() - startTime;  // RC time in microseconds
}
```

### Fault Types Detected

| Fault Type | Description | Detection Method |
|------------|-------------|------------------|
| `MAIN_CUT_POLE3` | Main line cut at Pole 3 | RC Time < 2.05ms |
| `MAIN_CUT_POLE4_BR_OFF` | Pole 4 cut, branch disconnected | RC Time < 3.05ms |
| `BRANCH_OPEN_POLE5` | Branch open at end | RC Time < 5.00ms |
| `BRANCH_CUT_B1` | Branch cut at junction | RC Time < 7.50ms |
| `MAIN_CUT_POLE4_BR_ACTIVE` | Pole 4 cut, branch connected | RC Time < 8.90ms |
| `LINE_HEALTHY` | No fault detected | RC Time > 8.90ms |

---

## 📱 Flutter Mobile App

### App Architecture

```
lib/
├── main.dart                    # App entry point
├── config/
│   └── app_config.dart          # Colors, constants, themes
├── models/
│   ├── phase_data.dart          # Phase data model
│   ├── fault_log.dart           # Fault log model
│   ├── fault_status.dart        # Fault resolution tracking
│   ├── sensor_data.dart         # Raw sensor data
│   ├── sensor_log.dart          # Hive storage model
│   └── user_profile.dart        # User authentication
├── providers/
│   ├── auth_provider.dart       # Authentication state
│   └── phase_data_provider.dart # Real-time data state
├── screens/
│   ├── login_screen.dart        # Authentication UI
│   ├── dashboard_screen.dart    # Main monitoring dashboard
│   ├── phase_graphs_screen.dart # Historical graphs
│   └── history_download_screen.dart # Data export
├── services/
│   ├── auth_service.dart        # Firebase auth
│   ├── websocket_service.dart   # WebSocket client
│   ├── relay_service.dart       # HTTP relay control
│   └── storage_service.dart     # Hive local storage
├── utils/
└── widgets/
    ├── circular_gauge.dart      # Animated voltage/current gauges
    ├── connection_status.dart   # Live/Offline indicator
    ├── fault_log_panel.dart     # Fault list with resolution
    ├── phase_meter_box.dart     # Phase tabs with gauges
    ├── power_analysis_section.dart # Energy & cost display
    ├── relay_control_panel.dart # Remote relay toggle
    └── voltage_current_chart.dart # Historical charts
```

### State Management

The app uses **Provider** for state management with two main providers:

#### PhaseDataProvider

```dart
class PhaseDataProvider with ChangeNotifier {
    // Phase data for R, Y, B
    PhaseData _rPhase, _yPhase, _bPhase;
    
    // Fault tracking
    List<FaultLog> _faultLogs = [];      // Last 10 faults (FIFO)
    List<FaultStatus> _faultStatuses = []; // Resolution tracking
    
    // Energy tracking
    double _totalEnergy = 0.0;  // Wh
    
    // WebSocket connection
    void initializeWebSocket(String ip) {
        _webSocketService = WebSocketService(ip);
        _webSocketService.stream.listen(_handleWebSocketMessage);
        _webSocketService.connect();
    }
}
```

### WebSocket Communication

```dart
class WebSocketService {
    // Connect to ESP32 WebSocket server
    void connect() {
        _channel = IOWebSocketChannel.connect(
            Uri.parse('ws://$_ip:81'),
            connectTimeout: Duration(seconds: 10),
        );
        
        _channel.stream.listen(
            _handleMessage,
            onError: _handleError,
            onDone: _handleDisconnect,
        );
    }
    
    // Auto-reconnect with exponential backoff
    void _scheduleReconnect() {
        int delay = (1 << _reconnectAttempts).clamp(1, 60);
        Timer(Duration(seconds: delay), () => connect());
    }
}
```

### JSON Message Format

**Sensor Data (from ESP32):**
```json
{
    "type": "sensor_data",
    "timestamp": 123456789,
    "voltage_R": 12.5,
    "current_R": 0.85,
    "power_R": 10.625,
    "status_R": "NORMAL",
    "relay_R": false,
    "pole_R": 0,
    "distance_R": 0,
    "faultType_R": "NORMAL",
    "cutDetected_R": false,
    "voltage_Y": 12.3,
    "current_Y": 0.72,
    "power_Y": 8.856,
    "status_Y": "NORMAL",
    "voltage_B": 12.4,
    "current_B": 0.65,
    "power_B": 8.06,
    "status_B": "NORMAL"
}
```

**Fault Log (from ESP32):**
```json
{
    "type": "fault_log",
    "phase": "R",
    "fault_type": "MAIN_CUT_POLE3",
    "pole_number": 3,
    "distance": 1.5999,
    "timestamp": 123456789
}
```

---

## 🚀 Installation & Setup

### Prerequisites

- Flutter SDK 3.8.1 or later
- Android Studio / VS Code
- Arduino IDE 2.x
- Two ESP32 development boards
- ADS1115 ADC module
- Current sensors (ACS712 or SCT-013)
- 3-channel relay module

### Step 1: Hardware Setup

1. **Wire ESP32 #1 (Sensor Node):**
   ```
   ADS1115:    SDA → GPIO 21, SCL → GPIO 22
   Relay 1:    GPIO 25 (Phase R)
   Relay 2:    GPIO 26 (Phase Y)
   Relay 3:    GPIO 27 (Phase B)
   RC P1:      OUT → GPIO 32, ADC → GPIO 34
   RC P2:      OUT → GPIO 33, ADC → GPIO 35
   ```

2. **Get ESP32 #2 MAC Address:**
   - Upload a simple sketch that prints `WiFi.macAddress()`
   - Note the MAC address (e.g., `E8:6B:EA:CF:3A:84`)

3. **Update Sender Code:**
   - Open `ESP32_Sender.ino`
   - Update line ~75:
     ```cpp
     uint8_t receiverMac[] = {0xXX, 0xXX, 0xXX, 0xXX, 0xXX, 0xXX};
     ```

### Step 2: Flash ESP32 Boards

1. **Install Required Libraries:**
   - Adafruit ADS1X15
   - ArduinoJson
   - WebSockets (by Markus Sattler)
   - LoRa (by Sandeep Mistry)

2. **Flash ESP32 #1:**
   ```bash
   # Select: ESP32 Dev Module
   # Upload: ESP32_Sender.ino
   ```

3. **Flash ESP32 #2:**
   ```bash
   # Select: ESP32 Dev Module
   # Upload: ESP32_Receiver_AP_WebSocket.ino
   ```

### Step 3: Flutter App Setup

1. **Clone and Install Dependencies:**
   ```bash
   cd app_sih
   flutter pub get
   ```

2. **Configure Default IP (optional):**
   - Edit `lib/config/app_config.dart`:
     ```dart
     static const String defaultIp = '192.168.4.1';
     ```

3. **Run the App:**
   ```bash
   flutter run
   ```

4. **Build APK:**
   ```bash
   flutter build apk --release
   ```

### Step 4: Connect Everything

1. Power on both ESP32 boards
2. ESP32 #2 creates WiFi hotspot: `ESP32-HUB` (password: `12345678`)
3. Connect your phone to `ESP32-HUB`
4. Open the app and connect to `192.168.4.1`
5. View real-time data on the dashboard!

---

## 📖 API Reference

### HTTP Endpoints (ESP32 #2)

#### Control Relay
```http
GET /cmd?pin={pin}&state={state}
```

| Parameter | Type | Description |
|-----------|------|-------------|
| `pin` | int | GPIO pin (25, 26, or 27) |
| `state` | int | 0 (OFF) or 1 (ON) |

**Example:**
```bash
curl "http://192.168.4.1/cmd?pin=25&state=1"
# Turns ON Relay 1 (Phase R)
```

### WebSocket Events (Port 81)

#### Connection Established
```json
{"type": "connection", "status": "connected"}
```

#### Sensor Data (every 200ms)
```json
{
    "type": "sensor_data",
    "voltage_R": 12.5,
    "current_R": 0.85
}
```

#### Fault Detection
```json
{
    "type": "fault_log",
    "phase": "R",
    "fault_type": "MAIN_CUT_POLE3",
    "pole_number": 3,
    "distance": 1.5999,
    "timestamp": 123456789
}
```

#### Debug Message
```json
{
    "type": "debug",
    "message": "[P1] HIGH-IMPEDANCE FAULT → MAIN CUT at POLE-3"
}
```

---

## ✨ Features

### ✅ Implemented

| Category | Features |
|----------|----------|
| **Monitoring** | Live voltage/current for 3 phases, Power calculation, Connection status |
| **Visualization** | Circular gauges, Time-series charts, Phase tabs (R/Y/B) |
| **Fault Detection** | Phase cut detection, Load drop detection, RC distance measurement |
| **Fault Management** | Real-time alerts, Fault log (FIFO), Resolution tracking |
| **Power Analysis** | Energy (Wh), Cost (₹7.50/kWh), Load factor |
| **Communication** | ESP-NOW (2-10ms), WebSocket, Auto-reconnect |
| **Control** | Remote relay control via HTTP API |
| **Authentication** | Firebase Auth ready, Role-based access |

### 🚧 Planned

- [ ] Detailed historical graphs (Phase Graphs Page)
- [ ] Data export (Excel/CSV)
- [ ] 3D pole visualization
- [ ] Push notifications (FCM)
- [ ] Offline mode with Hive caching

---

## 🔧 Troubleshooting

### ESP-NOW Not Working

1. **Check MAC Address:**
   - Ensure receiver MAC in `ESP32_Sender.ino` matches actual ESP32 #2 MAC
   - Print MAC on startup: `Serial.println(WiFi.macAddress())`

2. **WiFi Mode:**
   - ESP32 #1: Must be in `WIFI_STA` mode
   - ESP32 #2: Must be in `WIFI_AP_STA` mode (not just `WIFI_AP`)

3. **Same Channel:**
   - Both ESP32s should operate on the same WiFi channel (default: 0 = auto)

### WebSocket Connection Failed

1. **Correct IP:**
   - Default AP IP is `192.168.4.1`
   - Check with Serial monitor

2. **Correct Port:**
   - WebSocket runs on port `81`
   - URL format: `ws://192.168.4.1:81`

3. **Phone Connected to ESP32-HUB:**
   - Ensure phone is on the `ESP32-HUB` network
   - Password: `12345678`

### No Sensor Data

1. **ADS1115 Connection:**
   - Check I2C wiring (SDA: 21, SCL: 22)
   - Verify with I2C scanner sketch

2. **Current Sensor:**
   - Ensure current sensor is properly powered
   - Check ADC channel configuration

---

## 📊 Performance Metrics

| Metric | Value |
|--------|-------|
| ESP-NOW Latency | 2-10 ms |
| WebSocket Update Rate | 200 ms |
| Sensor Sampling Rate | 120 ms |
| Fault Detection Time | < 500 ms |
| App Reconnect Timeout | Exponential (1-60s) |
| Historical Data Buffer | 12 points |
| Fault Log Queue Size | 10 entries (FIFO) |

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|------------|
| **Mobile App** | Flutter 3.8.1+, Dart |
| **State Management** | Provider |
| **Charts** | FL Chart, Syncfusion Charts |
| **Backend** | Firebase Auth, Cloud Firestore |
| **Local Storage** | Hive |
| **Networking** | WebSocket, HTTP |
| **Hardware** | ESP32, ADS1115, LoRa SX1278 |
| **Protocol** | ESP-NOW, WebSocket, JSON |

---

## 📄 License

This project is developed for **KSEBL (Kerala State Electricity Board Limited)** monitoring requirements.

---

## 👥 Contributors

**Built with ❤️ using Flutter & ESP32**

---

## 📞 Support

For technical support or feature requests, please refer to the documentation files:
- `FEATURE_LIST.md` - Complete feature checklist
- `FEATURES_GUIDE.md` - Detailed feature guide
- `QUICK_START.md` - Quick setup guide
- `DEVELOPMENT_SUMMARY.md` - Development notes
