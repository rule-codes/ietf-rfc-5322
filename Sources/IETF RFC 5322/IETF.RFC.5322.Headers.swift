extension IETF.RFC.`5322` {

    public struct Headers: Hashable, Sendable {

        private var fields: [Header]

        public init() {
            self.fields = []
        }
    }
}

extension IETF.RFC.`5322`.Headers: Swift::RandomAccessCollection {

    public var startIndex: Int { fields.startIndex }

    public var endIndex: Int { fields.endIndex }

    public subscript(position: Int) -> IETF.RFC.`5322`.Header {
        get { fields[position] }
        set { fields[position] = newValue }
    }
}

extension IETF.RFC.`5322`.Headers: Swift::MutableCollection {}

extension IETF.RFC.`5322`.Headers: Swift::RangeReplaceableCollection {

    public mutating func replaceSubrange(
        _ subrange: Range<Int>,
        with newElements: some Swift::Collection<IETF.RFC.`5322`.Header>
    ) {
        fields.replaceSubrange(subrange, with: newElements)
    }
}

extension IETF.RFC.`5322`.Headers: ExpressibleByArrayLiteral {

    public init(arrayLiteral elements: IETF.RFC.`5322`.Header...) {
        self.fields = elements
    }
}

extension IETF.RFC.`5322`.Headers: ExpressibleByDictionaryLiteral {

    public init(dictionaryLiteral elements: (IETF.RFC.`5322`.Header.Name, IETF.RFC.`5322`.Header.Value)...) {
        self.fields = elements.map { IETF.RFC.`5322`.Header(name: $0.0, value: $0.1) }
    }
}

extension IETF.RFC.`5322`.Headers {

    public subscript(name: IETF.RFC.`5322`.Header.Name) -> IETF.RFC.`5322`.Header.Value? {
        get {
            first(where: { $0.name == name })?.value
        }
        set {
            removeAll(where: { $0.name == name })
            if let newValue {
                append(IETF.RFC.`5322`.Header(name: name, value: newValue))
            }
        }
    }

    public func all(_ name: IETF.RFC.`5322`.Header.Name) -> Self {
        filter { $0.name == name }
    }

    public func values(for name: IETF.RFC.`5322`.Header.Name) -> [IETF.RFC.`5322`.Header.Value] {
        compactMap { $0.name == name ? $0.value : nil }
    }
}
