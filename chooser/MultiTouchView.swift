import UIKit

final class MultiTouchView: UIView {
    var onTouchPointsChanged: (([TouchPoint]) -> Void)?

    private var pointsByTouchID: [ObjectIdentifier: TouchPoint] = [:]
    private var touchOrder: [ObjectIdentifier] = []

    private let impact = UIImpactFeedbackGenerator(style: .light)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = true
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)

        impact.prepare()
        for touch in touches {
            let id = ObjectIdentifier(touch)
            let location = touch.location(in: self)
            pointsByTouchID[id] = TouchPoint(id: id, location: location, color: .random())
            if !touchOrder.contains(id) {
                touchOrder.append(id)
            }
            impact.impactOccurred(intensity: 0.6)
        }
        publish()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)

        for touch in touches {
            let id = ObjectIdentifier(touch)
            guard var existing = pointsByTouchID[id] else { continue }
            existing.location = touch.location(in: self)
            pointsByTouchID[id] = existing
        }
        publish()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        removeTouches(touches)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        removeTouches(touches)
    }

    private func removeTouches(_ touches: Set<UITouch>) {
        for touch in touches {
            let id = ObjectIdentifier(touch)
            pointsByTouchID.removeValue(forKey: id)
            if let index = touchOrder.firstIndex(of: id) {
                touchOrder.remove(at: index)
            }
        }
        publish()
    }

    private func publish() {
        let points = touchOrder.compactMap { pointsByTouchID[$0] }
        if Thread.isMainThread {
            onTouchPointsChanged?(points)
        } else {
            DispatchQueue.main.async { [points, weak self] in
                self?.onTouchPointsChanged?(points)
            }
        }
    }
}


