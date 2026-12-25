import Byte
import Cursor

extension IETF.RFC.`5322`.Message.Received {

    static func read(_ input: inout ArraySlice<Byte>) throws(IETF.RFC.`5322`.Message.Raw.Error) -> Self {
        var tokens: [Token] = []
        while true {
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            } catch {
                throw .unreadable(.received)
            }
            guard let next = input.first?.bitPattern, next != 0x3B else { break }
            tokens.append(try Self.token(&input, next: next))
        }
        guard IETF.RFC.`5322`.Token.take(0x3B, from: &input) else {
            return Self(read: tokens, date: nil)
        }
        do throws(IETF.RFC.`5322`.DateTime.Error) {
            let date = try IETF.RFC.`5322`.DateTime(ascii: input)
            input = []
            return Self(read: tokens, date: date)
        } catch {
            throw .unreadable(.received)
        }
    }

    private static func token(
        _ input: inout ArraySlice<Byte>,
        next: UInt8
    ) throws(IETF.RFC.`5322`.Message.Raw.Error) -> Token {
        if next == 0x3C {
            do throws(IETF.RFC.`5322`.Mailbox.Error) {
                let mailbox = try IETF.RFC.`5322`.Mailbox.read(&input)
                return .angle(localPart: mailbox.localPart, domain: mailbox.domain)
            } catch {
                throw .unreadable(.received)
            }
        }
        let start = input
        if let address = Self.address(&input) { return address }
        input = start
        if next != 0x5B {
            do throws(IETF.RFC.`5322`.Token.Error) {
                if let word = try IETF.RFC.`5322`.Word.read(&input) {
                    guard case .atom = word, input.first?.bitPattern == 0x2E else { return .word(word) }
                }
            } catch {
                throw .unreadable(.received)
            }
            input = start
        }
        do throws(IETF.RFC.`5322`.Domain.Error) {
            return .domain(try IETF.RFC.`5322`.Domain.read(&input))
        } catch {
            throw .unreadable(.received)
        }
    }

    private static func address(_ input: inout ArraySlice<Byte>) -> Token? {
        do throws(IETF.RFC.`5322`.Mailbox.LocalPart.Error) {
            let localPart = try IETF.RFC.`5322`.Mailbox.LocalPart.read(&input)
            guard IETF.RFC.`5322`.Token.take(0x40, from: &input) else { return nil }
            do throws(IETF.RFC.`5322`.Domain.Error) {
                return .address(localPart: localPart, domain: try IETF.RFC.`5322`.Domain.read(&input))
            } catch {
                return nil
            }
        } catch {
            return nil
        }
    }
}
