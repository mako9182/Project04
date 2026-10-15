# 자동차 부품 B2B Open Market - 요구사항 명세서

**파일 위치**: `docs/Project04_요구사항명세서_v1.0_260527.md`  
**작성일**: 2026-10-06 (구현 현황 기반 재작성)
**버전**: v2.0 (Project04 상세 요구사항)
**설명**: 자동차 부품 B2B Open Market의 기능 및 비기능 요구사항 명세

---

## 1. 개요

본 문서는 자동차 부품 B2B Open Market 플랫폼의 기능 요구사항(FR)과 비기능 요구사항(NFR)을 명시한다. 현재 구현 중인 29개 JSP 파일과 12개 데이터베이스 테이블을 기반으로 작성되었다.

---

## 2. 기능 요구사항 (Functional Requirements)

### 2.1 부품 관리 (Part Management)

#### FR-PART-001: 부품 검색
- **Buyer 전용**: partSearch.jsp
- **조건**: 부품명, Part No., OEM No. 중 하나로 검색
- **결과**: 검색된 부품 리스트 (공급사별 가격 포함)
- **페이지네이션**: 50,000건 부품을 20건씩 분할 조회

#### FR-PART-002: 부품 상세 조회
- **Buyer**: partDetail.jsp (이미지, 스펙, 공급사별 가격)
- **Supplier**: supplierPartDetail.jsp (자신이 등록한 부품)
- **이미지**: Base64 인코딩된 이미지 표시

#### FR-PART-003: 부품 등록 (Supplier 전용)
- **supplierPartEdit.jsp (CREATE 모드)**
- **입력**: 부품명, Part No., OEM No., 스펙, 단가, 이미지
- **처리**: Base64 이미지 변환 후 DB 저장
- **결과**: "부품이 등록되었습니다" 메시지

#### FR-PART-004: 부품 수정 (Supplier 전용)
- **supplierPartEdit.jsp (EDIT 모드)**
- **입력**: 기존 부품 정보 조회 → 수정 → 저장
- **결과**: "부품이 수정되었습니다" 메시지

#### FR-PART-005: 부품 삭제 (Supplier 전용)
- **supplierPartEdit.jsp (EDIT 모드)**
- **조건**: EDIT 모드에서만 삭제 버튼 표시
- **결과**: "부품이 삭제되었습니다" 메시지

#### FR-PART-006: 부품 자동완성
- **JavaScript onkeyup 이벤트**
- **실시간 검색**: AJAX로 부품명 검색 결과 표시

---

### 2.2 RFQ/견적/PO 프로세스 (RFQ/Quote/PO)

#### FR-RFQ-001: RFQ 작성 (Buyer 전용)
- **rfq.jsp**
- **입력**: 부품선택 → 수량, 목표가격, 납기일 입력
- **저장**: RFQ 테이블에 INSERT
- **확인**: RFQ 생성 메시지

#### FR-RFQ-002: RFQ 목록 조회
- **buyerRfqList.jsp**: Buyer가 작성한 RFQ 목록
- **supplierRfqList.jsp**: Supplier가 접수한 RFQ 목록
- **표시 정보**: 상태, 부품명, 수량, 목표가격, 납기일

#### FR-QUOTE-001: 견적 작성 (Supplier 전용)
- **supplierQuoteList.jsp**
- **입력**: RFQ 선택 → 단가, 수량, 납기일 입력
- **저장**: QUOTES 테이블에 INSERT
- **결과**: "견적이 제출되었습니다" 메시지

#### FR-QUOTE-002: 견적 비교 (Buyer 전용)
- **quoteCompare.jsp**
- **표시**: 같은 RFQ에 대한 여러 공급사 견적 비교
- **정렬**: 가격순, 납기순 정렬 가능
- **선택**: 최적 견적 선택 → PO 발주로 진행

#### FR-PO-001: PO 발주 (Buyer 전용)
- **purchaseOrder.jsp**
- **입력**: 견적선택 → 배송주소 → 발주
- **계산**: 발주금액 자동 계산 (단가 × 수량)
- **저장**: PURCHASE_ORDERS 테이블에 INSERT
- **결과**: "PO가 발주되었습니다" 메시지

#### FR-PO-002: PO 현황 조회
- **buyerPoList.jsp**: Buyer 발주 현황
- **supplierOrderList.jsp**: Supplier 수주 현황
- **상태**: 발주, 배송, 완료 등 표시

---

### 2.3 배송 관리 (Shipment Management)

#### FR-SHIP-001: 배송 정보 조회 ✨ (배송 추적 기능)
- **receivingDetail.jsp, shipmentDetail.jsp**
- **입력**: 송장번호 + 택배사 선택
- **API 호출**: DeliveryAPI `/tracking/trace` 엔드포인트
- **요청 형식**:
  ```json
  {
    "items": [{
      "courierCode": "대한통운",
      "trackingNumber": "1234567890"
    }]
  }
  ```
- **응답**: 배송 상태 배열 (events)
- **테이블 표시**: 상태 / 시간 / 위치 / 메모

#### FR-SHIP-002: 배송 경로 표시 ✨
- **Directions API 호출**: 출발지 → 도착지 경로 검색
- **경로 종류**:
  - **배송완료**: 초록색 Polyline (#10b981, 투명도 0.8)
  - **배송중**: 파란색 Polyline (#2c70b5, 투명도 0.7)
- **API 엔드포인트**: `/map-direction-15/v1/driving`
- **옵션**: `trafast` (최단 시간)

#### FR-SHIP-003: 배송 마커 표시 ✨
- **배송완료 지점**: SVG 체크 마커 (✓, 초록색)
- **배송중 지점**: SVG 핀 마커 (파란색)
- **현재위치**: SVG 펄스 마커 (빨강, 펄스 원 애니메이션)

#### FR-SHIP-004: 범례 표시 ✨
- **위치**: 지도 우측 상단 고정
- **내용**: 배송완료/배송중/현재위치 범례
- **스타일**: SVG 아이콘으로 실제 마커와 동일 표시

#### FR-SHIP-005: 배송 상태별 처리
- **배송완료**: 입고 버튼 활성화
- **배송중**: 배송 추적 지도 표시
- **미배송**: 배송 조회 불가능

---

### 2.4 입고 및 검수 (Receiving & Inspection)

#### FR-REC-001: 입고 등록 (Buyer 전용)
- **receiving.jsp**
- **입력**: 배송 선택 → 입고수량 → 저장
- **저장**: RECEIVINGS 테이블에 INSERT
- **입고일**: 자동으로 현재 날짜 설정

#### FR-REC-002: 입고 상세 조회
- **receivingDetail.jsp**
- **표시**: 입고일, 수량, 배송 추적 정보 통합 표시

#### FR-INS-001: 품질 검수 (Buyer 전용)
- **inspection.jsp**
- **입력**: 검수결과 (합격/불합격), 합격수량, 불합격 사유
- **저장**: INSPECTIONS 테이블에 INSERT
- **등급**: 합격률 기반 등급 산출

---

### 2.5 협력사 평가 (Supplier Rating)

#### FR-RATE-001: 평가 입력 (Buyer 전용)
- **rating.jsp**
- **입력**: 공급사선택 → 품질점수 → 납기점수 → 가격점수 → 협력도점수
- **범위**: 1~5 점 (또는 0~100점)
- **저장**: SUPPLIER_RATINGS 테이블에 INSERT

#### FR-RATE-002: 평가 현황 조회
- **평가 목록**: 공급사별 평가 점수 및 등급
- **등급 산출**: 평균 점수 기반 (A/B/C/D 또는 ★★★★★)
- **이력**: 연도별 평가 추이 조회

---

### 2.6 클레임 관리 (Claims) 🔨 진행 중

#### FR-CLAIM-001: 클레임 등록 (Buyer 전용)
- **claim.jsp**
- **입력**: PO선택 → 클레임사유 → 환불금액
- **저장**: CLAIMS 테이블에INSERT

#### FR-CLAIM-002: 클레임 현황 조회
- **클레임 목록**: 상태별 조회 (접수/처리/완료)
- **상세**: 클레임 상세 정보 및 처리 내역

---

### 2.7 대시보드 (Dashboard)

#### FR-DASH-001: Buyer 대시보드
- **buyerDashboard.jsp**
- **KPI**: 진행중 RFQ, 대기 견적, 진행중 발주, 입고 예정
- **최근 거래**: 최근 RFQ, PO, 입고 현황 요약

#### FR-DASH-002: Supplier 대시보드
- **supplierDashboard.jsp**
- **KPI**: 접수한 RFQ, 작성한 견적, 수주 현황, 배송 대기
- **최근 거래**: 최근 RFQ, 수주, 출하 현황 요약

---

## 3. 비기능 요구사항 (Non-Functional Requirements)

### 3.1 보안 (Security)
- **NFR-SEC-001**: PreparedStatement 사용 (SQL 인젝션 방지)
- **NFR-SEC-002**: 파일 업로드 제한 (이미지만, 10MB 이하)
- **NFR-SEC-003**: Base64 인코딩으로 이미지 보안 저장
- **NFR-SEC-004**: 비밀번호 암호화 저장 (선택)

### 3.2 성능 (Performance)
- **NFR-PERF-001**: 부품 검색 응답시간 2초 이내 (50,000건)
- **NFR-PERF-002**: 페이지 로드 시간 3초 이내
- **NFR-PERF-003**: API 호출 타임아웃 10초

### 3.3 가용성 (Availability)
- **NFR-AVAIL-001**: Tomcat 24시간 운영
- **NFR-AVAIL-002**: API 에러 시 graceful fallback (빈 지도 표시 등)

### 3.4 사용성 (Usability)
- **NFR-USAB-001**: 테이블 글씨 가운데 정렬
- **NFR-USAB-002**: 버튼 가운데 정렬
- **NFR-USAB-003**: 이미지 미리보기 기능

### 3.5 확장성 (Scalability)
- **NFR-SCAL-001**: 동시 접속 100명 이상 처리
- **NFR-SCAL-002**: 부품 DB 50,000건 이상 지원

---

## 4. 제약사항 (Constraints)

| 제약사항 | 상세 |
|---------|------|
| **기술 스택** | Java JSP, Apache Tomcat 9.0, MySQL 8.0 (변경 불가) |
| **개발 언어** | JSP, JavaScript, SQL (Java 클래스 최소화) |
| **라이브러리** | Gson, JSON-Simple, COS만 사용 |
| **외부 API** | DeliveryAPI, Naver Maps API 의존 |
| **DB 크기** | 50,000개 부품 + 거래 데이터 |

---

## 5. 우선순위

| 우선순위 | 기능 | 상태 |
|---------|------|------|
| **P0 (필수)** | 부품관리, RFQ, 견적, PO, 입고 | ✅ 완료 |
| **P1 (중요)** | 배송추적, 검수, 평가 | ✅ 배송 완료 / 검수 진행 |
| **P2 (선택)** | 클레임, 통계, 고도화 | 🔨 진행 중 |

---

**마지막 업데이트**: 2026-10-06 / 구현 현황 기반 완전 재작성
