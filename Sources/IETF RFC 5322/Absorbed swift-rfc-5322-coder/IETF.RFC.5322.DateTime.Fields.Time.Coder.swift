#if Coder
    import ASCII
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.DateTime.Fields.Time {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Time.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Time.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> (Int, Int, Int?) {
            IETF.RFC.`5322`.Whitespace.Coder<Input, Buffer>().parse(&input)
            let number = ASCII.Decimal.Coder<Input, Buffer, Int>()
            let hour: Int
            do throws(ASCII.Decimal.Error) {
                hour = try number.parse(&input)
            } catch { throw .malformed }
            guard Self.readColon(&input) else { throw .malformed }
            let minute: Int
            do throws(ASCII.Decimal.Error) {
                minute = try number.parse(&input)
            } catch { throw .malformed }
            guard Self.readColon(&input) else { return (hour, minute, nil) }
            do throws(ASCII.Decimal.Error) {
                return (hour, minute, try number.parse(&input))
            } catch { throw .malformed }
        }

        public borrowing func serialize(_ output: (Int, Int, Int?), into buffer: inout Buffer) throws(Failure) {
            buffer.append(contentsOf: [Byte](utf8: " "))
            let number = ASCII.Decimal.Coder<Input, Buffer, Int>(count: .exactly(2))
            do throws(ASCII.Decimal.Error) {
                try number.serialize(output.0, into: &buffer)
                buffer.append(contentsOf: [Byte](utf8: ":"))
                try number.serialize(output.1, into: &buffer)
                if let second = output.2 {
                    buffer.append(contentsOf: [Byte](utf8: ":"))
                    try number.serialize(second, into: &buffer)
                }
            } catch { throw .malformed }
        }

        private static func readColon(_ input: inout Input) -> Bool {
            let mark = input.checkpoint
            if input.next()?.bitPattern == 0x3A { return true }
            input.seek(to: mark)
            return false
        }
    }
#endif
