import CoreGraphics
import SwiftUI

struct TouchColor: Hashable {
    var r: Double
    var g: Double
    var b: Double

    var swiftUIColor: Color {
        Color(red: r, green: g, blue: b)
    }

    static func random() -> TouchColor {
        // Biased towards brighter, saturated colors for dark backgrounds.
        let hue = Double.random(in: 0.0..<1.0)
        let saturation = Double.random(in: 0.75...1.0)
        let brightness = Double.random(in: 0.85...1.0)
        return TouchColor.fromHSB(h: hue, s: saturation, b: brightness)
    }

    static func fromHSB(h: Double, s: Double, b: Double) -> TouchColor {
        // Convert HSB/HSV to RGB.
        let i = Int(h * 6.0)
        let f = (h * 6.0) - Double(i)
        let p = b * (1.0 - s)
        let q = b * (1.0 - f * s)
        let t = b * (1.0 - (1.0 - f) * s)

        switch i % 6 {
        case 0: return TouchColor(r: b, g: t, b: p)
        case 1: return TouchColor(r: q, g: b, b: p)
        case 2: return TouchColor(r: p, g: b, b: t)
        case 3: return TouchColor(r: p, g: q, b: b)
        case 4: return TouchColor(r: t, g: p, b: b)
        default: return TouchColor(r: b, g: p, b: q)
        }
    }
}

struct TouchPoint: Identifiable, Hashable {
    let id: ObjectIdentifier
    var location: CGPoint
    var color: TouchColor
}


