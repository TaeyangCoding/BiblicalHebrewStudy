extension VocabularyWord {
    // Pointed forms follow the public-domain Westminster Leningrad Codex.
    // Text checked against the Open Scriptures Hebrew Bible (https://github.com/openscriptures/morphhb).
    // The verse references identify attested forms. Korean glosses are written for these lessons.
    static let starterWords: [VocabularyWord] = [
        .init(id: "eretz", hebrew: "אֶרֶץ", meaning: "땅", chapter: 1), // Gen 1:10
        .init(id: "melekh", hebrew: "מֶלֶךְ", meaning: "왕", chapter: 1), // Gen 14:1
        .init(id: "ben", hebrew: "בֵּן", meaning: "아들", chapter: 1), // Gen 4:25

        .init(id: "or", hebrew: "אוֹר", meaning: "빛", chapter: 2), // Gen 1:3
        .init(id: "mayim", hebrew: "מַיִם", meaning: "물", chapter: 2), // Gen 1:6
        .init(id: "ruach", hebrew: "רוּחַ", meaning: "바람", chapter: 2), // Ps 1:4

        .init(id: "yom", hebrew: "יוֹם", meaning: "날, 낮", chapter: 3), // Gen 1:5
        .init(id: "shalom", hebrew: "שָׁלוֹם", meaning: "평안, 평화", chapter: 3), // Gen 43:23
        .init(id: "laylah", hebrew: "לָיְלָה", meaning: "밤", chapter: 3), // Gen 1:5

        .init(id: "yamim", hebrew: "יַמִּים", meaning: "바다들", chapter: 4), // Gen 1:10
        .init(id: "melakhim", hebrew: "מְלָכִים", meaning: "왕들", chapter: 4), // Gen 14:9
        .init(id: "yadayim", hebrew: "יָדַיִם", meaning: "두 손", chapter: 4), // Prov 6:10

        .init(id: "haor", hebrew: "הָאוֹר", meaning: "그 빛", chapter: 5), // Gen 1:4
        .init(id: "uvein", hebrew: "וּבֵין", meaning: "그리고 ~ 사이에", chapter: 5), // Gen 1:4
        .init(id: "hashamayim", hebrew: "הַשָּׁמַיִם", meaning: "그 하늘", chapter: 5), // Gen 1:1

        .init(id: "laor", hebrew: "לָאוֹר", meaning: "빛에게, 빛에", chapter: 6), // Gen 1:5
        .init(id: "bein", hebrew: "בֵּין", meaning: "~ 사이에", chapter: 6), // Gen 1:4
        .init(id: "et", hebrew: "אֵת", meaning: "한정된 직접목적어를 표시하는 말", chapter: 6), // Gen 1:1

        .init(id: "tov", hebrew: "טוֹב", meaning: "좋은", chapter: 7), // Gen 1:4
        .init(id: "gadol", hebrew: "גָּדוֹל", meaning: "큰", chapter: 7), // Gen 12:2
        .init(id: "hakaton", hebrew: "הַקָּטֹן", meaning: "작은 (정관사가 붙은 형태)", chapter: 7), // Gen 1:16

        .init(id: "mi", hebrew: "מִי", meaning: "누구", chapter: 8), // Gen 27:18
        .init(id: "atah", hebrew: "אַתָּה", meaning: "너 (남성 단수)", chapter: 8), // Gen 27:18
        .init(id: "hazeh", hebrew: "הַזֶּה", meaning: "이 (남성 단수 지시형)", chapter: 8), // Gen 28:17

        .init(id: "binkha", hebrew: "בִּנְךָ", meaning: "네 아들", chapter: 9), // Gen 22:2
        .init(id: "lekha", hebrew: "לְךָ", meaning: "네게", chapter: 9), // Gen 3:11
        .init(id: "oto", hebrew: "אֹתוֹ", meaning: "그를", chapter: 9), // Gen 37:24
        .init(id: "ito", hebrew: "אִתּוֹ", meaning: "그와 함께", chapter: 9), // Gen 22:3

        .init(id: "penei", hebrew: "פְּנֵי", meaning: "~의 표면", chapter: 10), // Gen 1:2
        .init(id: "beit", hebrew: "בֵּית", meaning: "~의 집", chapter: 10), // Gen 28:17
        .init(id: "reshit", hebrew: "רֵאשִׁית", meaning: "~의 시작", chapter: 10), // Ps 111:10

        .init(id: "echad", hebrew: "אֶחָד", meaning: "하나", chapter: 11), // Gen 1:5
        .init(id: "shenei", hebrew: "שְׁנֵי", meaning: "둘 (남성 연계형)", chapter: 11), // Gen 1:16
        .init(id: "hashevii", hebrew: "הַשְּׁבִיעִי", meaning: "일곱째", chapter: 11) // Gen 2:2
    ]
}
