import Testing
import Typesetting

extension `Typesetting Tests` {
    @Suite
    struct `Words broken into lines` {
        static func words(_ widths: [Double], gap: Double = 1) -> [Typesetting.Word<Double>] {
            widths.map { Typesetting.Word(width: $0, gap: gap) }
        }

        @Test
        func `No words give no lines`() {
            #expect(Typesetting.lines(of: Self.words([]), within: 10).isEmpty)
        }

        @Test
        func `No measure keeps all words on one line`() {
            #expect(Typesetting.lines(of: Self.words([5, 5, 5]), within: nil) == [0..<3])
        }

        @Test
        func `Words that fit stay on one line, gaps counted`() {
            #expect(Typesetting.lines(of: Self.words([4, 4, 4]), within: 12) == [0..<2, 2..<3])
            #expect(Typesetting.lines(of: Self.words([4, 4]), within: 9) == [0..<2])
        }

        @Test
        func `A word wider than the measure has a line of its own`() {
            #expect(Typesetting.lines(of: Self.words([2, 30, 2]), within: 10) == [0..<1, 1..<2, 2..<3])
        }

        @Test
        func `Quantized widths break the same way`() {
            let words = [3, 3, 3].map { Typesetting.Word(width: $0, gap: 1) }
            #expect(Typesetting.lines(of: words, within: 7) == [0..<2, 2..<3])
        }
    }
}
