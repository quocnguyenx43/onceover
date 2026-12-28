import Metal
import MetalPerformanceShaders
import QuartzCore
import simd

/// Draws the mark as a 3D line of light. It writes itself in, stays, runs out at the tick, and starts again without a seam.
final class LineRenderer {
    static let loop = 14.0
    /// The moment for a still picture: the full line, a little turned.
    static let still = 4.0

    let device: MTLDevice
    private let queue: MTLCommandQueue
    private let tube: MTLRenderPipelineState, shape: MTLRenderPipelineState, glow: MTLRenderPipelineState
    private let depth: MTLDepthStencilState, noDepth: MTLDepthStencilState
    private let points: MTLBuffer, indices: MTLBuffer
    private let pointCount: Int, indexCount: Int
    private var targets: Targets?

    private struct Frame {
        var projection: simd_float4x4, view: simd_float4x4
        var tail: Float, head: Float, wave: Float, flow: Float
        var last: UInt32
    }

    /// Textures for one size: the smooth picture, and a quarter-size one for the glow.
    private struct Targets {
        let width: Int, height: Int
        let color: MTLTexture, depth: MTLTexture, smallShape: MTLTexture, smallGlow: MTLTexture, smallDepth: MTLTexture
        let blur: MPSImageGaussianBlur
    }

    init?(mark: [CGPoint]) {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue(),
              let library = try? device.makeLibrary(source: LineShader.source, options: nil) else { return nil }
        self.device = device
        self.queue = queue

        func pipeline(_ vertex: String, _ fragment: String, samples: Int) -> MTLRenderPipelineState? {
            let setup = MTLRenderPipelineDescriptor()
            setup.vertexFunction = library.makeFunction(name: vertex)
            setup.fragmentFunction = library.makeFunction(name: fragment)
            setup.colorAttachments[0].pixelFormat = .bgra8Unorm
            setup.depthAttachmentPixelFormat = .depth32Float
            setup.rasterSampleCount = samples
            return try? device.makeRenderPipelineState(descriptor: setup)
        }
        func depthState(_ on: Bool) -> MTLDepthStencilState? {
            let setup = MTLDepthStencilDescriptor()
            setup.depthCompareFunction = on ? .less : .always
            setup.isDepthWriteEnabled = on
            return device.makeDepthStencilState(descriptor: setup)
        }
        let curve = Self.curve(mark), triangles = Self.triangles()
        guard let tube = pipeline("tubeVertex", "tubeFragment", samples: 4), let shape = pipeline("tubeVertex", "tubeFragment", samples: 1), let glow = pipeline("sheetVertex", "glowFragment", samples: 4),
              let depth = depthState(true), let noDepth = depthState(false),
              let points = device.makeBuffer(bytes: curve, length: curve.count * MemoryLayout<Float>.stride),
              let indices = device.makeBuffer(bytes: triangles, length: triangles.count * MemoryLayout<UInt16>.stride) else { return nil }
        self.tube = tube; self.shape = shape; self.glow = glow; self.depth = depth; self.noDepth = noDepth
        self.points = points; self.indices = indices
        pointCount = curve.count / 3
        indexCount = triangles.count
    }

    /// Evenly spaced points on the mark, with depth so that the line passes over itself.
    private static func curve(_ mark: [CGPoint]) -> [Float] {
        var lengths = [0.0]
        for (a, b) in zip(mark, mark.dropFirst()) { lengths.append(lengths.last! + hypot(b.x - a.x, b.y - a.y)) }
        let steps = 400
        var result: [Float] = [], j = 0
        for step in 0...steps {
            let u = Double(step) / Double(steps), distance = lengths.last! * u
            while j < mark.count - 2 && lengths[j + 1] < distance { j += 1 }
            let k = (distance - lengths[j]) / (lengths[j + 1] - lengths[j]), a = mark[j], b = mark[j + 1]
            let x = a.x + (b.x - a.x) * k, y = a.y + (b.y - a.y) * k
            result += [Float((x - 50) / 21), Float((53 - y) / 21), Float(0.42 * sin((u - 0.5) * .pi * 2.1))]
        }
        return result
    }

    private static func triangles() -> [UInt16] {
        let row = LineShader.sides + 1
        return (0..<LineShader.rings - 1).flatMap { ring in
            (0..<LineShader.sides).flatMap { side in
                let a = UInt16(ring * row + side), b = a + UInt16(row)
                return [a, a + 1, b, b, a + 1, b + 1]
            }
        }
    }

    /// Draws one moment into `target`, and presents it if it belongs to a layer.
    func draw(at time: Double, into target: MTLTexture, scale: Double, present drawable: CAMetalDrawable? = nil, wait: Bool = false) {
        guard let targets = targets(for: target, scale: scale), let commands = queue.makeCommandBuffer() else { return }
        let c = time.truncatingRemainder(dividingBy: Self.loop), isVisible = c > 0.03 && c < 13.55
        var frame = frame(at: time, aspect: Double(target.width) / Double(target.height))

        func drawTube(_ encoder: MTLRenderCommandEncoder, _ pipeline: MTLRenderPipelineState) {
            encoder.setRenderPipelineState(pipeline)
            encoder.setDepthStencilState(depth)
            encoder.setVertexBuffer(points, offset: 0, index: 0)
            encoder.setVertexBytes(&frame, length: MemoryLayout<Frame>.stride, index: 1)
            encoder.setFragmentBytes(&frame, length: MemoryLayout<Frame>.stride, index: 1)
            encoder.drawIndexedPrimitives(type: .triangle, indexCount: indexCount, indexType: .uint16, indexBuffer: indices, indexBufferOffset: 0)
        }

        let small = MTLRenderPassDescriptor()
        small.colorAttachments[0].texture = targets.smallShape
        small.colorAttachments[0].loadAction = .clear
        small.colorAttachments[0].clearColor = MTLClearColor()
        small.colorAttachments[0].storeAction = .store
        small.depthAttachment.texture = targets.smallDepth
        small.depthAttachment.loadAction = .clear
        if let encoder = commands.makeRenderCommandEncoder(descriptor: small) {
            if isVisible { drawTube(encoder, shape) }
            encoder.endEncoding()
        }
        targets.blur.encode(commandBuffer: commands, sourceTexture: targets.smallShape, destinationTexture: targets.smallGlow)

        let full = MTLRenderPassDescriptor()
        full.colorAttachments[0].texture = targets.color
        full.colorAttachments[0].resolveTexture = target
        full.colorAttachments[0].loadAction = .clear
        full.colorAttachments[0].clearColor = MTLClearColor()
        full.colorAttachments[0].storeAction = .multisampleResolve
        full.depthAttachment.texture = targets.depth
        full.depthAttachment.loadAction = .clear
        if let encoder = commands.makeRenderCommandEncoder(descriptor: full) {
            encoder.setRenderPipelineState(glow)
            encoder.setDepthStencilState(noDepth)
            encoder.setFragmentTexture(targets.smallGlow, index: 0)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            if isVisible { drawTube(encoder, tube) }
            encoder.endEncoding()
        }
        if let drawable { commands.present(drawable) }
        commands.commit()
        if wait { commands.waitUntilCompleted() }
    }

    /// Every part repeats after 14 seconds, or after a whole fraction of it.
    private func frame(at time: Double, aspect: Double) -> Frame {
        let c = time.truncatingRemainder(dividingBy: Self.loop), turn = c * 2 * .pi / Self.loop
        let tail = Self.smooth((c - 11.6) / 2), head = Self.smooth(c / 2.6)
        let flow = (c / 3.5).truncatingRemainder(dividingBy: 1) * 1.8 - 0.4
        let y = simd_quatf(angle: Float(sin(turn) * 0.5), axis: [0, 1, 0]), x = simd_quatf(angle: Float(cos(turn) * 0.16), axis: [1, 0, 0])
        var view = simd_float4x4(x * y)
        view.columns.3 = [0, 0, aspect < 1.2 ? -14 : -11, 1]
        return Frame(projection: Self.perspective(aspect: Float(aspect)), view: view, tail: Float(tail), head: Float(head), wave: Float(turn * 2), flow: Float(flow), last: UInt32(pointCount - 1))
    }

    private static func smooth(_ x: Double) -> Double {
        let x = min(1, max(0, x))
        return x * x * (3 - 2 * x)
    }

    /// A camera with a field of view of 30 degrees.
    private static func perspective(aspect: Float) -> simd_float4x4 {
        let near: Float = 0.1, far: Float = 50, f = 1 / tan(Float.pi / 12)
        return simd_float4x4(columns: ([f / aspect, 0, 0, 0], [0, f, 0, 0], [0, 0, far / (near - far), -1], [0, 0, far * near / (near - far), 0]))
    }

    private func targets(for target: MTLTexture, scale: Double) -> Targets? {
        if let targets, targets.width == target.width, targets.height == target.height { return targets }
        func texture(_ format: MTLPixelFormat, _ width: Int, _ height: Int, samples: Int = 1, usage: MTLTextureUsage = .renderTarget) -> MTLTexture? {
            let setup = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: format, width: width, height: height, mipmapped: false)
            setup.usage = usage
            setup.storageMode = .private
            if samples > 1 { setup.textureType = .type2DMultisample; setup.sampleCount = samples }
            return device.makeTexture(descriptor: setup)
        }
        let w = target.width, h = target.height, sw = max(1, w / 4), sh = max(1, h / 4)
        guard let color = texture(.bgra8Unorm, w, h, samples: 4), let depth = texture(.depth32Float, w, h, samples: 4),
              let smallShape = texture(.bgra8Unorm, sw, sh, usage: [.renderTarget, .shaderRead]), let smallDepth = texture(.depth32Float, sw, sh),
              let smallGlow = texture(.bgra8Unorm, sw, sh, usage: [.shaderRead, .shaderWrite]) else { return nil }
        // drop-shadow(0 0 22px) in the mock
        let made = Targets(width: w, height: h, color: color, depth: depth, smallShape: smallShape, smallGlow: smallGlow, smallDepth: smallDepth, blur: MPSImageGaussianBlur(device: device, sigma: Float(22 * scale / 4)))
        made.blur.edgeMode = .zero
        targets = made
        return made
    }
}
