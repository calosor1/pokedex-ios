import AppKit

let size = 1024
let canvas = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                       bytesPerRow: size * 4, space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: canvas, flipped: false)
NSColor(calibratedRed: 0.06, green: 0.10, blue: 0.16, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: size, height: size).fill()
let ball = NSBezierPath(ovalIn: NSRect(x: 162, y: 162, width: 700, height: 700))
NSGraphicsContext.saveGraphicsState()
ball.addClip()
NSColor(calibratedWhite: 0.97, alpha: 1).setFill()
NSRect(x: 162, y: 162, width: 700, height: 700).fill()
NSColor(calibratedRed: 0.92, green: 0.23, blue: 0.28, alpha: 1).setFill()
NSRect(x: 162, y: 512, width: 700, height: 350).fill()
NSColor(calibratedWhite: 0.12, alpha: 1).setFill()
NSRect(x: 162, y: 488, width: 700, height: 48).fill()
NSGraphicsContext.restoreGraphicsState()
NSColor(calibratedWhite: 0.12, alpha: 1).setStroke()
ball.lineWidth = 40
ball.stroke()
NSColor(calibratedWhite: 0.12, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 390, y: 390, width: 244, height: 244)).fill()
NSColor.white.setFill()
NSBezierPath(ovalIn: NSRect(x: 434, y: 434, width: 156, height: 156)).fill()
NSGraphicsContext.restoreGraphicsState()
let bitmap = NSBitmapImageRep(cgImage: canvas.makeImage()!)
let png = bitmap.representation(using: .png, properties: [:])!
try png.write(to: URL(fileURLWithPath: "Pokedex/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png"))
