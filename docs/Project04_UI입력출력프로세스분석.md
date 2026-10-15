# 자동차 부품 B2B Open Market - UI 입력-프로세스-출력 분석

**작성일**: 2026-10-06 (최종 업데이트)
**목적**: 자동차 부품 B2B Open Market 프로젝트의 UI 입력, 프로세스, 출력 요소 및 데이터베이스 테이블 관계 분석

---

## 1. 인증 관리 UI

### 1.1 login.jsp - 로그인

| 항목 | 내용 |
|------|------|
| **입력** | user_id (VARCHAR), password (VARCHAR) |
| **프로세스** | 1. users 테이블에서 user_id 조회<br>2. 비밀번호 검증 (bcrypt 해싱)<br>3. 세션 생성 (user_id, role, company_id)<br>4. KPI 조회 (실시간 대시보드 데이터) |
| **출력** | 세션 정보, 로그인 성공/실패 메시지, KPI 위젯 표시 |
| **관련 테이블** | users |
| **관계** | - (단일 테이블 조회) |

---

### 1.2 signup.jsp - 회원가입

| 항목 | 내용 |
|------|------|
| **입력** | user_id, password, user_name, email, company_name, biz_no, role (admin/vendor/scm) |
| **프로세스** | 1. 입력값 검증<br>2. role에 따른 승인 프로세스 설정 (이중/삼중 승인)<br>3. users 테이블 INSERT (status='PENDING')<br>4. vendors 테이블 INSERT (신규 협력사 경우)<br>5. 승인 대기 알림 |
| **출력** | 가입 완료 메시지, 승인 대기 상태, 가입 확인 이메일 |
| **관련 테이블** | users, vendors |
| **관계** | users (N) : vendors (1) - company_id 외래키 |

---

## 2. 발주 관리 UI

### 2.1 bidReg.jsp - 발주 등록

| 항목 | 내용 |
|------|------|
| **입력** | title, budget, deadline, part_name (자동완성), quantity, material, spec, files (다중 이미지, 최대 5MB) |
| **프로세스** | 1. 권한 검사 (Admin만 접근)<br>2. 부품명 입력 시 parts_db LIKE/FULLTEXT 검색 (AJAX)<br>3. 부품정보 자동 채우기<br>4. 이미지 파일 검증 및 BLOB 변환<br>5. bids 테이블 INSERT (status='OPEN')<br>6. bid_images 테이블 INSERT (다중) |
| **출력** | 발주 ID, 생성 일시, 성공 메시지, bidList.jsp 리다이렉트 |
| **관련 테이블** | bids, bid_images, parts_db, users |
| **관계** | bids (1) : bid_images (N)<br>bids (N) : parts_db (부품 검색)<br>users → bids (creator_id 외래키, 1:N) |

---

### 2.2 bidList.jsp - 발주 목록 조회

| 항목 | 내용 |
|------|------|
| **입력** | 필터 (상태), 검색어, 정렬 (최신순/예산순) |
| **프로세스** | 1. 권한 검사 (역할별로 표시 범위 다름)<br>2. bids 테이블 조회 (WHERE 조건 적용)<br>3. 페이지네이션 (20건/페이지)<br>4. 각 발주별 입찰 건수 조회 (bid_applications COUNT)<br>5. 배송 현황 조회 (deliveries 상태) |
| **출력** | 발주 목록 (발주명, 부품, 수량, 상태, 입찰 건수), 페이지 네이션, 통계 |
| **관련 테이블** | bids, bid_applications, deliveries |
| **관계** | bids (1) : bid_applications (N)<br>bids (1) : deliveries (N) |

---

## 3. 입찰 관리 UI

### 3.1 bidItemReg.jsp - 입찰 신청

| 항목 | 내용 |
|------|------|
| **입력** | bid_id (숨겨진), vendor_id, quote_price, production_capacity, lead_time, moq, transport_cost |
| **프로세스** | 1. 권한 검사 (Vendor만)<br>2. 발주 마감일 확인<br>3. 입력값 검증<br>4. 협력사 과거 데이터 조회 (evaluations)<br>5. 위험도 자동 평가:<br>   - delay_risk = 배송 지연률<br>   - defect_rate = 불량률<br>   - risk_grade = (delay_risk + defect_rate)/2<br>6. 협력사 인증 현황 조회 (bid_certifications)<br>7. bid_applications INSERT<br>8. bid_certifications INSERT |
| **출력** | 입찰 ID, 제출 일시, 위험도 등급 (Low/Medium/High), 성공 메시지 |
| **관련 테이블** | bid_applications, bid_certifications, evaluations, vendors, bids |
| **관계** | bid_applications (N:1) → bids<br>bid_applications (N:1) → vendors<br>bid_certifications (1:1) → bid_applications<br>evaluations (N:1) → vendors |

---

### 3.2 bidApproval.jsp - 입찰 승인

| 항목 | 내용 |
|------|------|
| **입력** | bid_id, 선택한 app_id (협력사), 선택 사유 (체크박스), 상세 설명 (텍스트) |
| **프로세스** | 1. 권한 검사 (SCM만)<br>2. 발주별 모든 입찰 조회 (bid_applications)<br>3. 각 입찰의 협력사 정보 조회 (vendors)<br>4. GA 알고리즘 실행 (선택):<br>   - 최적 협력사 추천 (점수 표시)<br>5. 최종 협력사 선택<br>6. bid_applications 상태 변경 (APPROVED/REJECTED)<br>7. bid_selection_reasons INSERT (선택 사유)<br>8. deliveries AUTO INSERT (배송 생성)<br>9. bids 상태 변경 (CLOSED) |
| **출력** | 승인 결과, 배송 ID, 정산 예정액, 성공 메시지 |
| **관련 테이블** | bid_applications, bid_selection_reasons, deliveries, vendors, evaluations, bids |
| **관계** | bid_applications (1:1) → bid_selection_reasons<br>bid_applications (1:1) → deliveries<br>bid_applications (N:1) → vendors<br>deliveries (N:1) → vendors |

---

## 4. 배송 관리 UI

### 4.1 delivery.jsp - 배송 추적

| 항목 | 내용 |
|------|------|
| **입력** | delivery_id (URL 파라미터), status 업데이트 (Vendor), 위치 정보 |
| **프로세스** | 1. 권한 검사 (자신의 배송만)<br>2. deliveries 테이블 조회<br>3. 협력사/부품 정보 조회 (vendors, parts)<br>4. Naver Maps API 호출:<br>   - 출발지/도착지 좌표 전송<br>   - 경로, 거리, 시간 응답<br>   - API 오류 시: 직선거리 + 예상 시간 계산<br>5. 배송 상태 업데이트 (SCHEDULED → IN_TRANSIT → DELIVERED)<br>6. deliveries 테이블 UPDATE |
| **출력** | Naver Maps 지도, 배송 경로 (거리, 예상시간), 배송 단계별 상태, 현재 위치 표시 |
| **관련 테이블** | deliveries, vendors, parts, settlements (배송완료 시) |
| **관계** | deliveries (N:1) → vendors<br>deliveries (N:1) → parts<br>deliveries (1:1) → settlements |

---

### 4.2 deliveryList.jsp - 배송 목록

| 항목 | 내용 |
|------|------|
| **입력** | 필터 (상태), 협력사, 기간 |
| **프로세스** | 1. 권한 검사 (역할별로 표시 범위 다름)<br>2. deliveries 테이블 조회<br>3. 배송 상태별 COUNT (통계)<br>4. 지연 배송 감지 (예상 도착일 > 현재)<br>5. 협력사 정보 JOIN (vendors) |
| **출력** | 배송 목록 (배송번호, 부품명, 협력사, 상태), 통계 (완료/진행중/지연), 페이지네이션 |
| **관련 테이블** | deliveries, vendors, parts, bids |
| **관계** | deliveries (N:1) → vendors<br>deliveries (N:1) → parts<br>bids → deliveries (배송 기반) |

---

## 5. 협력사 관리 UI

### 5.1 vendorList.jsp - 협력사 목록

| 항목 | 내용 |
|------|------|
| **입력** | 검색어 (협력사명), 정렬 (신용등급/입찰건수) |
| **프로세스** | 1. vendors 테이블 조회<br>2. 각 협력사별 입찰 건수 COUNT (bid_applications)<br>3. 각 협력사별 최신 평가 점수 조회 (evaluations)<br>4. 검색/정렬 적용<br>5. 페이지네이션 |
| **출력** | 협력사 목록 (회사명, 신용등급, 입찰건수, 평가점수, 등급), 페이지네이션 |
| **관련 테이블** | vendors, bid_applications, evaluations |
| **관계** | vendors (1) : bid_applications (N)<br>vendors (1) : evaluations (N) |

---

### 5.2 vendorDetail.jsp - 협력사 상세정보

| 항목 | 내용 |
|------|------|
| **입력** | vendor_id (URL 파라미터) |
| **프로세스** | 1. vendors 테이블 조회 (기본 정보)<br>2. 최신 평가 조회 (evaluations)<br>3. 입찰 이력 조회 (bid_applications - 최근 5건)<br>4. 인증 현황 조회 (bid_certifications)<br>5. 배송 현황 조회 (deliveries - 최근 현황)<br>6. 협력사 사용자 조회 (users - company_id 기반) |
| **출력** | 협력사 정보, 평가 현황, 입찰 이력, 인증서, 배송 실적, 담당자 연락처 |
| **관련 테이블** | vendors, evaluations, bid_applications, bid_certifications, deliveries, users |
| **관계** | vendors (1) : evaluations (N)<br>vendors (1) : bid_applications (N)<br>bid_applications (1) : bid_certifications (N)<br>vendors (1) : deliveries (N)<br>vendors (1) : users (N) |

---

### 5.3 evaluationList.jsp - 협력사 평가 목록

| 항목 | 내용 |
|------|------|
| **입력** | 평가월 (YYYY-MM), 협력사 검색 |
| **프로세스** | 1. evaluations 테이블 조회 (해당 월)<br>2. 자동 계산된 평가 데이터 조회:<br>   - delivery_rate (납기 준수율)<br>   - quality_rate (품질 합격률)<br>   - total_score (종합 점수)<br>   - grade (등급)<br>3. 협력사명 JOIN (vendors)<br>4. 정렬 및 페이지네이션 |
| **출력** | 평가 목록 (협력사명, 납기율, 품질율, 점수, 등급), 통계 |
| **관련 테이블** | evaluations, vendors |
| **관계** | evaluations (N:1) → vendors |

---

### 5.4 evaluation.jsp - 협력사 월간 평가 상세

| 항목 | 내용 |
|------|------|
| **입력** | vendor_id, eval_year (평가월), 추가 항목 (기술력, 의사소통 등 - 선택) |
| **프로세스** | 1. 권한 검사 (SCM만)<br>2. 배송 데이터 집계 (deliveries):<br>   - 월간 배송 건수<br>   - 정시 도착 건수<br>   - delivery_rate = 정시/전체<br>3. 불량률 집계 (bid_applications):<br>   - 월간 납품 부품 수<br>   - 불량 부품 수<br>   - quality_rate = 합격/전체<br>4. 종합 점수 계산:<br>   - total_score = delivery_rate×0.5 + quality_rate×0.5<br>5. 등급 산정 (A+/A/B/C/D/F)<br>6. evaluations INSERT/UPDATE |
| **출력** | 평가 상세 (납기율, 품질율, 기타 항목), 종합 점수, 등급, 저장 결과 |
| **관련 테이블** | evaluations, deliveries, bid_applications, vendors |
| **관계** | evaluations (1:1) → vendors<br>evaluations ← deliveries (배송 기반)<br>evaluations ← bid_applications (납품 기반) |

---

## 6. 시스템 관리 UI

### 6.1 dashboard.jsp - 메인 대시보드

| 항목 | 내용 |
|------|------|
| **입력** | - (페이지 로드 시 자동 조회) |
| **프로세스** | 1. 실시간 KPI 계산:<br>   - 발주 건수: SELECT COUNT FROM bids<br>   - 입찰 건수: SELECT COUNT FROM bid_applications<br>   - 배송 건수: SELECT COUNT FROM deliveries<br>   - 평가 건수: SELECT COUNT FROM evaluations<br>2. OTIF 계산 = 정시배송 / 전체배송<br>3. TCO 절감 = (목표-실제) / 목표<br>4. 협력사 수: SELECT COUNT DISTINCT vendor_id<br>5. 오차율 계산<br>6. 미읽은 공지 조회 (notice_reads)<br>7. 최근 활동 로그 조회 |
| **출력** | KPI 카드 (발주, 입찰, 배송, 평가 건수), 성능 지표 (OTIF, TCO 절감율), 미읽은 공지 (3개), 최근 활동 |
| **관련 테이블** | bids, bid_applications, deliveries, evaluations, vendors, notices, notice_reads |
| **관계** | 모든 테이블 참조 (집계용) |

---

### 6.2 notice.jsp - 공지사항

| 항목 | 내용 |
|------|------|
| **입력** | 공지 검색, 타입 필터 (공지/경고/성공) |
| **프로세스** | 1. notices 테이블 조회 (역할별 필터)<br>2. 최신순 정렬<br>3. 미읽음 공지 확인 (LEFT JOIN notice_reads)<br>4. 공지 상세 클릭 시 notice_reads INSERT (읽음 기록)<br>5. 공지 개수 업데이트 |
| **출력** | 공지 목록 (제목, 날짜, 타입), 미읽음 표시, 읽음 기록, 페이지네이션 |
| **관련 테이블** | notices, notice_reads, users |
| **관계** | notices (1) : notice_reads (N)<br>notices (N:1) → users (created_by)<br>notice_reads (N:1) → users |

---

### 6.3 settlement.jsp - 정산 관리

| 항목 | 내용 |
|------|------|
| **입력** | 필터 (상태: PENDING/COMPLETED), 월 선택 |
| **프로세스** | 1. 권한 검사 (Admin/SCM만)<br>2. settlements 테이블 조회<br>3. 배송 정보 JOIN (deliveries)<br>4. 협력사 정보 JOIN (vendors)<br>5. 상태별 통계 계산:<br>   - 총액 SUM<br>   - 완료액 SUM<br>   - 대기액 SUM<br>6. 상태 변경 (PENDING → COMPLETED) 시 UPDATE<br>7. 정산 기록 저장 |
| **출력** | 정산 목록 (배송번호, 금액, 세금, 상태), 통계 (총액/완료/대기), 상태 변경 버튼 |
| **관련 테이블** | settlements, deliveries, vendors, parts |
| **관계** | settlements (1:1) → deliveries<br>deliveries (N:1) → vendors<br>deliveries (N:1) → parts |

---

### 6.4 supplymgt.jsp - 공급 최적화 (GA)

| 항목 | 내용 |
|------|------|
| **입력** | bid_id 선택, GA 실행 버튼, 모집단 크기, 세대 수 (선택) |
| **프로세스** | 1. bid_id에 해당하는 모든 입찰 조회 (bid_applications)<br>2. 각 협력사 정보 조회 (vendors, evaluations)<br>3. GA 알고리즘 실행:<br>   - 적합도 = w1×가격 + w2×납기 + w3×품질 + w4×생산능력<br>   - 세대 20~30<br>   - 수렴 기준: 개선 < 1% 또는 세대 도달<br>4. 최적 협력사 추천 (상위 3개)<br>5. TCO 분석: (목표비용 - 최적비용) / 목표비용 |
| **출력** | GA 실행 진행률, 최적 협력사 추천 (순위/점수/이유), TCO 절감 효과, 선택 버튼 |
| **관련 테이블** | bid_applications, vendors, evaluations, bids |
| **관계** | bid_applications (N:1) → bids<br>bid_applications (N:1) → vendors<br>evaluations (N:1) → vendors |

---

### 6.5 parts_db_view.jsp - 부품 DB 조회

| 항목 | 내용 |
|------|------|
| **입력** | 검색어 (부품명), 카테고리 필터 |
| **프로세스** | 1. parts_db 테이블 검색:<br>   - LIKE 검색: WHERE part_name LIKE '%keyword%'<br>   - 또는 FULLTEXT 검색<br>2. 카테고리 필터 적용<br>3. 결과 정렬 (이름/가격)<br>4. 페이지네이션 (20건/페이지)<br>5. 응답 시간 < 1초 |
| **출력** | 부품 목록 (부품코드, 부품명, 카테고리, 단가, 재질, 사양), 페이지네이션 |
| **관련 테이블** | parts_db |
| **관계** | - (단일 테이블 조회) |

---

### 6.6 profile.jsp - 프로필 수정

| 항목 | 내용 |
|------|------|
| **입력** | 이메일, 전화번호, 주소, 회사명, 사업자번호, 인증서 파일, 기존 비밀번호, 신규 비밀번호 |
| **프로세스** | 1. 권한 검사 (자신의 프로필만)<br>2. 기본 정보 수정 (users UPDATE)<br>3. 회사 정보 수정 (vendors UPDATE - company_id 기반)<br>4. 인증서 파일 업로드:<br>   - 파일 유효성 검사<br>   - BLOB 변환<br>   - vendors 테이블 biz_doc/corp_doc 저장<br>5. 비밀번호 변경 시:<br>   - 기존 비밀번호 검증<br>   - 신규 비밀번호 해싱<br>   - users 테이블 UPDATE<br>6. 변경사항 저장 |
| **출력** | 저장 완료 메시지, 수정된 정보 확인, 성공/실패 상태 |
| **관련 테이블** | users, vendors |
| **관계** | users (N:1) → vendors (company_id) |

---

## 7. 공통 UI

### 7.1 navbar.jsp - 상단 네비게이션

| 항목 | 내용 |
|------|------|
| **입력** | - (세션 정보 기반) |
| **프로세스** | 1. 세션에서 user_id, role 조회<br>2. 역할별 메뉴 표시<br>3. 미읽은 공지 수 조회 (notice_reads)<br>4. 로그아웃 클릭 시 세션 삭제 |
| **출력** | 로고, 역할별 메뉴, 사용자명, 미읽은 공지 배지, 로그아웃 버튼 |
| **관련 테이블** | users, notices, notice_reads |
| **관계** | notice_reads (N:1) → notices |

---

### 7.2 sidebar.jsp - 좌측 사이드바

| 항목 | 내용 |
|------|------|
| **입력** | - (세션 정보 기반) |
| **프로세스** | 1. 세션에서 role 조회<br>2. 역할별 메뉴 (발주, 입찰, 배송, 평가, 정산, 공지, 대시보드)<br>3. 현재 페이지 강조 표시<br>4. 메뉴 클릭 시 해당 페이지로 이동 |
| **출력** | 역할별 메뉴 목록, 활성 메뉴 표시 |
| **관련 테이블** | - (UI 네비게이션만) |
| **관계** | - |

---

## 8. 데이터베이스 관계도 요약

### 8.1 전체 테이블 관계

```
users (1) ----→ vendors (다:1) ← company_id
  ↓
  ├─→ bids (다:1) ← creator_id
  │    ├─→ bid_applications (1:N)
  │    │    ├─→ bid_certifications (1:N)
  │    │    ├─→ bid_selection_reasons (1:N)
  │    │    └─→ deliveries (1:1)
  │    │         ├─→ settlements (1:1)
  │    │         └─→ evaluations (되돌아감)
  │    ├─→ bid_images (1:N)
  │    └─→ parts_db (부품 검색)
  │
  ├─→ notices (다:1) ← created_by
  │    └─→ notice_reads (1:N)
  │
  └─→ vendors (협력사) (1:N)
       ├─→ bid_applications (1:N)
       ├─→ deliveries (1:N)
       ├─→ evaluations (1:N)
       └─→ parts (1:N)

parts ←─ deliveries (N:1)
parts_db ←─ bids (부품 검색)
```

### 8.2 주요 관계 (1:N, N:1, N:M)

| 관계 | 설명 |
|------|------|
| **users (1) : vendors (N)** | company_id - 사용자는 협력사에 속함 |
| **bids (1) : bid_applications (N)** | bid_id - 발주에 여러 협력사가 입찰 |
| **bid_applications (1) : bid_certifications (N)** | app_id - 입찰마다 인증 현황 |
| **bid_applications (1) : bid_selection_reasons (N)** | app_id - 입찰마다 선택 사유 |
| **bids (1) : bid_images (N)** | bid_id - 발주마다 여러 이미지 |
| **deliveries (1) : settlements (1)** | delivery_id - 배송 1건 = 정산 1건 |
| **vendors (1) : evaluations (N)** | vendor_id - 협력사 월별 평가 |
| **vendors (1) : deliveries (N)** | vendor_id - 협력사의 여러 배송 |
| **vendors (1) : bid_applications (N)** | vendor_id - 협력사의 여러 입찰 |
| **vendors (1) : parts (N)** | vendor_id - 협력사의 여러 부품 |
| **parts (1) : deliveries (N)** | part_code - 부품의 여러 배송 |
| **notices (1) : notice_reads (N)** | notice_id - 공지 1개 = 사용자별 읽음 기록 |

---

## 9. 요약

- **총 UI 개수**: 20개 (인증 2개, 발주 2개, 입찰 2개, 배송 2개, 협력사 4개, 시스템 6개, 공통 2개)
- **관련 테이블**: 14개
- **핵심 관계**: 
  - 1:N (발주-입찰, 발주-이미지, 배송-정산)
  - N:1 (모든 외래키)
  - 1:1 (배송-정산)
- **자동화 프로세스**: 위험도 평가, 평가 자동 계산, 정산 자동 생성, GA 알고리즘
