extension IETF.RFC.`5322`.Domain {

    @frozen public enum Error: Swift::Error, Hashable {

        case invalid(String)

        case token(IETF.RFC.`5322`.Token.Error)
    }
}
