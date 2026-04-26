//
//  HeaderView.swift
//  SwiftChallenge
//

import SwiftUI

/// Top header matching the Figma reference: App title, search bar, and filter tabs.
struct HeaderView: View {
    
    @Binding var searchText: String
    @Binding var selectedFilter: String
    
    private let filters = ["All", "Shared", "Starred"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Top bar with title and icons
            HStack {
                Text("VoiceNotes")
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .foregroundColor(Color.App.primaryText)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button(action: {}) {
                        Image(.icAdd)
                            .foregroundColor(Color.App.primaryText)
                    }
                    
                    Button(action: {}) {
                        Image(.icCalendar)
                            .foregroundColor(Color.App.primaryText)
                    }
                    
                    Button(action: {}) {
                        Image(.icSettings)
                            .foregroundColor(Color.App.primaryText)
                    }
                }
            }
            
            // Search bar
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(.icSearch)
                        .foregroundColor(Color.App.secondaryText)
                    
                    TextField("Search", text: $searchText)
                        .font(.system(size: 16))
                        .foregroundColor(Color.App.primaryText)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.App.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Ask AI button
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Image(.icAi)
                        Text("Ask AI")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color.App.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.App.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            
            // Filter tabs
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { filter in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = filter
                        }
                    }) {
                        Text(filter)
                            .font(.system(size: 14, weight: selectedFilter == filter ? .semibold : .regular))
                            .foregroundColor(selectedFilter == filter ? Color.App.primaryText : Color.App.secondaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                selectedFilter == filter
                                    ? Color.App.cardBackground
                                    : Color.clear
                            )
                            .clipShape(Capsule())
                    }
                }
                Spacer()
            }
        }
        .padding(.horizontal, 20)
    }
}
