#if Coder
    import ASCII
    import Byte
    import IETF_RFC

    extension IETF.RFC.`5322` {
        enum Scan {
        }
    }

    extension IETF.RFC.`5322`.Scan {
        static func append<Buffer: RangeReplaceableCollection<Byte>>(_ string: String, into buffer: inout Buffer) {
            buffer.append(contentsOf: string.utf8.lazy.map(Byte.init(bitPattern:)))
        }

        static func append<Buffer: RangeReplaceableCollection<ASCII.Code>>(_ string: String, into buffer: inout Buffer) {
            buffer.append(contentsOf: string.utf8.lazy.map { IETF.RFC.`5322`.Token.ascii($0) })
        }

        static func isWhitespace(_ byte: Byte) -> Bool {
            let code = byte.bitPattern
            return code == 0x20 || code == 0x09
        }
    }
#endif
