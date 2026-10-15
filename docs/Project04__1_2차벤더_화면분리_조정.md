# Project04 - 1·2차 벤더 화면분리 조정

## 1. 첫 화면도 분리했습니다

portal.jsp에서 사용자가 프로그램을 선택합니다.

```
┌──────────────────────────────────────────────┐
│       자동차 부품 B2B Open Market           │
├─────────────────────┬────────────────────────┤
│   수요자 Buyer      │    공급자 Supplier     │
│                     │                        │
│ 부품검색            │ 부품등록               │
│ RFQ                 │ 가격/재고관리          │
│ 견적비교            │ RFQ 접수               │
│ PO                  │ 견적작성               │
│ 입고/검수           │ 수주/출하              │
│                     │                        │
│ [Buyer 시스템]      │ [Supplier 시스템]      │
└─────────────────────┴────────────────────────┘
```

## 2. 수요자(Buyer) 화면

문서에서 정의한 부품검색 → 공급업체 비교 → RFQ → 견적비교 → 발주 → 입고/검수 흐름을 Buyer 전용 메뉴로 분리했습니다.

**Buyer Dashboard**
- 회사정보
- 부품 통합검색
- RFQ 작성
- RFQ 현황
- 견적 비교
- PO 작성
- 발주현황
- 입고
- 품질검수
- 클레임
- 공급업체 평가

Buyer 화면은 파란색 계열 UI로 만들었습니다.

## 3. 공급자(Supplier) 화면

Supplier는 문서의 회사등록 → 부품등록 → 가격·재고관리 → RFQ 확인 → 견적 제출 → 수주 → 출하 구조를 적용했습니다.

**Supplier Dashboard**
- 회사정보
- 신규 Part Master
- 등록 부품·가격·재고
- RFQ 접수
- 견적 작성
- 견적 현황
- 수주현황
- 출하관리
- 거래이력

Supplier 화면은 녹색 계열 UI로 구분했습니다.

## 4. 화면만 나누고 DB는 공통입니다

이 부분이 중요합니다. Buyer DB와 Supplier DB를 따로 만들지는 않았습니다.

```
                 공통 PART
                    │
Buyer ── RFQ ── Quote ── Supplier
  │                   │
  └────── PO ─────────┘
          │
       Shipment
          │
      Receiving
          │
      Inspection
          │
        Rating
```

즉,

`PART_ID → RFQ_ID → QUOTE_ID → PO_ID → SHIPMENT_ID`

로 연결됩니다. 문서에서도 동일 부품을 여러 Supplier가 공급할 수 있기 때문에 PART와 SUPPLIER_PART를 분리하는 것이 중요하다고 정의하고 있습니다.

| 구분 | 첫 화면 JSP | 역할 |
|---|---|---|
| 전체 시스템 | portal.jsp | 수요자/공급자 시스템 선택 |
| 수요자(Buyer) | buyerDashboard.jsp | 수요자 전용 메인화면 |
| 공급자(Supplier) | supplierDashboard.jsp | 공급자 전용 메인화면 |

즉, 수요자 프로그램을 별도로 실행한다면 첫 화면은:

`http://localhost:8080/Project04/buyerDashboard.jsp`

이고, 공급자 프로그램의 첫 화면은:

`http://localhost:8080/Project04/supplierDashboard.jsp`

입니다.

현재 index.jsp는 먼저 portal.jsp로 이동하도록 되어 있어서 전체 시스템으로 접속하면 “수요자 Buyer / 공급자 Supplier” 선택 화면이 먼저 나옵니다.
