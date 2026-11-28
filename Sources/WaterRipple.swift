import MetalKit
import QuartzCore
import SwiftUI

struct WaterRippleOverlay: NSViewRepresentable {
    let openedAt: TimeInterval?

    func makeNSView(context: Context) -> RippleView { RippleView() }
    func updateNSView(_ view: RippleView, context: Context) { view.play(openedAt: openedAt) }
    static func dismantleNSView(_ view: RippleView, coordinator: ()) { view.stop() }

    final class RippleView: MTKView, MTKViewDelegate {
        private static let duration: TimeInterval = 2.45
        private var openedAt: TimeInterval?
        private var renderer: RippleRenderer?
        private var preparation: Task<Void, Never>?

        init() {
            super.init(frame: .zero, device: nil)
            wantsLayer = true
            layer?.isOpaque = false
            clearColor = MTLClearColorMake(0, 0, 0, 0)
            colorPixelFormat = .bgra8Unorm
            autoResizeDrawable = false
            preferredFramesPerSecond = 60
            isHidden = true
            isPaused = true
            delegate = self
            preparation = Task { [weak self] in
                guard let renderer = await RippleRenderer.prepared.value, !Task.isCancelled, let self else { return }
                self.renderer = renderer
                self.device = renderer.device
                self.layer?.isOpaque = false
                self.startIfCurrent()
            }
        }

        required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        override var isOpaque: Bool { false }
        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func layout() {
            super.layout()
            // The water reflections are soft at the point-sized resolution.
            drawableSize = CGSize(width: max(1, bounds.width.rounded()), height: max(1, bounds.height.rounded()))
        }

        func play(openedAt: TimeInterval?) {
            guard self.openedAt != openedAt else { return }
            self.openedAt = openedAt
            startIfCurrent()
        }

        private func startIfCurrent() {
            guard renderer != nil, let openedAt, CACurrentMediaTime() - openedAt < Self.duration else {
                isPaused = true
                isHidden = true
                return
            }
            isHidden = false
            isPaused = false
        }

        func stop() {
            preparation?.cancel()
            isPaused = true
            isHidden = true
            delegate = nil
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) { }

        func draw(in view: MTKView) {
            guard window?.isVisible == true, let openedAt else {
                isPaused = true
                isHidden = true
                return
            }
            let progress = (CACurrentMediaTime() - openedAt) / Self.duration
            guard let renderer, let drawable = currentDrawable, let pass = currentRenderPassDescriptor,
                  let commands = renderer.queue.makeCommandBuffer() else {
                if progress >= 1 { isPaused = true; isHidden = true }
                return
            }
            // Present the final transparent frame so a rapid reopen cannot show the old wave.
            renderer.encode(in: commands, pass: pass, size: bounds.size, progress: progress)
            commands.present(drawable)
            commands.commit()
            if progress >= 1 { isPaused = true; isHidden = true }
        }
    }
}

final class RippleRenderer: @unchecked Sendable {
    static let prepared = Task.detached(priority: .utility) { RippleRenderer() }
    let device: MTLDevice
    let queue: MTLCommandQueue
    private let pipeline: MTLRenderPipelineState

    init?() {
        guard let url = Bundle.main.url(forResource: "WaterRipple", withExtension: "metal"),
              let source = try? String(contentsOf: url, encoding: .utf8),
              let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else { return nil }
        do {
            let library = try device.makeLibrary(source: source, options: nil)
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = library.makeFunction(name: "rippleVertex")
            descriptor.fragmentFunction = library.makeFunction(name: "rippleFragment")
            descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipeline = try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            NSLog("MacPulse water ripple: %@", error.localizedDescription)
            return nil
        }
        self.device = device
        self.queue = queue
    }

    func encode(in commands: MTLCommandBuffer, pass: MTLRenderPassDescriptor, size: CGSize, progress: Double) {
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }
        var uniforms = SIMD4<Float>(Float(size.width), Float(size.height), Float(progress), 0)
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout.size(ofValue: uniforms), index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
    }
}
