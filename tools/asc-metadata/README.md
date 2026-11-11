# App Store Connect — 메타데이터 업로드 (AI Frame Fix)

문구 파일을 수정한 뒤 스크립트로 App Store Connect에 반영합니다.

## 파일 (업로드되는 필드)

### `listings.mjs`

로케일별 스토어 문구. `description` / `promotionalText`는 백틱(\`...\`) 멀티라인 문자열로 쓰면 개행이 그대로 보입니다.

| 키 | App Store |
|---------|-----------|
| `name` | 앱 정보 현지화 — 이름 (최대 30자) |
| `subtitle` | 앱 정보 현지화 — 부제 (최대 30자) |
| `description` | 버전 — 설명 (최대 4000자) |
| `keywords` | 버전 — 키워드 (최대 100자) |
| `promotionalText` | 버전 — 홍보용 텍스트 (최대 170자) |

로케일: `ko` · `en-US` · `ja` · `zh-Hans`

### `whats-new.json`

| JSON 값 | App Store |
|---------|-----------|
| 로케일 문자열 | 버전 — 새로운 기능 (What’s New) |

## 1회 설정

```bash
cd client/tools/asc-metadata
cp .env.example .env
# ASC_ISSUER_ID=... 만 입력 (이미 .env에 있으면 생략)
```

AuthKey 기본:

`/Users/smart/Projects/auth/fastlaneAuthKeys/AuthKey_7FN57R567Z.p8`

Bundle ID 기본: `com.smartcompany.aiFrameFix`

## 사용

```bash
cd client/tools/asc-metadata

./update-metadata.sh --dry-run
./update-metadata.sh

./update-whats-new.sh
./update-metadata.sh --only promotionalText
./update-metadata.sh --only name,subtitle
./update-metadata.sh --version 1.0.0
```

## 주의

- Connect에 없는 로케일(`ko` / `ja` / `zh-Hans` 등)은 스크립트가 **자동 생성**을 시도합니다.
- 설명/키워드/What’s New는 버전이 **편집 가능**할 때 갱신됩니다. 라이브(`READY_FOR_SALE`)만 있으면 새 버전을 만든 뒤 `--version x.y.z`로 올려 주세요.
- 홍보용 텍스트는 라이브 중에도 되는 경우가 많습니다.
- Node 18+ 필요.
- 백틱 문자열 안에 `` ` `` 또는 `${` 가 있으면 이스케이프하세요.
