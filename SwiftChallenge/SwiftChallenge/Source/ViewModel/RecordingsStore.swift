//
//  RecordingsStore.swift
//  SwiftChallenge
//

import Foundation
import Combine

/// Manages persistence of recording metadata as JSON in the Documents directory.
final class RecordingsStore: ObservableObject {
    
    // MARK: - Properties
    
    @Published var recordings: [Recording] = []
    
    private let metadataURL: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("recordings.json")
    }()
    
    // MARK: - Init
    
    init() {
        ensureRecordingsDirectory()
        load()
    }
    
    // MARK: - Directory Management
    
    private func ensureRecordingsDirectory() {
        let dir = Recording.recordingsDirectory
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - CRUD
    
    func add(_ recording: Recording) {
        recordings.insert(recording, at: 0)
        save()
    }
    
    func rename(_ recording: Recording, to newTitle: String) {
        guard let index = recordings.firstIndex(where: { $0.id == recording.id }) else { return }
        recordings[index].title = newTitle
        save()
    }
    
    func delete(_ recording: Recording) {
        // Remove the audio file
        try? FileManager.default.removeItem(at: recording.fileURL)
        // Remove from metadata
        recordings.removeAll { $0.id == recording.id }
        save()
    }
    
    func delete(at offsets: IndexSet) {
        for index in offsets {
            let recording = recordings[index]
            try? FileManager.default.removeItem(at: recording.fileURL)
        }
        for index in offsets.sorted().reversed() {
            recordings.remove(at: index)
        }
        save()
    }
    
    // MARK: - Persistence
    
    private func load() {
        guard FileManager.default.fileExists(atPath: metadataURL.path),
              let data = try? Data(contentsOf: metadataURL) else { return }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        recordings = (try? decoder.decode([Recording].self, from: data)) ?? []
    }
    
    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        guard let data = try? encoder.encode(recordings) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }
}
