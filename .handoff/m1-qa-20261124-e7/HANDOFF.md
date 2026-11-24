# 성서 히브리어 12장 화면 검증

2026년 11월 24일. M1의 12장 구현본을 M5 지정 기기에서 격리 검증하기 위한 자료입니다. 기기 사용은 총괄이 조율합니다. 제품 작업 담당은 M1 epoch 7입니다.

## 소스와 M1 확인

- 제품 브랜치 `m1/alphabet-lesson`, 공식 GitHub 커밋 `c181ba5d26aa77e738dff5109cd2010ced507967`.
- 번들 내부 M1 커밋 `36845fcafca8d27451450b9955b1d77462a71a24`. 양쪽 Git 트리 `2504bd48e26064bee3bb6f8b154916f51441a127`.
- `source.bundle`은 673,754바이트이며 SHA-256은 `5eaa71184e914a07264a6f06a5a962c2ae3fc3c88b183e408e2d922274497ac5`입니다. 별도 폴더에 clone한 후 `git fsck --full --no-dangling`과 매니페스트 34개 항목 확인을 통과했습니다. 미커밋·미추적 소스 0개입니다.
- M1 Xcode 27.2(27B52), iOS/시뮬레이터 SDK 27.2. 지정 iPhone 18 Pro UUID는 M1에 없습니다.
- 보존된 검증은 WLC 형태·형태소 5개 대조, 12장 문제 3개 채점과 기록 복원 모델 검증, 단어 5개와 한글·로마자 읽기, 서명 없는 arm64 앱·UI 테스트 타깃 빌드 통과입니다. 이번 점검에서 재빌드하지 않았습니다.

## M5 검증 항목

1. 정확한 소스를 새 작업 폴더에 체크아웃하고 위 트리를 대조합니다. 지정 iPhone 18 Pro(`AF311097-664F-46F3-BFB5-5F203D8EEBDB`)와 iOS 27.2 런타임, 사용자 데이터와 기기 점유 상태를 확인한 후 총괄이 지정한 임대를 사용합니다. 기존 프로젝트·기기·앱 기록을 보존합니다.
2. 테스트용 저장소를 사용해 **문법 → 12장 → 연습 문제 풀기**에 진입합니다. 정답은 화면 순서대로 **2·3·1번**입니다. 결과 3/3, 12장 학습 기록 보존, 13장 준비 중 안내를 확인합니다.
3. **단어 → 모든 장 단어 → 12장 → 단어 카드 시작**에서 5개를 확인합니다. 첫 카드 `בָּרָא`의 **답 보기**에서 ‘창조했다’, ‘바라’, ‘bara’가 표시되고, 채점 뒤 `קָרָא`로 넘어가는지 확인합니다.
4. 밝은 모드와 어두운 모드에서 홈의 **1강 시작/이어서 학습**, 단어 탭의 **단어 카드 시작**, 카드의 **답 보기/기억했어요**를 캡처합니다. 활성 버튼은 초록 바탕과 밝은 글자가 구별돼야 합니다. 내 단어가 없는 테스트 저장소에서 비활성 단어 카드 시작과 보조 버튼도 확인합니다. 원래 기기 외관을 기록하고 점검 뒤 복원합니다.

기존 XCUITest의 빠른 범위는 `StudyFlowTests/testHomeStartsFirstLessonAndContinuesToNextLesson`, `StudyFlowTests/testAvailableAndUpcomingChaptersHaveDifferentDestinations`, `VocabularyFlowTests/testChapterTwelveVocabularyCardsAndReading`입니다. 12장 채점과 재실행 저장의 전체 자동 검증은 `StudyFlowTests/testEveryAvailableChapterCompletesAndPersists`에도 포함되어 있습니다.

```sh
xcodebuild -project BiblicalHebrewStudy.xcodeproj \
  -scheme BiblicalHebrewStudy \
  -destination 'platform=iOS Simulator,id=AF311097-664F-46F3-BFB5-5F203D8EEBDB' \
  -parallel-testing-enabled NO \
  -only-testing:BiblicalHebrewStudyUITests/StudyFlowTests/testHomeStartsFirstLessonAndContinuesToNextLesson \
  -only-testing:BiblicalHebrewStudyUITests/StudyFlowTests/testAvailableAndUpcomingChaptersHaveDifferentDestinations \
  -only-testing:BiblicalHebrewStudyUITests/VocabularyFlowTests/testChapterTwelveVocabularyCardsAndReading \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=YES CODE_SIGNING_ALLOWED=NO test
```

총괄 확인에 필요한 결과는 실제 커밋·기기 UUID·시험 결과·밝은/어두운 캡처·발견된 결함입니다. 제품 소스 수정은 M1 담당이 이어갑니다. 출시와 TestFlight는 보류 상태입니다.
