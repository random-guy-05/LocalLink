import Foundation
import CoreGraphics

enum RuntimeCompatibility {
    #if LOCALLINK_LEGACY
    static let legacyAPIs = true
    #else
    static let legacyAPIs = false
    #endif
}

enum PicturePreset: String, CaseIterable {
    case retina = "Retina", sharp = "Studio", smooth = "Balanced", travel = "Travel"

    private var settings: (width: Int, height: Int, mbps: Int, symbol: String) {
        switch self {
        case .retina: return (3840, 2160, 70, "display")
        case .sharp:  return (5120, 3200, 120, "sparkles")
        case .smooth: return (2560, 1600, 35, "water.waves")
        case .travel: return (1920, 1080, 12, "airplane")
        }
    }

    var symbol: String { settings.symbol }

    var subtitle: String {
        "Up to \(settings.width) × \(settings.height) · \(settings.mbps) Mbps"
    }

    func request(hevc: Bool, audio: Bool) -> StreamRequest {
        StreamRequest(width: settings.width, height: settings.height, fps: 60,
                      mbps: settings.mbps, hevc: hevc, audio: audio)
    }
}

enum DesktopScale: String, CaseIterable { case fit = "Fit", fill = "Fill", actual = "Actual pixels" }

enum DisplayGeometry {
    static func capture(source: CGSize, maximum: CGSize) -> CGSize {
        guard source.width > 0, source.height > 0, maximum.width >= 16, maximum.height >= 16 else { return .zero }
        let factor = min(1, maximum.width / source.width, maximum.height / source.height)
        return CGSize(width: max(16, floor(source.width * factor / 2) * 2), height: max(16, floor(source.height * factor / 2) * 2))
    }
    static func viewport(source: CGSize, bounds: CGRect, scale: DesktopScale, backing: CGFloat) -> CGRect {
        guard source.width > 0, source.height > 0, bounds.width > 0, bounds.height > 0 else { return .zero }
        let factor: CGFloat
        switch scale {
        case .fit: factor = min(bounds.width / source.width, bounds.height / source.height)
        case .fill: factor = max(bounds.width / source.width, bounds.height / source.height)
        case .actual: factor = 1 / max(1, backing)
        }
        let size = CGSize(width: source.width * factor, height: source.height * factor)
        return CGRect(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2, width: size.width, height: size.height)
    }
}

/// Monotonic heartbeats determine health; unchanged desktop frames never expire a session.
struct SessionHealth {
    static let heartbeatInterval: TimeInterval = 3
    static let timeout: TimeInterval = 18
    static func timedOut(now: TimeInterval, lastResponse: TimeInterval) -> Bool { now - lastResponse > timeout }
    static func retryDelay(attempt: Int) -> TimeInterval { min(15, pow(2, Double(max(0, min(attempt - 1, 4))))) }
}
