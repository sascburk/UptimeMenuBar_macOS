import AppKit
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: swift generate_icon.swift <output.png>\n", stderr)
    exit(1)
}

let outputPath = CommandLine.arguments[1]
let size = NSSize(width: 1024, height: 1024)

let image = NSImage(size: size)
image.lockFocus()

guard let context = NSGraphicsContext.current?.cgContext else {
    fputs("Failed to acquire graphics context.\n", stderr)
    exit(1)
}

let bounds = CGRect(origin: .zero, size: size)

let bgPath = NSBezierPath(roundedRect: bounds.insetBy(dx: 32, dy: 32), xRadius: 220, yRadius: 220)
bgPath.addClip()

let colorSpace = CGColorSpaceCreateDeviceRGB()
let colors = [NSColor(calibratedRed: 0.16, green: 0.22, blue: 0.36, alpha: 1.0).cgColor,
              NSColor(calibratedRed: 0.06, green: 0.10, blue: 0.18, alpha: 1.0).cgColor] as CFArray
let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0])!
context.drawLinearGradient(gradient,
                           start: CGPoint(x: 0, y: size.height),
                           end: CGPoint(x: size.width, y: 0),
                           options: [])

NSColor.white.setStroke()
let ring = NSBezierPath()
ring.lineWidth = 58
ring.lineCapStyle = .round
ring.appendArc(withCenter: NSPoint(x: 512, y: 530),
               radius: 260,
               startAngle: 0,
               endAngle: 360)
ring.stroke()

let hourHand = NSBezierPath()
hourHand.lineWidth = 52
hourHand.lineCapStyle = .round
hourHand.move(to: NSPoint(x: 512, y: 530))
hourHand.line(to: NSPoint(x: 512, y: 710))
hourHand.stroke()

let minuteHand = NSBezierPath()
minuteHand.lineWidth = 40
minuteHand.lineCapStyle = .round
minuteHand.move(to: NSPoint(x: 512, y: 530))
minuteHand.line(to: NSPoint(x: 650, y: 455))
minuteHand.stroke()

let centerDot = NSBezierPath(ovalIn: CGRect(x: 472, y: 490, width: 80, height: 80))
NSColor.white.setFill()
centerDot.fill()

image.unlockFocus()

guard let tiffData = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiffData),
      let pngData = rep.representation(using: .png, properties: [:]) else {
    fputs("Failed to encode PNG.\n", stderr)
    exit(1)
}

let outputURL = URL(fileURLWithPath: outputPath)
try pngData.write(to: outputURL)
print("Icon written to \(outputPath)")
