#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Typesetting

    extension Allocations {
        static let font: ISO.`14496`.`22`.FontFile = {
            let box: [UInt8] = [
                0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
                0, 3,
                0, 0,
                1, 1, 1, 1,
                0, 0, 1, 144, 0, 0, 254, 112,
                0, 0, 0, 0, 2, 188, 0, 0,
            ]
            return ISO.`14496`.`22`.FontFile(
                data: [],
                head: ISO.`14496`.`22`.HeadTable(unitsPerEm: 1000),
                hhea: ISO.`14496`.`22`.HheaTable(ascender: 800, descender: -200, lineGap: 100, advanceWidthMax: 500, numberOfHMetrics: 3),
                hmtx: ISO.`14496`.`22`.HmtxTable(
                    hMetrics: [
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 500, leftSideBearing: 0),
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 500, leftSideBearing: 0),
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 300, leftSideBearing: 0),
                    ],
                    leftSideBearings: [],
                    numberOfHMetrics: 3
                ),
                maxp: ISO.`14496`.`22`.MaxpTable(numGlyphs: 3),
                cmap: ISO.`14496`.`22`.CmapTable(version: 0, encodingRecords: [], unicodeMapping: [0x41: 1, 0x20: 2]),
                name: ISO.`14496`.`22`.NameTable(format: 0, nameRecords: [], strings: [:]),
                post: ISO.`14496`.`22`.PostTable(
                    version: ISO.`14496`.`22`.Fixed(integer: 3, fraction: 0),
                    italicAngle: 0,
                    underlinePosition: -100,
                    underlineThickness: 50,
                    isFixedPitch: false
                ),
                loca: ISO.`14496`.`22`.LocaTable(offsets: [0, 0, UInt32(box.count), UInt32(box.count)]),
                glyf: ISO.`14496`.`22`.GlyfTable(data: box.map(Byte.init(_:)), tableOffset: 0)
            )
        }()
        static func text() throws(Typesetting.Error) -> Typesetting.Text {
            try Typesetting.Text("AA A", font: font, size: 100)
        }

        static let map = Matrix<2, 3, Double>(rows: [[0.6, -0.8, 12], [0.8, 0.6, -3]])
        static let line = Typesetting.Plane.Path.polyline(vertices: [.init([20, 50]), .init([60, 50]), .init([400, 50])])!

        @Test
        func `Typesetting.Metrics.init(font:size:)`() {
            Self.record("Typesetting.Metrics.init(font:size:)", expected: 1) {
                do throws(Typesetting.Error) { Benchmark.consume(try Typesetting.Metrics(font: Self.font, size: 100)) } catch {}
            }
        }

        @Test
        func `Typesetting.Level.height(in:)`() throws {
            let metrics = try Self.text().metrics
            Self.record("Typesetting.Level.height(in:)", expected: 0) {
                Benchmark.consume(Typesetting.Level.cap(0.5).height(in: metrics))
            }
        }

        @Test
        func `Typesetting.Text.init(_:font:size:measure:alignment:leading:tracking:figures:)`() {
            Self.record("Typesetting.Text.init(_:font:size:measure:alignment:leading:tracking:figures:)", expected: 33) {
                do throws(Typesetting.Error) {
                    Benchmark.consume(
                        try Typesetting.Text("AA A", font: Self.font, size: 100, measure: 120, alignment: .center, leading: 120, tracking: 0, figures: .proportional)
                    )
                } catch {}
            }
        }

        @Test
        func `Typesetting.Text.init(_:bytes:size:measure:alignment:leading:tracking:figures:)`() throws {
            let bytes = try ISO.`14496`.`22`.FontSubsetter(fontFile: Self.font).subset(characters: ["A", " "])
            Self.record("Typesetting.Text.init(_:bytes:size:measure:alignment:leading:tracking:figures:)", expected: 66) {
                do throws(Typesetting.Error) {
                    Benchmark.consume(
                        try Typesetting.Text("AA A", bytes: bytes, size: 100, measure: 120, alignment: .center, leading: 120, tracking: 0, figures: .proportional)
                    )
                } catch {}
            }
        }

        @Test
        func `Typesetting.Text.init(_:font:size:fitting:least:)`() {
            Self.record("Typesetting.Text.init(_:font:size:fitting:least:)", expected: 124) {
                do throws(Typesetting.Error) { Benchmark.consume(try Typesetting.Text("AA A", font: Self.font, size: 100, fitting: 160, least: 10)) } catch {}
            }
        }

        @Test
        func `Typesetting.Text.ascent`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.ascent", expected: 0) { Benchmark.consume(text.ascent) }
        }

        @Test
        func `Typesetting.Text.descent`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.descent", expected: 0) { Benchmark.consume(text.descent) }
        }

        @Test
        func `Typesetting.Text.width`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.width", expected: 0) { Benchmark.consume(text.width) }
        }

        @Test
        func `Typesetting.Text.glyphs`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.glyphs", expected: 1) { Benchmark.consume(text.glyphs) }
        }

        @Test
        func `Typesetting.Text.path`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.path", expected: 10) { Benchmark.consume(text.path) }
        }

        @Test
        func `Typesetting.Text.path(of:)`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.path(of:)", expected: 13) { Benchmark.consume(Typesetting.Text.path(of: text.lines[0].glyphs)) }
        }

        @Test
        func `Typesetting.Text.bounds`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.bounds", expected: 10) { Benchmark.consume(text.bounds) }
        }

        @Test
        func `Typesetting.Text.point(at:level:)`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.point(at:level:)", expected: 0) { Benchmark.consume(text.point(at: .center, level: .ascent)) }
        }

        @Test
        func `Typesetting.Text.size(fitting:maximum:)`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.size(fitting:maximum:)", expected: 0) { Benchmark.consume(text.size(fitting: 100, maximum: 200)) }
        }

        @Test
        func `Typesetting.Text.circled(center:radius:start:side:anchor:level:)`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.circled(center:radius:start:side:anchor:level:)", expected: 8) {
                Benchmark.consume(
                    text.circled(center: .init([0, 0]), radius: 50, start: Angle.Radian.Value(_unchecked: 0.5), side: .outside, anchor: .center, level: .baseline)
                )
            }
        }

        @Test
        func `Typesetting.Text.along(_:tolerance:anchor:level:)`() throws {
            let text = try Self.text()
            Self.record("Typesetting.Text.along(_:tolerance:anchor:level:)", expected: 17) {
                do throws(Typesetting.Plane.Path.Error) { Benchmark.consume(try text.along(Self.line, tolerance: 0.01, anchor: .leading, level: .baseline)) } catch {}
            }
        }

        @Test
        func `Typesetting.Glyph.path`() throws {
            let glyph = try Self.text().glyphs[0]
            Self.record("Typesetting.Glyph.path", expected: 2) { Benchmark.consume(glyph.path) }
        }

        @Test
        func `Typesetting.Glyph.transformed(by:)`() throws {
            let glyph = try Self.text().glyphs[0]
            Self.record("Typesetting.Glyph.transformed(by:)", expected: 2) { Benchmark.consume(glyph.transformed(by: Self.map)) }
        }
    }
#endif
