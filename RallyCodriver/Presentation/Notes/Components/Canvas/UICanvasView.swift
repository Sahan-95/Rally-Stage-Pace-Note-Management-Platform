// Copyright ©2023 Rally Solutions. All rights reserved.

import PencilKit
import SwiftUI

struct UICanvasView: UIViewRepresentable, Identifiable {
    var id: UUID
    @Binding var canvasTool: CanvasTool
    @Binding var magicButtonTool: CanvasTool?
    @Binding var drawingData: PKDrawing
    @Binding var imageData: Data
    @Binding var pendingIconStamp: UIImage?
    @Binding var iconStamps: [IconStampData]
    @Binding var recolorColor: UIColor?
    var splitActions: SplitActions
    var canvasSize: CGSize

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = DraggableIconCanvasView()
        canvas.isRecolorModeActive = recolorColor != nil
        // Initialize with the current split tool state
        canvas.isSplitToolModeActive = splitActions.isAddSplitTapped()

        // Wire the absorber's tap back to the coordinator so recolor logic runs.
        let coordinator = context.coordinator
        canvas.setRecolorTapHandler { [weak coordinator] point in
            coordinator?.handleRecolorTap(at: point)
        }
        
        // Wire the split tool absorber's tap back to the coordinator so split logic runs.
        canvas.setSplitToolTapHandler { [weak coordinator] point in
            coordinator?.handleSplitToolTap(at: point)
        }

#if targetEnvironment(simulator)
        canvas.drawingPolicy = .anyInput
#else
        canvas.drawingPolicy = .pencilOnly
#endif
        canvas.backgroundColor = UIColor.clear
        canvas.isOpaque = false


        let onTapGesture = UITapGestureRecognizer(target: context.coordinator,
                                                  action: #selector(Coordinator.onTap(_:)))
        canvas.addGestureRecognizer(onTapGesture)

        if let tool = canvasTool.tool {
            canvas.tool = tool
        }
        canvas.drawing = drawingData
        canvas.delegate = context.coordinator
        context.coordinator.setCanvasView(canvas)
        
        // background image
        let image = UIImage(data: imageData)
        let imageResize = image?.resize(to: canvasSize, contentMode: .contentFill)
        let imageView = UIImageView(image: imageResize)
        let subView = canvas.subviews[0]
        subView.addSubview(imageView)
        subView.sendSubviewToBack(imageView)
        
        // Restore previously saved icon stamps
        for stamp in iconStamps {
            context.coordinator.addIconImageView(to: canvas, assetName: stamp.assetName, frame: stamp.frame)
        }
        
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        // Update parent reference synchronously to ensure bindings are always fresh
        context.coordinator.parent = self

        if let draggableCanvas = canvas as? DraggableIconCanvasView {
            draggableCanvas.isRecolorModeActive = recolorColor != nil
            draggableCanvas.isSplitToolModeActive = splitActions.isAddSplitTapped()
        }

        // Sync icon stamp subviews with the binding so that icons survive
        // SwiftUI re-renders and are always draggable after insertion.
        context.coordinator.syncIconStamps(on: canvas, with: iconStamps)
        
        DispatchQueue.main.async {
            self.setCanvasTool(canvas, self.canvasTool)
            self.setMagicButtonTool(canvas, self.magicButtonTool)
            
            // Compare stroke counts as a reliable way to detect changes
            if self.drawingData.strokes.count != canvas.drawing.strokes.count
                || self.drawingData.dataRepresentation() != canvas.drawing.dataRepresentation() {
                context.coordinator.isUpdatingFromBinding = true
                canvas.drawing = self.drawingData
                context.coordinator.isUpdatingFromBinding = false
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    // MARK: - Canvas Tools logic

    private func setCanvasTool(_ canvas: PKCanvasView, _ tool: CanvasTool) {
        // When in recolor mode, set lasso tool to prevent drawing
        if recolorColor != nil {
            canvas.tool = PKLassoTool()
            return
        }
        
        switch canvasTool.type {
        case .lineWidthTool:
            updateCurrentToolSize(canvas, for: tool.indexSizeSelectedValue)

        case .eraserDropdownTool, .eraserTool, .vectorEraserTool:
            // Ensure the PKTool width matches the selected size index before applying
            var toolToUpdate = canvasTool
            toolToUpdate.updateSelectedSizeValue(toolToUpdate.indexSizeSelectedValue)
            if let pkTool = toolToUpdate.tool {
                canvas.tool = pkTool
            }

        default:
            if let pkTool = tool.tool {
                canvas.tool = pkTool
            }
        }
    }

    private func updateCurrentToolSize(_ canvas: PKCanvasView, for index: Int) {
        switch canvasTool.tool {
        case var inkTool as PKInkingTool:
            guard let newSize = canvasTool.sizes[safe: index] else { return }
            inkTool.width = newSize
            canvasTool.tool = inkTool
            guard let tool = canvasTool.tool else { return }
            canvas.tool = tool

        default:
            break
        }
    }

    // MARK: - Magic Buttons logic

    private func setMagicButtonTool(_ canvas: PKCanvasView, _ magicTool: CanvasTool?) {
        guard let tool = magicTool?.tool else { return }
        canvas.tool = tool
    }
}

// MARK: - Coordinator

class Coordinator: NSObject {
    var parent: UICanvasView
    var isUpdatingFromBinding: Bool = false
    private weak var canvasView: PKCanvasView?

    init(parent: UICanvasView) {
        self.parent = parent
        super.init()
        
        // Listen for icon stamp insertion notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleIconStampNotification(_:)),
            name: Notification.notificationInsertIconStamp,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    /// Called from makeUIView to store a reference to the canvas
    func setCanvasView(_ canvas: PKCanvasView) {
        self.canvasView = canvas
    }
    
    
    @objc func onTap(_ sender: UITapGestureRecognizer) {
        // Recolor mode is handled exclusively by RecolorTapAbsorberView.
        // Guard here as a safety fallback to avoid any double-execution.
        guard parent.recolorColor == nil else { return }

        let touchPoint = sender.location(in: sender.view)
        if parent.splitActions.isAddSplitTapped() {
            parent.splitActions.addSplit(parent.id, touchPoint)
        }
    }

    /// Called by `RecolorTapAbsorberView` when the user taps while the
    /// change-color tool is active.
    func handleRecolorTap(at pointInCanvas: CGPoint) {
        guard let recolorColor = parent.recolorColor,
              let canvas = canvasView else { return }
        recolorStroke(at: pointInCanvas, in: canvas, with: recolorColor)
    }
    
    /// Called by `SplitToolTapAbsorberView` when the user taps while the
    /// split tool is active.
    func handleSplitToolTap(at pointInCanvas: CGPoint) {
        guard parent.splitActions.isAddSplitTapped() else { return }
        parent.splitActions.addSplit(parent.id, pointInCanvas)
    }
    
    // MARK: - Recolor Stroke

    /// Attempts to recolor the topmost stroke that the user tapped.
    /// Uses segment-based distance so taps between sparse path points are caught,
    /// and adapts the hit radius to each stroke's actual rendered width plus a
    /// fixed padding so thin strokes are easy to select.
    private func recolorStroke(at point: CGPoint, in canvas: PKCanvasView, with color: UIColor) {
        var drawing = canvas.drawing

        for (index, stroke) in drawing.strokes.enumerated().reversed() {
            guard strokeHitTest(stroke: stroke, at: point) else { continue }

            // Replace only the ink color, preserving path, transform and mask
            let newInk = PKInk(stroke.ink.inkType, color: color)
            drawing.strokes[index] = PKStroke(
                ink: newInk,
                path: stroke.path,
                transform: stroke.transform,
                mask: stroke.mask
            )

            isUpdatingFromBinding = true
            canvas.drawing = drawing
            parent.drawingData = drawing
            isUpdatingFromBinding = false
            return
        }
    }

    /// Returns `true` when `point` falls within the stroke's effective hit area.
    ///
    /// Hit area = half the rendered stroke width at each point + `hitPadding`.
    /// Segments between consecutive path points are tested rather than just the
    /// discrete points, so gaps in sparse paths do not cause missed taps.
    private func strokeHitTest(stroke: PKStroke, at point: CGPoint) -> Bool {
        let path = stroke.path
        /// Extra padding (points) added around the stroke's actual width.
        let hitPadding: CGFloat = 10

        guard path.count > 0 else { return false }

        // Single-point (dot) stroke
        if path.count == 1 {
            let p = path[0]
            let hitRadius = max(p.size.width, p.size.height) / 2 + hitPadding
            return hypot(p.location.x - point.x, p.location.y - point.y) <= hitRadius
        }

        // Multi-point stroke: check each segment between consecutive path points
        for i in 0..<(path.count - 1) {
            let pa = path[i]
            let pb = path[i + 1]

            // Use the average brush size of both endpoints so gradually-widening
            // strokes are handled correctly
            let avgBrushSize = (max(pa.size.width, pa.size.height) +
                                max(pb.size.width, pb.size.height)) / 2
            let hitRadius = avgBrushSize / 2 + hitPadding

            if distanceFromPoint(point, toSegmentFrom: pa.location, to: pb.location) <= hitRadius {
                return true
            }
        }

        return false
    }

    /// Returns the shortest distance from point `p` to the line segment `a → b`.
    private func distanceFromPoint(_ p: CGPoint, toSegmentFrom a: CGPoint, to b: CGPoint) -> CGFloat {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let lengthSquared = dx * dx + dy * dy

        guard lengthSquared > 0 else {
            // Degenerate zero-length segment — treat as a single point
            return hypot(p.x - a.x, p.y - a.y)
        }

        // Project `p` onto the infinite line through `a` and `b`, then clamp to [0, 1]
        let t = max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / lengthSquared))
        let closestX = a.x + t * dx
        let closestY = a.y + t * dy
        return hypot(p.x - closestX, p.y - closestY)
    }
    
    // MARK: - Icon Stamp Handling
    
    @objc private func handleIconStampNotification(_ notification: Notification) {
        guard let payload = notification.object as? [String: Any],
              let image = payload["image"] as? UIImage,
              let assetName = payload["assetName"] as? String,
              let canvas = canvasView else { return }
        
        // Only handle on the canvas that is currently visible on screen
        guard canvas.window != nil,
              canvas.bounds.size != .zero,
              isCanvasVisible(canvas) else { return }
        
        // Place the icon at the center of the visible area
        let visibleRect = canvas.bounds
        let stampSize: CGFloat = 50
        let stampOrigin = CGPoint(
            x: visibleRect.midX - stampSize / 2,
            y: visibleRect.midY - stampSize / 2
        )
        let frame = CGRect(origin: stampOrigin, size: CGSize(width: stampSize, height: stampSize))
        
        addIconImageView(to: canvas, assetName: assetName, frame: frame)
        
        // Persist to the binding so it saves with the document
        let stampData = IconStampData(assetName: assetName, x: stampOrigin.x, y: stampOrigin.y, width: stampSize, height: stampSize)
        parent.iconStamps.append(stampData)
    }
    
    /// Creates and adds a draggable icon UIImageView to the canvas.
    func addIconImageView(to canvas: PKCanvasView, assetName: String, frame: CGRect) {
        guard let image = UIImage(named: assetName) else { return }

        let shouldUseOriginalColor = IconStampData.shouldRenderWithOriginalColor(assetName: assetName)
        let renderedImage = shouldUseOriginalColor ? image : image.withRenderingMode(.alwaysTemplate)

        let imageView = UIImageView(image: renderedImage)
        if !shouldUseOriginalColor {
            imageView.tintColor = .darkGray
        }
        imageView.frame = frame
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        imageView.tag = 8888
        imageView.accessibilityIdentifier = assetName // Store asset name for persistence
        
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleIconDrag(_:)))
        panGesture.delegate = self
        imageView.addGestureRecognizer(panGesture)
        
        canvas.addSubview(imageView)
        canvas.bringSubviewToFront(imageView)
    }
    
    /// Checks if the canvas is visible in the current viewport
    private func isCanvasVisible(_ canvas: PKCanvasView) -> Bool {
        guard let superview = canvas.superview else { return false }
        let frameInWindow = superview.convert(canvas.frame, to: nil)
        guard let window = canvas.window else { return false }
        return window.bounds.intersects(frameInWindow)
    }
    
    /// Handles dragging an icon stamp to reposition it on the canvas.
    @objc private func handleIconDrag(_ gesture: UIPanGestureRecognizer) {
        guard let iconView = gesture.view,
              let canvas = canvasView else { return }
        
        let translation = gesture.translation(in: iconView.superview)
        iconView.center = CGPoint(
            x: iconView.center.x + translation.x,
            y: iconView.center.y + translation.y
        )
        gesture.setTranslation(.zero, in: iconView.superview)
        
        switch gesture.state {
        case .began:
            showDeleteZone(in: canvas)
            
        case .changed:
            let locationInCanvas = gesture.location(in: canvas)
            let isInDeleteZone = deleteZoneView?.frame.contains(locationInCanvas) ?? false
            updateDeleteZoneHighlight(isActive: isInDeleteZone)
            
        case .ended, .cancelled:
            let locationInCanvas = gesture.location(in: canvas)
            let shouldDelete = deleteZoneView?.frame.contains(locationInCanvas) ?? false
            
            if shouldDelete {
                // Animate icon removal
                UIView.animate(withDuration: 0.2, animations: {
                    iconView.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                    iconView.alpha = 0
                }) { _ in
                    iconView.removeFromSuperview()
                    self.updateIconStampsBinding()
                }
            } else {
                updateIconStampsBinding()
            }
            
            hideDeleteZone()
            
        default:
            break
        }
    }
    
    // MARK: - Delete Zone
    
    private static let deleteZoneTag = 9999
    private var deleteZoneView: UIView? {
        canvasView?.viewWithTag(Self.deleteZoneTag)
    }
    
    private func showDeleteZone(in canvas: PKCanvasView) {
        // Remove any existing delete zone
        canvas.viewWithTag(Self.deleteZoneTag)?.removeFromSuperview()
        
        let zoneWidth: CGFloat = 120
        let zoneHeight: CGFloat = 60
        let visibleRect = CGRect(
            origin: canvas.contentOffset,
            size: canvas.bounds.size
        )
        
        let zone = UIView(frame: CGRect(
            x: visibleRect.midX - zoneWidth / 2,
            y: visibleRect.maxY - zoneHeight - 20,
            width: zoneWidth,
            height: zoneHeight
        ))
        zone.tag = Self.deleteZoneTag
        zone.backgroundColor = UIColor.systemRed.withAlphaComponent(0.15)
        zone.layer.cornerRadius = 12
        zone.layer.borderWidth = 2
        zone.layer.borderColor = UIColor.systemRed.withAlphaComponent(0.5).cgColor
        
        // Add trash icon
        let trashConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        let trashImage = UIImage(systemName: "trash", withConfiguration: trashConfig)
        let trashView = UIImageView(image: trashImage)
        trashView.tintColor = UIColor.systemRed
        trashView.contentMode = .scaleAspectFit
        trashView.translatesAutoresizingMaskIntoConstraints = false
        zone.addSubview(trashView)
        NSLayoutConstraint.activate([
            trashView.centerXAnchor.constraint(equalTo: zone.centerXAnchor),
            trashView.centerYAnchor.constraint(equalTo: zone.centerYAnchor),
            trashView.widthAnchor.constraint(equalToConstant: 30),
            trashView.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        zone.alpha = 0
        canvas.addSubview(zone)
        canvas.bringSubviewToFront(zone)
        
        UIView.animate(withDuration: 0.25) {
            zone.alpha = 1
        }
    }
    
    private func updateDeleteZoneHighlight(isActive: Bool) {
        guard let zone = deleteZoneView else { return }
        UIView.animate(withDuration: 0.15) {
            zone.backgroundColor = isActive
                ? UIColor.systemRed.withAlphaComponent(0.4)
                : UIColor.systemRed.withAlphaComponent(0.15)
            zone.transform = isActive
                ? CGAffineTransform(scaleX: 1.15, y: 1.15)
                : .identity
        }
    }
    
    private func hideDeleteZone() {
        guard let zone = deleteZoneView else { return }
        UIView.animate(withDuration: 0.2, animations: {
            zone.alpha = 0
        }) { _ in
            zone.removeFromSuperview()
        }
    }
    
    /// Reconciles the icon stamp UIImageViews on the canvas with the iconStamps
    /// binding.  This is called from `updateUIView` on every SwiftUI update so
    /// that icons inserted via the notification are immediately draggable and
    /// survive any view re-creation.
    ///
    /// The method is idempotent: it only adds missing icons and removes orphaned
    /// ones, leaving existing icons (with their current drag positions) untouched.
    func syncIconStamps(on canvas: PKCanvasView, with stamps: [IconStampData]) {
        // Build a set of asset names + frames currently on the canvas
        let existingIcons = canvas.subviews.filter { $0.tag == 8888 }
        let existingKeys = Set(existingIcons.compactMap { icon -> String? in
            guard let name = icon.accessibilityIdentifier else { return nil }
            return "\(name)_\(icon.frame.origin.x)_\(icon.frame.origin.y)"
        })

        // Add any stamps that are in the binding but not yet on the canvas
        for stamp in stamps {
            let key = "\(stamp.assetName)_\(stamp.x)_\(stamp.y)"
            if !existingKeys.contains(key) {
                addIconImageView(to: canvas, assetName: stamp.assetName, frame: stamp.frame)
            }
        }

        // Remove orphaned icon subviews that are no longer in the binding
        let bindingKeys = Set(stamps.map { "\($0.assetName)_\($0.x)_\($0.y)" })
        for icon in existingIcons {
            guard let name = icon.accessibilityIdentifier else { continue }
            let key = "\(name)_\(icon.frame.origin.x)_\(icon.frame.origin.y)"
            if !bindingKeys.contains(key) {
                icon.removeFromSuperview()
            }
        }
    }
    
    /// Syncs all icon stamp UIImageView positions back to the binding for persistence.
    private func updateIconStampsBinding() {
        guard let canvas = canvasView else { return }
        var stamps: [IconStampData] = []
        for subview in canvas.subviews where subview.tag == 8888 {
            if let assetName = subview.accessibilityIdentifier {
                stamps.append(IconStampData(
                    assetName: assetName,
                    x: subview.frame.origin.x,
                    y: subview.frame.origin.y,
                    width: subview.frame.width,
                    height: subview.frame.height
                ))
            }
        }
        parent.iconStamps = stamps
    }
}

extension Coordinator: PKCanvasViewDelegate {
    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        // Skip if the change was triggered by a programmatic update from the binding
        guard !isUpdatingFromBinding else { return }
        DispatchQueue.main.async { [weak self] in
            if self?.parent.drawingData != canvasView.drawing {
                self?.parent.drawingData = canvasView.drawing
            }
        }
    }
}

extension Coordinator: UIGestureRecognizerDelegate {
    /// Allow the icon's pan gesture to be recognized simultaneously with other gestures
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return false // Don't allow simultaneous — icon drag takes priority
    }
    
    /// Only recognize the pan gesture if the touch is inside an icon stamp view
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let view = gestureRecognizer.view, view.tag == 8888 else { return true }
        return true
    }
    
    /// Make PKCanvasView's internal drawing gesture recognizers require the icon's
    /// pan gesture to fail before they can begin.  This ensures that when the user
    /// touches an icon stamp, the icon's drag gesture always takes priority over
    /// the canvas's drawing gesture — even on the first interaction after insertion.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // If this is the icon's pan gesture, require the other (canvas drawing)
        // gesture to wait for it to fail — giving the icon drag priority.
        if gestureRecognizer.view?.tag == 8888 {
            return true
        }
        return false
    }
}

extension PKCanvasView {
    func disableMenuInteractions() {
        let views = [self] + self.subviews
        for view in views {
            for interaction in view.interactions where interaction is UIEditMenuInteraction {
                view.removeInteraction(interaction)
            }
        }
    }
}

// MARK: - DraggableIconCanvasView

/// A PKCanvasView subclass that routes touches on icon stamp subviews
/// directly to those subviews, bypassing PKCanvasView's drawing gesture handling.
/// Also supports cross-document copy/cut/paste via UIPasteboard.general.
class DraggableIconCanvasView: PKCanvasView {
    
    /// Custom UTI for PKDrawing data on the system pasteboard.
    static let drawingPasteboardType = "com.rallycodriver.pkdrawing"

    // MARK: - Recolor Mode

    /// Transparent overlay that intercepts all touches while the change-color tool
    /// is active.  By being the `hitTest` result it becomes the first-responder
    /// candidate, so its `canPerformAction` / `target(forAction:)` returning `false`
    /// is evaluated *before* any PKCanvasView-internal subview — preventing the
    /// "Select All / Insert Space" system edit menu from ever appearing.
    private let recolorAbsorber = RecolorTapAbsorberView()

    /// Active Auto Layout constraints for the absorber (stored so they can be
    /// cleanly deactivated when recolor mode ends).
    private var recolorAbsorberConstraints: [NSLayoutConstraint] = []

    /// `true` while the change-color tool is active.
    var isRecolorModeActive: Bool = false {
        didSet {
            guard isRecolorModeActive != oldValue else { return }
            if isRecolorModeActive {
                addSubview(recolorAbsorber)
                // Pin to frameLayoutGuide so the absorber always covers the
                // *visible* area of this scroll view, regardless of scroll position.
                let constraints = [
                    recolorAbsorber.topAnchor.constraint(equalTo: frameLayoutGuide.topAnchor),
                    recolorAbsorber.leadingAnchor.constraint(equalTo: frameLayoutGuide.leadingAnchor),
                    recolorAbsorber.bottomAnchor.constraint(equalTo: frameLayoutGuide.bottomAnchor),
                    recolorAbsorber.trailingAnchor.constraint(equalTo: frameLayoutGuide.trailingAnchor),
                ]
                NSLayoutConstraint.activate(constraints)
                recolorAbsorberConstraints = constraints
                bringSubviewToFront(recolorAbsorber)
            } else {
                NSLayoutConstraint.deactivate(recolorAbsorberConstraints)
                recolorAbsorberConstraints = []
                recolorAbsorber.removeFromSuperview()
            }
        }
    }

    /// Registers the closure that `RecolorTapAbsorberView` calls when the user
    /// taps the canvas in recolor mode.  The point is in the canvas's own
    /// coordinate space (i.e. the content coordinate space of this scroll view).
    func setRecolorTapHandler(_ handler: @escaping (CGPoint) -> Void) {
        recolorAbsorber.onTap = handler
    }

    // MARK: - Split Tool Mode

    /// Transparent overlay that intercepts all touches while the split tool is active.
    /// Works similarly to `recolorAbsorber`, but for the split tool.
    private let splitToolAbsorber = SplitToolTapAbsorberView()

    /// Active Auto Layout constraints for the split tool absorber.
    private var splitToolAbsorberConstraints: [NSLayoutConstraint] = []

    /// `true` while the split tool is active.
    var isSplitToolModeActive: Bool = false {
        didSet {
            guard isSplitToolModeActive != oldValue else { return }
            if isSplitToolModeActive {
                addSubview(splitToolAbsorber)
                // Pin to frameLayoutGuide so the absorber always covers the
                // *visible* area of this scroll view, regardless of scroll position.
                let constraints = [
                    splitToolAbsorber.topAnchor.constraint(equalTo: frameLayoutGuide.topAnchor),
                    splitToolAbsorber.leadingAnchor.constraint(equalTo: frameLayoutGuide.leadingAnchor),
                    splitToolAbsorber.bottomAnchor.constraint(equalTo: frameLayoutGuide.bottomAnchor),
                    splitToolAbsorber.trailingAnchor.constraint(equalTo: frameLayoutGuide.trailingAnchor),
                ]
                NSLayoutConstraint.activate(constraints)
                splitToolAbsorberConstraints = constraints
                bringSubviewToFront(splitToolAbsorber)
            } else {
                NSLayoutConstraint.deactivate(splitToolAbsorberConstraints)
                splitToolAbsorberConstraints = []
                splitToolAbsorber.removeFromSuperview()
            }
        }
    }

    /// Registers the closure that `SplitToolTapAbsorberView` calls when the user
    /// taps the canvas while the split tool is active.
    func setSplitToolTapHandler(_ handler: @escaping (CGPoint) -> Void) {
        splitToolAbsorber.onTap = handler
    }

    // MARK: - Hit Testing
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // In recolor mode return the absorber for every touch so that
        // PKCanvasView's internal lasso-gesture machinery never receives the
        // event and cannot trigger the system edit menu.
        if isRecolorModeActive {
            return recolorAbsorber
        }

        // In split tool mode, return the absorber to handle split gestures
        if isSplitToolModeActive {
            return splitToolAbsorber
        }

        // Check if the touch lands on any icon stamp subview (tag 8888)
        // Iterate in reverse so topmost icons are checked first
        for subview in subviews.reversed() {
            if subview.tag == 8888 && subview.isUserInteractionEnabled && subview.frame.contains(point) {
                let localPoint = subview.convert(point, from: self)
                if let hitView = subview.hitTest(localPoint, with: event) {
                    // Ensure the icon is always on top so its gesture recognizers
                    // get priority over PKCanvasView's internal drawing gestures.
                    bringSubviewToFront(subview)
                    return hitView
                }
                bringSubviewToFront(subview)
                return subview
            }
        }
        // Default: let PKCanvasView handle it (drawing)
        return super.hitTest(point, with: event)
    }
    
    // MARK: - Cross-Document Copy/Cut/Paste
    
    override func copy(_ sender: Any?) {
        // Get the current drawing before copy (to compute what was selected)
        let drawingBefore = self.drawing
        
        // Let PencilKit handle its internal copy
        super.copy(sender)
        
        // After PK's copy, the selected strokes are on PK's internal pasteboard.
        // We also need to identify the selected strokes and save them to UIPasteboard.general.
        // The selected strokes are those present in drawingBefore but absent after a cut
        // For copy, the drawing doesn't change — we need to find selected strokes differently.
        // PencilKit doesn't expose selected strokes directly, so we use the drawing data
        // that PK places on its internal pasteboard. Instead, we snapshot the full drawing
        // and store it, then on paste we compute the difference.
        
        // Alternative reliable approach: store the selected strokes by capturing
        // the drawing state before and after a "cut" simulation.
        // Since we can't do that, we use PKDrawing's data representation that PK
        // already placed in the responder chain.
        
        // Best approach: Access what PK copied by checking if internal pasteboard has data
        // Since we can't access PK's internal pasteboard reliably, we use a workaround:
        // Perform a temporary cut to get selected strokes, then undo it.
        saveSelectedStrokesToSystemPasteboard()
    }
    
    override func cut(_ sender: Any?) {
        // Capture selected strokes before cut removes them
        saveSelectedStrokesToSystemPasteboard()
        
        // Let PencilKit handle the actual cut
        super.cut(sender)
    }
    
    override func paste(_ sender: Any?) {
        // First try to paste from system pasteboard (cross-document)
        if let drawingData = UIPasteboard.general.data(forPasteboardType: Self.drawingPasteboardType),
           let copiedDrawing = try? PKDrawing(data: drawingData) {
            
            // Check if PK's internal pasteboard also has content (same-document paste)
            // If so, let PK handle it (better positioning)
            // We detect this by trying super.paste and checking if drawing changed
            let drawingBefore = self.drawing
            super.paste(sender)
            
            if self.drawing == drawingBefore {
                // PK's paste didn't work (cross-document scenario)
                // Manually append the strokes from system pasteboard
                appendDrawingAtCenter(copiedDrawing)
            }
            // If PK's paste worked, the strokes are already added — done
        } else {
            // No cross-document data, try PK's default paste
            super.paste(sender)
        }
    }
    
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(paste(_:)) {
            // Enable paste if system pasteboard has our drawing data
            if UIPasteboard.general.data(forPasteboardType: Self.drawingPasteboardType) != nil {
                return true
            }
        }
        return super.canPerformAction(action, withSender: sender)
    }
    
    // MARK: - Private Helpers
    
    /// Saves the currently selected strokes to UIPasteboard.general.
    /// Uses the difference between the current drawing and what remains after a simulated cut.
    private func saveSelectedStrokesToSystemPasteboard() {
        let fullDrawing = self.drawing
        
        // Find selected strokes by temporarily performing cut via undoManager
        // PK marks selected strokes — we identify them by performing cut and diffing
        let beforeStrokes = Set(fullDrawing.strokes.map { $0.path.creationDate })
        
        // Use a more reliable method: save the entire current drawing,
        // perform the cut internally, diff, then undo
        guard let undoManager = self.undoManager else {
            // Fallback: can't determine selection, save entire drawing
            let data = fullDrawing.dataRepresentation()
            UIPasteboard.general.setData(data, forPasteboardType: Self.drawingPasteboardType)
            return
        }
        
        // Disable undo registration temporarily
        undoManager.disableUndoRegistration()
        
        // Perform cut to identify selected strokes
        let drawingBeforeCut = self.drawing
        
        // Trigger PK's internal cut
        super.cut(nil)
        
        let drawingAfterCut = self.drawing
        
        // Restore the original drawing
        self.drawing = drawingBeforeCut
        
        undoManager.enableUndoRegistration()
        
        // Find the strokes that were removed (= selected strokes)
        let afterDates = Set(drawingAfterCut.strokes.map { $0.path.creationDate })
        let selectedStrokes = drawingBeforeCut.strokes.filter { !afterDates.contains($0.path.creationDate) }
        
        guard !selectedStrokes.isEmpty else { return }
        
        // Create a new PKDrawing with only the selected strokes
        var selectedDrawing = PKDrawing()
        selectedDrawing.strokes = selectedStrokes
        
        // Save to system pasteboard
        let data = selectedDrawing.dataRepresentation()
        UIPasteboard.general.setData(data, forPasteboardType: Self.drawingPasteboardType)
    }
    
    /// Appends a drawing's strokes to the canvas, centered in the visible area.
    private func appendDrawingAtCenter(_ copiedDrawing: PKDrawing) {
        guard !copiedDrawing.strokes.isEmpty else { return }
        
        // Calculate the bounding box of the copied strokes
        let copiedBounds = copiedDrawing.bounds
        
        // Calculate the center of the visible area
        let visibleRect = CGRect(
            origin: contentOffset,
            size: bounds.size
        )
        let visibleCenter = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        
        // Calculate offset to center the pasted strokes in the visible area
        let copiedCenter = CGPoint(x: copiedBounds.midX, y: copiedBounds.midY)
        let offsetX = visibleCenter.x - copiedCenter.x
        let offsetY = visibleCenter.y - copiedCenter.y
        let transform = CGAffineTransform(translationX: offsetX, y: offsetY)
        
        // Transform and append strokes
        let transformedDrawing = copiedDrawing.transformed(using: transform)
        var currentDrawing = self.drawing
        currentDrawing.strokes.append(contentsOf: transformedDrawing.strokes)
        self.drawing = currentDrawing
    }
}

// MARK: - RecolorTapAbsorberView

/// A transparent full-screen overlay that is returned by `DraggableIconCanvasView.hitTest`
/// whenever the change-color tool is active.
///
/// ### Why this works
/// `PKCanvasView` internally uses a lasso-mode gesture recognizer on one of its private
/// subviews.  When that subview is the `hitTest` result it becomes the first-responder
/// candidate and its `canPerformAction` returns `true` for "Select All" / "Insert Space",
/// causing the system edit menu to appear on every empty-canvas tap.
///
/// By redirecting `hitTest` to this absorber we ensure that:
/// - The absorber — not any PKCanvasView-internal subview — is the first-responder
///   candidate, so only *its* `canPerformAction` (which always returns `false`) is
///   consulted.
/// - PKCanvasView's internal gesture recognizers are not in the superview chain of the
///   absorber and therefore never receive the touch at all.
/// - Scroll gestures still work because PKCanvasView's pan recognizer is an ancestor
///   of the absorber and is activated normally.
private final class RecolorTapAbsorberView: UIView {

    /// Called with the tap location in the **canvas** (PKCanvasView) coordinate space,
    /// which is the content coordinate space of the underlying scroll view.
    var onTap: ((CGPoint) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        translatesAutoresizingMaskIntoConstraints = false
        // Only respond to Apple Pencil taps on real devices, consistent with the
        // canvas's `drawingPolicy = .pencilOnly` setting.  On the simulator any
        // input is accepted (no physical Apple Pencil).
        let tap = PencilOnlyTapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    // Block every system edit-menu action so no menu can appear for this view.
    override var editingInteractionConfiguration: UIEditingInteractionConfiguration { .none }
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool { false }
    override func target(forAction action: Selector, withSender sender: Any?) -> Any? { nil }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        // `superview` is the DraggableIconCanvasView (a UIScrollView).
        // `location(in: superview)` returns the point in its coordinate system,
        // which is the content coordinate space — correct for stroke hit-testing.
        guard let canvas = superview else { return }
        onTap?(gesture.location(in: canvas))
    }
}

// MARK: - SplitToolTapAbsorberView

/// A transparent full-screen overlay that is returned by `DraggableIconCanvasView.hitTest`
/// whenever the split tool is active.
///
/// This works exactly like `RecolorTapAbsorberView` but for the split tool mode.
/// It prevents the system edit menu ("Select All" / "Insert Space") from appearing
/// when the user taps the canvas to add a new split.
private final class SplitToolTapAbsorberView: UIView {

    /// Called with the tap location in the **canvas** (PKCanvasView) coordinate space,
    /// which is the content coordinate space of the underlying scroll view.
    var onTap: ((CGPoint) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        translatesAutoresizingMaskIntoConstraints = false
        // Only respond to Apple Pencil taps on real devices, consistent with the
        // canvas's `drawingPolicy = .pencilOnly` setting.  On the simulator any
        // input is accepted (no physical Apple Pencil).
        let tap = PencilOnlyTapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    // Block every system edit-menu action so no menu can appear for this view.
    override var editingInteractionConfiguration: UIEditingInteractionConfiguration { .none }
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool { false }
    override func target(forAction action: Selector, withSender sender: Any?) -> Any? { nil }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        // `superview` is the DraggableIconCanvasView (a UIScrollView).
        // `location(in: superview)` returns the point in its coordinate system,
        // which is the content coordinate space — correct for adding splits.
        guard let canvas = superview else { return }
        onTap?(gesture.location(in: canvas))
    }
}

// MARK: - PencilOnlyTapGestureRecognizer

/// A `UITapGestureRecognizer` subclass that only recognizes taps made with an
/// Apple Pencil on real devices.
///
/// This mirrors the canvas's `drawingPolicy` configuration:
/// - **Real device:** only `.pencil` touches are accepted.
/// - **Simulator:** any input is accepted (no physical Apple Pencil available).
///
/// Finger touches are silently ignored so the change-color tool operates
/// exclusively with Apple Pencil, consistent with all other drawing tools.
private final class PencilOnlyTapGestureRecognizer: UITapGestureRecognizer {

    /// `true` when the current touch sequence began with an Apple Pencil.
    private var isPencilTouch = false

    /// Whether the gesture requires an Apple Pencil touch.
    /// On the simulator this returns `false` to allow testing without hardware.
    private var requiresPencil: Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        return true
        #endif
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        isPencilTouch = requiresPencil
            ? touches.contains { $0.type == .pencil }
            : true

        // Only forward pencil touches to the underlying gesture recognizer.
        // Non-pencil touches are ignored entirely so the tap never fires.
        guard isPencilTouch else { return }
        super.touchesBegan(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard isPencilTouch else { return }
        super.touchesMoved(touches, with: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        guard isPencilTouch else { return }
        super.touchesEnded(touches, with: event)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        guard isPencilTouch else { return }
        super.touchesCancelled(touches, with: event)
    }

    override func reset() {
        super.reset()
        isPencilTouch = false
    }
}
