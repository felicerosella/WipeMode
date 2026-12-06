// SPDX-License-Identifier: Apache-2.0
// Renders the WipeMode app icon. Usage: swift scripts/make-icon.swift <output.png> [size]
import AppKit

let arguments = CommandLine.arguments
guard arguments.count >= 2 else {
    FileHandle.standardError.write("usage: make-icon.swift <output.png> [size]\n".data(using: .utf8)!)
    exit(64)
}
let size = arguments.count >= 3 ? CGFloat(Double(arguments[2]) ?? 1024) : 1024
let pixels = Int(size)

guard
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0),
    let context = NSGraphicsContext(bitmapImageRep: rep)
else {
    FileHandle.standardError.write("cannot create bitmap context\n".data(using: .utf8)!)
    exit(70)
}
NSGraphicsContext.current = context
let s = size / 1024

// macOS icon grid: 824 pt body centred in a 1024 pt canvas.
let body = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
let bodyPath = NSBezierPath(roundedRect: body, xRadius: 185 * s, yRadius: 185 * s)
NSGradient(
    starting: NSColor(calibratedRed: 0.20, green: 0.78, blue: 0.80, alpha: 1),
    ending: NSColor(calibratedRed: 0.13, green: 0.36, blue: 0.85, alpha: 1)
)!.draw(in: bodyPath, angle: -90)

// Keycap.
let shadow = NSShadow()
shadow.shadowColor = NSColor(calibratedWhite: 0, alpha: 0.25)
shadow.shadowOffset = NSSize(width: 0, height: -14 * s)
shadow.shadowBlurRadius = 30 * s
NSGraphicsContext.saveGraphicsState()
shadow.set()
let cap = NSRect(x: 262 * s, y: 222 * s, width: 500 * s, height: 460 * s)
NSColor(calibratedWhite: 0.97, alpha: 1).setFill()
NSBezierPath(roundedRect: cap, xRadius: 90 * s, yRadius: 90 * s).fill()
NSGraphicsContext.restoreGraphicsState()
let top = NSRect(x: 302 * s, y: 292 * s, width: 420 * s, height: 360 * s)
NSGradient(starting: .white, ending: NSColor(calibratedWhite: 0.90, alpha: 1))!
    .draw(in: NSBezierPath(roundedRect: top, xRadius: 70 * s, yRadius: 70 * s), angle: -90)

func sparkle(center: NSPoint, radius: CGFloat, color: NSColor) {
    let path = NSBezierPath()
    let inner = radius * 0.22
    for i in 0..<8 {
        let angle = CGFloat(i) * .pi / 4 + .pi / 2
        let r = i % 2 == 0 ? radius : inner
        let point = NSPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
        i == 0 ? path.move(to: point) : path.line(to: point)
    }
    path.close()
    color.setFill()
    path.fill()
}

let accent = NSColor(calibratedRed: 0.13, green: 0.45, blue: 0.85, alpha: 1)
sparkle(center: NSPoint(x: 512 * s, y: 472 * s), radius: 130 * s, color: accent)
sparkle(center: NSPoint(x: 735 * s, y: 760 * s), radius: 80 * s, color: .white)
sparkle(center: NSPoint(x: 290 * s, y: 790 * s), radius: 48 * s, color: NSColor(calibratedWhite: 1, alpha: 0.85))

context.flushGraphics()
guard let data = rep.representation(using: .png, properties: [:]) else { exit(70) }
do {
    try data.write(to: URL(fileURLWithPath: arguments[1]))
} catch {
    FileHandle.standardError.write("cannot write \(arguments[1]): \(error.localizedDescription)\n".data(using: .utf8)!)
    exit(73)
}
