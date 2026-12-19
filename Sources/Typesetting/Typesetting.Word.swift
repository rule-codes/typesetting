extension Typesetting {
    @frozen public struct Word<Width: Comparable & AdditiveArithmetic & Sendable>: Sendable {
        public let width: Width

        public let gap: Width

        @inlinable
        public init(width: Width, gap: Width) {
            self.width = width
            self.gap = gap
        }
    }
}

extension Typesetting {
    public static func lines<Width: Comparable & AdditiveArithmetic & Sendable>(
        of words: [Word<Width>],
        within measure: Width?
    ) -> [Range<Int>] {
        guard !words.isEmpty else { return [] }
        guard let measure else { return [words.indices] }
        var lines: [Range<Int>] = []
        var start = 0
        var used = Width.zero
        for position in words.indices {
            let word = words[position]
            if position > start, used + word.width > measure {
                lines.append(start..<position)
                start = position
                used = .zero
            }
            used += word.width + word.gap
        }
        lines.append(start..<words.count)
        return lines
    }
}
