import SwiftUI

#if canImport(UIKit)
import UIKit
#endif
#if canImport(AppKit)
import AppKit
#endif

/// Icon types available from the Streamline Pixel icon pack
enum PixelIconType: String, CaseIterable {
    case feed = "icon-feed"
    case play = "icon-play"
    case clean = "icon-clean"
    case sleep = "icon-sleep"
    case wake = "icon-wake"
    case train = "icon-train"
    case hunger = "icon-hunger"
    case health = "icon-health"
    case menu = "icon-menu"
    case info = "icon-info"
    case dirty = "icon-dirty"
    case sick = "icon-sick"
    case timer = "icon-timer"
    case chat = "icon-chat"
}

/// A reusable view for displaying pixel-style icons from the asset catalog
struct PixelIcon: View, Equatable {
    let type: PixelIconType
    var size: CGFloat = 20
    var color: Color = AppTheme.Colors.lcdDark

    // Cache the base images to avoid bundle lookups
    private static let imageCache: [PixelIconType: Image] = {
        var cache: [PixelIconType: Image] = [:]
        for type in PixelIconType.allCases {
            cache[type] = Image(type.rawValue)
        }
        return cache
    }()

    var body: some View {
        (Self.imageCache[type] ?? Image(type.rawValue))
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .foregroundColor(color)
    }
}

#Preview {
    VStack(spacing: 20) {
        HStack(spacing: 16) {
            ForEach(PixelIconType.allCases.prefix(6), id: \.self) { type in
                VStack {
                    PixelIcon(type: type, size: 32)
                    Text(type.rawValue.replacingOccurrences(of: "icon-", with: ""))
                        .font(.system(size: 8, design: .monospaced))
                }
            }
        }
        HStack(spacing: 16) {
            ForEach(PixelIconType.allCases.suffix(6), id: \.self) { type in
                VStack {
                    PixelIcon(type: type, size: 32)
                    Text(type.rawValue.replacingOccurrences(of: "icon-", with: ""))
                        .font(.system(size: 8, design: .monospaced))
                }
            }
        }
    }
    .padding()
    .background(AppTheme.Colors.lcdBackground)
}
