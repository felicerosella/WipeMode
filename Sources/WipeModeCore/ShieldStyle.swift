// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Black shows dust and lint; white shows smudges and fingerprints.
public enum ShieldStyle: String, CaseIterable {
    case black
    case white

    public static let `default` = ShieldStyle.black

    public init(storedValue: String?) {
        self = storedValue.flatMap(ShieldStyle.init(rawValue:)) ?? .default
    }

    public var title: String {
        switch self {
        case .black: return "Black (shows dust)"
        case .white: return "White (shows smudges)"
        }
    }

    /// Background and foreground as white levels (0 = black, 1 = white).
    public var backgroundWhite: Double { self == .black ? 0 : 1 }
    public var foregroundWhite: Double { self == .black ? 0.55 : 0.45 }
    public var secondaryWhite: Double { self == .black ? 0.4 : 0.6 }
}
