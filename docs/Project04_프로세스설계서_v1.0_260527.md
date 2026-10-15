# 자동차 부품 B2B Open Market - 프로세스 설계서

**파일 위치**: `docs/Project04_프로세스설계서_v1.0_260527.md`  
**작성일**: 2026-10-06 (구현 현황 기반 재작성)
**버전**: v2.0 (Project04 비즈니스 프로세스)
**설명**: 자동차 부품 B2B Open Market의 거래 프로세스 및 배송 추적 프로세스

---

## 1. 핵심 비즈니스 프로세스

### 1.1 부품 거래 프로세스 (End-to-End)
```
[Buyer]                          [Supplier]
  ↓
1. 부품 검색
   └─ partSearch.jsp
   └─ 50,000개 부품에서 검색
  ↓
2. RFQ 작성
   └─ rfq.jsp
   └─ 부품선택 → 수량/목표가격/납기일 입력
   └─ RFQ 테이블에 INSERT
   └─ Supplier에게 요청
                                  ↓
                             3. RFQ 접수
                                  └─ supplierRfqList.jsp
                                  └─ 접수한 RFQ 목록 조회
  ↓
                             4. 견적 작성
                                  └─ supplierQuoteList.jsp
                                  └─ 단가/수량/납기일 입력
                                  └─ QUOTES 테이블에 INSERT
  ↓
5. 견적 비교
   └─ quoteCompare.jsp
   └─ 여러 공급사 견적 비교
   └─ 최적 견적 선택
  ↓
6. PO 발주
   └─ purchaseOrder.jsp
   └─ 견적선택 → 배송주소 → 발주
   └─ PURCHASE_ORDERS 테이블에 INSERT
                                  ↓
                             7. 수주 확인
                                  └─ supplierOrderList.jsp
                                  └─ 수주 현황 조회
  ↓
                             8. 출하 처리
                                  └─ shipmentDetail.jsp
                                  └─ 송장번호 + 택배사 기록
                                  └─ SHIPMENTS 테이블에 INSERT
  ↓
9. 입고 등록
   └─ receiving.jsp
   └─ 배송 → 입고 수량 입력
   └─ RECEIVINGS 테이블에 INSERT
  ↓
10. 품질 검수
    └─ inspection.jsp
    └─ 합격/불합격 판정
    └─ INSPECTIONS 테이블에 INSERT
  ↓
11. 협력사 평가
    └─ rating.jsp
    └─ 품질/납기/가격/협력도 점수 입력
    └─ SUPPLIER_RATINGS 테이블에 INSERT
  ↓
12. 거래 완료
```

### 1.2 배송 추적 프로세스 ✨
```
[Supplier]
  ↓
1. 출하 처리
   └─ shipmentDetail.jsp
   └─ 송장번호: 1234567890
   └─ 택배사: 대한통운
   └─ SHIPMENTS 테이블 UPDATE
  ↓
[Buyer]
  ↓
2. 배송 현황 조회
   └─ receivingDetail.jsp
   └─ "배송 현황 조회" 버튼 클릭
   └─ 송장번호 + 택배사 입력
  ↓
3. DeliveryAPI 호출 (백엔드)
   └─ POST https://api.deliveryapi.co.kr/tracking/trace
   └─ {"items": [{"courierCode": "cjgls", "trackingNumber": "1234567890"}]}
   └─ 응답: {"events": [{상태, 시간, 위치, 메모}, ...]}
  ↓
4. 배송 정보 테이블 표시
   └─ receivingDetail.jsp
   └─ 테이블: 상태 | 시간 | 위치 | 메모
   └─ 1행: 배송중 | 14:30 | 강남배송센터 | ...
   └─ 2행: 배송중 | 13:00 | 서울물류센터 | ...
  ↓
5. Directions API 호출 (프론트엔드)
   └─ GET /map-direction-15/v1/driving
   └─ ?start=37.4979,127.0276&goal=37.5665,126.9780&option=trafast
   └─ 응답: {"route": {"trafast": [{"path": [[위도,경도], ...]}]}}
  ↓
6. Naver Map 렌더링
   └─ 지도 컨테이너에 Naver Map 생성
   └─ Polyline 그리기
     ├─ 배송완료 구간: 초록색 (#10b981)
     ├─ 배송중 구간: 파란색 (#2c70b5)
  ↓
7. 마커 표시 (SVG)
   └─ 배송완료 지점: 체크 마커 (✓)
   └─ 배송중 지점: 핀 마커
   └─ 현재위치: 펄스 마커 (펄스 애니메이션)
  ↓
8. 범례 표시
   └─ 지도 우측 상단에 범례 박스
   └─ 배송완료 / 배송중 / 현재위치
```

---

## 2. 상태 다이어그램

### 2.1 RFQ 상태
```
작성 → 공개 → 마감
(open)   (open)  (closed)
 ↓       ↓        ↓
rfq.jsp  supplierQuoteList.jsp
```

### 2.2 PO 상태
```
발주 → 배송 → 입고 → 검수 → 완료
(ordered) (shipped) (received) (inspected) (completed)
```

### 2.3 배송 상태
```
접수 → 배송중 → 배송완료
(pending) (transit) (delivered)
```

---

## 3. 데이터 흐름 다이어그램

### 3.1 거래 데이터 흐름
```
PARTS (부품)
  ├─ part_id = PK
  └─ part_name = 검색용
      ↓
SUPPLIER_PARTS (공급사별 가격)
  ├─ supplier_id + part_id = 1:N 관계
  └─ unit_price = 견적용
      ↓
RFQ (수요 요청)
  ├─ rfq_id = PK
  ├─ buyer_id + part_id = 외래키
  └─ request_qty + target_price + quote_deadline
      ↓
QUOTES (견적)
  ├─ quote_id = PK
  ├─ rfq_id + supplier_id = 외래키
  └─ unit_price + delivery_date
      ↓
PURCHASE_ORDERS (발주)
  ├─ po_id = PK
  ├─ buyer_id + quote_id = 외래키
  └─ quantity + po_amount (자동 계산)
      ↓
SHIPMENTS (출하)
  ├─ shipment_id = PK
  ├─ supplier_id + po_id = 외래키
  └─ tracking_number + courier_company
      ↓
RECEIVINGS (입고)
  ├─ receiving_id = PK
  ├─ buyer_id + shipment_id = 외래키
  └─ received_qty + receiving_date
      ↓
INSPECTIONS (검수)
  ├─ inspection_id = PK
  └─ inspection_result + pass_qty + defect_qty
```

### 3.2 배송 추적 데이터 흐름
```
SHIPMENTS (tracking_number + courier_company)
  ↓
DeliveryAPI
  ├─ 요청: {courierCode, trackingNumber}
  └─ 응답: {events: [{status, time, location, memo}, ...]}
      ↓
Directions API
  ├─ 요청: {start: 37.4979,127.0276, goal: 37.5665,126.9780}
  └─ 응답: {route: {trafast: [{path: [[위도,경도], ...]}]}}
      ↓
Naver Map
  ├─ Polyline 그리기
  ├─ 마커 표시
  └─ 범례 표시
```

---

## 4. 액터별 프로세스

### 4.1 Buyer 프로세스
1. **부품 검색** → partSearch.jsp에서 50,000개 부품 검색
2. **RFQ 작성** → rfq.jsp에서 부품선택 → 수량/가격/납기 입력
3. **견적 비교** → quoteCompare.jsp에서 여러 공급사 견적 비교
4. **PO 발주** → purchaseOrder.jsp에서 최적 견적 선택 → 발주
5. **배송 추적** → receivingDetail.jsp에서 배송 현황 실시간 조회
6. **입고 등록** → receiving.jsp에서 수령 → 입고 기록
7. **검수** → inspection.jsp에서 품질 검수
8. **평가** → rating.jsp에서 협력사 평가

### 4.2 Supplier 프로세스
1. **부품 등록** → supplierPartEdit.jsp에서 부품 등록/수정/삭제
2. **RFQ 접수** → supplierRfqList.jsp에서 접수한 RFQ 확인
3. **견적 작성** → supplierQuoteList.jsp에서 견적 제시
4. **수주 확인** → supplierOrderList.jsp에서 수주 현황 확인
5. **출하 처리** → shipmentDetail.jsp에서 배송 정보 기록
6. **배송 추적** → shipmentDetail.jsp에서 배송 상태 확인

---

## 5. 에러 처리 프로세스

### 5.1 배송 추적 에러
```
DeliveryAPI 호출 실패
  ├─ 유효하지 않은 송장번호
  │   └─ 오류 메시지: "유효하지 않은 송장번호입니다"
  ├─ 네트워크 타임아웃
  │   └─ 오류 메시지: "배송 정보 조회 중 오류"
  └─ API 서버 오류
      └─ 기본 서울 중심 지도만 표시

Directions API 호출 실패
  ├─ 경로가 없는 경우 (섬 등)
  │   └─ Polyline 미표시, 지도만 표시
  └─ API 서버 오류
      └─ 마커만 표시
```

### 5.2 입력 검증
```
필수값 미입력
  ├─ RFQ: 부품 선택, 수량, 납기일
  │   └─ "필수 항목을 입력하세요"
  ├─ PO: 배송주소
  │   └─ "배송주소를 입력하세요"
  └─ 부품 등록: 부품명, Part No
      └─ "필수 항목을 입력하세요"

중복 데이터
  └─ 이미 생성된 RFQ/PO
      └─ "이미 존재하는 데이터입니다"
```

---

## 6. 시간 흐름

### 6.1 평균 소요 시간
| 단계 | 소요 시간 |
|------|---------|
| 부품 검색 | 1초 |
| RFQ 작성 | 2분 |
| 견적 받기 | 1-3시간 |
| 견적 비교 | 5분 |
| PO 발주 | 1분 |
| 배송 (평균) | 3-5일 |
| 배송 추적 조회 | 실시간 |
| 입고 등록 | 1분 |
| 검수 | 30분 |
| **전체 거래** | **3-5일** |

### 6.2 배송 추적 시간대
```
09:00 - 배송 접수 (대전센터)
       ↓
11:00 - 배송 진행 (서울물류센터)
       ↓
13:00 - 배송 진행 (강남배송센터)
       ↓
14:30 - 배송 완료 (배송지)
```

---

## 7. 주요 의사결정 포인트

### 7.1 견적 선택
**의사결정**: 단가 vs 납기일 vs 공급사 신뢰도
- 저가 공급사 선택 → 빠른 납기 가능
- 고가 공급사 선택 → 품질 우수
- 평가 등급 공급사 선택 → 신뢰도 높음

### 7.2 검수 판정
**의사결정**: 합격 vs 불합격
- 합격 → 다음 단계 (평가)
- 불합격 → 클레임 발생

### 7.3 평가 점수
**의사결정**: 협력사별 만족도 평가
- A등급 (90~100점) → 우수 공급사
- B등급 (80~89점) → 양호 공급사
- C등급 (70~79점) → 보통 공급사
- D등급 (60~69점) → 미흡 공급사

---

**마지막 업데이트**: 2026-10-06 / 구현 현황 기반 완전 재작성
