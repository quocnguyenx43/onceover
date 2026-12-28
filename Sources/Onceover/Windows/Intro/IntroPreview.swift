import AppKit
import Metal
import SwiftUI

/// Pictures of the intro at five moments of its loop, over a painted sky, because a picture without a screen has no desktop to blur.
@MainActor
enum IntroPreview {
    static func render(to folder: URL) {
        guard let renderer = LineRenderer(mark: MarkShape.rest) else { return }
        for time in [0.9, 1.8, 4.0, 8.0, 12.4] {
            WindowsPreview.write(picture(at: time, renderer: renderer, size: CGSize(width: 1512, height: 982)), to: folder.appendingPathComponent("intro-\(time).png"))
        }
    }

    private static func picture(at time: Double, renderer: LineRenderer, size: CGSize) -> NSBitmapImageRep {
        let picture = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height), bitsPerSample: 8, samplesPerPixel: 4,
                                       hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: picture)
        defer { NSGraphicsContext.restoreGraphicsState() }
        let context = NSGraphicsContext.current!.cgContext, bounds = CGRect(origin: .zero, size: size)

        NSGradient(colors: [NSColor(srgbRed: 0.12, green: 0.39, blue: 0.87, alpha: 1), NSColor(srgbRed: 0.04, green: 0.17, blue: 0.67, alpha: 1), NSColor(srgbRed: 0.05, green: 0.14, blue: 0.51, alpha: 1)])!.draw(in: bounds, angle: 90)
        context.saveGState()
        context.translateBy(x: size.width * 0.5, y: size.height * 0.56)
        context.scaleBy(x: size.width * 0.75, y: size.height * 0.75)
        let shade = CGGradient(colorsSpace: nil, colors: Veil.shadeColors as CFArray, locations: Veil.shadeStops.map { CGFloat(truncating: $0) })!
        context.drawRadialGradient(shade, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 1, options: .drawsAfterEndLocation)
        context.restoreGState()

        let area = IntroLayout(size: size).line
        if let line = image(at: time, renderer: renderer, size: area.size) {
            context.draw(line, in: CGRect(x: area.minX, y: size.height - area.maxY, width: area.width, height: area.height))
        }
        let stage = IntroStage()
        stage.showText = true
        stage.showSkip = true
        let text = NSHostingView(rootView: IntroText(stage: stage, lessMotion: false, start: {}, skip: {}))
        text.frame = bounds
        WindowsPreview.settle(text)
        WindowsPreview.picture(of: text).draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: false, hints: nil)
        return picture
    }

    private static func image(at time: Double, renderer: LineRenderer, size: CGSize) -> CGImage? {
        let width = Int(size.width * 2), height = Int(size.height * 2)
        let setup = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: width, height: height, mipmapped: false)
        setup.usage = .renderTarget
        setup.storageMode = .shared
        guard let texture = renderer.device.makeTexture(descriptor: setup) else { return nil }
        renderer.draw(at: time, into: texture, scale: 2, wait: true)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        texture.getBytes(&pixels, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue).union(.byteOrder32Little)
        guard let data = CGDataProvider(data: Data(pixels) as CFData), let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: space, bitmapInfo: info, provider: data, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
