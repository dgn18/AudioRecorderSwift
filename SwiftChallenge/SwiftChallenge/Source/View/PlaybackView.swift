//
//  PlaybackView.swift
//  SwiftChallenge
//

import SwiftUI

/// Inline playback controls shown when a recording is selected.
/// Displays a progress waveform, play/pause, time labels, and a seek slider.
struct PlaybackView: View {
    
    let recording: Recording
    @ObservedObject var player: AudioPlayerManager
    
    @State private var isSeeking = false
    @State private var seekProgress: Double = 0
    
    var body: some View {
        VStack(spacing: 12) {
            // Waveform with progress
            PlaybackWaveformView(
                progress: isSeeking ? seekProgress : player.progress
            )
            .frame(height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            // Seek slider
            Slider(
                value: isSeeking ? $seekProgress : Binding(
                    get: { player.progress },
                    set: { player.seek(to: $0) }
                ),
                in: 0...1
            ) { editing in
                isSeeking = editing
                if !editing {
                    player.seek(to: seekProgress)
                }
            }
            .tint(Color.App.waveformBlue)
            
            // Controls row: time, play/pause, duration
            HStack {
                Text(player.currentTime.formattedMMSS)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(Color.App.secondaryText)
                
                Spacer()
                
                Button(action: {
                    player.play(recording: recording)
                }) {
                    Image(systemName: player.isPlaying && player.currentRecordingID == recording.id
                        ? "pause.circle.fill"
                        : "play.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(Color.App.primaryText)
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text(recording.duration.formattedMMSS)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(Color.App.secondaryText)
            }
        }
        .padding(16)
        .background(Color.App.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
        .transition(.asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .opacity
        ))
    }
}

#Preview {
    PlaybackView(
        recording: Recording(
            id: UUID(),
            title: "Test Recording",
            fileName: "test.m4a",
            date: Date(),
            duration: 125
        ),
        player: AudioPlayerManager()
    )
}
