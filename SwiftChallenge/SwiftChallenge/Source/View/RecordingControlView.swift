//
//  RecordingControlView.swift
//  SwiftChallenge
//

import SwiftUI

/// Bottom recording panel with live waveform and controls.
/// Slides up when recording starts, shows waveform + Done button.
struct RecordingControlView: View {
    
    @ObservedObject var recorder: AudioRecorderManager
    @ObservedObject var store: RecordingsStore
    
    @State private var recordingFileName: String?
    @State private var showPermissionAlert = false
    
    var body: some View {
        VStack(spacing: 0) {
            if recorder.isRecording {
                recordingPanel
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity)
                    ))
            } else {
                recordButton
                    .padding(.bottom, 16)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Please enable microphone access in Settings to record audio.")
        }
        .alert("Recording Error", isPresented: $recorder.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(recorder.errorMessage ?? "An unknown error occurred.")
        }
    }
    
    // MARK: - Record Button
    
    private var recordButton: some View {
        Button(action: toggleRecording) {
            ZStack {
                // Outer pulsing ring (when recording)
                if recorder.isRecording {
                    Circle()
                        .stroke(Color.App.recordRed.opacity(0.3), lineWidth: 3)
                        .frame(width: 80, height: 80)
                        .scaleEffect(recorder.isRecording ? 1.3 : 1.0)
                        .opacity(recorder.isRecording ? 0 : 1)
                        .animation(
                            .easeInOut(duration: 1.0).repeatForever(autoreverses: false),
                            value: recorder.isRecording
                        )
                }
                
                // Main button
                Circle()
                    .fill(Color.App.recordRed)
                    .frame(width: 64, height: 64)
                    .overlay {
                        if recorder.isRecording {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(.white)
                                .frame(width: 22, height: 22)
                        } else {
                            Circle()
                                .fill(.white)
                                .frame(width: 24, height: 24)
                        }
                    }
                    .shadow(color: Color.App.recordRed.opacity(0.4), radius: recorder.isRecording ? 12 : 6, y: 2)
                    .scaleEffect(recorder.isRecording ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: recorder.isRecording)
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Recording Panel
    
    private var recordingPanel: some View {
        VStack(spacing: 12) {
            // Pill containing timer, pause and wave
            ZStack(alignment: .bottom) {
                // Background
                Capsule()
                    .fill(Color(uiColor: .systemGray5))
                
                // The blue wave at the bottom, clipped to capsule
                SmoothWaveformView(samples: recorder.soundSamples)
                    .clipShape(Capsule())
                
                // Timer and pause
                HStack(spacing: 10) {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 18, weight: .black))
                    
                    Text(recorder.elapsedTime.formattedMMSS)
                        .font(.system(size: 22, weight: .semibold, design: .default))
                        .contentTransition(.numericText())
                }
                .foregroundColor(Color.App.primaryText)
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 64)
            .padding(.horizontal, 16)
            .padding(.top, 24)
            
            // Done button
            Button(action: stopAndSave) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 18, weight: .bold))
                    Text("Done")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(Color.App.doneText)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.App.doneBg)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(Color.App.background)
                .shadow(color: .black.opacity(0.08), radius: 20, y: -4)
        )
        .overlay(alignment: .top) {
            Circle()
                .fill(Color.App.background)
                .frame(width: 36, height: 36)
                .shadow(color: .black.opacity(0.05), radius: 5, y: -2)
                .overlay {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.App.secondaryText)
                }
                .offset(y: -18)
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Actions
    
    private func toggleRecording() {
        if recorder.isRecording {
            stopAndSave()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        // Check permission
        guard recorder.permissionGranted else {
            recorder.checkPermission()
            // After requesting, check again
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if !recorder.permissionGranted {
                    showPermissionAlert = true
                }
            }
            return
        }
        
        // Haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            if let url = recorder.startRecording() {
                recordingFileName = url.lastPathComponent
            }
        }
    }
    
    private func stopAndSave() {
        // Haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        guard let result = recorder.stopRecording() else { return }
        
        let fileName = result.url.lastPathComponent
        let recordingNumber = store.recordings.count + 1
        
        let recording = Recording(
            id: UUID(),
            title: "Recording \(recordingNumber)",
            fileName: fileName,
            date: Date(),
            duration: result.duration
        )
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            store.add(recording)
            recordingFileName = nil
        }
    }
}

#Preview {
    RecordingControlView(
        recorder: AudioRecorderManager(),
        store: RecordingsStore()
    )
}
