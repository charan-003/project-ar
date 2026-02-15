import SwiftUI
import ARKit
import RealityKit

struct ARContainerView: UIViewRepresentable {
    @ObservedObject var sessionManager: ARSessionManager
    @ObservedObject var placementManager: PlacementManager
    var selectedProduct: Product?
    var isDeleteMode: Bool
    var onPlaced: (Product) -> Void
    var onDeleted: (String) -> Void
    var onStatus: (String) -> Void

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        let coachingOverlay = ARCoachingOverlayView()
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        coachingOverlay.session = arView.session
        coachingOverlay.goal = .horizontalPlane
        coachingOverlay.activatesAutomatically = true
        arView.addSubview(coachingOverlay)

        arView.environment.lighting.intensityExponent = 1.0

        sessionManager.configure(arView: arView)
        placementManager.setup(arView: arView)

        let tapGesture = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        tapGesture.delegate = context.coordinator
        arView.addGestureRecognizer(tapGesture)

        context.coordinator.arView = arView
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.selectedProduct = selectedProduct
        context.coordinator.isDeleteMode = isDeleteMode
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(
            placementManager: placementManager,
            selectedProduct: selectedProduct,
            isDeleteMode: isDeleteMode,
            onPlaced: onPlaced,
            onDeleted: onDeleted,
            onStatus: onStatus
        )
    }

    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var placementManager: PlacementManager
        var selectedProduct: Product?
        var isDeleteMode: Bool
        var onPlaced: (Product) -> Void
        var onDeleted: (String) -> Void
        var onStatus: (String) -> Void
        weak var arView: ARView?

        init(placementManager: PlacementManager,
             selectedProduct: Product?,
             isDeleteMode: Bool,
             onPlaced: @escaping (Product) -> Void,
             onDeleted: @escaping (String) -> Void,
             onStatus: @escaping (String) -> Void) {
            self.placementManager = placementManager
            self.selectedProduct = selectedProduct
            self.isDeleteMode = isDeleteMode
            self.onPlaced = onPlaced
            self.onDeleted = onDeleted
            self.onStatus = onStatus
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            return true
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = arView else { return }
            let location = gesture.location(in: arView)

            // DELETE MODE: tap entity to remove it
            if isDeleteMode {
                if let entity = arView.entity(at: location) {
                    if let productId = placementManager.deleteEntity(entity) {
                        onDeleted(productId)
                        onStatus("Item deleted")
                    }
                } else {
                    onStatus("No object at tap point")
                }
                return
            }

            // PLACEMENT MODE: need a selected product
            guard let product = selectedProduct else {
                onStatus("Select an item below first")
                return
            }

            // Raycast
            var results = arView.raycast(from: location, allowing: .existingPlaneGeometry, alignment: .any)
            if results.isEmpty {
                results = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .any)
            }

            guard let hit = results.first else {
                onStatus("No surface detected — scan more")
                return
            }

            placementManager.placeItem(product: product, at: hit.worldTransform)
            onPlaced(product)
        }
    }
}
