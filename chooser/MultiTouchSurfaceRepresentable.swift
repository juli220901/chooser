import SwiftUI

struct MultiTouchSurfaceRepresentable: UIViewRepresentable {
    @Binding var touchPoints: [TouchPoint]

    func makeUIView(context: Context) -> MultiTouchView {
        let view = MultiTouchView()
        view.onTouchPointsChanged = { points in
            // Avoid implicit animations from rapid touch move updates.
            withTransaction(Transaction(animation: nil)) {
                touchPoints = points
            }
        }
        return view
    }

    func updateUIView(_ uiView: MultiTouchView, context: Context) {
        // No-op: UIKit drives updates via touches.
    }
}


