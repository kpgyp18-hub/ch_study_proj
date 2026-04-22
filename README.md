# ch_study_proj

중국어 학습 플랫폼 모노레포입니다.

## Service Layout
- Frontend (Flutter): repository root
- Backend (API): `backend/`
- ML Server (Inference): `ml-server/`
- Shared contracts: `shared/`
- Infra configs: `infra/`
- Architecture notes: `docs/ARCHITECTURE.md`

## Quick Start

Frontend:
```bash
./flutter/bin/flutter run -d chrome --web-port 5050
```

Backend:
```bash
cd backend
# Python 3.10 uvicorn 사용 (의존성이 3.10에 설치됨)
C:/Users/smhrd/AppData/Local/Programs/Python/Python310/Scripts/uvicorn.exe app.main:app --reload --port 8000
```

ML Server:
```bash
cd ml-server
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8100
```

---

## 구현 현황

### Flutter (Frontend)

#### Core
| 파일 | 설명 |
|------|------|
| `core/config/app_config.dart` | 멀티 환경 설정 (dev/staging/prod), `apiBaseUrl` + `mlBaseUrl` |
| `core/theme/app_theme.dart` | 딥 레드 + 골드 Material3 테마, `AppColors` 상수 |
| `core/state/user_session.dart` | 인증 상태 관리 (`flutter_secure_storage`) |
| `core/network/study_api.dart` | 로그인/회원가입/진도 API |
| `core/network/health_api.dart` | 백엔드 헬스체크 |
| `core/network/pronunciation_api.dart` | ML 서버 발음 분석 API (multipart 업로드) |

#### Features
| 화면 | 경로 | 설명 |
|------|------|------|
| `HomePage` | `/` | 그라디언트 헤더, 카드 메뉴 (단어장/발음연습/진도/로그인/회원가입), 백엔드 연결 확인 |
| `LoginPage` | `/login` | 이메일/비밀번호, 로그인 성공 시 홈 스택 초기화 |
| `SignupPage` | `/signup` | 비밀번호 확인 필드, 클라이언트 유효성 검사 |
| `VocabularyListPage` | `/vocabulary` | HSK1 단어 90개, 플래시카드/퀴즈/발음 진입 (앱바 아이콘) |
| `FlashcardPage` | (push) | 3D 카드 뒤집기, 한자→뜻 확인 |
| `QuizPage` | (push) | 4지선다, A/B/C/D 배지, 정답 피드백, 결과 다이얼로그 |
| `PronunciationPage` | `/pronunciation` | STT(zh-CN) + 오디오 녹음, ML 서버 채점, 점수 시각화 |
| `ProgressPage` | `/progress` | 학습 진도 저장/조회 (JWT 인증) |

#### 데이터
- `assets/data/hsk1_words.json` — HSK1 단어 90개 (한자, 병음, 뜻)

---

### Backend (FastAPI + SQLite)

#### API 목록
| 메서드 | 경로 | 설명 | 인증 |
|--------|------|------|------|
| `GET` | `/health` | 헬스체크 | 불필요 |
| `POST` | `/api/v1/auth/signup` | 회원가입 (bcrypt 해싱) | 불필요 |
| `POST` | `/api/v1/auth/login` | 로그인 (JWT 발급) | 불필요 |
| `POST` | `/api/v1/progress` | 학습 진도 저장/갱신 | JWT |
| `GET` | `/api/v1/progress/me` | 내 진도 조회 | JWT |

#### 보안
- 비밀번호: `bcrypt` 직접 해싱 (passlib 우회 — bcrypt 3.2.2 호환 문제로 직접 사용)
- 인증: `python-jose` JWT (24시간 만료)
- `SECRET_KEY`, `DATABASE_URL` → `backend/.env` 환경변수

#### CORS 허용 Origins
`localhost:5050`, `localhost:7070`, `localhost:8080`, `localhost:9090`

#### 환경 주의사항
- Python 3.10 (`C:/Users/smhrd/AppData/Local/Programs/Python/Python310/`) 환경에서 실행
- `passlib` 제거, `bcrypt==3.2.2` 직접 사용 (bcrypt 4.x와 passlib 1.7.4 충돌)

---

### ML Server (FastAPI)

#### API 목록
| 메서드 | 경로 | 설명 |
|--------|------|------|
| `GET` | `/health` | 헬스체크 |
| `POST` | `/api/v1/inference` | 범용 추론 (스텁) |
| `POST` | `/api/v1/pronunciation/analyze` | 발음 채점 |

#### 발음 채점 파이프라인 (`/api/v1/pronunciation/analyze`)
```
입력: audio (multipart) + hanzi + recognized_text
  ↓
① PyAV로 WebM/Opus 오디오 로드 (시스템 ffmpeg 불필요)
② librosa → MFCC + Delta 특징 추출
③ gTTS로 기준 발음 생성 (zh-cn, 결과 캐시)
④ librosa.sequence.dtw → 음향 유사도 (60%)
⑤ difflib.SequenceMatcher → 텍스트 일치도 (40%)
  ↓
출력: acoustic_score, text_score, combined_score, feedback
```

#### 채점 가중치
- 음향 유사도 (MFCC + DTW): **60%**
- 텍스트 일치도 (STT 결과): **40%**

---

## 환경 변수

### Frontend (`.env.dev`)
```
APP_NAME=Chinese Study DEV
API_BASE_URL=http://127.0.0.1:8000
ML_BASE_URL=http://127.0.0.1:8100
```

### Backend (`backend/.env`)
```
SECRET_KEY=dev-secret-key-change-me-in-production
DATABASE_URL=sqlite:///./ch_study.db
```

---

## 다음 작업 후보
- [ ] 퀴즈 점수 → Backend Progress API 자동 저장
- [ ] 발음 연습 Native(Android/iOS) 오디오 파일 읽기 지원
- [ ] 공통 위젯 추출 (`ProgressAppBar`, `NavigationButtonPair`)
- [ ] HSK2 단어 데이터 추가
- [ ] 상태관리 라이브러리 도입 (Riverpod)
- [ ] go_router 마이그레이션
