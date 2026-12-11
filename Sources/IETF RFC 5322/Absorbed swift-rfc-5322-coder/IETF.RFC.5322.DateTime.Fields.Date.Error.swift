#if Coder

    extension IETF.RFC.`5322`.DateTime.Fields.Date {

        @frozen public enum Error: Swift::Error, Equatable {
            case malformed
        }
    }
#endif
