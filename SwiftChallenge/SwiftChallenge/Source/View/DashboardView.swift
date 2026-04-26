//
//  ContentView.swift
//  SwiftChallenge
//
//  Created by Deekshith G Nath on 25/04/26.
//

import SwiftUI

/// Root view composing the Header, Recordings List, and Recording Controls.
struct DashboardView: View {
    
    // MARK: - State
    
    @StateObject private var store = RecordingsStore()
    @StateObject private var recorder = AudioRecorderManager()
    @StateObject private var player = AudioPlayerManager()
    
    @State private var searchText = ""
    @State private var selectedFilter = "All"
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                HeaderView(searchText: $searchText, selectedFilter: $selectedFilter)
                    .padding(.top, 8)
                
                if store.recordings.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        RecordingsListView(store: store, player: player)
                            .padding(.top, 8)
                    }
                }
            }
            .padding(.bottom, recorder.isRecording ? 280 : 120)
            
            RecordingControlView(recorder: recorder, store: store)
                .background(Color.App.background)
        }
        .background(Color.App.background)
        .ignoresSafeArea(.container, edges: .bottom)
        .alert("Playback Error", isPresented: $player.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(player.errorMessage ?? "An unknown error occurred.")
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
                .frame(height: 80)
            
            Image(systemName: "waveform.circle")
                .font(.system(size: 64))
                .foregroundColor(Color.App.secondaryText.opacity(0.4))
            
            Text("No Recordings Yet")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color.App.primaryText)
            
            Text("Tap the record button below to\ncreate your first voice note.")
                .font(.system(size: 15))
                .foregroundColor(Color.App.secondaryText)
                .multilineTextAlignment(.center)
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
}
