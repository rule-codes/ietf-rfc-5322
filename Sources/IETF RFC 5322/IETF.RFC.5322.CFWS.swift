public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct CFWS: Hashable, Sendable {

        public let comments: [Comment]
    }
}

extension IETF.RFC.`5322`.CFWS {

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        let start = input.checkpoint
        var comments: [IETF.RFC.`5322`.Comment] = []
        var found = false
        while true {
            if IETF.RFC.`5322`.Whitespace.Folding.read(&input) != nil {
                found = true
                continue
            }
            do throws(IETF.RFC.`5322`.Token.Error) {
                guard let comment = try IETF.RFC.`5322`.Comment.read(&input) else { break }
                comments.append(comment)
                found = true
            } catch {
                input.seek(to: start)
                throw error
            }
        }
        return found ? Self(comments: comments) : nil
    }
}
