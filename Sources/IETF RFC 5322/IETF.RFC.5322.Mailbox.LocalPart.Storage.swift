import ASCII
public import Byte
import INCITS_4

extension IETF.RFC.`5322`.Mailbox.LocalPart {
    @usableFromInline package enum Storage: Hashable, Sendable {
        case dotAtom([Byte])
        case quoted([Byte])
    }
}
