import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322.Comment Tests` {

    @Test
    func `a comment built from text can be generated`() throws {
        #expect(try IETF.RFC.`5322`.Comment("a (b)").isGenerable)
    }
}
