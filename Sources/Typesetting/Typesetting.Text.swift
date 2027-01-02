public import Angle
public import Byte
public import Cardinal
public import Geometry
public import ISO_14496_22
public import Layout
import Matrix
import Numeric
import Vector

extension Typesetting {
    @frozen public struct Text: Hashable {
        public let lines: [Line]

        public let measure: Double

        public let metrics: Metrics

        public let leading: Double
    }
}

extension Typesetting.Text {
    public init(
        _ string: String,
        font: ISO.`14496`.`22`.FontFile,
        size: Double,
        measure: Double? = nil,
        alignment: Direction::Direction.Horizontal.Alignment = .leading,
        leading: Double? = nil,
        tracking: Double = 0,
        figures: Typesetting.Figures = .proportional
    ) throws(Typesetting.Error) {
        let metrics = try Typesetting.Metrics(font: font, size: size)
        if let measure {
            guard measure > 0, measure.isFinite else { throw .measure }
        }
        guard tracking.isFinite else { throw .tracking }
        let scale = size / Double(font.unitsPerEm)
        let step = leading ?? (metrics.ascent + metrics.descent + metrics.gap)
        let tracked = tracking * size
        let figure = Typesetting.Metrics.figure(of: font)
        let sized = Matrix<2, 3, Double>(rows: [[scale, 0, 0], [0, scale, 0]])
        var outlines: [UInt16: Typesetting.Plane.Path] = [:]
        var centred: [Cell: Typesetting.Plane.Path] = [:]
        var lines: [ArraySlice<Mark>] = []
        var text: [Unicode.Scalar] = []
        var bytes = string.utf8.makeIterator()
        var decoder = UTF8()
        while case .scalarValue(let scalar) = decoder.decode(&bytes) {
            text.append(scalar)
        }
        for paragraph in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var marks: [Mark] = []
            marks.reserveCapacity(paragraph.count)
            var pen = 0.0
            var previous: (index: UInt16, share: Double?, units: Double)?
            for scalar in paragraph {
                let index = font.glyphIndex(for: scalar.value) ?? 0
                let natural = Double(font.advanceWidth(for: index))
                var units = natural
                var outline: Typesetting.Plane.Path
                if let found = outlines[index] {
                    outline = found
                } else {
                    do throws(ISO.`14496`.`22`.Outline.Error) {
                        outline = try font.outline(for: index).transformed(by: sized, to: Typesetting.Space.self)
                    } catch {
                        throw .outline(error)
                    }
                    outlines[index] = outline
                }
                let share = figures.share(of: scalar)
                if let share {
                    units = Double(figure) * share
                    let cell = Cell(index: index, share: share)
                    if let found = centred[cell] {
                        outline = found
                    } else {
                        outline = outline.transformed(by: .translation(Vector([(units - natural) / 2 * scale, 0])))
                        centred[cell] = outline
                    }
                }
                if let previous {
                    var advance = previous.units
                    if previous.share == nil, share == nil {
                        do throws(ISO.`14496`.`22`.FontFile.ParsingError) {
                            advance += try font.kerning(left: previous.index, right: index).underlying
                        } catch {
                            throw .font(error)
                        }
                    }
                    pen = pen + advance * scale + tracked
                }
                marks.append(Mark(scalar: scalar, index: index, outline: outline, start: pen, width: units * scale))
                previous = (index, share, units)
            }
            var start = 0
            if let measure {
                var origin = 0.0
                var opportunity: (position: Int, origin: Double)?
                var blank = false
                for (position, mark) in zip(marks.indices, marks) {
                    if !mark.blank {
                        if blank { opportunity = (position, mark.start) }
                        if let cut = opportunity, mark.start - origin + mark.width > measure {
                            lines.append(marks.prefix(cut.position).dropFirst(start))
                            start = cut.position
                            origin = cut.origin
                            opportunity = nil
                        }
                    }
                    blank = mark.blank
                }
            }
            lines.append(marks.dropFirst(start))
        }
        let widths = lines.map(Mark.width(of:))
        let within = measure ?? widths.reduce(0) { Swift.max($0, $1) }
        self.lines = zip(lines, widths).enumerated().map { number, line in
            let (marks, width) = line
            let baseline = 0 - Double(number) * step
            let indent = alignment.indent(of: width, in: within, direction: .leftToRight)
            let origin = marks.first?.start ?? 0
            let glyphs = marks.map { mark in
                Typesetting.Glyph(
                    scalar: mark.scalar,
                    index: mark.index,
                    origin: Typesetting.Plane.Point<2>([indent + mark.start - origin, baseline]),
                    advance: mark.width,
                    outline: mark.outline
                )
            }
            return Typesetting.Line(glyphs: glyphs, baseline: baseline, width: width)
        }
        self.measure = within
        self.metrics = metrics
        self.leading = step
    }

    public init(
        _ string: String,
        bytes: [Byte],
        size: Double,
        measure: Double? = nil,
        alignment: Direction::Direction.Horizontal.Alignment = .leading,
        leading: Double? = nil,
        tracking: Double = 0,
        figures: Typesetting.Figures = .proportional
    ) throws(Typesetting.Error) {
        let font: ISO.`14496`.`22`.FontFile
        do throws(ISO.`14496`.`22`.FontFile.ParsingError) {
            font = try ISO.`14496`.`22`.FontFile(data: bytes)
        } catch {
            throw .font(error)
        }
        try self.init(string, font: font, size: size, measure: measure, alignment: alignment, leading: leading, tracking: tracking, figures: figures)
    }
}

extension Typesetting.Text {
    public var glyphs: [Typesetting.Glyph] {
        lines.flatMap { $0.glyphs }
    }

    public var path: Typesetting.Plane.Path {
        Self.path(of: glyphs)
    }

    public static func path(of glyphs: some Swift.Sequence<Typesetting.Glyph>) -> Typesetting.Plane.Path {
        Typesetting.Plane.Path(subpaths: glyphs.flatMap { $0.path.subpaths })
    }

    public var bounds: Typesetting.Plane.Rectangle? {
        path.boundingBox
    }

    public var ascent: Double { metrics.ascent }

    public var descent: Double { metrics.descent }

    public var width: Double {
        lines.reduce(0) { Swift.max($0, $1.width) }
    }

    public func point(at anchor: Direction::Direction.Horizontal.Alignment, level: Typesetting.Level = .baseline) -> Typesetting.Plane.Point<2> {
        Typesetting.Plane.Point<2>([anchor.indent(of: 0, in: measure, direction: .leftToRight), level.height(in: metrics)])
    }

    public func size(fitting measure: Double, maximum: Double = .infinity) -> Double {
        let width = width
        guard width > 0 else { return maximum }
        return Swift.min(metrics.size * measure / width, maximum)
    }

    public static func length(of string: String) -> Cardinal {
        Cardinal(
            string.utf8.reduce(into: UInt(0)) { count, byte in
                if byte & 0xc0 != 0x80, byte != 0x0a { count &+= 1 }
            }
        )
    }
}

extension Typesetting.Text {
    public func circled(
        center: Typesetting.Plane.Point<2>,
        radius: Double,
        start: Angle.Radian.Value<Double>,
        side: Typesetting.Side = .outside,
        anchor: Direction::Direction.Horizontal.Alignment = .leading,
        level: Typesetting.Level = .baseline
    ) -> [Typesetting.Glyph] {
        guard radius > 0, radius.isFinite else { return [] }
        let point = point(at: anchor, level: level)
        let turn: Double = side == .outside ? 1 : -1
        return glyphs.map { glyph in
            let along = glyph.origin[0] + glyph.advance / 2 - point[0]
            let rise = glyph.origin[1] - point[1]
            let angle = start.underlying - turn * along / radius
            let (cosine, sine) = (Double.cos(angle), Double.sin(angle))
            let reach = radius + turn * rise
            let place = Typesetting.Plane.Point<2>([center[0] + reach * cosine, center[1] + reach * sine])
            return Self.turned(glyph, to: place, along: (x: turn * sine, y: -turn * cosine))
        }
    }

    public func along(
        _ path: Typesetting.Plane.Path,
        tolerance: Typesetting.Plane.Length,
        anchor: Direction::Direction.Horizontal.Alignment = .leading,
        level: Typesetting.Level = .baseline
    ) throws(Typesetting.Plane.Path.Error) -> [Typesetting.Glyph] {
        let flat = try path.flattened(tolerance: tolerance)
        var pieces: [(from: Typesetting.Plane.Point<2>, way: (x: Double, y: Double), start: Double)] = []
        var travelled = 0.0
        for subpath in flat.subpaths {
            var points = [subpath.start]
            points.append(contentsOf: subpath.segments.lazy.compactMap { $0.end })
            if subpath.isClosed { points.append(subpath.start) }
            for (from, to) in zip(points, points.dropFirst()) {
                let (x, y) = (to[0] - from[0], to[1] - from[1])
                let length = (x * x + y * y).squareRoot()
                guard length > 0, length.isFinite else { continue }
                pieces.append((from, (x / length, y / length), travelled))
                travelled += length
            }
        }
        guard let first = pieces.first else { return [] }
        let point = point(at: anchor, level: level)
        return glyphs.map { glyph in
            let along = glyph.origin[0] + glyph.advance / 2 - point[0]
            let rise = glyph.origin[1] - point[1]
            let piece = pieces.last { $0.start <= along } ?? first
            let into = along - piece.start
            let place = Typesetting.Plane.Point<2>([
                piece.from[0] + into * piece.way.x - rise * piece.way.y,
                piece.from[1] + into * piece.way.y + rise * piece.way.x,
            ])
            return Self.turned(glyph, to: place, along: piece.way)
        }
    }

    static func turned(_ glyph: Typesetting.Glyph, to place: Typesetting.Plane.Point<2>, along way: (x: Double, y: Double)) -> Typesetting.Glyph {
        let middle = (x: glyph.origin[0] + glyph.advance / 2, y: glyph.origin[1])
        let map = Matrix<2, 3, Double>(rows: [
            [way.x, -way.y, place[0] - way.x * middle.x + way.y * middle.y],
            [way.y, way.x, place[1] - way.y * middle.x - way.x * middle.y],
        ])
        return glyph.transformed(by: map)
    }
}

extension Typesetting.Text {
    public init(
        _ string: Swift.String,
        font: ISO.`14496`.`22`.FontFile,
        size: Double,
        fitting measure: Double,
        least: Double
    ) throws(Typesetting.Error) {
        var size = size
        var text = try Self(string, font: font, size: size)
        while text.width > measure, size > least {
            let smaller = size * 0.95
            guard smaller < size else { break }
            size = smaller
            text = try Self(string, font: font, size: size)
        }
        self = text
    }
}
