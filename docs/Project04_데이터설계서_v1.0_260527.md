# 자동차 부품 B2B Open Market - 데이터 설계서

**파일 위치**: `docs/Project04_데이터설계서_v1.0_260527.md`  
**작성일**: 2026-10-06 (구현 현황 기반 재작성)
**버전**: v2.0 (autoparts_b2b DB 12테이블)
**설명**: 자동차 부품 B2B Open Market의 MySQL 데이터베이스 스키마, 테이블 구조, 관계도, 인덱싱

---

## 1. 데이터베이스 개요

### 1.1 기본 정보
- **DB명**: autoparts_b2b
- **DBMS**: MySQL 8.0
- **인코딩**: utf8mb4 (한글 지원)
- **테이블 수**: 12개
- **총 예상 레코드**: 100만 건 이상 (부품 50K + 거래 데이터)

### 1.2 데이터 모델 (E-R 다이어그램)
```
BUYERS (1) ──◇─ RFQ (N)
             ├─ PURCHASE_ORDERS (N)
             ├─ RECEIVINGS (N)
             └─ CLAIMS (N)

SUPPLIERS (1) ──◇─ SUPPLIER_PARTS (N)
              ├─ QUOTES (N)
              ├─ SHIPMENTS (N)
              └─ SUPPLIER_RATINGS (N)

PARTS (1) ──◇─ SUPPLIER_PARTS (N)

SUPPLIER_PARTS (1) ──◇─ QUOTES (N)

RFQ (1) ──◇─ QUOTES (N)

QUOTES (1) ──◇─ PURCHASE_ORDERS (N)

PURCHASE_ORDERS (1) ──◇─ SHIPMENTS (N)
                      ├─ CLAIMS (N)
                      └─ INSPECTIONS (N)

SHIPMENTS (1) ──◇─ RECEIVINGS (N)
            └─ INSPECTIONS (N)
```

---

## 2. 테이블 정의

### 2.1 BUYERS (구매업체)
```sql
CREATE TABLE buyers (
  buyer_id varchar(30) NOT NULL,
  password varchar(100) NOT NULL,
  company_name varchar(150) NOT NULL,
  representative varchar(100) DEFAULT NULL,
  business_no varchar(50) NOT NULL,
  address varchar(255) DEFAULT NULL,
  manager_name varchar(100) NOT NULL,
  department varchar(100) DEFAULT NULL,
  phone varchar(30) DEFAULT NULL,
  email varchar(120) NOT NULL,
  company_intro text,
  homepage varchar(255) DEFAULT NULL,
  products varchar(255) DEFAULT NULL,
  contact_type varchar(100) DEFAULT NULL,
  PRIMARY KEY (buyer_id)
);
```
**용도**: 구매업체 정보 저장
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.2 SUPPLIERS (공급업체)
```sql
CREATE TABLE suppliers (
  supplier_id varchar(30) NOT NULL,
  password varchar(100) NOT NULL,
  company_name varchar(150) NOT NULL,
  business_no varchar(50) NOT NULL,
  representative varchar(100) DEFAULT NULL,
  address varchar(255) NOT NULL,
  manager_name varchar(100) NOT NULL,
  phone varchar(30) NOT NULL,
  email varchar(120) NOT NULL,
  company_intro text,
  homepage varchar(255) DEFAULT NULL,
  certifications varchar(255) DEFAULT NULL,
  contact_type varchar(50) DEFAULT '본사',
  PRIMARY KEY (supplier_id)
);
```
**용도**: 공급업체 정보 저장
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.3 PARTS (부품 마스터)
```sql
CREATE TABLE parts (
  part_id varchar(30) NOT NULL,
  part_number varchar(80) NOT NULL,
  oem_part_no varchar(80) DEFAULT NULL,
  part_name varchar(150) NOT NULL,
  category varchar(100) NOT NULL,
  sub_category varchar(100) DEFAULT NULL,
  vehicle_maker varchar(100) DEFAULT NULL,
  vehicle_model varchar(100) DEFAULT NULL,
  model_year varchar(30) DEFAULT NULL,
  engine_model varchar(100) DEFAULT NULL,
  specification text NOT NULL,
  material varchar(100) DEFAULT NULL,
  weight_kg decimal(10,2) DEFAULT NULL,
  part_image longtext,
  drawing_file longtext,
  vehicle_type varchar(50) DEFAULT '내연',
  PRIMARY KEY (part_id)
);
```
**용도**: 50,000개 차량 부품 정보
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)
**이미지**: Base64 인코딩된 PNG/JPG 이미지 (10MB 이하)

### 2.4 SUPPLIER_PARTS (공급사별 부품)
```sql
CREATE TABLE supplier_parts (
  supplier_part_id varchar(30) NOT NULL,
  supplier_id varchar(30) NOT NULL,
  part_id varchar(30) NOT NULL,
  sale_price decimal(15,2) NOT NULL,
  currency varchar(10) NOT NULL,
  moq int NOT NULL,
  inventory_qty int NOT NULL,
  safety_stock int DEFAULT NULL,
  daily_capacity int DEFAULT NULL,
  lead_time_days int NOT NULL,
  price_valid_until date DEFAULT NULL,
  production_available varchar(10) DEFAULT NULL,
  rating decimal(3,2) DEFAULT '0.00',
  PRIMARY KEY (supplier_part_id)
);
```
**용도**: 공급사별 부품, 단가, 재고 관리
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.5 RFQ (수요 요청)
```sql
CREATE TABLE rfq (
  rfq_id varchar(30) NOT NULL,
  buyer_id varchar(30) NOT NULL,
  part_id varchar(30) NOT NULL,
  part_name varchar(150) NOT NULL,
  part_number varchar(80) DEFAULT NULL,
  request_qty int NOT NULL,
  unit varchar(20) NOT NULL,
  target_price decimal(15,2) DEFAULT NULL,
  desired_delivery_date date NOT NULL,
  delivery_location varchar(255) NOT NULL,
  required_spec text NOT NULL,
  drawing_file varchar(255) DEFAULT NULL,
  spec_file varchar(255) DEFAULT NULL,
  quality_condition text,
  cert_requirement varchar(150) DEFAULT NULL,
  quote_deadline date NOT NULL,
  status varchar(30) DEFAULT 'RFQ진행',
  vehicle_type varchar(255) DEFAULT '내연',
  PRIMARY KEY (rfq_id)
);
```
**용도**: Buyer의 수요 요청
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.6 QUOTES (견적)
```sql
CREATE TABLE quotes (
  quote_id varchar(30) NOT NULL,
  rfq_id varchar(30) NOT NULL,
  supplier_id varchar(30) NOT NULL,
  quote_price decimal(15,2) NOT NULL,
  supply_qty int NOT NULL,
  supply_date date NOT NULL,
  moq int DEFAULT NULL,
  shipping_cost decimal(15,2) DEFAULT NULL,
  payment_terms varchar(100) DEFAULT NULL,
  valid_until date NOT NULL,
  note text,
  status varchar(30) DEFAULT '제출',
  PRIMARY KEY (quote_id)
);
```
**용도**: Supplier의 견적
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.7 PURCHASE_ORDERS (발주)
```sql
CREATE TABLE purchase_orders (
  po_id varchar(30) NOT NULL,
  buyer_id varchar(30) NOT NULL,
  supplier_id varchar(30) NOT NULL,
  quote_id varchar(30) NOT NULL,
  part_id varchar(30) NOT NULL,
  order_qty int NOT NULL,
  unit_price decimal(15,2) NOT NULL,
  total_amount decimal(15,2) NOT NULL,
  requested_delivery_date date NOT NULL,
  delivery_address varchar(255) NOT NULL,
  payment_terms varchar(100) DEFAULT NULL,
  note text,
  order_status varchar(30) DEFAULT '발주',
  PRIMARY KEY (po_id)
);
```
**용도**: Buyer의 발주
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.8 SHIPMENTS (출하)
```sql
CREATE TABLE shipments (
  shipment_id varchar(30) NOT NULL,
  po_id varchar(30) NOT NULL,
  shipment_qty int NOT NULL,
  shipment_date date NOT NULL,
  carrier varchar(100) DEFAULT NULL,
  tracking_no varchar(100) DEFAULT NULL,
  eta date DEFAULT NULL,
  shipment_status varchar(30) NOT NULL,
  shipment_from_address varchar(255) DEFAULT NULL,
  shipment_to_address varchar(255) DEFAULT NULL,
  PRIMARY KEY (shipment_id)
);
```
**용도**: Supplier의 출하 정보 및 배송 추적
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)
**배송추적**: DeliveryAPI로 tracking_number + courier_company 조합 조회

### 2.9 RECEIVINGS (입고)
```sql
CREATE TABLE receivings (
  receiving_id varchar(30) NOT NULL,
  po_id varchar(30) NOT NULL,
  actual_receiving_date date DEFAULT NULL,
  receiving_qty int DEFAULT NULL,
  receiving_status varchar(30) DEFAULT NULL,
  PRIMARY KEY (receiving_id)
);
```
**용도**: Buyer의 입고 기록
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.10 INSPECTIONS (품질 검수)
```sql
CREATE TABLE inspections (
  inspection_id varchar(30) NOT NULL,
  receiving_id varchar(30) NOT NULL,
  pass_qty int DEFAULT NULL,
  defect_qty int DEFAULT NULL,
  inspection_result varchar(30) DEFAULT NULL,
  inspection_note text,
  PRIMARY KEY (inspection_id)
);
```
**용도**: 입고된 부품의 품질 검수
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

### 2.11 SUPPLIER_RATINGS (협력사 평가)
```sql
CREATE TABLE supplier_ratings (
  rating_id varchar(30) NOT NULL,
  buyer_id varchar(30) DEFAULT NULL,
  supplier_id varchar(30) DEFAULT NULL,
  po_id varchar(30) DEFAULT NULL,
  price_score decimal(3,2) DEFAULT NULL,
  quality_score decimal(3,2) DEFAULT NULL,
  delivery_score decimal(3,2) DEFAULT NULL,
  response_score decimal(3,2) DEFAULT NULL,
  overall_score decimal(3,2) DEFAULT NULL,
  comment text,
  rating_status varchar(30) DEFAULT '진행중',
  PRIMARY KEY (rating_id)
);
```
**용도**: 협력사 평가 기록
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)
**등급**: 평균점수 기반 (90~100=A, 80~89=B, 70~79=C, 60~69=D)

### 2.12 CLAIMS (클레임)
```sql
CREATE TABLE claims (
  claim_id varchar(30) NOT NULL,
  po_id varchar(30) DEFAULT NULL,
  supplier_id varchar(30) DEFAULT NULL,
  claim_type varchar(50) DEFAULT NULL,
  claim_content text,
  claim_status varchar(30) DEFAULT NULL,
  created_date date DEFAULT NULL,
  supplier_response text,
  response_date date DEFAULT NULL,
  response_status varchar(30) DEFAULT NULL,
  buyer_id varchar(30) DEFAULT NULL,
  PRIMARY KEY (claim_id)
);
```
**용도**: Buyer의 클레임 접수 및 처리
**인덱스**: 기본 키(PK) 기준 (SQL에 보조 인덱스 미정의)

---

## 3. 데이터 흐름

### 3.1 부품 거래 프로세스
```
1. PARTS (부품 마스터) 조회
   └─ partSearch.jsp: 부품명/Part No./OEM No. 검색

2. SUPPLIER_PARTS (공급사별 가격) 조회
   └─ partDetail.jsp: 공급사별 단가 표시

3. RFQ (수요 요청) 생성
   └─ rfq.jsp: 부품선택 → 수량/목표가격/납기일 입력

4. QUOTES (견적) 작성
   └─ supplierQuoteList.jsp: Supplier가 단가/수량/납기일 제시

5. PURCHASE_ORDERS (발주) 생성
   └─ purchaseOrder.jsp: 견적선택 → 발주

6. SHIPMENTS (출하) 생성
   └─ shipmentDetail.jsp: 송장번호 + 택배사 기록

7. RECEIVINGS (입고) 등록
   └─ receiving.jsp: 입고수량 기록

8. INSPECTIONS (검수) 수행
   └─ inspection.jsp: 검수결과 기록

9. SUPPLIER_RATINGS (평가) 입력
   └─ rating.jsp: 평가점수 기록

10. CLAIMS (클레임) 처리 (필요시)
    └─ claim.jsp: 클레임사유 + 환불금액
```

### 3.2 배송 추적 데이터 흐름
```
SHIPMENTS (출하)
├─ tracking_number (송장번호)
├─ courier_company (택배사)
└─ DeliveryAPI 호출
   └─ 배송 상태 배열 (events)
      ├─ status (상태: 배송중/완료/반송)
      ├─ time (시간)
      ├─ location (위치: 강남배송센터 등)
      └─ memo (메모)

RECEIVINGS (입고)
└─ shipment_id → SHIPMENTS → tracking_number + courier_company
   └─ DeliveryAPI 조회 → Directions API 경로 표시
```

---

## 4. 인덱싱 전략

### 4.1 필수 인덱스
| 테이블 | 인덱스 | 용도 |
|--------|--------|------|
| PARTS | part_name, part_number, oem_part_no | 검색 성능 |
| SUPPLIER_PARTS | supplier_id, part_id | 공급사별 부품 조회 |
| RFQ | buyer_id, rfq_status | Buyer RFQ 조회 |
| QUOTES | rfq_id, supplier_id | 견적 비교 |
| PURCHASE_ORDERS | buyer_id, po_status | PO 현황 |
| SHIPMENTS | po_id, tracking_number | 배송 추적 |
| RECEIVINGS | buyer_id, shipment_id | 입고 현황 |
| SUPPLIER_RATINGS | supplier_id | 협력사 평가 |

---

## 5. 데이터 보안

### 5.1 민감 정보
- **비밀번호**: 암호화 저장 (선택사항)
- **이미지**: Base64 인코딩 (LONGTEXT)
- **거래금액**: DECIMAL로 정확한 금액 계산

### 5.2 접근 제어
- **Buyer**: 자신의 RFQ/PO/입고/평가만 조회 가능
- **Supplier**: 자신의 QUOTES/출하만 조회 가능
- **관리자**: 모든 테이블 조회 가능

---

## 6. 성능 최적화

### 6.1 쿼리 최적화
- **페이지네이션**: LIMIT/OFFSET (부품 50,000건)
- **컬럼 선택**: SELECT * 대신 필요한 컬럼만 선택
- **JOIN 최소화**: 필요시에만 JOIN

### 6.2 데이터베이스 유지보수
- **정기적 백업**: 일일 자동 백업
- **데이터 정제**: 불필요한 거래 데이터 아카이빙
- **인덱스 재구축**: 월 1회 인덱스 REBUILD

---

**마지막 업데이트**: 2026-10-06 / 구현 현황 기반 완전 재작성
