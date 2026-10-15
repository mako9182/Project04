# 자동차 부품 B2B Open Market - 프로젝트 기획서

**파일 위치**: `docs/Project04_프로젝트기획서_v1.0_260527.md`  
**작성일**: 2026-10-06 (현황 기반 재작성)
**버전**: v2.0 (Project04 구현 현황 반영)
**설명**: 자동차 부품 B2B Open Market - 구매자/공급자 분리 플랫폼 (기초설계 완료, 배송추적 기능 구현)

---

## 1. 프로젝트 개요

### 1.1 프로젝트 명칭
**자동차 부품 B2B Open Market (1·2차 벤더 화면분리)**
- 구매자(Buyer)와 공급자(Supplier)를 위한 분리된 역할 기반 부품 거래 플랫폼
- 온라인 기반 RFQ/견적/PO 통합 프로세스 구현
- 실시간 배송 추적 및 품질 관리 기능 제공

### 1.2 프로젝트 기간 및 스폰서
| 항목 | 내용 |
|------|------|
| **프로젝트 시작일** | 2026년 9월 1일 |
| **현재 단계** | 기초 설계 완료 ✅ / 구현 60% (배송 추적 완료) |
| **예상 완료일** | 2026년 12월 31일 |
| **총 프로젝트 기간** | 약 4개월 |
| **프로젝트 스폰서** | 윤승정 교수님 |

### 1.3 프로젝트 목표
**구매자와 공급자가 온라인 플랫폼에서 부품을 검색, 견적, 발주, 배송 추적하는 투명한 B2B 거래 생태계 구축**

---

## 2. 현황 분석

### 2.1 자동차 부품 거래의 문제점
- **정보 단절**: 구매자-공급자 간 직접 거래 채널 부재
- **비효율적 프로세스**: 전화/이메일 기반 수동 견적 요청
- **배송 불투명**: 배송 현황 추적 불가능
- **거래 기록 부재**: 거래 이력 및 평가 데이터 부족

### 2.2 솔루션
- **역할 기반 분리 UI**: Buyer(파란색) / Supplier(녹색) 별도 인터페이스
- **통합 거래 플로우**: 부품검색 → RFQ → 견적 → PO → 입고 → 검수 → 평가
- **실시간 배송 추적**: DeliveryAPI + Naver Maps Directions API
- **거래 데이터 축적**: 평가 점수 산출, 공급자 신뢰도 관리

---

## 3. 기능 범위

### 3.1 완료된 기능 (✅ 구현 완료)

#### A. 부품 관리
- **부품 검색**: 50,000개 부품을 부품명/Part No./OEM No. 기반 검색
- **부품 상세 조회**: 공급사별 가격 비교, 이미지 표시
- **부품 등록/수정/삭제** (Supplier): 부품 정보 입력, Base64 이미지 저장
- **자동완성**: 사용자 입력 시 실시간 부품명 검색

#### B. RFQ/견적/PO 프로세스
- **RFQ 작성** (Buyer): 부품선택 → 수량/목표가격/납기일 입력 → DB 저장
- **견적 작성** (Supplier): RFQ 접수 → 단가/수량/납기일 제시
- **견적 비교** (Buyer): 여러 공급사 견적 비교 테이블 표시
- **PO 발주** (Buyer): 견적선택 → 발주금액 자동계산 → 발주 생성

#### C. 입고 및 배송 추적 (✨ 최근 완료)
- **배송 정보 조회**: DeliveryAPI로 실시간 배송 상태 조회
  - 송장번호 + 택배사로 배송 정보 검색
  - 배송 상태 테이블 표시 (상태/시간/위치/메모)

- **배송 경로 표시**: Naver Maps Directions API
  - 배송완료 구간: 초록색 Polyline (#10b981)
  - 배송중 구간: 파란색 Polyline (#2c70b5)

- **배송 마커 표시**: SVG 마커
  - 배송완료 지점: 체크 표시 마커 (✓, 초록색)
  - 배송중 지점: 파란 핀 마커
  - 현재위치: 펄스 애니메이션 마커 (빨강, 펄스 원)

- **범례**: 지도 우측 상단에 모든 마커/경로 범례 표시

#### D. 입고 및 검수
- **입고 등록**: 출하 정보 확인 → 입고 수량 입력 → DB 저장
- **입고 상세 조회**: 입고일, 수량, 배송 경로 표시
- **품질 검수**: 검수 결과 입력 (합격/불합격), 메모 추가

#### E. 협력사 평가
- **평가 입력**: 품질, 납기, 가격, 협력도 점수 입력
- **평가 점수화**: 등급 산출 (A/B/C/D)
- **이력 관리**: 연도별 평가 추이 조회

#### F. UI/UX 개선
- **테이블 글씨 가운데 정렬**: 모든 리스트 페이지
- **버튼 가운데 정렬**: action-cell 스타일 통일
- **이미지 표시**: Base64 이미지 디코딩 및 렌더링

### 3.2 진행 중인 기능 (🔨 구현 진행)
- 배송 추적 기능 테스트 및 검증
- 클레임 관리 (등록·응답·상태 관리 구현, 판정 고도화는 향후)

### 3.3 향후 계획 (📋 예정)
- partSearch.jsp에 썸네일 표시
- 부품 도면 파일 업로드 기능
- 클레임 알고리즘 고도화
- 협력사 평가 통계 분석

---

## 4. 기술 스택

| 계층 | 기술 | 비고 |
|------|------|------|
| **프론트엔드** | HTML/CSS/JavaScript | 반응형 웹 (모바일 미지원) |
| **백엔드** | Java JSP | Apache Tomcat 9.0 |
| **데이터베이스** | MySQL 8.0 | autoparts_b2b (12개 테이블) |
| **외부 API** | DeliveryAPI, Naver Maps | 배송 추적 및 경로 표시 |
| **라이브러리** | Gson, JSON-Simple, COS | JSON 처리, 파일 업로드 |

---

## 5. 데이터베이스 구조

### 5.1 12개 테이블
| # | 테이블명 | 용도 | 주요 컬럼 |
|---|---------|------|---------|
| 1 | BUYERS | 구매업체 정보 | buyer_id, company_name, manager_name, email, phone |
| 2 | SUPPLIERS | 공급업체 정보 | supplier_id, company_name, business_no, email, phone |
| 3 | PARTS | 부품 마스터 | part_id, part_number, oem_part_no, part_name, specification, part_image |
| 4 | SUPPLIER_PARTS | 공급사별 부품 | supplier_id, part_id, sale_price, moq, inventory_qty, lead_time_days |
| 5 | RFQ | 수요 요청 | rfq_id, buyer_id, part_id, request_qty, target_price, quote_deadline |
| 6 | QUOTES | 견적 | quote_id, rfq_id, supplier_id, quote_price, supply_qty, supply_date, valid_until, status |
| 7 | PURCHASE_ORDERS | 발주 | po_id, buyer_id, supplier_id, quote_id, part_id, order_qty, unit_price, total_amount, order_status |
| 8 | SHIPMENTS | 출하 | shipment_id, po_id, shipment_qty, shipment_date, carrier, tracking_no, shipment_status |
| 9 | RECEIVINGS | 입고 | receiving_id, po_id, actual_receiving_date, receiving_qty, receiving_status |
| 10 | INSPECTIONS | 검수 | inspection_id, receiving_id, pass_qty, defect_qty, inspection_result, inspection_note |
| 11 | SUPPLIER_RATINGS | 공급사 평가 | rating_id, buyer_id, supplier_id, po_id, price_score, quality_score, delivery_score, response_score, overall_score, rating_status |
| 12 | CLAIMS | 클레임 | claim_id, buyer_id, po_id, supplier_id, claim_type, claim_content, claim_status, created_date |

### 5.2 데이터 흐름
```
PART (50,000개)
  ↓
SUPPLIER_PARTS (공급사별 가격)
  ↓
RFQ (Buyer 수요 요청)
  ↓
QUOTES (Supplier 견적)
  ↓
PURCHASE_ORDERS (PO 발주)
  ↓
SHIPMENTS (Supplier 출하)
  ↓
RECEIVINGS (Buyer 입고)
  ↓
INSPECTIONS (품질 검수)
  ↓
SUPPLIER_RATINGS (협력사 평가)
```

---

## 6. 시스템 아키텍처

### 6.1 4계층 구조
```
┌─────────────────────────────────────┐
│  Presentation (JSP 화면)             │
│  - buyerDashboard.jsp               │
│  - supplierDashboard.jsp            │
│  - partSearch.jsp, rfq.jsp 등       │
├─────────────────────────────────────┤
│  Business Logic (JSP 내 처리 로직)   │
│  - RFQ/견적/PO 생성/조회            │
│  - 배송 정보 조회                    │
│  - 평가 점수 계산                    │
├─────────────────────────────────────┤
│  Persistence (DB 접근)              │
│  - db.jsp (getConnection 공통 함수) │
│  - PreparedStatement (보안)          │
├─────────────────────────────────────┤
│  Data (MySQL Database)              │
│  - autoparts_b2b (12 테이블)        │
└─────────────────────────────────────┘
```

### 6.2 JSP 파일 구성 (59개)
**공통**: header.jsp, style.css
**Buyer (파란색)**: buyerDashboard, buyerHeader, partSearch, rfq, quoteCompare, purchaseOrder, receiving, inspection, claim, rating (10개)
**Supplier (녹색)**: supplierDashboard, supplierHeader, supplierPart, supplierQuoteList, supplierRfqList, supplierOrderList, shipmentDetail (7개)
**상세 페이지**: partDetail, supplierPartDetail, partEdit, receivingDetail, shipmentDetail (5개)
**개발용**: initDb.jsp, db.jsp (2개)
**기타**: portal.jsp, index.jsp 등 (5개)

---

## 7. 주요 특징

### 7.1 역할 기반 분리 (RBAC)
- **Buyer** (파란색 테마): 부품검색 → RFQ → 견적비교 → PO → 입고/검수 → 클레임/평가
- **Supplier** (녹색 테마): 부품등록 → RFQ접수 → 견적작성 → 수주/출하 → 거래이력
- 메뉴/버튼/테이블 역할별 노출 제어

### 7.2 배송 추적 (DeliveryAPI + Naver Maps)
**구현 상세**:
- `receivingDetail.jsp` 및 `shipmentDetail.jsp`에 배송 추적 기능 통합
- 송장번호 + 택배사 입력 → DeliveryAPI 호출 → 배송 정보 테이블 표시
- 배송 지점들을 Directions API로 경로 검색 → Polyline 그리기
- SVG 마커로 배송완료/진행/현재위치 구분 표시
- 범례 우측 상단에 고정 표시

### 7.3 보안
- **SQL 보안**: PreparedStatement 사용 (SQL 인젝션 방지)
- **파일 보안**: 업로드 파일 크기/확장자 검증
- **데이터 보안**: Base64 이미지 암호화 저장

### 7.4 성능
- **부품 검색**: 50,000건 페이지네이션 처리
- **API 호출**: DeliveryAPI, Directions API 타임아웃 처리
- **응답 속도**: 일반 페이지 2초 이내

---

## 8. 성공 기준

| 구분 | 기준 | 현황 |
|------|------|------|
| **기능** | 부품검색, RFQ, 견적, PO, 입고, 배송추적, 검수, 평가 100% 구현 | ✅ 90% |
| **배송추적** | DeliveryAPI 연동 + Directions API 경로 표시 | ✅ 완료 |
| **UI/UX** | Buyer/Supplier 분리, 테이블 정렬, 이미지 표시 | ✅ 완료 |
| **테스트** | end-to-end 테스트 시나리오 검증 | 🔨 진행 중 |
| **보안** | SQL 인젝션, XSS 취약점 없음 | ✅ 예방 적용 |

---

## 9. 프로젝트 일정

| 단계 | 기간 | 상태 | 산출물 |
|------|------|------|--------|
| **기초 설계** | 9월 1-15 | ✅ 완료 | 설계 문서, DB 스키마 |
| **구현** | 9월 16-29 | ✅ 완료 | 부품관리, RFQ, 견적, PO, 입고 |
| **배송 추적** | 9월 30-10월 6 | ✅ 완료 | DeliveryAPI + Directions API |
| **검수/평가** | 10월 7-20 | 🔨 진행 | 검수, 평가 고도화 |
| **테스트** | 10월 21-31 | 🔨 예정 | end-to-end 테스트 |
| **배포** | 11월-12월 | 📋 예정 | 최종 배포 |

---

## 10. 주요 리스크 및 대응

| 리스크 | 확률 | 영향 | 대응 |
|--------|------|------|------|
| **API 의존성** | 중 | 중 | DeliveryAPI 에러 처리, 더미 데이터 테스트 |
| **DB 성능** | 낮음 | 중 | 인덱싱 최적화, 페이지네이션 처리 |
| **일정 지연** | 낮음 | 높음 | 우선순위 관리, 병렬 작업 |
| **사용자 오류** | 중 | 낮음 | 입력 검증, 도움말 추가 |

---

## 11. 용어 정의

| 용어 | 정의 |
|------|------|
| **RFQ** | Request For Quote - 구매자가 공급자에게 보내는 수요 요청 |
| **PO** | Purchase Order - 구매자가 공급자에게 보내는 발주서 |
| **Shipment** | 공급자가 구매자에게 보내는 배송 |
| **Receiving** | 구매자가 배송받은 상품을 입고 등록 |
| **Inspection** | 입고된 상품의 품질 검수 |
| **DeliveryAPI** | 택배 배송 현황 조회 API (택배사별 지원) |
| **Directions API** | Naver Maps 경로 검색 API |
| **RBAC** | Role-Based Access Control - 역할 기반 접근 제어 |
| **Base64** | 이진 데이터를 텍스트로 인코딩하는 방식 |

---

**마지막 업데이트**: 2026-10-06 / 구현 현황 기반 완전 재작성
