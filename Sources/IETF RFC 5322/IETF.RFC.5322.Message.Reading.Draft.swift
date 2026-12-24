extension IETF.RFC.`5322`.Message.Reading {

    enum Draft {
        case trace(Trace)
        case resent(Resent)
    }
}

extension IETF.RFC.`5322`.Message.Reading.Draft {

    func block() throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.Block {
        switch self {
        case .trace(let trace):
            .trace(
                .init(read: trace.received, returnPath: trace.returnPath, additionalHeaders: trace.additionalHeaders)
            )

        case .resent(let resent): .resent(try resent.value())
        }
    }
}
