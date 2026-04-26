//
//  RecordingsListView.swift
//  SwiftChallenge
//

import SwiftUI

/// Displays the list of saved recordings with playback integration.
struct RecordingsListView: View {
    
    @ObservedObject var store: RecordingsStore
    @ObservedObject var player: AudioPlayerManager
    
    @State private var selectedRecordingID: UUID?
    @State private var renamingRecording: Recording?
    @State private var renameText = ""
    @State private var showRenameAlert = false
    
    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(store.recordings) { recording in
                VStack(spacing: 0) {
                    RecordingRow(
                        recording: recording,
                        isCurrentlyPlaying: player.isPlaying && player.currentRecordingID == recording.id,
                        isActive: selectedRecordingID == recording.id,
                        onPlay: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                if selectedRecordingID == recording.id {
                                    player.play(recording: recording)
                                } else {
                                    selectedRecordingID = recording.id
                                    player.play(recording: recording)
                                }
                            }
                        },
                        onRename: {
                            renamingRecording = recording
                            renameText = recording.title
                            showRenameAlert = true
                        },
                        onDelete: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                if player.currentRecordingID == recording.id {
                                    player.stop()
                                    selectedRecordingID = nil
                                }
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.warning)
                                store.delete(recording)
                            }
                        }
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            if selectedRecordingID == recording.id {
                                selectedRecordingID = nil
                                player.stop()
                            } else {
                                selectedRecordingID = recording.id
                            }
                        }
                    }
                    
                    // Inline playback controls
                    if selectedRecordingID == recording.id {
                        PlaybackView(recording: recording, player: player)
                            .padding(.top, 4)
                            .padding(.bottom, 8)
                    }
                    
                    Divider()
                        .padding(.leading, 20)
                }
            }
        }
        .alert("Rename Recording", isPresented: $showRenameAlert) {
            TextField("Recording name", text: $renameText)
            Button("Cancel", role: .cancel) { }
            Button("Save") {
                if let recording = renamingRecording, !renameText.isEmpty {
                    store.rename(recording, to: renameText)
                }
            }
        } message: {
            Text("Enter a new name for this recording.")
        }
    }
}

#Preview {
    let store = RecordingsStore()
    let player = AudioPlayerManager()
    RecordingsListView(store: store, player: player)
}
