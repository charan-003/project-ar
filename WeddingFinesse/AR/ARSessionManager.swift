import ARKit
import RealityKit
import Combine

class ARSessionManager: NSObject, ObservableObject {
    @Published var floorDetected: Bool = false
    @Published var wallDetected: Bool = false
    @Published var statusMessage: String = "Point your iPad at the floor"

    weak var arView: ARView?

    func configure(arView: ARView) {
        self.arView = arView
        arView.session.delegate = self

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.environmentTexturing = .automatic

        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            config.sceneReconstruction = .mesh
        }

        if ARWorldTrackingConfiguration.supportsFrameSemantics(.sceneDepth) {
            config.frameSemantics.insert(.sceneDepth)
        }

        arView.environment.sceneUnderstanding.options.insert(.occlusion)
        arView.environment.sceneUnderstanding.options.insert(.receivesLighting)
        arView.renderOptions.insert(.disableMotionBlur)

        arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        statusMessage = "Scanning floor..."
    }

    func pause() {
        arView?.session.pause()
    }

    func reset() {
        floorDetected = false
        wallDetected = false
        statusMessage = "Point your iPad at the floor"
        if let arView = arView {
            configure(arView: arView)
        }
    }
}

// MARK: - ARSessionDelegate

extension ARSessionManager: ARSessionDelegate {
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        for anchor in anchors {
            guard let plane = anchor as? ARPlaneAnchor else { continue }
            DispatchQueue.main.async {
                if plane.alignment == .horizontal && !self.floorDetected {
                    self.floorDetected = true
                    self.statusMessage = "Floor detected! Tap to place tables"
                }
                if plane.alignment == .vertical && !self.wallDetected {
                    self.wallDetected = true
                }
            }
        }
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.statusMessage = "AR Error: \(error.localizedDescription)"
        }
    }

    func sessionWasInterrupted(_ session: ARSession) {
        DispatchQueue.main.async {
            self.statusMessage = "Session interrupted"
        }
    }

    func sessionInterruptionEnded(_ session: ARSession) {
        DispatchQueue.main.async {
            self.statusMessage = "Resuming..."
        }
    }
}
