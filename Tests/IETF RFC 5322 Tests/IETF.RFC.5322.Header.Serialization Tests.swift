#if Coder
    import ASCII
    import Byte
    import IETF_RFC_5322
    import Testing

    @Suite
    struct `IETF.RFC.5322.Header.Serialization Tests` {

        @Test
        func `a name, a value and a local part serialize alike to codes and to bytes`() throws {
            let name = IETF.RFC.`5322`.Header.Name.subject
            var codes: [ASCII.Code] = []
            var bytes: [Byte] = []
            IETF.RFC.`5322`.Header.Name.serialize(name, into: &codes)
            IETF.RFC.`5322`.Header.Name.serialize(name, into: &bytes)
            #expect(codes.map(\.underlying) == [UInt8]("Subject".utf8))
            #expect(bytes == [Byte](utf8: "Subject"))

            let value = try IETF.RFC.`5322`.Header.Value("Hello")
            codes = []
            bytes = []
            IETF.RFC.`5322`.Header.Value.serialize(value, into: &codes)
            IETF.RFC.`5322`.Header.Value.serialize(value, into: &bytes)
            #expect(codes.map(\.underlying) == [UInt8]("Hello".utf8))
            #expect(bytes == [Byte](utf8: "Hello"))

            let local = try IETF.RFC.`5322`.Mailbox.LocalPart("john.doe")
            codes = []
            bytes = []
            IETF.RFC.`5322`.Mailbox.LocalPart.serialize(local, into: &codes)
            IETF.RFC.`5322`.Mailbox.LocalPart.serialize(local, into: &bytes)
            #expect(codes.map(\.underlying) == [UInt8]("john.doe".utf8))
            #expect(bytes == [Byte](utf8: "john.doe"))
        }
    }
#endif
