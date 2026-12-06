import XCTest
@testable import VerbaMac

/// The parsers build their NSRegularExpressions once with `try!`; these tests
/// run each one so a bad pattern fails here instead of crashing the app.
final class StaticRegexTests: XCTestCase {
    func testMorpheusOutputParserReadsNLLines() {
        let stdout = """
        cactus
        <NL>N cactus  masc nom sg\t\t\tus_i</NL>
        <NL>N a)nqrw/pou,a)/nqrwpos  masc gen sg\t\t\tos_ou</NL>
        """
        let analyses = MorpheusOutputParser.parse(stdout: stdout, language: .latin, surfaceForm: "cactus")
        XCTAssertEqual(analyses.count, 2)
        XCTAssertTrue(analyses[0].morphology.contains("nom sg"), analyses[0].morphology)
    }

    func testGenderRefinerReplacesMorpheusGender() {
        let out = GenderRefiner.refineGreekMorphology("masc/fem gen sg", lsjGender: "ὁ")
        XCTAssertFalse(out.contains("masc/fem"), out)
    }
}
