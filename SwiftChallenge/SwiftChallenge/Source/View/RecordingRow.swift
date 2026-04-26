//
//  RecordingRow.swift
//  SwiftChallenge
//

import SwiftUI

/// A single recording list item matching the Figma layout:
/// date/time, title, play button with duration, and action icons.
struct RecordingRow: View {
    
    let recording: Recording
    let isCurrentlyPlaying: Bool
    let isActive: Bool
    let onPlay: () -> Void
    let onRename: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Date subtitle
            Text(recording.date.formattedRecording)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Color.App.secondaryText)
            
            // Title
            Text(recording.title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.App.primaryText)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            // Bottom row: play button + duration, spacer, action icons
            HStack(spacing: 12) {
                // Play button with duration
                Button(action: onPlay) {
                    HStack(spacing: 6) {
                        Image(systemName: isCurrentlyPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 11))
                        Text(recording.duration.formattedMMSS)
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                    }
                    .foregroundColor(Color.App.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.App.cardBackground)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                // Action icons
                HStack(spacing: 16) {
                    Button(action: onRename) {
                        Image("ic_edit")
                            .foregroundColor(Color.App.secondaryText)
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {}) {
                        Image("ic_share")
                            .foregroundColor(Color.App.secondaryText)
                    }
                    .buttonStyle(.plain)
                    
                    Menu {
                        Button(action: onRename) {
                            Label("Rename", systemImage: "pencil")
                        }
                        Button(role: .destructive, action: onDelete) {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image("ic_threeDots")
                            .foregroundColor(Color.App.secondaryText)
                    }
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 20)
        .background(isActive ? Color.App.cardBackground.opacity(0.5) : Color.clear)
        .contentShape(Rectangle())
    }
}

#Preview {
    RecordingRow(
        recording: Recording(
            id: UUID(),
            title: "Momentum in FIFA and Startup Strategy",
            fileName: "test.m4a",
            date: Date(),
            duration: 83
        ),
        isCurrentlyPlaying: false,
        isActive: false,
        onPlay: {},
        onRename: {},
        onDelete: {}
    )
}
