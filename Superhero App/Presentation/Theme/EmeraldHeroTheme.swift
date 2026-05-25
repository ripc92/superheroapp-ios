//
//  EmeraldHeroTheme.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import SwiftUI

enum EmeraldHeroColor {
    static let backgroundMain = Color(hex: 0x031F1D)
    static let backgroundSecondary = Color(hex: 0x052E2B)
    static let backgroundCard = Color(hex: 0x073B37)
    static let backgroundCardActive = Color(hex: 0x0B4A43)
    static let borderSutil = Color(hex: 0x0F5F55)
    static let emeraldPrimary = Color(hex: 0x059669)
    static let tealSecondary = Color(hex: 0x14B8A6)
    static let goldImpact = Color(hex: 0xFCD34D)
    static let textPrimary = Color(hex: 0xECFDF5)
    static let textSecondary = Color(hex: 0xA7F3D0)
    static let textMuted = Color(hex: 0x5EEAD4)
    static let statusError = Color(hex: 0xF87171)
}

extension Color {
    init(hex: UInt, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
