#if Coder

    extension IETF.RFC.`5322`.Message.ID.Parts {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedOpenAngle
            case expectedAtSign
            case expectedCloseAngle
        }
    }
#endif
