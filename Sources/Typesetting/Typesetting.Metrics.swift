public import ISO_14496_22

extension Typesetting {
    @frozen public struct Metrics: Hashable {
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
        let vertical = Self.vertical(of: font)
        let ascent = Double(vertical.ascender)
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
        self.descent = -Double(vertical.descender) * scale
        self.gap = Double(vertical.lineGap) * scale
        self.cap = cap * scale
        self.ex = ex * scale
        self.figure = Double(Self.figure(of: font)) * scale
        self.pitch = font.isMonospaced ? Double(font.advanceWidth(for: font.glyphIndex(for: 0x20) ?? 0)) * scale : nil
    }

    static func vertical(of font: ISO.`14496`.`22`.FontFile) -> (ascender: Int16, descender: Int16, lineGap: Int16) {
        if let os2 = font.os2, os2.fsSelection.contains(.useTypoMetrics) {
            return (os2.sTypoAscender, os2.sTypoDescender, os2.sTypoLineGap)
        }
        return (font.ascender, font.descender, font.lineGap)
    }

    static func figure(of font: ISO.`14496`.`22`.FontFile) -> UInt16 {
        var widest: UInt16 = 0
        for scalar: UInt32 in 0x30...0x39 {
            var index: UInt16 = 0
            if let found = font.glyphIndex(for: scalar) { index = found }
            widest = Swift.max(widest, font.advanceWidth(for: index))
        }
        return widest
    }
}
