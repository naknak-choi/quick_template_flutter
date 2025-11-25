# Flutter LLM 상호작용 템플릿

Flutter 앱과 Python 백엔드를 사용하여 Ollama 로컬 LLM과 상호작용할 수 있는 Docker 기반 템플릿입니다.

## 프로젝트 구조

```
.
├── lib/
│   ├── main.dart              # Flutter 메인 앱
│   └── services/
│       └── api_service.dart   # 백엔드 API 통신 서비스
├── backend/
│   ├── main.py                # FastAPI 백엔드 서버
│   └── requirements.txt       # Python 의존성
├── Dockerfile.flutter         # Flutter 앱 Dockerfile
├── Dockerfile.backend         # 백엔드 서버 Dockerfile
├── docker-compose.yml         # Docker Compose 설정
├── scripts/
│   └── init-ollama.sh        # Ollama 초기화 스크립트 (모델 자동 다운로드)
├── web/                      # `flutter create .` 실행 시 생성되는 웹 자산
└── pubspec.yaml              # Flutter 의존성
```

## 사전 요구사항

- Docker 및 Docker Compose 설치
- 최소 8GB RAM (Ollama 모델 실행을 위해)

## 사용 방법

### 1. 프로젝트 클론 및 이동

```bash
cd quick_template_flutter
```

### 2. Flutter 플랫폼 초기화 (최초 1회)

로컬에서 Flutter를 직접 실행하거나 플랫폼 자산을 저장소에 포함하려면 아래 명령으로 기본 구조를 생성하세요:

```bash
flutter create . --platforms web
```

여러 플랫폼을 한 번에 생성하려면 `--platforms web,android,ios`처럼 쉼표로 구분해 입력하면 됩니다.

> 이미 `web/`, `android/`, `ios/` 등이 존재한다면 건너뛰어도 됩니다.

### 3. Docker Compose로 모든 서비스 실행

**Windows PowerShell에서:**
```powershell
docker-compose up --build
```

**또는 백그라운드에서 실행하려면:**
```powershell
docker-compose up -d --build
```

이 명령은 다음 서비스들을 시작합니다:
- **Ollama**: 로컬 LLM 서버 (포트 11434) - 모델 자동 다운로드 포함
- **Backend**: FastAPI 서버 (포트 8000)
- **Flutter**: 웹 앱 (포트 8080)

> **참고**: Ollama 서비스는 시작 시 `llama2` 모델을 자동으로 다운로드합니다. 
> 모델 다운로드는 처음 실행 시 시간이 걸릴 수 있습니다 (수 GB 크기).

### 4. 모델 변경 (선택사항)

다른 모델을 사용하려면 `docker-compose.yml`의 `OLLAMA_MODEL` 환경 변수를 수정:

```yaml
ollama:
  environment:
    - OLLAMA_MODEL=mistral  # 또는 codellama, llama2:7b 등
```

그리고 컨테이너를 재시작:
```powershell
docker-compose down
docker-compose up --build
```

또는 수동으로 모델을 다운로드하려면:
```powershell
docker exec -it ollama ollama pull mistral
```

### 5. 애플리케이션 접근

브라우저에서 다음 주소로 접근:
- **Flutter 앱**: http://localhost:8080
- **백엔드 API**: http://localhost:8000
- **API 문서**: http://localhost:8000/docs

## 서비스 중지

```bash
docker-compose down
```

데이터 볼륨까지 삭제하려면:
```bash
docker-compose down -v
```

## 문제 해결

### Ollama 모델이 응답하지 않는 경우

1. 모델이 다운로드되었는지 확인:
   ```bash
   docker exec -it ollama ollama list
   ```

2. Ollama 서비스가 정상 실행 중인지 확인:
   ```bash
   docker logs ollama
   ```

3. 백엔드 서버 로그 확인:
   ```bash
   docker logs backend
   ```

### Flutter 앱이 백엔드에 연결되지 않는 경우

Docker 네트워크 내에서는 `backend:8000`으로 접근하지만, 브라우저에서 직접 접근할 때는 CORS 문제가 발생할 수 있습니다. `backend/main.py`의 CORS 설정을 확인하세요.

### 포트 충돌

다른 서비스가 이미 포트를 사용 중인 경우, `docker-compose.yml`에서 포트 매핑을 변경하세요.

## 개발 모드

### Flutter 앱 로컬 개발

```bash
cd /path/to/project
flutter pub get
flutter run -d chrome --web-port=8080
```

이 경우 `lib/services/api_service.dart`의 `baseUrl`을 `http://localhost:8000`으로 변경해야 합니다.

### 백엔드 로컬 개발

```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

## 라이선스

이 프로젝트는 템플릿으로 자유롭게 사용할 수 있습니다.

