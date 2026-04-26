//
//  AudioPlayerManager.swift
//  SwiftChallenge
//

import AVFoundation
import Foundation
import Combine

/// Manages audio playback with progress tracking and seek support.
final class AudioPlayerManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    
    // MARK: - Published State
    
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var currentRecordingID: UUID?
    @Published var errorMessage: String?
    @Published var showError = false
    
    /// Playback progress from 0.0 to 1.0.
    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }
    
    // MARK: - Private
    
    private var audioPlayer: AVAudioPlayer?
    private var progressTimer: Timer?
    
    // MARK: - Playback Controls
    
    /// Loads and plays an audio file.
    func play(recording: Recording) {
        // If same recording, toggle pause/play
        if currentRecordingID == recording.id, let player = audioPlayer {
            if player.isPlaying {
                pause()
            } else {
                resume()
            }
            return
        }
        
        // Stop any current playback
        stop()
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            
            audioPlayer = try AVAudioPlayer(contentsOf: recording.fileURL)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            
            isPlaying = true
            currentRecordingID = recording.id
            duration = audioPlayer?.duration ?? 0
            currentTime = 0
            
            startProgressTimer()
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Playback failed: \(error.localizedDescription)"
                self.showError = true
            }
        }
    }
    
    /// Pauses playback.
    func pause() {
        audioPlayer?.pause()
        isPlaying = false
        stopProgressTimer()
    }
    
    /// Resumes paused playback.
    func resume() {
        audioPlayer?.play()
        isPlaying = true
        startProgressTimer()
    }
    
    /// Stops playback and resets state.
    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        currentRecordingID = nil
        stopProgressTimer()
    }
    
    /// Seeks to a specific progress (0.0 to 1.0).
    func seek(to progress: Double) {
        guard let player = audioPlayer else { return }
        let targetTime = progress * player.duration
        player.currentTime = targetTime
        currentTime = targetTime
    }
    
    /// Seeks to a specific time in seconds.
    func seek(toTime time: TimeInterval) {
        guard let player = audioPlayer else { return }
        player.currentTime = min(time, player.duration)
        currentTime = player.currentTime
    }
    
    // MARK: - AVAudioPlayerDelegate
    
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
            self?.currentTime = 0
            self?.stopProgressTimer()
        }
    }
    
    // MARK: - Progress Timer
    
    private func startProgressTimer() {
        stopProgressTimer()
        progressTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            guard let self, let player = self.audioPlayer else { return }
            self.currentTime = player.currentTime
        }
    }
    
    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }
}
