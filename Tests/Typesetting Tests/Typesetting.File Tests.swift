#if File
    import File_System_Test_Support
    import ISO_14496_22_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing
    import Typesetting
    import Typesetting_File

    @Suite(.hang)
    struct `File Tests` {
        @Test
        func `a file that is not there gives no font, and says it could not be read`() throws {
            do throws(Typesetting.File.Error) {
                _ = try ISO.`14496`.`22`.FontFile(reading: "/no/such/font.ttf")
                Issue.record("a font was read")
            } catch {
                guard case .read = error else {
                    Issue.record("\(error)")
                    return
                }
            }
        }

        @Test
        func `a font's file is read as the font its bytes hold`() throws {
            let sketched = ISO.`14496`.`22`.FontFile(
                sketches: [.init(advance: 500), .init(advance: 640, contours: [[(0, 0), (500, 0), (250, 700)]])],
                mapping: [0x41: 1],
                unitsPerEm: 2000
            )
            let bytes = try ISO.`14496`.`22`.FontSubsetter(fontFile: sketched).subset(characters: ["A"])
            let temporary = File_System::File.temporary(extension: "ttf")
            try temporary { path in
                try File_System::File.System.Write.Atomic.write(bytes.span, to: path)
                let font = try ISO.`14496`.`22`.FontFile(reading: path)
                #expect(font.unitsPerEm == 2000)
                #expect(try ISO.`14496`.`22`.FontFile(reading: path.string) == font)
                #expect(font.advanceWidth(for: UInt32(0x41)) == 640)
                #expect(try Typesetting.Text("A", font: font, size: 100) == Typesetting.Text("A", bytes: bytes, size: 100))
            }
        }

        @Test
        func `a file that holds no font fails with the font package's error`() throws {
            let temporary = File_System::File.temporary(extension: "ttf")
            try temporary { path in
                try File_System::File.System.Write.Atomic.write([Byte](repeating: Byte(0xFF), count: 12).span, to: path)
                do throws(Typesetting.File.Error) {
                    _ = try ISO.`14496`.`22`.FontFile(reading: path)
                    Issue.record("a font was read")
                } catch {
                    guard case .font = error else {
                        Issue.record("\(error)")
                        return
                    }
                }
            }
        }

        @Test
        func `a text that is no path fails with the path's error, before any file is read`() {
            #expect(throws: Typesetting.File.Error.path(.empty)) { try ISO.`14496`.`22`.FontFile(reading: "") }
        }
    }
#endif
