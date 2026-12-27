extension IETF.RFC.`5322`.DateTime.Components {
    @frozen public enum Error: Swift::Error, Equatable {
        case yearOutOfRange(Int)
        case monthOutOfRange(Int)
        case dayOutOfRange(Int, month: Int, year: Int)
        case hourOutOfRange(Int)
        case minuteOutOfRange(Int)
        case secondOutOfRange(Int)
        case weekdayOutOfRange(Int)
    }
}

extension IETF.RFC.`5322`.DateTime.Components.Error: Swift.Hashable {}
