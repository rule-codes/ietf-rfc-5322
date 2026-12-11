#if Coder
    public import Byte

    extension IETF.RFC.`5322`.DateTime {

        @frozen public enum Fields {}
    }

    extension IETF.RFC.`5322`.DateTime.Fields {

        public typealias Output = (
            dayOfWeek: [Byte]?,
            day: Int,
            month: [Byte],
            year: Int,
            hour: Int,
            minute: Int,
            second: Int?,
            zone: [Byte]
        )

        static func isLetter(_ byte: Byte) -> Bool {
            let code = byte.bitPattern
            return (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A)
        }
    }
#endif
