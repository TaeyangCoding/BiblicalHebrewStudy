extension VocabularyWord {
    // Pointed forms follow the public-domain Westminster Leningrad Codex.
    // Text checked against the Open Scriptures Hebrew Bible (https://github.com/openscriptures/morphhb).
    // The verse references identify attested forms. Korean glosses are written for these lessons.
    static let starterWords: [VocabularyWord] = [
        .init(id: "eretz", hebrew: "אֶרֶץ", meaning: "땅", chapter: 1), // Gen 1:10
        .init(id: "melekh", hebrew: "מֶלֶךְ", meaning: "왕", chapter: 1), // Gen 14:1
        .init(id: "ben", hebrew: "בֵּן", meaning: "아들", chapter: 1), // Gen 4:25
        .init(id: "derekh", hebrew: "דֶּרֶךְ", meaning: "길, 여정", chapter: 1), // Exod 3:18
        .init(id: "malakh", hebrew: "מַלְאַךְ", meaning: "사자, 전령", chapter: 1), // Exod 3:2

        .init(id: "or", hebrew: "אוֹר", meaning: "빛", chapter: 2), // Gen 1:3
        .init(id: "mayim", hebrew: "מַיִם", meaning: "물", chapter: 2), // Gen 1:6
        .init(id: "ruach", hebrew: "רוּחַ", meaning: "바람", chapter: 2), // Ps 1:4
        .init(id: "kodesh", hebrew: "קֹדֶשׁ", meaning: "거룩함", chapter: 2), // Exod 3:5
        .init(id: "sur", hebrew: "סוּר", meaning: "물러서라", chapter: 2), // Ps 34:15

        .init(id: "yom", hebrew: "יוֹם", meaning: "날, 낮", chapter: 3), // Gen 1:5
        .init(id: "shalom", hebrew: "שָׁלוֹם", meaning: "평안, 평화", chapter: 3), // Gen 43:23
        .init(id: "laylah", hebrew: "לָיְלָה", meaning: "밤", chapter: 3), // Gen 1:5
        .init(id: "mizmor", hebrew: "מִזְמוֹר", meaning: "노래, 시편", chapter: 3), // Ps 23:1
        .init(id: "ra", hebrew: "רָע", meaning: "악, 해로운 일", chapter: 3), // Ps 23:4

        .init(id: "yamim", hebrew: "יַמִּים", meaning: "바다들", chapter: 4), // Gen 1:10
        .init(id: "melakhim", hebrew: "מְלָכִים", meaning: "왕들", chapter: 4), // Gen 14:9
        .init(id: "yadayim", hebrew: "יָדַיִם", meaning: "두 손", chapter: 4), // Prov 6:10
        .init(id: "banim", hebrew: "בָּנִים", meaning: "아들들", chapter: 4), // Gen 5:4
        .init(id: "banot", hebrew: "בָּנוֹת", meaning: "딸들", chapter: 4), // Exod 2:16

        .init(id: "haor", hebrew: "הָאוֹר", meaning: "그 빛", chapter: 5), // Gen 1:4
        .init(id: "uvein", hebrew: "וּבֵין", meaning: "그리고 ~ 사이에", chapter: 5), // Gen 1:4
        .init(id: "hashamayim", hebrew: "הַשָּׁמַיִם", meaning: "그 하늘", chapter: 5), // Gen 1:1
        .init(id: "vehasene", hebrew: "וְהַסְּנֶה", meaning: "그리고 그 떨기나무는", chapter: 5), // Exod 3:2
        .init(id: "uvkhol", hebrew: "וּבְכָל", meaning: "그리고 모든 ~에", chapter: 5), // Deut 6:5

        .init(id: "laor", hebrew: "לָאוֹר", meaning: "빛에게, 빛에", chapter: 6), // Gen 1:5
        .init(id: "bein", hebrew: "בֵּין", meaning: "~ 사이에", chapter: 6), // Gen 1:4
        .init(id: "et", hebrew: "אֵת", meaning: "한정된 직접목적어를 표시하는 말", chapter: 6), // Gen 1:1
        .init(id: "bayabasha", hebrew: "בַיַּבָּשָׁה", meaning: "마른 땅 위로", chapter: 6), // Exod 14:29
        .init(id: "begei", hebrew: "בְּגֵיא", meaning: "~의 골짜기에서", chapter: 6), // Ps 23:4

        .init(id: "tov", hebrew: "טוֹב", meaning: "좋은", chapter: 7), // Gen 1:4
        .init(id: "gadol", hebrew: "גָּדוֹל", meaning: "큰", chapter: 7), // Gen 12:2
        .init(id: "hakaton", hebrew: "הַקָּטֹן", meaning: "작은 (정관사가 붙은 형태)", chapter: 7), // Gen 1:16
        .init(id: "hagadol", hebrew: "הַגָּדוֹל", meaning: "큰 (정관사가 붙은 형태)", chapter: 7), // Deut 1:19
        .init(id: "tova", hebrew: "טוֹבָה", meaning: "좋은 (여성 단수)", chapter: 7), // Deut 1:25

        .init(id: "mi", hebrew: "מִי", meaning: "누구", chapter: 8), // Gen 27:18
        .init(id: "atah", hebrew: "אַתָּה", meaning: "너 (남성 단수)", chapter: 8), // Gen 27:18
        .init(id: "hazeh", hebrew: "הַזֶּה", meaning: "이 (남성 단수 지시형)", chapter: 8), // Gen 28:17
        .init(id: "hazot", hebrew: "הַזֹּאת", meaning: "이 (여성 단수 지시형)", chapter: 8), // Deut 4:8
        .init(id: "anokhi", hebrew: "אָנֹכִי", meaning: "나", chapter: 8), // Deut 4:8

        .init(id: "binkha", hebrew: "בִּנְךָ", meaning: "네 아들", chapter: 9), // Gen 22:2
        .init(id: "lekha", hebrew: "לְךָ", meaning: "네게", chapter: 9), // Gen 3:11
        .init(id: "oto", hebrew: "אֹתוֹ", meaning: "그를", chapter: 9), // Gen 37:24
        .init(id: "ito", hebrew: "אִתּוֹ", meaning: "그와 함께", chapter: 9), // Gen 22:3
        .init(id: "roi", hebrew: "רֹעִי", meaning: "나의 목자", chapter: 9), // Ps 23:1

        .init(id: "penei", hebrew: "פְּנֵי", meaning: "~의 표면", chapter: 10), // Gen 1:2
        .init(id: "beit", hebrew: "בֵּית", meaning: "~의 집", chapter: 10), // Gen 28:17
        .init(id: "reshit", hebrew: "רֵאשִׁית", meaning: "~의 시작", chapter: 10), // Ps 111:10
        .init(id: "admat", hebrew: "אַדְמַת", meaning: "~의 땅", chapter: 10), // Exod 3:5
        .init(id: "yemei", hebrew: "יְמֵי", meaning: "~의 날들", chapter: 10), // Gen 5:4

        .init(id: "echad", hebrew: "אֶחָד", meaning: "하나", chapter: 11), // Gen 1:5
        .init(id: "shenei", hebrew: "שְׁנֵי", meaning: "둘 (남성 연계형)", chapter: 11), // Gen 1:16
        .init(id: "hashevii", hebrew: "הַשְּׁבִיעִי", meaning: "일곱째", chapter: 11), // Gen 2:2
        .init(id: "shivat", hebrew: "שִׁבְעַת", meaning: "일곱 (남성 명사 앞의 연계형)", chapter: 11), // Exod 12:15
        .init(id: "harishon", hebrew: "הָרִאשׁוֹן", meaning: "첫째 (정관사가 붙은 형태)", chapter: 11), // Exod 12:15

        .init(id: "bara", hebrew: "בָּרָא", meaning: "그가 창조했다", chapter: 12), // Gen 1:1
        .init(id: "qara", hebrew: "קָרָא", meaning: "그가 불렀다, 이름을 붙였다", chapter: 12), // Gen 1:5
        .init(id: "shamati", hebrew: "שָׁמַעְתִּי", meaning: "내가 들었다", chapter: 12), // Gen 3:10
        .init(id: "vayigdal", hebrew: "וַיִּגְדַּל", meaning: "그리고 그가 자랐다", chapter: 12), // Gen 21:8
        .init(id: "vaagadela", hebrew: "וַאֲגַדְּלָה", meaning: "그리고 내가 크게 하겠다", chapter: 12) // Gen 12:2
    ]

    // Learner-oriented reading aids based on the pointed forms above.
    // These use an Israeli-style classroom convention without vowel length,
    // stress, or reconstructed historical contrasts. kh marks ח and soft כ,
    // ts marks צ, and an apostrophe marks an internal break when helpful.
    static let studyPronunciations: [String: String] = [
        "eretz": "erets",
        "melekh": "melekh",
        "ben": "ben",
        "or": "or",
        "mayim": "mayim",
        "ruach": "ruakh",
        "yom": "yom",
        "shalom": "shalom",
        "laylah": "layla",
        "yamim": "yamim",
        "melakhim": "melakhim",
        "yadayim": "yadayim",
        "haor": "ha'or",
        "uvein": "uvein",
        "hashamayim": "hashamayim",
        "laor": "la'or",
        "bein": "bein",
        "et": "et",
        "tov": "tov",
        "gadol": "gadol",
        "hakaton": "hakaton",
        "mi": "mi",
        "atah": "ata",
        "hazeh": "haze",
        "binkha": "binkha",
        "lekha": "lekha",
        "oto": "oto",
        "ito": "ito",
        "penei": "penei",
        "beit": "beit",
        "reshit": "reshit",
        "echad": "ekhad",
        "shenei": "shenei",
        "hashevii": "hashevi'i",
        "derekh": "derekh",
        "malakh": "mal'akh",
        "kodesh": "kodesh",
        "sur": "sur",
        "mizmor": "mizmor",
        "ra": "ra",
        "banim": "banim",
        "banot": "banot",
        "vehasene": "vehasene",
        "uvkhol": "uvkhol",
        "bayabasha": "bayabasha",
        "begei": "begei",
        "hagadol": "hagadol",
        "tova": "tova",
        "hazot": "hazot",
        "anokhi": "anokhi",
        "roi": "ro'i",
        "admat": "admat",
        "yemei": "yemei",
        "shivat": "shiv'at",
        "harishon": "harishon",
        "bara": "bara",
        "qara": "kara",
        "shamati": "shamati",
        "vayigdal": "vayigdal",
        "vaagadela": "va'agadela"
    ]

    // Hangul reading aids approximate the classroom sounds for Korean learners.
    // The Hebrew influence on consonants and stress may not fit Korean spelling.
    static let studyHangulPronunciations: [String: String] = [
        "eretz": "에레츠",
        "melekh": "멜레흐",
        "ben": "벤",
        "or": "오르",
        "mayim": "마임",
        "ruach": "루아흐",
        "yom": "욤",
        "shalom": "샬롬",
        "laylah": "라일라",
        "yamim": "야밈",
        "melakhim": "멜라힘",
        "yadayim": "야다임",
        "haor": "하오르",
        "uvein": "우베인",
        "hashamayim": "하샤마임",
        "laor": "라오르",
        "bein": "베인",
        "et": "에트",
        "tov": "토브",
        "gadol": "가돌",
        "hakaton": "하카톤",
        "mi": "미",
        "atah": "아타",
        "hazeh": "하제",
        "binkha": "빈하",
        "lekha": "레하",
        "oto": "오토",
        "ito": "이토",
        "penei": "페네이",
        "beit": "베이트",
        "reshit": "레쉬트",
        "echad": "에하드",
        "shenei": "셰네이",
        "hashevii": "하셰비이",
        "derekh": "데레흐",
        "malakh": "말아흐",
        "kodesh": "코데쉬",
        "sur": "수르",
        "mizmor": "미즈모르",
        "ra": "라",
        "banim": "바님",
        "banot": "바노트",
        "vehasene": "베하세네",
        "uvkhol": "우브홀",
        "bayabasha": "바야바샤",
        "begei": "베게이",
        "hagadol": "하가돌",
        "tova": "토바",
        "hazot": "하조트",
        "anokhi": "아노히",
        "roi": "로이",
        "admat": "아드마트",
        "yemei": "예메이",
        "shivat": "쉬브아트",
        "harishon": "하리숀",
        "bara": "바라",
        "qara": "카라",
        "shamati": "샤마티",
        "vayigdal": "바이그달",
        "vaagadela": "바아가델라"
    ]
}
