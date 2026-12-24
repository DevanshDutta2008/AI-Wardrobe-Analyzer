import AlmirahCore
import SwiftUI

/// Simple drawings of clothes, used until you add a photo.
/// Every point is written on a 100 x 100 grid and stretched to fit.
struct GarmentShape: Shape {
    let kind: ClothingKind

    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let left = rect.midX - side / 2
        let top = rect.midY - side / 2
        func p(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: left + side * x / 100, y: top + side * y / 100)
        }

        var path = Path()
        switch kind {
        case .top:
            path.move(to: p(36, 14))
            path.addQuadCurve(to: p(64, 14), control: p(50, 30))
            path.addLine(to: p(78, 20))
            path.addLine(to: p(95, 42))
            path.addLine(to: p(81, 53))
            path.addLine(to: p(73, 44))
            path.addLine(to: p(73, 88))
            path.addLine(to: p(27, 88))
            path.addLine(to: p(27, 44))
            path.addLine(to: p(19, 53))
            path.addLine(to: p(5, 42))
            path.addLine(to: p(22, 20))
        case .bottom:
            path.move(to: p(30, 8))
            path.addLine(to: p(70, 8))
            path.addLine(to: p(77, 93))
            path.addLine(to: p(56, 93))
            path.addLine(to: p(50, 38))
            path.addLine(to: p(44, 93))
            path.addLine(to: p(23, 93))
        case .shoes:
            path.move(to: p(8, 34))
            path.addQuadCurve(to: p(34, 32), control: p(20, 44))
            path.addLine(to: p(56, 50))
            path.addQuadCurve(to: p(93, 66), control: p(90, 50))
            path.addLine(to: p(93, 74))
            path.addLine(to: p(8, 74))
        case .extra:
            path.move(to: p(34, 12))
            path.addLine(to: p(50, 34))
            path.addLine(to: p(66, 12))
            path.addLine(to: p(80, 20))
            path.addLine(to: p(94, 72))
            path.addLine(to: p(80, 76))
            path.addLine(to: p(74, 52))
            path.addLine(to: p(74, 90))
            path.addLine(to: p(52, 90))
            path.addLine(to: p(52, 40))
            path.addLine(to: p(48, 40))
            path.addLine(to: p(48, 90))
            path.addLine(to: p(26, 90))
            path.addLine(to: p(26, 52))
            path.addLine(to: p(20, 76))
            path.addLine(to: p(6, 72))
            path.addLine(to: p(20, 20))
        }
        path.closeSubpath()
        return path
    }
}
