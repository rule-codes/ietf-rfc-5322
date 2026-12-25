import Byte
import Cursor

extension IETF.RFC.`5322`.Message.Reading {

    static func bytes(_ header: IETF.RFC.`5322`.Header) -> ArraySlice<Byte> {
        ArraySlice(header.value.octets)
    }

    private static func whole<Value, Failure: Swift::Error>(
        _ header: IETF.RFC.`5322`.Header,
        _ read: (inout ArraySlice<Byte>) throws(Failure) -> Value
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> Value {
        var input = bytes(header)
        let value: Value
        do throws(Failure) {
            value = try read(&input)
        } catch {
            throw .unreadable(header.name)
        }
        guard input.isEmpty else { throw .unreadable(header.name) }
        return value
    }

    static func addresses(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> [IETF.RFC.`5322`.Address] {
        try whole(header) { (input: inout ArraySlice<Byte>) throws(IETF.RFC.`5322`.Mailbox.Error) in
            try IETF.RFC.`5322`.Address.List.read(&input).addresses
        }
    }

    static func blind(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> [IETF.RFC.`5322`.Address] {
        var input = bytes(header)
        do throws(IETF.RFC.`5322`.Token.Error) {
            repeat {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            } while IETF.RFC.`5322`.Token.take(0x2C, from: &input)
        } catch {
            throw .unreadable(header.name)
        }
        return input.isEmpty ? [] : try addresses(header)
    }

    static func address(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Address {
        try whole(header) { (input: inout ArraySlice<Byte>) throws(IETF.RFC.`5322`.Mailbox.Error) in
            try IETF.RFC.`5322`.Address.read(&input)
        }
    }

    static func date(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.DateTime {
        do throws(IETF.RFC.`5322`.DateTime.Error) {
            return try .init(ascii: bytes(header))
        } catch {
            throw .unreadable(header.name)
        }
    }

    static func identifier(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.ID {
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            return try .init(ascii: bytes(header))
        } catch {
            throw .unreadable(header.name)
        }
    }

    static func identifiers(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.ID.List? {
        let list = try whole(header) { (input: inout ArraySlice<Byte>) throws(IETF.RFC.`5322`.Message.ID.Error) in
            try IETF.RFC.`5322`.Message.ID.List.read(&input)
        }
        return list.ids.isEmpty ? nil : list
    }

    static func phrases(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Phrase.List {
        try whole(header) { (input: inout ArraySlice<Byte>) throws(IETF.RFC.`5322`.Token.Error) in
            try IETF.RFC.`5322`.Phrase.List.read(&input)
        }
    }

    static func path(
        _ header: IETF.RFC.`5322`.Header
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.Path {
        var input = bytes(header)
        do throws(IETF.RFC.`5322`.Token.Error) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
            if IETF.RFC.`5322`.Token.take(0x3C, from: &input) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
                if IETF.RFC.`5322`.Token.take(0x3E, from: &input) {
                    _ = try IETF.RFC.`5322`.CFWS.read(&input)
                    if input.isEmpty { return .empty }
                }
            }
        } catch {
            throw .unreadable(header.name)
        }
        let mailbox = try whole(header) { (input: inout ArraySlice<Byte>) throws(IETF.RFC.`5322`.Mailbox.Error) in
            try IETF.RFC.`5322`.Mailbox.read(&input)
        }
        guard mailbox.displayName == nil else { throw .unreadable(header.name) }
        return .address(localPart: mailbox.localPart, domain: mailbox.domain)
    }

    static func originator(
        from: IETF.RFC.`5322`.Address.List,
        sender: IETF.RFC.`5322`.Address?,
        as name: IETF.RFC.`5322`.Header.Name
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.Originator {
        do throws(IETF.RFC.`5322`.Message.Originator.Error) {
            return try .init(from: from, sender: sender)
        } catch {
            switch error {
            case .missingSender: throw .missing(name)
            case .emptyFrom, .senderNamesSeveral: throw .unreadable(name)
            }
        }
    }

    static func destination(
        to: [IETF.RFC.`5322`.Address],
        cc: [IETF.RFC.`5322`.Address],
        bcc: [IETF.RFC.`5322`.Address]?
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> IETF.RFC.`5322`.Message.Destination {
        do throws(IETF.RFC.`5322`.Message.Destination.Error) {
            return try .init(
                to: to.isEmpty ? nil : .init(to),
                cc: cc.isEmpty ? nil : .init(cc),
                bcc: bcc.map { .init($0) }
            )
        } catch {
            switch error {
            case .emptyTo: throw .unreadable(.to)
            case .emptyCc: throw .unreadable(.cc)
            }
        }
    }
}
