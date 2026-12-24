import Byte

extension IETF.RFC.`5322`.Message {

    func validate() throws(Error) {
        try validateTexts()
        try validateLists()
        try validateNames(additionalHeaders)
        for case .trace(let trace) in blocks {
            try validateNames(trace.additionalHeaders)
        }
        for field in fields(bcc: .kept) {
            guard field.isGenerable else { throw .ungenerableHeader(field.name) }
            guard IETF.RFC.`5322`.Header.line(named: field.name.description, field.body) != nil else {
                throw .lineTooLong(field.name)
            }
        }
        try validateBody()
    }

    private func validateTexts() throws(Error) {
        if let subject, let reason = subject.rfc5322FieldBodyInjectionReason {
            throw .invalidText(.subject, reason: reason)
        }
        for comment in comments {
            if let reason = comment.rfc5322FieldBodyInjectionReason {
                throw .invalidText(.comments, reason: reason)
            }
        }
    }

    private func validateLists() throws(Error) {
        if let replyTo, replyTo.addresses.isEmpty { throw .emptyField(.replyTo) }
        if let inReplyTo, inReplyTo.ids.isEmpty { throw .emptyField(.inReplyTo) }
        if let references, references.ids.isEmpty { throw .emptyField(.references) }
        if keywords.contains(where: \.phrases.isEmpty) { throw .emptyField(.keywords) }
    }

    private func validateNames(_ headers: IETF.RFC.`5322`.Headers) throws(Error) {
        let defined = Self.definedFields
        if let header = headers.first(where: { defined.contains($0.name) }) {
            throw .repeatedHeader(header.name)
        }
    }

    private func validateBody() throws(Error) {
        var length = 0
        var isAfterReturn = false
        for byte in body {
            let code = byte.bitPattern
            guard code != 0 else { throw .nullInBody }
            guard isAfterReturn == (code == 0x0A) else { throw .bareLineBreakInBody }
            isAfterReturn = code == 0x0D
            guard code != 0x0D, code != 0x0A else {
                length = 0
                continue
            }
            length += 1
            guard length <= IETF.RFC.`5322`.Header.maximumLineLength else { throw .bodyLineTooLong }
        }
        guard !isAfterReturn else { throw .bareLineBreakInBody }
    }
}
