import ARKit
import RealityKit
import UIKit
import Combine

class PlacementManager: ObservableObject {
    weak var arView: ARView?

    // Map anchor → product ID so we know which cart item to decrement on delete
    private var anchorProductMap: [AnchorEntity: String] = [:]
    private var placedAnchors: [AnchorEntity] = []

    // Callback to notify ARPreviewView when an entity is deleted (passes product ID)
    var onEntityDeleted: ((String) -> Void)?

    // MARK: - Setup

    func setup(arView: ARView) {
        self.arView = arView
        print("[PM] Setup with arView")
    }

    // MARK: - Place Item (generic — works for any product)

    func placeItem(product: Product, at worldTransform: simd_float4x4) {
        guard let arView = arView else {
            print("[PM] placeItem: arView is nil!")
            return
        }

        let position = SIMD3<Float>(
            worldTransform.columns.3.x,
            worldTransform.columns.3.y,
            worldTransform.columns.3.z
        )
        print("[PM] Placing \(product.name) at \(position)")

        let anchor = AnchorEntity(world: position)
        anchor.name = product.id

        switch product.category {
        case .tablecloths:
            buildTable(on: anchor, color: product.color, arView: arView)
        case .backdrops:
            buildBackdrop(on: anchor, color: product.color, arView: arView)
        case .chairCovers:
            buildChair(on: anchor, color: product.color, arView: arView)
        case .centerpieces:
            buildCenterpiece(on: anchor, color: product.color, arView: arView)
        default:
            buildGenericItem(on: anchor, color: product.color, arView: arView)
        }

        arView.scene.addAnchor(anchor)
        placedAnchors.append(anchor)
        anchorProductMap[anchor] = product.id

        print("[PM] \(product.name) added. Total anchors: \(placedAnchors.count)")

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    // MARK: - Build Table

    private func buildTable(on anchor: AnchorEntity, color: String?, arView: ARView) {
        let tableDiameter: Float = 1.5
        let tableThickness: Float = 0.03
        let legHeight: Float = 0.75

        let topMesh = MeshResource.generateCylinder(height: tableThickness, radius: tableDiameter / 2)
        var topMaterial = SimpleMaterial()
        topMaterial.color = .init(tint: color != nil ? UIColor(hex: color!) : UIColor(red: 0.85, green: 0.82, blue: 0.78, alpha: 1.0))
        topMaterial.roughness = .float(0.3)
        let topEntity = ModelEntity(mesh: topMesh, materials: [topMaterial])
        topEntity.position = SIMD3<Float>(0, legHeight + tableThickness / 2, 0)

        let legMesh = MeshResource.generateCylinder(height: legHeight, radius: 0.05)
        var legMaterial = SimpleMaterial()
        legMaterial.color = .init(tint: UIColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 1.0))
        legMaterial.roughness = .float(0.5)
        let legEntity = ModelEntity(mesh: legMesh, materials: [legMaterial])
        legEntity.position = SIMD3<Float>(0, legHeight / 2, 0)

        anchor.addChild(topEntity)
        anchor.addChild(legEntity)

        topEntity.components.set(GroundingShadowComponent(castsShadow: true))
        legEntity.components.set(GroundingShadowComponent(castsShadow: true))

        let shape = ShapeResource.generateBox(width: tableDiameter, height: tableThickness + legHeight, depth: tableDiameter)
        topEntity.collision = CollisionComponent(shapes: [shape])
        arView.installGestures([.translation, .scale], for: topEntity)
    }

    // MARK: - Build Backdrop

    private func buildBackdrop(on anchor: AnchorEntity, color: String?, arView: ARView) {
        let width: Float = 2.5
        let height: Float = 3.0
        let depth: Float = 0.05

        let mesh = MeshResource.generateBox(width: width, height: height, depth: depth, cornerRadius: 0.02)
        var material = SimpleMaterial()
        material.color = .init(tint: color != nil ? UIColor(hex: color!) : UIColor.white)
        material.roughness = .float(0.2)

        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.position = SIMD3<Float>(0, height / 2, 0)
        anchor.addChild(entity)

        entity.components.set(GroundingShadowComponent(castsShadow: true))
        let shape = ShapeResource.generateBox(width: width, height: height, depth: depth)
        entity.collision = CollisionComponent(shapes: [shape])
        arView.installGestures([.translation, .scale], for: entity)
    }

    // MARK: - Build Chair

    private func buildChair(on anchor: AnchorEntity, color: String?, arView: ARView) {
        let seatW: Float = 0.45
        let seatD: Float = 0.45
        let seatH: Float = 0.04
        let legH: Float = 0.45
        let backH: Float = 0.5

        // Seat
        let seatMesh = MeshResource.generateBox(width: seatW, height: seatH, depth: seatD, cornerRadius: 0.01)
        var seatMat = SimpleMaterial()
        seatMat.color = .init(tint: color != nil ? UIColor(hex: color!) : UIColor.white)
        seatMat.roughness = .float(0.3)
        let seat = ModelEntity(mesh: seatMesh, materials: [seatMat])
        seat.position = SIMD3<Float>(0, legH + seatH / 2, 0)

        // Backrest
        let backMesh = MeshResource.generateBox(width: seatW, height: backH, depth: 0.03, cornerRadius: 0.01)
        let back = ModelEntity(mesh: backMesh, materials: [seatMat])
        back.position = SIMD3<Float>(0, legH + seatH + backH / 2, -seatD / 2 + 0.015)

        // Legs (single cylinder placeholder)
        let legMesh = MeshResource.generateBox(width: 0.04, height: legH, depth: 0.04)
        var legMat = SimpleMaterial()
        legMat.color = .init(tint: UIColor(red: 0.3, green: 0.22, blue: 0.15, alpha: 1.0))
        let leg = ModelEntity(mesh: legMesh, materials: [legMat])
        leg.position = SIMD3<Float>(0, legH / 2, 0)

        anchor.addChild(seat)
        anchor.addChild(back)
        anchor.addChild(leg)

        seat.components.set(GroundingShadowComponent(castsShadow: true))
        back.components.set(GroundingShadowComponent(castsShadow: true))

        let shape = ShapeResource.generateBox(width: seatW, height: legH + seatH + backH, depth: seatD)
        seat.collision = CollisionComponent(shapes: [shape])
        arView.installGestures([.translation, .scale], for: seat)
    }

    // MARK: - Build Centerpiece

    private func buildCenterpiece(on anchor: AnchorEntity, color: String?, arView: ARView) {
        // Base plate
        let baseMesh = MeshResource.generateCylinder(height: 0.02, radius: 0.15)
        var baseMat = SimpleMaterial()
        baseMat.color = .init(tint: color != nil ? UIColor(hex: color!) : UIColor(red: 0.8, green: 0.7, blue: 0.5, alpha: 1.0))
        baseMat.metallic = .float(0.6)
        let base = ModelEntity(mesh: baseMesh, materials: [baseMat])
        base.position = SIMD3<Float>(0, 0.01, 0)

        // Tall center piece
        let stemMesh = MeshResource.generateCylinder(height: 0.4, radius: 0.02)
        let stem = ModelEntity(mesh: stemMesh, materials: [baseMat])
        stem.position = SIMD3<Float>(0, 0.22, 0)

        // Top sphere decoration
        let topMesh = MeshResource.generateSphere(radius: 0.08)
        var topMat = SimpleMaterial()
        topMat.color = .init(tint: color != nil ? UIColor(hex: color!) : UIColor(red: 0.9, green: 0.85, blue: 0.7, alpha: 1.0))
        let top = ModelEntity(mesh: topMesh, materials: [topMat])
        top.position = SIMD3<Float>(0, 0.46, 0)

        anchor.addChild(base)
        anchor.addChild(stem)
        anchor.addChild(top)

        base.components.set(GroundingShadowComponent(castsShadow: true))
        let shape = ShapeResource.generateBox(width: 0.3, height: 0.5, depth: 0.3)
        base.collision = CollisionComponent(shapes: [shape])
        arView.installGestures([.translation, .scale], for: base)
    }

    // MARK: - Build Generic Item

    private func buildGenericItem(on anchor: AnchorEntity, color: String?, arView: ARView) {
        let mesh = MeshResource.generateBox(width: 0.3, height: 0.3, depth: 0.3, cornerRadius: 0.03)
        var material = SimpleMaterial()
        material.color = .init(tint: color != nil ? UIColor(hex: color!) : UIColor.gray)
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.position = SIMD3<Float>(0, 0.15, 0)
        anchor.addChild(entity)

        entity.components.set(GroundingShadowComponent(castsShadow: true))
        let shape = ShapeResource.generateBox(width: 0.3, height: 0.3, depth: 0.3)
        entity.collision = CollisionComponent(shapes: [shape])
        arView.installGestures([.translation, .scale], for: entity)
    }

    // MARK: - Delete Entity

    func deleteEntity(_ entity: Entity) -> String? {
        // Walk up to find the AnchorEntity
        var target: Entity = entity
        while let parent = target.parent {
            if parent is AnchorEntity {
                target = parent
                break
            }
            target = parent
        }

        guard let anchorTarget = target as? AnchorEntity else {
            entity.removeFromParent()
            return nil
        }

        let productId = anchorProductMap[anchorTarget]

        anchorTarget.removeFromParent()
        placedAnchors.removeAll { $0 === anchorTarget }
        anchorProductMap.removeValue(forKey: anchorTarget)

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)

        if let pid = productId {
            onEntityDeleted?(pid)
        }

        print("[PM] Deleted entity. Product: \(productId ?? "unknown"). Remaining: \(placedAnchors.count)")
        return productId
    }

    // MARK: - Clear All

    func clearAll() -> [String: Int] {
        // Count how many of each product were placed, so caller can reset placedCounts
        var counts: [String: Int] = [:]
        for anchor in placedAnchors {
            if let pid = anchorProductMap[anchor] {
                counts[pid, default: 0] += 1
            }
        }

        for anchor in placedAnchors {
            anchor.removeFromParent()
        }
        placedAnchors.removeAll()
        anchorProductMap.removeAll()
        print("[PM] Cleared all.")
        return counts
    }
}

// MARK: - UIColor hex helper

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 3:
            (r, g, b) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (128, 128, 128)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: 1.0
        )
    }
}
