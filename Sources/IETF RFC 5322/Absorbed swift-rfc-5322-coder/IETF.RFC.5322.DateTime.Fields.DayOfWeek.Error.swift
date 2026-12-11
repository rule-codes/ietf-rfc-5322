#if Coder

    extension IETF.RFC.`5322`.DateTime.Fields.DayOfWeek {

        @frozen public enum Error: Swift::Error, Equatable {
            case malformed
        }
    }
#endif
