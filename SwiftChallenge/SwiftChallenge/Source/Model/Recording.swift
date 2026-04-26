//
//  Recording.swift
//  SwiftChallenge
//

import Foundation

/// Represents a single audio recording with metadata.
struct Recording: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    let fileName: String
    let date: Date
    let duration: TimeInterval
    
    /// Full URL to the audio file in the Documents/Recordings directory.
    var fileURL: URL {
        Recording.recordingsDirectory.appendingPathComponent(fileName)
    }
    
    /// The shared recordings directory path.
    static var recordingsDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("Recordings", isDirectory: true)
    }
}
