//
//  ColorExtensions.swift
//  SwiftChallenge
//

import SwiftUI

// MARK: - Design System Colors

extension Color {
    /// App color palette matching the Figma reference.
    enum App {
        static let background = Color.white
        static let cardBackground = Color("cl_searchBarGrey")
        static let primaryText = Color(red: 0.1, green: 0.1, blue: 0.1)
        static let secondaryText = Color("cl_lightgrey")
        static let recordRed = Color(red: 1.0, green: 0.23, blue: 0.19)
        static let waveformBlue = Color("cl_lightBlue")
        static let waveformFill = Color("cl_lightBlue").opacity(0.4)
        static let doneBg = Color("cl_themeGreen").opacity(0.15)
        static let doneText = Color("cl_themeGreen")
        static let separator = Color(uiColor: .separator)
    }
}
