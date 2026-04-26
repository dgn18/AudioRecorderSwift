# VoiceNotes — iOS Audio Recorder

A polished SwiftUI voice recorder app with **live waveform visualization**, a **recordings list**, and full **playback controls**.

---

## ✨ Features

### Core
- **Record audio** with a single tap — tap again to stop and save
- **Live waveform** visualization during recording (real-time amplitude metering)
- **Recordings list** showing title, duration, and date/time
- **Playback controls** — play, pause, seek with progress slider and waveform

### Bonus
- **Rename** recordings via the context menu or edit icon
- **Delete** recordings with haptic feedback
- **Haptic feedback** on record start/stop and delete actions
- **Smooth animations** — spring transitions, pulsing record button, waveform bars
- **Empty state** UI when no recordings exist

---

## 🏗 Architecture

**Pattern:** MVVM with `@Observable` (iOS 17+)  
**UI Framework:** SwiftUI  
**Audio:** `AVAudioRecorder` (recording with metering) + `AVAudioPlayer` (playback)  
**Persistence:** JSON metadata file + `.m4a` audio files in Documents/Recordings/

```
SwiftChallenge/
├── SwiftChallengeApp.swift         # App entry point
├── ContentView.swift               # Root composition view
├── MAinFolder1/
│   ├── Model/
│   │   └── Models/
│   │       └── Recording.swift             # Recording data model
│   ├── ViewModel/
│   │   └── ViewModels/
│   │       ├── AudioRecorderManager.swift  # AVAudioRecorder wrapper with metering
│   │       ├── AudioPlayerManager.swift    # AVAudioPlayer wrapper with progress
│   │       └── RecordingsStore.swift       # JSON persistence layer
│   └── View/
│       └── Views/
│           ├── HeaderView.swift            # App title, search bar, filter tabs
│           ├── RecordingControlView.swift  # Record button + recording panel
│           ├── WaveformView.swift          # Canvas-based waveform visualizations
│           ├── RecordingsListView.swift    # List of saved recordings
│           ├── RecordingRow.swift          # Individual recording row
│           └── PlaybackView.swift          # Playback controls with seek slider
└── Helpers/
    └── Extensions.swift            # Color palette, date/time formatters
```

---

## 🔧 Setup Instructions

### Requirements
- **Xcode 26** (or later)
- **iOS 26.2** deployment target
- Physical device recommended for microphone recording (Simulator has limited mic support)

### Steps
1. Clone the repository:
   ```bash
   git clone <repo-url>
   cd SwiftChallenge
   ```
2. Open in Xcode:
   ```bash
   open SwiftChallenge.xcodeproj
   ```
3. Select your signing team in **Signing & Capabilities**
4. Build and run on a device or simulator (`⌘R`)

> **Note:** The app will request microphone permission on first launch. Microphone access is required for recording functionality.

---

## 🎨 Design

The UI follows the provided Figma reference with:
- Clean white background with system gray cards
- Soft blue waveform bars (`#7B8EC8`)
- Red record button with pulsing animation
- Green "Done" button for stopping recordings
- Monospaced time displays
- SF Symbols throughout

---

## 📱 Tech Stack Details

| Component | Technology |
|-----------|-----------|
| Recording | `AVAudioRecorder` with `isMeteringEnabled` |
| Metering | `Timer` at 30fps sampling `averagePower(forChannel:)` |
| Waveform | SwiftUI `Canvas` drawing normalized amplitude bars |
| Playback | `AVAudioPlayer` with `AVAudioPlayerDelegate` |
| Progress | `Timer`-driven progress updates at 30fps |
| Persistence | `Codable` models → JSON file in Documents |
| Audio Format | AAC (`.m4a`), 44.1kHz, mono |

---

## 📄 License

MIT
