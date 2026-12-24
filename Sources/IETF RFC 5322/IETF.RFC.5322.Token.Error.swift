public import Byte

extension IETF.RFC.`5322`.Token {

    @frozen public enum Error: Swift::Error, Hashable {

        case unterminatedComment

        case unterminatedQuotedString

        case invalidCharacter(Byte)

        case notGenerable(String)
    }
}
