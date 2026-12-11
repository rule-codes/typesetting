public import ISO_14496_22

extension Typesetting {
    @frozen public struct Metrics: Sendable, Hashable {
        public let size: Double

        public let ascent: Double

        public let descent: Double

        public let gap: Double

        public let cap: Double

        public let ex: Double

        public let figure: Double

        public let pitch: Double?
    }
}

extension Typesetting.Metrics {
    public init(font: ISO.`14496`.`22`.FontFile, size: Double) throws(Typesetting.Error) {
        guard size > 0, size.isFinite else { throw .size }
        guard font.unitsPerEm > 0 else { throw .units }
        let scale = size / Double(font.unitsPerEm)
        let ascent = Double(font.ascender)
        let measured: (cap: Int16?, ex: Int16?)
        do throws(ISO.`14496`.`22`.Outline.Error) {
            measured = (try font.sCapHeight, try font.sxHeight)
        } catch {
            throw .outline(error)
        }
        let cap = measured.cap.map(Double.init) ?? ascent
        let ex = measured.ex.map(Double.init) ?? cap
        self.size = size
        self.ascent = ascent * scale
        self.descent = -Double(font.descender) * scale
        self.gap = Double(font.lineGap) * scale
        self.cap = cap * scale
        self.ex = ex * scale
        self.figure = Double(Self.figure(of: font)) * scale
        self.pitch = font.isMonospaced ? Double(font.advanceWidth(for: font.glyphIndex(for: 0x20) ?? 0)) * scale : nil
    }

    static func figure(of font: ISO.`14496`.`22`.FontFile) -> UInt16 {
        (0x30...0x39).map { (scalar: UInt32) in font.advanceWidth(for: font.glyphIndex(for: scalar) ?? 0) }.max() ?? 0
    }
}
