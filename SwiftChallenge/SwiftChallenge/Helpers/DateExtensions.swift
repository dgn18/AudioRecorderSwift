//
//  DateExtensions.swift
//  SwiftChallenge
//

import Foundation

// MARK: - Date Formatting

extension Date {
    /// Formats a date as `"Sep 3 · 12:30 PM"`.
    var formattedRecording: String {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "MMM d"
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"
        
        return "\(dayFormatter.string(from: self)) · \(timeFormatter.string(from: self))"
    }
}
