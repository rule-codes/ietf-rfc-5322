public import IETF_RFC_1123

extension IETF.RFC.`5322`.Domain {

    @usableFromInline
    package enum Form: Hashable, Sendable {
        case host(IETF.RFC.`1123`.Domain)
        case dotAtom(String)
        case literal(String)
    }
}
