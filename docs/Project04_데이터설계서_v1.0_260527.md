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
CREATE TABLE BUYERS (
  buyer_id VARCHAR(50) PRIMARY KEY,
  company_name VARCHAR(100) NOT NULL,
  manager_name VARCHAR(50),
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(20),
  address VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```
**용도**: 구매업체 정보 저장
**인덱스**: buyer_id (PK), email (UNIQUE)

### 2.2 SUPPLIERS (공급업체)
```sql
CREATE TABLE SUPPLIERS (
  supplier_id VARCHAR(50) PRIMARY KEY,
  company_name VARCHAR(100) NOT NULL,
  business_no VARCHAR(20),
  certifications TEXT,
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(20),
  address VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```
**용도**: 공급업체 정보 저장
**인덱스**: supplier_id (PK), email (UNIQUE)

### 2.3 PARTS (부품 마스터)
```sql
CREATE TABLE PARTS (
  part_id VARCHAR(50) PRIMARY KEY,
  part_number VARCHAR(50) UNIQUE NOT NULL,
  oem_part_no VARCHAR(50),
  part_name VARCHAR(100) NOT NULL,
  category VARCHAR(50),
  specification TEXT,
  material VARCHAR(100),
  weight_kg DECIMAL(10,2),
  part_image LONGTEXT,  -- Base64 인코딩 이미지
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_part_name (part_name),
  INDEX idx_part_number (part_number),
  INDEX idx_oem_part_no (oem_part_no)
);
```
**용도**: 50,000개 차량 부품 정보
**인덱스**: part_id (PK), part_number (UNIQUE), part_name, oem_part_no (검색 성능)
**이미지**: Base64 인코딩된 PNG/JPG 이미지 (10MB 이하)

### 2.4 SUPPLIER_PARTS (공급사별 부품)
```sql
CREATE TABLE SUPPLIER_PARTS (
  supplier_part_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id VARCHAR(50) NOT NULL,
  part_id VARCHAR(50) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  stock_qty INT DEFAULT 0,
  lead_time_days INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id),
  FOREIGN KEY (part_id) REFERENCES PARTS(part_id),
  UNIQUE KEY unique_supplier_part (supplier_id, part_id),
  INDEX idx_part_id (part_id),
  INDEX idx_supplier_id (supplier_id)
);
```
**용도**: 공급사별 부품, 단가, 재고 관리
**인덱스**: PK, UNIQUE (supplier_id + part_id), part_id, supplier_id

### 2.5 RFQ (수요 요청)
```sql
CREATE TABLE RFQ (
  rfq_id VARCHAR(50) PRIMARY KEY,
  buyer_id VARCHAR(50) NOT NULL,
  part_id VARCHAR(50) NOT NULL,
  request_qty INT NOT NULL,
  target_price DECIMAL(12,2),
  quote_deadline DATE,
  rfq_status VARCHAR(20) DEFAULT 'open',  -- open/closed
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (buyer_id) REFERENCES BUYERS(buyer_id),
  FOREIGN KEY (part_id) REFERENCES PARTS(part_id),
  INDEX idx_buyer_id (buyer_id),
  INDEX idx_part_id (part_id),
  INDEX idx_rfq_status (rfq_status)
);
```
**용도**: Buyer의 수요 요청
**인덱스**: rfq_id (PK), buyer_id, part_id, rfq_status

### 2.6 QUOTES (견적)
```sql
CREATE TABLE QUOTES (
  quote_id VARCHAR(50) PRIMARY KEY,
  rfq_id VARCHAR(50) NOT NULL,
  supplier_id VARCHAR(50) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  quantity INT NOT NULL,
  delivery_date DATE,
  quote_status VARCHAR(20) DEFAULT 'submitted',  -- submitted/accepted/rejected
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (rfq_id) REFERENCES RFQ(rfq_id),
  FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id),
  INDEX idx_rfq_id (rfq_id),
  INDEX idx_supplier_id (supplier_id),
  INDEX idx_quote_status (quote_status)
);
```
**용도**: Supplier의 견적
**인덱스**: quote_id (PK), rfq_id, supplier_id, quote_status

### 2.7 PURCHASE_ORDERS (발주)
```sql
CREATE TABLE PURCHASE_ORDERS (
  po_id VARCHAR(50) PRIMARY KEY,
  buyer_id VARCHAR(50) NOT NULL,
  quote_id VARCHAR(50) NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(12,2),
  po_amount DECIMAL(14,2),  -- quantity * unit_price
  po_date DATE,
  po_status VARCHAR(20) DEFAULT 'ordered',  -- ordered/shipped/received/completed
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (buyer_id) REFERENCES BUYERS(buyer_id),
  FOREIGN KEY (quote_id) REFERENCES QUOTES(quote_id),
  INDEX idx_buyer_id (buyer_id),
  INDEX idx_quote_id (quote_id),
  INDEX idx_po_status (po_status)
);
```
**용도**: Buyer의 발주
**인덱스**: po_id (PK), buyer_id, quote_id, po_status

### 2.8 SHIPMENTS (출하)
```sql
CREATE TABLE SHIPMENTS (
  shipment_id VARCHAR(50) PRIMARY KEY,
  supplier_id VARCHAR(50) NOT NULL,
  po_id VARCHAR(50) NOT NULL,
  shipment_qty INT NOT NULL,
  shipment_date DATE,
  shipment_address VARCHAR(255),
  tracking_number VARCHAR(100),
  courier_company VARCHAR(50),  -- 택배사 (대한통운, CJ대한통운 등)
  shipment_status VARCHAR(20) DEFAULT 'pending',  -- pending/shipped/delivered
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id),
  FOREIGN KEY (po_id) REFERENCES PURCHASE_ORDERS(po_id),
  INDEX idx_supplier_id (supplier_id),
  INDEX idx_po_id (po_id),
  INDEX idx_shipment_status (shipment_status),
  INDEX idx_tracking_number (tracking_number)
);
```
**용도**: Supplier의 출하 정보 및 배송 추적
**인덱스**: shipment_id (PK), supplier_id, po_id, shipment_status, tracking_number
**배송추적**: DeliveryAPI로 tracking_number + courier_company 조합 조회

### 2.9 RECEIVINGS (입고)
```sql
CREATE TABLE RECEIVINGS (
  receiving_id VARCHAR(50) PRIMARY KEY,
  buyer_id VARCHAR(50) NOT NULL,
  shipment_id VARCHAR(50) NOT NULL,
  received_qty INT NOT NULL,
  receiving_date DATE DEFAULT CURDATE(),
  receiving_status VARCHAR(20) DEFAULT 'received',  -- received/inspected/completed
  memo TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (buyer_id) REFERENCES BUYERS(buyer_id),
  FOREIGN KEY (shipment_id) REFERENCES SHIPMENTS(shipment_id),
  INDEX idx_buyer_id (buyer_id),
  INDEX idx_shipment_id (shipment_id),
  INDEX idx_receiving_status (receiving_status)
);
```
**용도**: Buyer의 입고 기록
**인덱스**: receiving_id (PK), buyer_id, shipment_id, receiving_status

### 2.10 INSPECTIONS (품질 검수)
```sql
CREATE TABLE INSPECTIONS (
  inspection_id VARCHAR(50) PRIMARY KEY,
  receiving_id VARCHAR(50) NOT NULL,
  shipment_id VARCHAR(50) NOT NULL,
  inspection_result VARCHAR(20),  -- pass/fail
  pass_qty INT DEFAULT 0,
  fail_qty INT DEFAULT 0,
  fail_reason TEXT,
  inspection_date DATE DEFAULT CURDATE(),
  inspector_name VARCHAR(50),
  memo TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (receiving_id) REFERENCES RECEIVINGS(receiving_id),
  FOREIGN KEY (shipment_id) REFERENCES SHIPMENTS(shipment_id),
  INDEX idx_receiving_id (receiving_id),
  INDEX idx_shipment_id (shipment_id),
  INDEX idx_inspection_result (inspection_result)
);
```
**용도**: 입고된 부품의 품질 검수
**인덱스**: inspection_id (PK), receiving_id, shipment_id, inspection_result

### 2.11 SUPPLIER_RATINGS (협력사 평가)
```sql
CREATE TABLE SUPPLIER_RATINGS (
  rating_id VARCHAR(50) PRIMARY KEY,
  supplier_id VARCHAR(50) NOT NULL,
  buyer_id VARCHAR(50),
  quality_score INT,  -- 1~5 또는 0~100
  delivery_score INT,
  price_score INT,
  cooperation_score INT,
  rating_date DATE DEFAULT CURDATE(),
  grade VARCHAR(10),  -- A/B/C/D
  memo TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id),
  FOREIGN KEY (buyer_id) REFERENCES BUYERS(buyer_id),
  INDEX idx_supplier_id (supplier_id),
  INDEX idx_buyer_id (buyer_id),
  INDEX idx_rating_date (rating_date)
);
```
**용도**: 협력사 평가 기록
**인덱스**: rating_id (PK), supplier_id, buyer_id, rating_date
**등급**: 평균점수 기반 (90~100=A, 80~89=B, 70~79=C, 60~69=D)

### 2.12 CLAIMS (클레임)
```sql
CREATE TABLE CLAIMS (
  claim_id VARCHAR(50) PRIMARY KEY,
  buyer_id VARCHAR(50) NOT NULL,
  po_id VARCHAR(50) NOT NULL,
  claim_reason VARCHAR(255),
  claim_amount DECIMAL(14,2),
  claim_status VARCHAR(20) DEFAULT 'open',  -- open/processing/resolved/closed
  response_memo TEXT,
  claim_date DATE DEFAULT CURDATE(),
  resolution_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (buyer_id) REFERENCES BUYERS(buyer_id),
  FOREIGN KEY (po_id) REFERENCES PURCHASE_ORDERS(po_id),
  INDEX idx_buyer_id (buyer_id),
  INDEX idx_po_id (po_id),
  INDEX idx_claim_status (claim_status),
  INDEX idx_claim_date (claim_date)
);
```
**용도**: Buyer의 클레임 접수 및 처리
**인덱스**: claim_id (PK), buyer_id, po_id, claim_status, claim_date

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
