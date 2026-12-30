#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum IconVariant {
    case light
    case dark
    case tinted
}

func makeContinuousRoundedRectPath(in rect: CGRect, radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func drawIcon(size: Int, variant: IconVariant, macStyle: Bool) -> CGImage {
    let width = size
    let height = size
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    context.setAllowsAntialiasing(true)
    context.setShouldAntialias(true)
    context.interpolationQuality = .high

    let fullSize = CGFloat(size)
    let iconRect: CGRect
    if macStyle {
        let inset = fullSize * 0.095
        iconRect = CGRect(x: inset, y: inset, width: fullSize - inset * 2, height: fullSize - inset * 2)
    } else {
        iconRect = CGRect(x: 0, y: 0, width: fullSize, height: fullSize)
    }

    let scale = iconRect.width / 1024.0
    let cornerRadius = macStyle ? iconRect.width * 0.2237 : 0

    context.saveGState()
    if macStyle {
        let shadowPath = makeContinuousRoundedRectPath(in: iconRect, radius: cornerRadius)
        context.setShadow(
            offset: CGSize(width: 0, height: -18 * scale),
            blur: 32 * scale,
            color: CGColor(red: 0, green: 0.03, blue: 0.06, alpha: 0.42)
        )
        context.addPath(shadowPath)
        context.setFillColor(CGColor(red: 0.04, green: 0.09, blue: 0.14, alpha: 1.0))
        context.fillPath()
        context.setShadow(offset: .zero, blur: 0, color: nil)
        context.addPath(shadowPath)
        context.clip()
    }

    // Background gradient
    let bgColors: [CGColor]
    switch variant {
    case .light:
        bgColors = [
            CGColor(red: 0.055, green: 0.145, blue: 0.225, alpha: 1.0),
            CGColor(red: 0.031, green: 0.075, blue: 0.130, alpha: 1.0),
        ]
    case .dark:
        bgColors = [
            CGColor(red: 0.035, green: 0.085, blue: 0.135, alpha: 1.0),
            CGColor(red: 0.014, green: 0.032, blue: 0.060, alpha: 1.0),
        ]
    case .tinted:
        bgColors = [
            CGColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0),
            CGColor(red: 0.04, green: 0.04, blue: 0.04, alpha: 1.0),
        ]
    }

    let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors as CFArray, locations: [0, 1])!
    context.drawLinearGradient(
        bgGradient,
        start: CGPoint(x: iconRect.midX, y: iconRect.maxY),
        end: CGPoint(x: iconRect.midX, y: iconRect.minY),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    let center = CGPoint(x: iconRect.midX, y: iconRect.midY)

    // Subtle ambient center glow
    let glowColors: [CGColor] = switch variant {
    case .tinted:
        [
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.20),
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.0),
        ]
    default:
        [
            CGColor(red: 0.11, green: 0.80, blue: 0.78, alpha: 0.28),
            CGColor(red: 0.06, green: 0.45, blue: 0.56, alpha: 0.08),
            CGColor(red: 0.03, green: 0.08, blue: 0.14, alpha: 0.0),
        ]
    }
    let glowLocations: [CGFloat] = variant == .tinted ? [0, 1] : [0, 0.45, 1]
    let glowGradient = CGGradient(
        colorsSpace: colorSpace,
        colors: glowColors as CFArray,
        locations: glowLocations
    )!
    context.drawRadialGradient(
        glowGradient,
        startCenter: center,
        startRadius: 0,
        endCenter: center,
        endRadius: 430 * scale,
        options: []
    )

    // Subtle cardinal crosshair hairlines
    let hairlineColor = variant == .tinted
        ? CGColor(red: 1, green: 1, blue: 1, alpha: 0.14)
        : CGColor(red: 0.35, green: 0.90, blue: 0.88, alpha: 0.14)
    context.setStrokeColor(hairlineColor)
    context.setLineWidth(3.5 * scale)
    let crossRadius = 375 * scale
    context.move(to: CGPoint(x: center.x - crossRadius, y: center.y))
    context.addLine(to: CGPoint(x: center.x + crossRadius, y: center.y))
    context.move(to: CGPoint(x: center.x, y: center.y - crossRadius))
    context.addLine(to: CGPoint(x: center.x, y: center.y + crossRadius))
    context.strokePath()

    // Swept radar wedge (72 degrees fanning behind the leading edge at 40 degrees)
    let wedgeRadius = 365 * scale
    let leadAngle = CGFloat.pi * 0.24
    let sliceCount = 140
    let totalSweep = CGFloat.pi * 0.40
    for index in 0 ..< sliceCount {
        let fraction = CGFloat(index) / CGFloat(sliceCount)
        let startAngle = leadAngle - totalSweep * (1.0 - fraction)
        let endAngle = leadAngle - totalSweep * (1.0 - CGFloat(index + 1) / CGFloat(sliceCount))
        let alpha = pow(Double(fraction), 2.1) * 0.36
        let sliceColor = variant == .tinted
            ? CGColor(red: 1, green: 1, blue: 1, alpha: alpha)
            : CGColor(red: 0.24, green: 0.94, blue: 0.88, alpha: alpha)
        context.setFillColor(sliceColor)
        context.move(to: center)
        context.addArc(center: center, radius: wedgeRadius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        context.closePath()
        context.fillPath()
    }

    // Concentric pulse rings
    let ringSpecs: [(radius: CGFloat, lineWidth: CGFloat, alpha: CGFloat)] = [
        (132, 16, 0.85),
        (246, 13, 0.62),
        (362, 10, 0.42),
    ]
    for spec in ringSpecs {
        let ringColor = variant == .tinted
            ? CGColor(red: 1, green: 1, blue: 1, alpha: spec.alpha)
            : CGColor(red: 0.22, green: 0.89, blue: 0.85, alpha: spec.alpha)
        context.setStrokeColor(ringColor)
        context.setLineWidth(spec.lineWidth * scale)
        context.addArc(center: center, radius: spec.radius * scale, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.strokePath()
    }

    // Leading radar beam ray
    let leadPoint = CGPoint(
        x: center.x + cos(leadAngle) * wedgeRadius,
        y: center.y + sin(leadAngle) * wedgeRadius
    )
    context.saveGState()
    let beamColor = variant == .tinted
        ? CGColor(red: 1, green: 1, blue: 1, alpha: 0.92)
        : CGColor(red: 0.62, green: 1.0, blue: 0.96, alpha: 0.95)
    context.setStrokeColor(beamColor)
    context.setLineWidth(12 * scale)
    context.setLineCap(.round)
    context.setShadow(offset: .zero, blur: 18 * scale, color: beamColor)
    context.move(to: center)
    context.addLine(to: leadPoint)
    context.strokePath()
    context.restoreGState()

    // Discovered host dots on rings
    let nodes: [(radius: CGFloat, angle: CGFloat, size: CGFloat, isPrimary: Bool)] = [
        (246, CGFloat.pi * 0.20, 32, true),
        (132, CGFloat.pi * 0.78, 26, true),
        (362, CGFloat.pi * 1.32, 24, false),
    ]
    for node in nodes {
        let nx = center.x + cos(node.angle) * node.radius * scale
        let ny = center.y + sin(node.angle) * node.radius * scale
        let dotRadius = node.size * scale

        let dotColor: CGColor
        let haloColor: CGColor
        if variant == .tinted {
            dotColor = CGColor(red: 1, green: 1, blue: 1, alpha: node.isPrimary ? 1.0 : 0.75)
            haloColor = CGColor(red: 1, green: 1, blue: 1, alpha: 0.45)
        } else if node.isPrimary {
            dotColor = CGColor(red: 0.45, green: 1.0, blue: 0.80, alpha: 1.0)
            haloColor = CGColor(red: 0.20, green: 0.90, blue: 0.68, alpha: 0.65)
        } else {
            dotColor = CGColor(red: 1.0, green: 0.80, blue: 0.35, alpha: 1.0)
            haloColor = CGColor(red: 1.0, green: 0.68, blue: 0.18, alpha: 0.50)
        }

        context.saveGState()
        context.setFillColor(haloColor)
        context.setShadow(offset: .zero, blur: 24 * scale, color: haloColor)
        context.addEllipse(in: CGRect(
            x: nx - dotRadius * 1.45,
            y: ny - dotRadius * 1.45,
            width: dotRadius * 2.9,
            height: dotRadius * 2.9
        ))
        context.fillPath()
        context.restoreGState()

        context.setFillColor(dotColor)
        context.addEllipse(in: CGRect(
            x: nx - dotRadius,
            y: ny - dotRadius,
            width: dotRadius * 2,
            height: dotRadius * 2
        ))
        context.fillPath()
    }

    // Center beacon core
    let coreRadius = 46 * scale
    let coreHalo = variant == .tinted
        ? CGColor(red: 1, green: 1, blue: 1, alpha: 0.45)
        : CGColor(red: 0.35, green: 0.98, blue: 0.94, alpha: 0.55)
    context.saveGState()
    context.setFillColor(coreHalo)
    context.setShadow(offset: .zero, blur: 26 * scale, color: coreHalo)
    context.addEllipse(in: CGRect(
        x: center.x - coreRadius * 1.5,
        y: center.y - coreRadius * 1.5,
        width: coreRadius * 3.0,
        height: coreRadius * 3.0
    ))
    context.fillPath()
    context.restoreGState()

    context.setFillColor(variant == .tinted ? CGColor(red: 1, green: 1, blue: 1, alpha: 1) : CGColor(red: 0.90, green: 1.0, blue: 0.99, alpha: 1))
    context.addEllipse(in: CGRect(
        x: center.x - coreRadius,
        y: center.y - coreRadius,
        width: coreRadius * 2,
        height: coreRadius * 2
    ))
    context.fillPath()

    // Crisp macOS subtle inner rim border
    if macStyle {
        let borderPath = makeContinuousRoundedRectPath(in: iconRect.insetBy(dx: 2 * scale, dy: 2 * scale), radius: cornerRadius)
        context.addPath(borderPath)
        context.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.14))
        context.setLineWidth(4 * scale)
        context.strokePath()
    }

    context.restoreGState()
    return context.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "IconGen", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create image destination"])
    }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else {
        throw NSError(domain: "IconGen", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to finalize PNG"])
    }
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let iconSet = root.appendingPathComponent("PingScanner/Assets.xcassets/AppIcon.appiconset")
let docsAssets = root.appendingPathComponent("docs/assets")

try writePNG(drawIcon(size: 1024, variant: .light, macStyle: false), to: iconSet.appendingPathComponent("AppIcon-iOS-1024.png"))
try writePNG(drawIcon(size: 1024, variant: .dark, macStyle: false), to: iconSet.appendingPathComponent("AppIcon-iOS-Dark-1024.png"))
try writePNG(drawIcon(size: 1024, variant: .tinted, macStyle: false), to: iconSet.appendingPathComponent("AppIcon-iOS-Tinted-1024.png"))
try writePNG(drawIcon(size: 1024, variant: .light, macStyle: true), to: docsAssets.appendingPathComponent("AppIcon-1024.png"))

let macSizes: [(file: String, px: Int)] = [
    ("AppIcon-mac-16.png", 16),
    ("AppIcon-mac-32.png", 32),
    ("AppIcon-mac-32@2x.png", 32),
    ("AppIcon-mac-64.png", 64),
    ("AppIcon-mac-128.png", 128),
    ("AppIcon-mac-256.png", 256),
    ("AppIcon-mac-256@2x.png", 256),
    ("AppIcon-mac-512.png", 512),
    ("AppIcon-mac-512@2x.png", 512),
    ("AppIcon-mac-1024.png", 1024),
]

for item in macSizes {
    try writePNG(drawIcon(size: item.px, variant: .light, macStyle: true), to: iconSet.appendingPathComponent(item.file))
}

let contentsJSON = """
{
  "images" : [
    {
      "filename" : "AppIcon-iOS-1024.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "appearances" : [
        {
          "appearance" : "luminosity",
          "value" : "dark"
        }
      ],
      "filename" : "AppIcon-iOS-Dark-1024.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "appearances" : [
        {
          "appearance" : "luminosity",
          "value" : "tinted"
        }
      ],
      "filename" : "AppIcon-iOS-Tinted-1024.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    },
    {
      "filename" : "AppIcon-mac-16.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "16x16"
    },
    {
      "filename" : "AppIcon-mac-32.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "16x16"
    },
    {
      "filename" : "AppIcon-mac-32@2x.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "32x32"
    },
    {
      "filename" : "AppIcon-mac-64.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "32x32"
    },
    {
      "filename" : "AppIcon-mac-128.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "128x128"
    },
    {
      "filename" : "AppIcon-mac-256.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "128x128"
    },
    {
      "filename" : "AppIcon-mac-256@2x.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "256x256"
    },
    {
      "filename" : "AppIcon-mac-512.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "256x256"
    },
    {
      "filename" : "AppIcon-mac-512@2x.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "512x512"
    },
    {
      "filename" : "AppIcon-mac-1024.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "512x512"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""

try contentsJSON.write(to: iconSet.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
print("Generated AppIcon assets successfully.")
