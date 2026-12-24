extension IETF.RFC.`5322`.Message.Reading.Draft {

    struct Trace {
        var returnPath: IETF.RFC.`5322`.Message.Path?
        var received: [IETF.RFC.`5322`.Message.Received] = []
        var additionalHeaders: IETF.RFC.`5322`.Headers = []
    }
}
