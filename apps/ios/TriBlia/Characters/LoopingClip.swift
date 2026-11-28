import AVFoundation
import SwiftUI
import UIKit

/// Reproduce en loop, sin sonido, un clip local con canal alfa (HEVC con
/// alfa en .mov, como los exporta Masko). Con `playing` en falso se queda
/// en el primer cuadro, para quien pidió reducir el movimiento.
struct LoopingClip: UIViewRepresentable {
    let url: URL
    var playing = true

    func makeUIView(context: Context) -> ClipView {
        ClipView(url: url)
    }

    func updateUIView(_ view: ClipView, context: Context) {
        view.setPlaying(playing)
    }

    static func dismantleUIView(_ view: ClipView, coordinator: ()) {
        view.stop()
    }

    final class ClipView: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
        private var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

        private let player = AVQueuePlayer()
        private var looper: AVPlayerLooper?

        init(url: URL) {
            super.init(frame: .zero)
            backgroundColor = .clear
            isOpaque = false
            isUserInteractionEnabled = false
            playerLayer.backgroundColor = UIColor.clear.cgColor
            playerLayer.videoGravity = .resizeAspect
            // Sin esto el canal alfa se pinta negro.
            playerLayer.pixelBufferAttributes = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            player.isMuted = true
            player.preventsDisplaySleepDuringVideoPlayback = false
            playerLayer.player = player
            looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) no se usa") }

        func setPlaying(_ playing: Bool) {
            if playing { player.play() } else { player.pause() }
        }

        func stop() {
            player.pause()
            looper?.disableLooping()
            looper = nil
            player.removeAllItems()
        }
    }
}
