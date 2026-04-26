//
//  FontExtensions.swift
//  SwiftChallenge
//

import SwiftUI

// MARK: - Custom Fonts

extension Font {
    /// Font weights for the custom SF Pro Display font.
    enum SFProWeight: String {
        case regular = "SFProDisplay-Regular"
        case medium = "SFProDisplay-Medium"
        case semibold = "SFProDisplay-Semibold"
        case light = "SFProDisplay-Light"
    }
    
    /// Creates a custom SF Pro Display font with the given weight and size.
    static func sfPro(size: CGFloat, weight: SFProWeight = .regular) -> Font {
        return Font.custom(weight.rawValue, size: size)
    }
}
