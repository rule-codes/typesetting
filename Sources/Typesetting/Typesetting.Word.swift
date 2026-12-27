extension Typesetting {
    @frozen public struct Word {
        public let width: Double

        public let gap: Double

        public init(width: Double, gap: Double) {
            self.width = width
            self.gap = gap
        }
    }
}

extension Typesetting {
    public static func lines(
        of words: [Word],
        within measure: Double?
    ) -> [Range<Int>] {
        guard !words.isEmpty else { return [] }
        guard let measure else { return [words.indices] }
        var lines: [Range<Int>] = []
        var start = 0
        var used = 0.0
        for position in words.indices {
            let word = words[position]
            if position > start, used + word.width > measure {
                lines.append(start..<position)
                start = position
                used = 0
            }
            used += word.width + word.gap
        }
        lines.append(words.indices.dropFirst(start))
        return lines
    }
}

extension Typesetting.Word: Swift.Equatable {}
extension Typesetting.Word: Swift.Hashable {}
