#if Coder

    extension IETF.RFC.`5322`.DateTime.Fields {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedDate
            case expectedTime
            case expectedZone
        }
    }
#endif
