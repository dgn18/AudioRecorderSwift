//
//  AudioRecorderManager.swift
//  SwiftChallenge
//

import AVFoundation
import Foundation
import Combine

/// Manages audio recording with real-time metering for waveform visualization.
final class AudioRecorderManager: ObservableObject {
    
    // MARK: - Published State
    
    @Published var isRecording = false
    @Published var soundSamples: [Float] = []
    @Published var elapsedTime: TimeInterval = 0
    @Published var permissionGranted = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    // MARK: - Private
    
    private var audioRecorder: AVAudioRecorder?
    private var meteringTimer: Timer?
    private var startTime: Date?
    private var currentFileURL: URL?
    
    /// Maximum number of samples to keep in the rolling buffer.
    private let maxSamples = 60
    
    // MARK: - Init
    
    init() {
        checkPermission()
    }
    
    // MARK: - Permission
    
    func checkPermission() {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            permissionGranted = true
        case .denied:
            permissionGranted = false
        case .undetermined:
            AVAudioApplication.requestRecordPermission { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permissionGranted = granted
                }
            }
        @unknown default:
            permissionGranted = false
        }
    }
    
    // MARK: - Recording
    func startRecording() -> URL? {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "AudioSession setup failed: \(error.localizedDescription)"
                self.showError = true
            }
            return nil
        }
        
        // Generate unique file name
        let fileName = "recording_\(UUID().uuidString).m4a"
        let fileURL = Recording.recordingsDirectory.appendingPathComponent(fileName)
        currentFileURL = fileURL
        
        // Recorder settings: AAC, 44.1 kHz, mono
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            isRecording = true
            soundSamples = []
            startTime = Date()
            elapsedTime = 0
            
            meteringTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
                self?.updateMetering()
            }
            
            return fileURL
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Recording failed to start: \(error.localizedDescription)"
                self.showError = true
            }
            return nil
        }
    }
    
    func stopRecording() -> (url: URL, duration: TimeInterval)? {
        guard let recorder = audioRecorder, let url = currentFileURL else { return nil }
        
        let duration = recorder.currentTime
        recorder.stop()
        
        meteringTimer?.invalidate()
        meteringTimer = nil
        
        isRecording = false
        elapsedTime = 0
        
        // Deactivate session so speaker works for playback
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        
        audioRecorder = nil
        currentFileURL = nil
        
        return (url, duration)
    }
    
    // MARK: - Metering
    
    private func updateMetering() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }
        
        recorder.updateMeters()
        
        // Get average power in dB (range: -160 to 0)
        let power = recorder.averagePower(forChannel: 0)
        
        // Normalize to 0...1 range
        let normalizedPower = max(0, (power + 50) / 50)
        
        // Add some minimum height so bars are always visible
        let sample = max(0.05, min(1.0, normalizedPower))
        
        soundSamples.append(sample)
        if soundSamples.count > maxSamples {
            soundSamples.removeFirst()
        }
        
        // Update elapsed time
        if let start = startTime {
            elapsedTime = Date().timeIntervalSince(start)
        }
    }
}
