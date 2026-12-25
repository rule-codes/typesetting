public import Matrix
import Numeric
import Vector

extension Typesetting {
    @frozen public struct Glyph: Hashable {
        public let scalar: Unicode.Scalar

        public let index: UInt16

        public let origin: Typesetting.Plane.Point<2>

        public let advance: Double

        public let outline: Typesetting.Plane.Path
    }
}

extension Typesetting.Glyph {
    public var path: Typesetting.Plane.Path {
        outline.transformed(by: .translation(Vector([origin[0], origin[1]])))
    }

    public func transformed(by map: Matrix<2, 3, Double>) -> Self {
        let place = map.applied(to: Vector([origin[0], origin[1]]))
        return Self(
            scalar: scalar,
            index: index,
            origin: Typesetting.Plane.Point<2>([place[0], place[1]]),
            advance: advance,
            outline: outline.transformed(by: Matrix<2, 3, Double>(linear: map.linear))
        )
    }
}
