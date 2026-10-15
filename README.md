# Project04 - 자동차 부품 B2B Open Market

1·2차 벤더 화면분리 구매자/공급자 거래 플랫폼 (Project04)

- Project04/: JSP 화면, DB 초기화 스크립트(DB/)
- docs/: 설계·계획·보고 문서

## 환경 설정 (.env)

비밀 값(DB 비밀번호, Naver API 키, DeliveryAPI 키)은 소스에 두지 않고 `.env`에서 읽습니다.

1. `.env.example`을 `.env`로 복사하고 값을 채웁니다.
2. 실행 중인 Tomcat의 웹앱 `WEB-INF/` 폴더에 `.env`를 둡니다. (예: `ROOT/WEB-INF/.env`)
   - 같은 이름의 환경 변수가 있으면 환경 변수가 우선합니다.
3. `.env`는 `.gitignore`에 등록되어 Git에 올라가지 않습니다.

`Project04/env.jsp`의 `envGet()`이 값을 읽고, `db.jsp`(DB 연결)와 `init.jsp`(DB 생성), `receivingDetail.jsp`·`shipmentDetail.jsp`(배송 추적)에서 사용합니다.
지오코딩 호출은 브라우저가 아니라 서버 프록시(`apiAction=geocode`)를 거치므로, Naver 시크릿 키가 브라우저에 노출되지 않습니다.
