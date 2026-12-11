extension Typesetting {
    @frozen public struct Line: Sendable, Hashable {
        public let glyphs: [Glyph]

        public let baseline: Double

        public let width: Double
    }
}
