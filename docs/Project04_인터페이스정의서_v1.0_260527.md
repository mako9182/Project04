# 자동차 부품 B2B Open Market - 인터페이스 정의서

**파일 위치**: `docs/Project04_인터페이스정의서_v1.0_260527.md`  
**작성일**: 2026-10-06 (구현 현황 기반 재작성)
**버전**: v2.0 (Project04 JSP + API)
**설명**: 자동차 부품 B2B Open Market의 JSP 페이지, AJAX API, 외부 API 정의

---

## 1. JSP 페이지 인터페이스

### 1.1 Buyer 페이지 목록
| 페이지 | 파일명 | 기능 | 입력 | 출력 |
|--------|--------|------|------|------|
| 대시보드 | buyerDashboard.jsp | KPI, 최근거래 | - | HTML |
| 부품검색 | partSearch.jsp | 부품 검색 | 검색어 | 부품 테이블 |
| RFQ작성 | rfq.jsp | RFQ 작성 | 부품, 수량, 가격, 납기 | 완료 메시지 |
| RFQ목록 | buyerRfqList.jsp | RFQ 현황 | - | RFQ 테이블 |
| 견적비교 | quoteCompare.jsp | 견적 비교 | RFQ선택 | 견적 테이블 |
| PO발주 | purchaseOrder.jsp | PO 발주 | 견적, 배송주소 | 완료 메시지 |
| PO현황 | buyerPoList.jsp | PO 조회 | - | PO 테이블 |
| 입고 | receiving.jsp | 입고 등록 | 배송선택, 수량 | 완료 메시지 |
| 입고상세 | receivingDetail.jsp | **배송 추적 통합** | 송장번호, 택배사 | 지도 + 테이블 |
| 검수 | inspection.jsp | 품질 검수 | 합격/불합격 | 완료 메시지 |

### 1.2 Supplier 페이지 목록
| 페이지 | 파일명 | 기능 | 입력 | 출력 |
|--------|--------|------|------|------|
| 대시보드 | supplierDashboard.jsp | KPI, 최근거래 | - | HTML |
| 부품목록 | supplierPart.jsp | 부품 목록 | - | 부품 테이블 |
| 부품등록 | supplierPartEdit.jsp | 부품 CRUD | 부품정보, 이미지 | 완료 메시지 |
| RFQ접수 | supplierRfqList.jsp | RFQ 목록 | - | RFQ 테이블 |
| 견적작성 | supplierQuoteList.jsp | 견적 제시 | 단가, 수량, 납기 | 완료 메시지 |
| 수주현황 | supplierOrderList.jsp | 수주 조회 | - | 수주 테이블 |
| 출하상세 | shipmentDetail.jsp | **배송 추적 통합** | 송장번호, 택배사 | 지도 + 테이블 |

---

## 2. AJAX API 정의

### 2.1 배송 추적 API (DeliveryAPI)
**엔드포인트** (JSP 프록시):
```
GET /Project04/receivingDetail.jsp?apiAction=tracking&trackingNo=...&courierCode=...
```

**요청 파라미터**:
```
- trackingNo: 송장번호 (필수)
- courierCode: 택배사 코드 (필수)
  ├─ cjgls (CJ대한통운)
  ├─ lotte (롯데택배)
  ├─ epost (우체국)
  ├─ dhl (DHL)
  └─ fedex (페덱스)
```

**응답 (JSON)**:
```json
{
  "data": [{
    "events": [
      {
        "status": "배송중",
        "statusCode": "transit",
        "time": "2026-10-06 14:30",
        "location": "강남배송센터",
        "description": "배송 중입니다"
      },
      {
        "status": "배송완료",
        "statusCode": "delivered",
        "time": "2026-10-06 16:00",
        "location": "배송지",
        "description": "배송이 완료되었습니다"
      }
    ]
  }],
  "currentLocation": "37.5665,126.9780"
}
```

**에러 응답**:
```json
{
  "error": true,
  "message": "유효하지 않은 송장번호이거나 택배사명입니다"
}
```

### 2.2 경로 표시 API (Directions API)
**엔드포인트** (JSP 프록시):
```
GET /Project04/receivingDetail.jsp?apiAction=directions&start=37.4979,127.0276&goal=37.5665,126.9780
```

**요청 파라미터**:
```
- start: 출발지 (위도,경도)
- goal: 도착지 (위도,경도)
```

**응답 (JSON)**:
```json
{
  "route": {
    "trafast": [{
      "path": [
        [37.4979, 127.0276],
        [37.5100, 127.0350],
        [37.5200, 127.0400],
        [37.5665, 126.9780]
      ],
      "distance": 25000,
      "duration": 1800000
    }]
  }
}
```

---

## 3. JavaScript AJAX 호출

### 3.1 배송 추적 조회
```javascript
function trackingShipment() {
  var trackingNo = document.getElementById('trackingNoInput').value;
  var courierSelect = document.getElementById('courierSelect').value;
  
  var url = '/Project04/receivingDetail.jsp?apiAction=tracking&trackingNo=' 
    + encodeURIComponent(trackingNo) 
    + '&courierCode=' + encodeURIComponent(courierSelect);
  
  fetch(url)
    .then(response => response.text())
    .then(text => {
      const data = JSON.parse(text);
      displayTrackingInfo(data);  // 배송 정보 테이블 표시
      displayTrackingMap(data);   // 지도 표시
    })
    .catch(error => console.error('Error:', error));
}
```

### 3.2 경로 표시
```javascript
function getDirectionsAndDraw(map, start, goal, color, opacity) {
  var url = '/Project04/receivingDetail.jsp?apiAction=directions&start=' 
    + encodeURIComponent(start) 
    + '&goal=' + encodeURIComponent(goal);
  
  fetch(url)
    .then(response => response.json())
    .then(data => {
      if (data.route && data.route.trafast && data.route.trafast[0]) {
        var path = data.route.trafast[0].path;
        var polylinePath = path.map(coord => new naver.maps.LatLng(coord[1], coord[0]));
        
        var polyline = new naver.maps.Polyline({
          path: polylinePath,
          map: map,
          strokeColor: color,
          strokeWeight: 4,
          strokeOpacity: opacity
        });
      }
    });
}
```

---

## 4. 데이터 입출력 인터페이스

### 4.1 RFQ 작성 폼 입출력
**입력**:
```
- 부품: [부품선택]
- 수량: [___] 개
- 목표가격: [___] 원
- 납기일: [____-__-__]
- [RFQ작성] 버튼
```

**출력**:
```
DB 저장: INSERT INTO RFQ (rfq_id, buyer_id, part_id, request_qty, target_price, quote_deadline, created_at)
메시지: "RFQ가 생성되었습니다"
```

### 4.2 배송 추적 입출력
**입력**:
```
- 송장번호: [__________]
- 택배사: [드롭다운]
- [조회] 버튼
```

**출력**:
```
테이블:
┌─────────────────────────────────┐
│ 상태 | 시간 | 위치 | 메모       │
├─────────────────────────────────┤
│ 배송중 | 14:30 | 강남센터 | ... │
│ 배송완료 | 16:00 | 배송지 | ... │
└─────────────────────────────────┘

지도:
- Naver Map 렌더링
- Polyline (초록색/파란색)
- 마커 (체크/핀/펄스)
- 범례 (우측 상단)
```

---

## 5. 데이터 포맷 정의

### 5.1 날짜 포맷
```
YYYY-MM-DD (HTML input type="date")
예: 2026-10-06

표시: YYYY년 MM월 DD일
예: 2026년 10월 06일
```

### 5.2 금액 포맷
```
숫자: 쉼표 포함
예: 1,000원, 10,000원, 1,000,000원

DB: DECIMAL(12,2) - 소수점 2자리까지
```

### 5.3 이미지 포맷
```
저장: Base64 인코딩 (LONGTEXT)
표시: <img src="data:image/png;base64,..." />

크기 제한: 10MB 이하
확장자: .jpg, .png, .gif
```

---

## 6. 외부 API 스펙

### 6.1 DeliveryAPI
- **제공사**: DeliveryAPI
- **엔드포인트**: `https://api.deliveryapi.co.kr/tracking/trace`
- **인증**: Basic Auth (API Key + Secret)
- **메소드**: POST
- **타임아웃**: 10초
- **재시도**: 최대 3회

### 6.2 Naver Maps Directions API
- **제공사**: Naver Cloud Platform
- **엔드포인트**: `https://maps.apigw.ntruss.com/map-direction-15/v1/driving`
- **인증**: x-ncp-apigw-api-key-id, x-ncp-apigw-api-key
- **메소드**: GET
- **타임아웃**: 10초
- **옵션**: trafast (최단 시간)

### 6.3 Naver Maps JavaScript API
- **버전**: v3
- **스크립트**: `https://openapi.map.naver.com/openapi/v3/maps.js`
- **기능**: Map, Polyline, Marker, InfoWindow

---

## 7. 에러 코드 및 메시지

### 7.1 성공 (200)
```
200 OK - 요청 성공
```

### 7.2 클라이언트 에러 (400)
```
400 Bad Request - 잘못된 파라미터
  예: 송장번호 미입력, 택배사 미선택

404 Not Found - 배송 정보 없음
  예: "유효하지 않은 송장번호입니다"
```

### 7.3 서버 에러 (500)
```
500 Internal Server Error - 서버 오류
  예: "배송 정보 조회 중 오류가 발생했습니다"
```

---

**마지막 업데이트**: 2026-10-06 / 구현 현황 기반 완전 재작성
