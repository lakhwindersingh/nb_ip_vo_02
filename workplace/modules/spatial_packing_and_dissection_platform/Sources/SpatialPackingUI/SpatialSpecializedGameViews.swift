import PuzzlePlatformUI
import SpatialPackingKit
import SwiftUI

#if os(iOS)
import SceneKit
import UIKit
#endif

// MARK: - 3D Polycube SceneKit Orbit Viewport

public struct Polycube3DViewport: View {
    public let width: Int
    public let height: Int
    public let depth: Int
    public let placements: [Placement]
    public let activeLayerZ: Int
    public let suggestedPlacement: Placement?

    public init(
        width: Int,
        height: Int,
        depth: Int,
        placements: [Placement],
        activeLayerZ: Int,
        suggestedPlacement: Placement?,
    ) {
        self.width = width
        self.height = height
        self.depth = depth
        self.placements = placements
        self.activeLayerZ = activeLayerZ
        self.suggestedPlacement = suggestedPlacement
    }

    public var body: some View {
        #if os(iOS)
        SceneKitPolycubeRepresentable(
            width: width,
            height: height,
            depth: depth,
            placements: placements,
            activeLayerZ: activeLayerZ,
            suggestedPlacement: suggestedPlacement,
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("3D polycube viewport, \(width) by \(height) by \(depth), \(placements.count) pieces placed")
        .accessibilityHint("Drag to orbit and pinch to zoom. Use the layer-slice grid below for exact cell placement.")
        #else
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(SpatialDesignTokens.surfaceElevatedDark)
            Text("3D Preview (\(width)×\(height)×\(depth)) — \(placements.count) placed")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
        }
        #endif
    }
}

#if os(iOS)
private struct SceneKitPolycubeRepresentable: UIViewRepresentable {
    let width: Int
    let height: Int
    let depth: Int
    let placements: [Placement]
    let activeLayerZ: Int
    let suggestedPlacement: Placement?

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = UIColor(SpatialDesignTokens.surfacePrimaryDark)
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true
        view.antialiasingMode = .multisampling4X
        view.scene = buildScene()
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        guard let root = uiView.scene?.rootNode else { return }
        root.childNodes.filter { $0.name == "dynamic_content" }.forEach { $0.removeFromParentNode() }
        let container = SCNNode()
        container.name = "dynamic_content"
        populateVoxels(into: container)
        root.addChildNode(container)
    }

    private func buildScene() -> SCNScene {
        let scene = SCNScene()
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        let maxDim = Float(max(width, height, depth))
        cameraNode.position = SCNVector3(maxDim * 1.45, maxDim * 1.25, maxDim * 1.75)
        cameraNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(cameraNode)

        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.position = SCNVector3(maxDim * 2, maxDim * 3, maxDim * 2)
        scene.rootNode.addChildNode(light)

        let container = SCNNode()
        container.name = "dynamic_content"
        populateVoxels(into: container)
        scene.rootNode.addChildNode(container)
        return scene
    }

    private func populateVoxels(into container: SCNNode) {
        let ox = Float(width - 1) / 2.0
        let oy = Float(depth - 1) / 2.0
        let oz = Float(height - 1) / 2.0

        // Translucent wireframe bounding frame
        let frameBox = SCNBox(width: CGFloat(width), height: CGFloat(depth), length: CGFloat(height), chamferRadius: 0.04)
        let frameMat = SCNMaterial()
        frameMat.diffuse.contents = UIColor.white.withAlphaComponent(0.05)
        frameMat.isDoubleSided = true
        frameBox.materials = [frameMat]
        let frameNode = SCNNode(geometry: frameBox)
        container.addChildNode(frameNode)

        // Highlight active Z layer plane
        let slicePlane = SCNBox(width: CGFloat(width) + 0.08, height: 0.04, length: CGFloat(height) + 0.08, chamferRadius: 0.01)
        let sliceMat = SCNMaterial()
        sliceMat.diffuse.contents = UIColor(SpatialDesignTokens.accentGoldBright).withAlphaComponent(0.28)
        slicePlane.materials = [sliceMat]
        let sliceNode = SCNNode(geometry: slicePlane)
        sliceNode.position = SCNVector3(0, Float(activeLayerZ) - oy - 0.5, 0)
        container.addChildNode(sliceNode)

        // Placed voxels with Comfy Cloud machined tile textures & PBR clearcoat
        for placement in placements {
            let mat = SCNMaterial()
            mat.lightingModel = .physicallyBased
            let texName = SpatialDesignTokens.tileTextureName(for: placement.pieceID)
            if let image = UIImage(named: texName) {
                mat.diffuse.contents = image
            } else {
                mat.diffuse.contents = UIColor(SpatialDesignTokens.color(for: placement.pieceID))
            }
            mat.metalness.contents = 0.55
            mat.roughness.contents = 0.25
            mat.clearCoat.contents = 0.65
            mat.clearCoatRoughness.contents = 0.14
            for cell in placement.occupiedCells {
                let box = SCNBox(width: 0.92, height: 0.92, length: 0.92, chamferRadius: 0.11)
                box.materials = [mat]
                let node = SCNNode(geometry: box)
                node.position = SCNVector3(Float(cell.x) - ox, Float(cell.z) - oy, Float(cell.y) - oz)
                container.addChildNode(node)
            }
        }

        // Suggested hint ghost voxels
        if let suggestedPlacement {
            let ghostMat = SCNMaterial()
            ghostMat.diffuse.contents = UIColor(SpatialDesignTokens.accentGoldBright).withAlphaComponent(0.65)
            for cell in suggestedPlacement.occupiedCells {
                let box = SCNBox(width: 0.96, height: 0.96, length: 0.96, chamferRadius: 0.1)
                box.materials = [ghostMat]
                let node = SCNNode(geometry: box)
                node.position = SCNVector3(Float(cell.x) - ox, Float(cell.z) - oy, Float(cell.y) - oz)
                container.addChildNode(node)
            }
        }
    }
}
#endif

// MARK: - MacMahon Interactive Game View

public struct MacMahonGameView: View {
    public let definition: VerifiedMacMahonDefinition
    @ObservedObject public var progress: SpatialPracticeProgressStore
    public let onExit: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var tiles: [MacMahonTile] = []
    @State private var selectedIndex: Int?
    @State private var hintsRemaining = 10
    @State private var isSolved = false
    @State private var startDate = Date()
    @State private var frozenSeconds: Int?
    @State private var statusText = "Tap any tile to rotate 90°. Drag a tile onto another to swap."
    @State private var undoStack: [[MacMahonTile]] = []
    @State private var showHelp = false

    private var boardMaxWidth: CGFloat {
        sizeClass == .regular ? SpatialDesignTokens.regularBoardMaxSide : SpatialDesignTokens.compactBoardMaxSide
    }

    public init(definition: VerifiedMacMahonDefinition, progress: SpatialPracticeProgressStore, onExit: @escaping () -> Void) {
        self.definition = definition
        self.progress = progress
        self.onExit = onExit
    }

    public var body: some View {
        ScrollView {
            if sizeClass == .regular {
                HStack(alignment: .top, spacing: 20) {
                    macMahonBoard
                        .frame(maxWidth: boardMaxWidth)
                    VStack(alignment: .leading, spacing: 12) {
                        gameHUD
                        instructionText
                        macMahonLegend
                        actionControls(compact: false)
                    }
                    .frame(maxWidth: 400, alignment: .leading)
                }
                .frame(maxWidth: 940)
                .frame(maxWidth: .infinity)
                .padding(18)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    gameHUD
                    instructionText
                    macMahonLegend
                    macMahonBoard
                    actionControls(compact: true)
                }
                .padding(12)
            }
        }
        .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
        .navigationTitle(definition.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button { showHelp = true } label: { Image(systemName: "questionmark.circle") }
                    .accessibilityLabel("Rules for \(definition.title)")
            }
        }
        .sheet(isPresented: $showHelp) {
            SpatialContextualHelpSheet(
                title: definition.title,
                details: [
                    "Tap any tile to rotate it 90° clockwise.",
                    "Drag and drop a tile onto another tile to swap their positions on the tray.",
                    "Match both the color and symbol on every touching edge. All outer edges must be \(SpatialDesignTokens.edgeLabel(for: definition.borderColor)).",
                ],
            )
        }
        .onAppear { if tiles.isEmpty { resetBoard() } }
    }

    private var gameHUD: some View {
        SpatialCompactGameHUD(
            subtitle: "\(definition.rows)×\(definition.columns) tiles • Match edge colors and symbols",
            startDate: startDate,
            isPaused: isSolved,
            frozenSeconds: frozenSeconds,
            hintsRemaining: hintsRemaining,
            maximumHints: 10,
            status: statusText,
            statusColor: isSolved ? .green : SpatialDesignTokens.readableBrand(for: colorScheme),
        )
    }

    private var instructionText: some View {
        Text("Tap any tile to rotate 90° • Drag a tile onto another to swap.")
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(10)
            .modifier(SpatialEditorialCardChrome())
    }

    private var macMahonLegend: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach([MacMahonEdgeColor.red, .blue, .yellow], id: \.self) { edge in
                    HStack(spacing: 4) {
                        Image(systemName: SpatialDesignTokens.edgeSymbol(for: edge))
                            .foregroundStyle(SpatialDesignTokens.edgeColor(for: edge))
                        Text(SpatialDesignTokens.edgeLabel(for: edge))
                            .font(.caption2.weight(.semibold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(SpatialDesignTokens.edgeColor(for: edge).opacity(0.12), in: Capsule())
                }
            }
        }
        .accessibilityLabel("Edge symbol legend")
    }

    private var macMahonBoard: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(minimum: SpatialDesignTokens.minTapTarget), spacing: 6), count: definition.columns),
            spacing: 6,
        ) {
            ForEach(tiles.indices, id: \.self) { index in
                let tile = tiles[index]
                let isSelected = selectedIndex == index
                Button { rotateAt(index) } label: {
                    MacMahonTileView(tile: tile, isSelected: isSelected, borderMismatch: hasBorderMismatch(at: index))
                }
                .buttonStyle(.plain)
                .draggable(tile.id)
                .dropDestination(for: String.self) { droppedIDs, _ in
                    guard let draggedID = droppedIDs.first,
                          let sourceIndex = tiles.firstIndex(where: { $0.id == draggedID }),
                          sourceIndex != index, !isSolved else { return false }
                    undoStack.append(tiles)
                    tiles.swapAt(sourceIndex, index)
                    selectedIndex = index
                    evaluateBoard()
                    return true
                }
                .accessibilityLabel("Tile \(tile.id), row \(index / definition.columns + 1), column \(index % definition.columns + 1)")
                .accessibilityValue("Top \(SpatialDesignTokens.edgeLabel(for: tile.top)), right \(SpatialDesignTokens.edgeLabel(for: tile.right)), bottom \(SpatialDesignTokens.edgeLabel(for: tile.bottom)), left \(SpatialDesignTokens.edgeLabel(for: tile.left))\(isSelected ? ", selected" : "")")
                .accessibilityHint("Tap to rotate 90 degrees clockwise, or drag onto another tile to swap.")
            }
        }
        .padding(10)
        .frame(maxWidth: boardMaxWidth)
        .modifier(SpatialBoardSurfaceModifier(tint: SpatialDesignTokens.accentBrandLight))
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func actionControls(compact: Bool) -> some View {
        let controls = Group {
            Button { giveHint() } label: { Label("Hint (\(hintsRemaining))", systemImage: "lightbulb.fill") }
                .buttonStyle(SpatialPrimaryButtonStyle(tint: SpatialDesignTokens.accentGold))
                .disabled(hintsRemaining == 0 || isSolved)
            Button { undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }
                .buttonStyle(SpatialSecondaryButtonStyle())
                .disabled(undoStack.isEmpty)
            Button { resetBoard() } label: { Label("Reset", systemImage: "arrow.counterclockwise") }
                .buttonStyle(SpatialSecondaryButtonStyle())
        }
        if compact {
            ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 8) { controls } }
        } else {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) { controls }
        }
    }

    private func rotateAt(_ index: Int) {
        guard !isSolved else { return }
        let t = tiles[index]
        guard let rotated = try? MacMahonTile(id: t.id, top: t.left, right: t.top, bottom: t.right, left: t.bottom) else { return }
        undoStack.append(tiles)
        tiles[index] = rotated
        evaluateBoard()
    }

    private func hasBorderMismatch(at index: Int) -> Bool {
        let r = index / definition.columns
        let c = index % definition.columns
        let t = tiles[index]
        let b = definition.borderColor
        return (r == 0 && t.top != b)
            || (r == definition.rows - 1 && t.bottom != b)
            || (c == 0 && t.left != b)
            || (c == definition.columns - 1 && t.right != b)
    }

    private func giveHint() {
        guard hintsRemaining > 0, !isSolved else { return }
        for i in tiles.indices where tiles[i] != definition.solvedTiles[i] {
            undoStack.append(tiles)
            let target = definition.solvedTiles[i]
            if let currentIdx = tiles.firstIndex(where: { $0.id == target.id }) {
                tiles.swapAt(i, currentIdx)
            }
            tiles[i] = target
            hintsRemaining -= 1
            statusText = "Hint applied: aligned \(target.id) at R\(i / definition.columns + 1) C\(i % definition.columns + 1)."
            evaluateBoard()
            return
        }
    }

    private func undo() {
        guard let prev = undoStack.popLast() else { return }
        tiles = prev
        isSolved = false
        frozenSeconds = nil
        statusText = "Undid last move."
    }

    private func resetBoard() {
        var scrambled: [MacMahonTile] = []
        for (i, t) in definition.solvedTiles.enumerated() {
            var rot = t
            let turns = (i + 1) % 4
            for _ in 0..<turns {
                rot = (try? MacMahonTile(id: rot.id, top: rot.left, right: rot.top, bottom: rot.right, left: rot.bottom)) ?? rot
            }
            scrambled.append(rot)
        }
        if scrambled.count >= 2 { scrambled.swapAt(0, scrambled.count - 1) }
        tiles = scrambled
        selectedIndex = nil
        undoStack = []
        hintsRemaining = 10
        isSolved = false
        startDate = Date()
        frozenSeconds = nil
        statusText = "Tap any tile to rotate 90° • Drag a tile onto another to swap."
    }

    private func evaluateBoard() {
        do {
            _ = try MacMahonValidator.validate(
                rows: definition.rows,
                columns: definition.columns,
                tiles: tiles,
                uniformBorderColor: definition.borderColor,
            )
            isSolved = true
            let secs = max(0, Int(Date().timeIntervalSince(startDate)))
            frozenSeconds = secs
            statusText = "Solved! All touching edges and outer border match the verified certificate."
            progress.recordOutcome(puzzleID: definition.id, title: definition.title, difficulty: definition.difficulty, won: true, elapsedSeconds: secs)
        } catch MacMahonValidationError.horizontalEdgeMismatch(let r, let c) {
            statusText = "Edge mismatch between R\(r + 1) C\(c + 1) and C\(c + 2)."
        } catch MacMahonValidationError.verticalEdgeMismatch(let r, let c) {
            statusText = "Edge mismatch between R\(r + 1) C\(c + 1) and R\(r + 2)."
        } catch MacMahonValidationError.borderMismatch(let r, let c) {
            statusText = "Outer border mismatch at R\(r + 1) C\(c + 1) — needs \(SpatialDesignTokens.edgeLabel(for: definition.borderColor))."
        } catch {
            statusText = "Keep matching edges and borders."
        }
    }
}

private struct MacMahonTileView: View {
    let tile: MacMahonTile
    let isSelected: Bool
    let borderMismatch: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let c = CGPoint(x: w / 2, y: h / 2)
            let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
            ZStack {
                triangle([CGPoint(x: 0, y: 0), CGPoint(x: w, y: 0), c], color: SpatialDesignTokens.edgeColor(for: tile.top), start: .top, end: .bottom)
                triangle([CGPoint(x: w, y: 0), CGPoint(x: w, y: h), c], color: SpatialDesignTokens.edgeColor(for: tile.right), start: .trailing, end: .leading)
                triangle([CGPoint(x: w, y: h), CGPoint(x: 0, y: h), c], color: SpatialDesignTokens.edgeColor(for: tile.bottom), start: .bottom, end: .top)
                triangle([CGPoint(x: 0, y: h), CGPoint(x: 0, y: 0), c], color: SpatialDesignTokens.edgeColor(for: tile.left), start: .leading, end: .trailing)

                // Subtle top specular glass bevel sheen
                shape.fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.28), Color.clear, Color.black.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing,
                    ),
                )

                // Mandatory non-color symbols with embossed drop shadow
                Image(systemName: SpatialDesignTokens.edgeSymbol(for: tile.top))
                    .font(.system(size: min(w, h) * 0.16, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.55), radius: 1.5, x: 0, y: 1)
                    .position(x: w * 0.5, y: h * 0.18)
                Image(systemName: SpatialDesignTokens.edgeSymbol(for: tile.right))
                    .font(.system(size: min(w, h) * 0.16, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.55), radius: 1.5, x: 0, y: 1)
                    .position(x: w * 0.82, y: h * 0.5)
                Image(systemName: SpatialDesignTokens.edgeSymbol(for: tile.bottom))
                    .font(.system(size: min(w, h) * 0.16, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.55), radius: 1.5, x: 0, y: 1)
                    .position(x: w * 0.5, y: h * 0.82)
                Image(systemName: SpatialDesignTokens.edgeSymbol(for: tile.left))
                    .font(.system(size: min(w, h) * 0.16, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.55), radius: 1.5, x: 0, y: 1)
                    .position(x: w * 0.18, y: h * 0.5)

                // Brushed brass center medallion badge
                Text(tile.id)
                    .font(.system(.caption2, design: .rounded).weight(.bold))
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(
                        LinearGradient(colors: [Color.black.opacity(0.82), Color.black.opacity(0.60)], startPoint: .top, endPoint: .bottom),
                        in: Capsule(),
                    )
                    .overlay(Capsule().stroke(SpatialDesignTokens.accentGoldBright.opacity(0.75), lineWidth: 0.9))
                    .foregroundStyle(.white)
            }
            .clipShape(shape)
            .overlay(
                shape.strokeBorder(
                    isSelected ? SpatialDesignTokens.accentGoldBright : (borderMismatch ? Color.red.opacity(0.90) : Color.white.opacity(0.68)),
                    lineWidth: isSelected ? 3.5 : (borderMismatch ? 2.2 : 1.2),
                )
                .allowsHitTesting(false),
            )
            .shadow(color: Color.black.opacity(isSelected ? 0.36 : 0.22), radius: isSelected ? 5 : 2.5, x: 0, y: 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(minWidth: 48, minHeight: 48)
    }

    private func triangle(_ pts: [CGPoint], color: Color, start: UnitPoint, end: UnitPoint) -> some View {
        let p = Path { path in
            path.addLines(pts)
            path.closeSubpath()
        }
        return p.fill(
            LinearGradient(
                colors: [color.opacity(0.98), color.opacity(0.74)],
                startPoint: start,
                endPoint: end,
            ),
        )
        .overlay(
            p.stroke(
                LinearGradient(colors: [SpatialDesignTokens.accentGoldBright.opacity(0.65), Color.white.opacity(0.45)], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 1.2,
            ),
        )
    }
}

// MARK: - Polygon Dissection Interactive Game View

public struct PolygonDissectionGameView: View {
    public let definition: VerifiedDissectionDefinition
    @ObservedObject public var progress: SpatialPracticeProgressStore
    public let onExit: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var pieces: [IntegerPolygon] = []
    @State private var selectedPieceID: String?
    @State private var hintsRemaining = 10
    @State private var isSolved = false
    @State private var startDate = Date()
    @State private var frozenSeconds: Int?
    @State private var statusText = "Drag any polygon directly onto the target grid to solve."
    @State private var undoStack: [[IntegerPolygon]] = []
    @State private var draggingPieceID: String?
    @State private var dragTranslation: CGSize = .zero
    @State private var showHelp = false

    public init(definition: VerifiedDissectionDefinition, progress: SpatialPracticeProgressStore, onExit: @escaping () -> Void) {
        self.definition = definition
        self.progress = progress
        self.onExit = onExit
    }

    private var gridMax: Int {
        max(
            definition.target.vertices.map(\.x).max() ?? 4,
            definition.target.vertices.map(\.y).max() ?? 4,
        )
    }

    private var boardMaxSide: CGFloat {
        sizeClass == .regular ? SpatialDesignTokens.regularBoardMaxSide : SpatialDesignTokens.compactBoardMaxSide
    }

    public var body: some View {
        ScrollView {
            if sizeClass == .regular {
                HStack(alignment: .top, spacing: 20) {
                    dissectionBoard
                        .frame(maxWidth: boardMaxSide)
                    VStack(alignment: .leading, spacing: 12) {
                        gameHUD
                        interactionPanel
                    }
                    .frame(maxWidth: 400, alignment: .leading)
                }
                .frame(maxWidth: 940)
                .frame(maxWidth: .infinity)
                .padding(18)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    gameHUD
                    dissectionBoard
                    interactionPanel
                }
                .padding(12)
            }
        }
        .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
        .navigationTitle(definition.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button { showHelp = true } label: { Image(systemName: "questionmark.circle") }
                    .accessibilityLabel("Rules for \(definition.title)")
            }
        }
        .sheet(isPresented: $showHelp) {
            SpatialContextualHelpSheet(
                title: definition.title,
                details: [
                    "Drag any polygon directly on the board to move and snap it onto the integer lattice.",
                    "The target area is \(SpatialDesignTokens.areaDescription(areaTwice: definition.target.areaTwice)). The doubled integer is used internally so half-unit areas remain exact.",
                    "Use Hint to snap one polygon to its verified target position. Undo and Reset remain available.",
                ],
            )
        }
        .onAppear { if pieces.isEmpty { resetBoard() } }
    }

    private var gameHUD: some View {
        SpatialCompactGameHUD(
            subtitle: "\(definition.solvedPieces.count) convex polygons • Target area: \(SpatialDesignTokens.areaDescription(areaTwice: definition.target.areaTwice))",
            startDate: startDate,
            isPaused: isSolved,
            frozenSeconds: frozenSeconds,
            hintsRemaining: hintsRemaining,
            maximumHints: 10,
            status: statusText,
            statusColor: isSolved ? .green : SpatialDesignTokens.readableBrand(for: colorScheme),
        )
    }

    private var dissectionBoard: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height, boardMaxSide)
            let pad: CGFloat = 18
            let scale = (side - pad * 2) / CGFloat(max(gridMax, 1))
            ZStack {
                Canvas { context, _ in
                    for gridLine in 0...gridMax {
                        let offset = pad + CGFloat(gridLine) * scale
                        var vertical = Path()
                        vertical.move(to: CGPoint(x: offset, y: pad))
                        vertical.addLine(to: CGPoint(x: offset, y: side - pad))
                        context.stroke(vertical, with: .color(.secondary.opacity(0.22)), lineWidth: 0.7)
                        var horizontal = Path()
                        horizontal.move(to: CGPoint(x: pad, y: offset))
                        horizontal.addLine(to: CGPoint(x: side - pad, y: offset))
                        context.stroke(horizontal, with: .color(.secondary.opacity(0.22)), lineWidth: 0.7)
                    }
                    context.stroke(
                        path(for: definition.target, pad: pad, scale: scale),
                        with: .color(SpatialDesignTokens.accentGold),
                        style: StrokeStyle(lineWidth: 2.5, dash: [6, 4]),
                    )
                    for piece in pieces {
                        let rawPath = path(for: piece, pad: pad, scale: scale)
                        let offset = piece.id == draggingPieceID ? dragTranslation : .zero
                        let piecePath = rawPath.applying(CGAffineTransform(translationX: offset.width, y: offset.height))
                        let base = SpatialDesignTokens.color(for: piece.id)
                        let selected = piece.id == selectedPieceID || piece.id == draggingPieceID
                        let bounds = piecePath.boundingRect
                        context.fill(
                            piecePath,
                            with: .linearGradient(
                                Gradient(colors: [base.opacity(selected ? 1.0 : 0.94), base.opacity(selected ? 0.78 : 0.68)]),
                                startPoint: CGPoint(x: bounds.minX, y: bounds.minY),
                                endPoint: CGPoint(x: bounds.maxX, y: bounds.maxY),
                            ),
                        )
                        context.fill(
                            piecePath,
                            with: .linearGradient(
                                Gradient(colors: [.white.opacity(0.26), .clear, .black.opacity(0.18)]),
                                startPoint: CGPoint(x: bounds.midX, y: bounds.minY),
                                endPoint: CGPoint(x: bounds.midX, y: bounds.maxY),
                            ),
                        )
                        context.stroke(
                            piecePath,
                            with: .color(selected ? SpatialDesignTokens.accentGoldBright : .white.opacity(0.85)),
                            lineWidth: selected ? 3 : 1.6,
                        )
                        context.draw(
                            Text(piece.id).font(.system(.caption2, design: .rounded).weight(.bold)).foregroundStyle(.white),
                            at: CGPoint(x: bounds.midX, y: bounds.midY),
                        )
                    }
                }
                .frame(width: side, height: side)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { value in
                            guard !isSolved else { return }
                            if draggingPieceID == nil {
                                if let hit = pieces.reversed().first(where: { path(for: $0, pad: pad, scale: scale).contains(value.startLocation) }) {
                                    draggingPieceID = hit.id
                                    selectedPieceID = hit.id
                                }
                            }
                            if draggingPieceID != nil {
                                dragTranslation = value.translation
                            }
                        }
                        .onEnded { value in
                            guard let id = draggingPieceID else { return }
                            let dx = Int((value.translation.width / max(scale, 1)).rounded())
                            let dy = Int((value.translation.height / max(scale, 1)).rounded())
                            draggingPieceID = nil
                            dragTranslation = .zero
                            if dx != 0 || dy != 0 {
                                selectedPieceID = id
                                nudge(dx: dx, dy: dy)
                            }
                        },
                )
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: boardMaxSide)
        .frame(height: boardMaxSide)
        .padding(10)
        .modifier(SpatialBoardSurfaceModifier(tint: SpatialDesignTokens.accentGold))
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private var interactionPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "hand.draw.fill")
                    .font(.caption)
                    .foregroundStyle(SpatialDesignTokens.accentGold)
                    .accessibilityHidden(true)
                Text("Drag any polygon directly on the board to snap it into place.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 68), spacing: 8)], spacing: 8) {
                ForEach(pieces) { piece in
                    Button {
                        selectedPieceID = piece.id
                        statusText = "Selected \(piece.id). Drag it on the board or tap Hint."
                    } label: {
                        Text(piece.id)
                    }
                    .buttonStyle(SpatialSecondaryButtonStyle(tint: SpatialDesignTokens.color(for: piece.id), isActive: selectedPieceID == piece.id))
                    .accessibilityLabel("Polygon \(piece.id)")
                    .accessibilityValue("\(selectedPieceID == piece.id ? "Selected. " : "")\(positionDescription(for: piece))")
                    .accessibilityAction(named: "Move left") { selectedPieceID = piece.id; nudge(dx: -1, dy: 0) }
                    .accessibilityAction(named: "Move right") { selectedPieceID = piece.id; nudge(dx: 1, dy: 0) }
                    .accessibilityAction(named: "Move up") { selectedPieceID = piece.id; nudge(dx: 0, dy: -1) }
                    .accessibilityAction(named: "Move down") { selectedPieceID = piece.id; nudge(dx: 0, dy: 1) }
                    .disabled(isSolved)
                }
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                Button { snapHint() } label: { Label("Hint (\(hintsRemaining))", systemImage: "lightbulb.fill") }
                    .buttonStyle(SpatialPrimaryButtonStyle(tint: SpatialDesignTokens.accentGold))
                    .disabled(hintsRemaining == 0 || isSolved)
                Button { undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }
                    .buttonStyle(SpatialSecondaryButtonStyle())
                    .disabled(undoStack.isEmpty)
                Button { resetBoard() } label: { Label("Reset", systemImage: "arrow.counterclockwise") }
                    .buttonStyle(SpatialSecondaryButtonStyle())
            }
        }
        .padding(12)
        .modifier(SpatialEditorialCardChrome())
    }

    private func positionDescription(for piece: IntegerPolygon) -> String {
        let minX = (piece.vertices.map(\.x).min() ?? 0) + 1
        let maxX = (piece.vertices.map(\.x).max() ?? 0) + 1
        let minY = (piece.vertices.map(\.y).min() ?? 0) + 1
        let maxY = (piece.vertices.map(\.y).max() ?? 0) + 1
        return "columns \(minX) through \(maxX), rows \(minY) through \(maxY)"
    }

    private func path(for polygon: IntegerPolygon, pad: CGFloat, scale: CGFloat) -> Path {
        var p = Path()
        for (i, v) in polygon.vertices.enumerated() {
            let pt = CGPoint(x: pad + CGFloat(v.x) * scale, y: pad + CGFloat(v.y) * scale)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }

    private func nudge(dx: Int, dy: Int) {
        guard let id = selectedPieceID, let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let movedVerts = pieces[idx].vertices.map { IntegerPoint2D(x: $0.x + dx, y: $0.y + dy) }
        guard movedVerts.allSatisfy({ (0...gridMax).contains($0.x) && (0...gridMax).contains($0.y) }),
              let moved = try? IntegerPolygon(id: id, vertices: movedVerts) else {
            statusText = "Cannot move \(id) outside the \(gridMax)×\(gridMax) target frame."
            return
        }
        undoStack.append(pieces)
        pieces[idx] = moved
        evaluate()
    }

    private func snapHint() {
        guard hintsRemaining > 0, !isSolved else { return }
        let solvedByID = Dictionary(uniqueKeysWithValues: definition.solvedPieces.map { ($0.id, $0) })
        for i in pieces.indices {
            if let goal = solvedByID[pieces[i].id], pieces[i] != goal {
                undoStack.append(pieces)
                pieces[i] = goal
                selectedPieceID = goal.id
                hintsRemaining -= 1
                statusText = "Hint: snapped \(goal.id) into its verified integer position."
                evaluate()
                return
            }
        }
    }

    private func undo() {
        guard let prev = undoStack.popLast() else { return }
        pieces = prev
        isSolved = false
        frozenSeconds = nil
        statusText = "Undid last move."
    }

    private func resetBoard() {
        // Shift up to 2 pieces inside bounds by 1 unit so players immediately start solving cleanly.
        var initial = definition.solvedPieces
        var shifted = 0
        for i in initial.indices where shifted < min(3, initial.count) {
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                let verts = initial[i].vertices.map { IntegerPoint2D(x: $0.x + dx, y: $0.y + dy) }
                if verts.allSatisfy({ (0...gridMax).contains($0.x) && (0...gridMax).contains($0.y) }),
                   let moved = try? IntegerPolygon(id: initial[i].id, vertices: verts) {
                    initial[i] = moved
                    shifted += 1
                    break
                }
            }
        }
        pieces = initial
        selectedPieceID = initial.first?.id
        undoStack = []
        hintsRemaining = 10
        isSolved = false
        startDate = Date()
        frozenSeconds = nil
        statusText = "Drag any polygon directly on the board to snap it into place."
    }

    private func evaluate() {
        do {
            _ = try PolygonDissectionValidator.validate(target: definition.target, pieces: pieces)
            isSolved = true
            let secs = max(0, Int(Date().timeIntervalSince(startDate)))
            frozenSeconds = secs
            statusText = "Solved! Verified exact area and zero polygon overlap."
            progress.recordOutcome(puzzleID: definition.id, title: definition.title, difficulty: definition.difficulty, won: true, elapsedSeconds: secs)
        } catch GeometryError.polygonsOverlap {
            statusText = "Two polygons overlap — nudge pieces apart or tap Undo."
        } catch GeometryError.polygonOutsideBoard {
            statusText = "A polygon extends outside the target outline."
        } catch {
            statusText = "Keep adjusting pieces inside the target outline."
        }
    }
}
