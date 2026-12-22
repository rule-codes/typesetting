#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Testing
    import Typesetting_File

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `ISO.1449622.FontFile.init(reading:)`() throws {
            let font = ISO.`1449622`.FontFile(
                data: [],
                head: ISO.`1449622`.HeadTable(unitsPerEm: 1000),
                hhea: ISO.`1449622`.HheaTable(ascender: 800, descender: -200, lineGap: 100, advanceWidthMax: 500, numberOfHMetrics: 2),
                hmtx: ISO.`1449622`.HmtxTable(
                    hMetrics: [
                        ISO.`1449622`.LongHorMetric(advanceWidth: 500, leftSideBearing: 0),
                        ISO.`1449622`.LongHorMetric(advanceWidth: 300, leftSideBearing: 0),
                    ],
                    leftSideBearings: [],
                    numberOfHMetrics: 2
                ),
                maxp: ISO.`1449622`.MaxpTable(numGlyphs: 2),
                cmap: ISO.`1449622`.CmapTable(version: 0, encodingRecords: [], unicodeMapping: [0x20: 1]),
                name: ISO.`1449622`.NameTable(format: 0, nameRecords: [], strings: [:]),
                post: ISO.`1449622`.PostTable(
                    version: ISO.`1449622`.Fixed(integer: 3, fraction: 0),
                    italicAngle: 0,
                    underlinePosition: -100,
                    underlineThickness: 50,
                    isFixedPitch: false
                ),
                loca: ISO.`1449622`.LocaTable(offsets: [0, 0, 0]),
                glyf: ISO.`1449622`.GlyfTable(data: [], tableOffset: 0)
            )
            let path = NSTemporaryDirectory() + "typesetting-allocations.ttf"
            let bytes = try ISO.`1449622`.FontSubsetter(fontFile: font).subset(characters: [" "])
            FileManager.default.createFile(atPath: path, contents: Data(bytes.map(\.underlying)))
            Self.record("ISO.`1449622`.FontFile.init(reading: Swift.String)", expected: 27) {
                do throws(Typesetting.File.Error) { Benchmark.consume(try ISO.`1449622`.FontFile(reading: path)) } catch {}
            }
        }
    }
#endif
