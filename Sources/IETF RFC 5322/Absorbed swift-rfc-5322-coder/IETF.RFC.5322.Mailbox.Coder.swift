#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.Mailbox {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`5322`.Mailbox.Coder {
        public typealias Output = IETF.RFC.`5322`.Mailbox

        public typealias Failure = IETF.RFC.`5322`.Mailbox.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            var bytes: [Byte] = []
            var quoted = false
            var escaped = false
            var angled = false

            while true {
                let mark = input.checkpoint
                guard let byte = input.next() else { break }
                let code = byte.bitPattern

                if quoted {
                    if escaped {
                        escaped = false
                    } else if code == 0x5C {
                        escaped = true
                    } else if code == 0x22 {
                        quoted = false
                    }
                    bytes.append(byte)
                    continue
                }

                if code == 0x0D || code == 0x0A || (!angled && (code == 0x2C || code == 0x3B)) {
                    input.seek(to: mark)
                    break
                }

                if code == 0x22 {
                    quoted = true
                } else if code == 0x3C {
                    angled = true
                } else if code == 0x3E {
                    angled = false
                }

                bytes.append(byte)
            }

            var lower = bytes.startIndex
            var upper = bytes.endIndex
            while lower < upper, IETF.RFC.`5322`.Scan.isWhitespace(bytes[lower]) { lower += 1 }
            while upper > lower, IETF.RFC.`5322`.Scan.isWhitespace(bytes[upper - 1]) { upper -= 1 }

            do throws(Failure) {
                return try IETF.RFC.`5322`.Mailbox(ascii: bytes[lower..<upper])
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`5322`.Scan.append(output.description, into: &buffer)
        }
    }
#endif
