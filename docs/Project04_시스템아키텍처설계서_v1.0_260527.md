# 자동차 부품 B2B Open Market - 시스템 아키텍처 설계서

**파일 위치**: `docs/Project04_시스템아키텍처설계서_v1.0_260527.md`  
**작성일**: 2026-10-06 (구현 현황 기반 재작성)
**버전**: v2.0 (Project04 JSP 구조)
**설명**: 자동차 부품 B2B Open Market의 4계층 시스템 아키텍처

---

## 1. 시스템 아키텍처 개요

### 1.1 아키텍처 구조 (4계층)
```
┌─────────────────────────────────────────────────────┐
│         Presentation Layer (JSP)                    │
│  - Buyer UI (buyerDashboard.jsp 등, 파란색)         │
│  - Supplier UI (supplierDashboard.jsp 등, 녹색)    │
│  - HTML/CSS/JavaScript 렌더링                       │
├─────────────────────────────────────────────────────┤
│         Business Logic Layer (JSP 로직)             │
│  - RFQ/견적/PO 생성/조회 로직                       │
│  - 배송 추적 정보 처리                              │
│  - DeliveryAPI/Directions API 호출                  │
│  - 평가 점수 계산                                   │
├─────────────────────────────────────────────────────┤
│         Persistence Layer (db.jsp)                  │
│  - Connection 관리 (getConnection())                │
│  - PreparedStatement 사용                           │
│  - 트랜잭션 관리                                     │
│  - 예외 처리                                         │
├─────────────────────────────────────────────────────┤
│         Data Layer (MySQL Database)                 │
│  - autoparts_b2b DB                                 │
│  - 12개 테이블 (BUYERS, SUPPLIERS, PARTS 등)      │
└─────────────────────────────────────────────────────┘
```

### 1.2 기술 스택
| 계층 | 기술 | 버전 | 역할 |
|------|------|------|------|
| **Presentation** | JSP/HTML/CSS | HTML5 | 사용자 인터페이스 |
| **Business** | JavaScript/AJAX | ES5+ | 클라이언트 로직 |
| **Business** | JSP Scriptlet | Java | 서버 로직 |
| **Persistence** | db.jsp | JSP | DB 접근 |
| **Persistence** | JDBC | Java 8+ | DB 드라이버 |
| **Data** | MySQL | 8.0 | 데이터베이스 |
| **WAS** | Apache Tomcat | 9.0 | 웹 서버 |
| **라이브러리** | Gson | 2.10.1 | JSON 처리 |
| **라이브러리** | JSON-Simple | 1.1.1 | JSON 처리 |
| **라이브러리** | COS | - | 파일 업로드 |
| **외부 API** | DeliveryAPI | - | 배송 추적 |
| **외부 API** | Naver Maps | v3 | 지도 표시 |

---

## 2. JSP 파일 구성 (59개)

### 2.1 Buyer 시스템 (파란색, 10개 파일)
| 파일명 | 용도 | 주요 기능 |
|--------|------|---------|
| buyerDashboard.jsp | 메인 화면 | Buyer KPI, 최근 거래 |
| buyerHeader.jsp | 헤더/메뉴 | 메뉴 네비게이션 |
| partSearch.jsp | 부품 검색 | 50,000개 부품 검색 |
| rfq.jsp | RFQ 작성 | 부품선택 → 수량/가격/납기 입력 |
| buyerRfqList.jsp | RFQ 현황 | 자신의 RFQ 목록 조회 |
| quoteCompare.jsp | 견적 비교 | 여러 공급사 견적 비교 |
| purchaseOrder.jsp | PO 발주 | 견적선택 → 발주 |
| buyerPoList.jsp | PO 현황 | 발주 현황 조회 |
| receiving.jsp | 입고 등록 | 배송 → 입고 처리 |
| inspection.jsp | 검수 | 품질 검수 수행 |

### 2.2 Supplier 시스템 (녹색, 7개 파일)
| 파일명 | 용도 | 주요 기능 |
|--------|------|---------|
| supplierDashboard.jsp | 메인 화면 | Supplier KPI, 최근 거래 |
| supplierHeader.jsp | 헤더/메뉴 | 메뉴 네비게이션 |
| supplierPart.jsp | 부품 관리 | 부품 목록 조회 |
| supplierPartEdit.jsp | 부품 등록/수정/삭제 | CRUD 처리 |
| supplierQuoteList.jsp | 견적 작성 | RFQ 접수 → 견적 제시 |
| supplierRfqList.jsp | RFQ 접수 | Supplier가 접수한 RFQ |
| supplierOrderList.jsp | 수주 현황 | 수주 현황 조회 |

### 2.3 상세 페이지 (5개 파일)
| 파일명 | 용도 | 주요 기능 |
|--------|------|---------|
| partDetail.jsp | 부품 상세 | 이미지, 스펙, 공급사별 가격 |
| supplierPartDetail.jsp | 부품 상세 (Supplier) | 자신이 등록한 부품 상세 |
| partEdit.jsp | 부품 수정 | 부품 정보 수정 (기존) |
| receivingDetail.jsp | 입고 상세 | **배송 추적 통합** |
| shipmentDetail.jsp | 출하 상세 | **배송 추적 통합** |

### 2.4 공통/개발 (7개 파일)
| 파일명 | 용도 | 비고 |
|--------|------|------|
| header.jsp | 공통 헤더 | 모든 페이지 포함 |
| portal.jsp | 첫 화면 | Buyer/Supplier 선택 |
| index.jsp | 리다이렉트 | portal.jsp로 이동 |
| initDb.jsp | DB 초기화 | 개발용 (initDb 실행) |
| db.jsp | DB 관리 | 개발용 (테스트 쿼리) |
| style.css | 스타일시트 | 공통 CSS |
| claim.jsp | 클레임 | 클레임 등록·응답·상태 관리 (구현) |

---

## 3. 컴포넌트별 상세 구조

### 3.1 Presentation Layer (JSP)

#### Buyer 화면 흐름
```
portal.jsp (Buyer 선택)
  ↓
buyerDashboard.jsp (Buyer 메인)
  ├─ partSearch.jsp (부품 검색)
  │   └─ partDetail.jsp (부품 상세)
  ├─ rfq.jsp (RFQ 작성)
  ├─ buyerRfqList.jsp (RFQ 목록)
  │   └─ rfq.jsp (RFQ 수정)
  ├─ quoteCompare.jsp (견적 비교)
  ├─ purchaseOrder.jsp (PO 발주)
  ├─ buyerPoList.jsp (PO 현황)
  ├─ receiving.jsp (입고)
  │   └─ receivingDetail.jsp (입고 상세 + 배송추적)
  ├─ inspection.jsp (검수)
  ├─ claim.jsp (클레임)
  └─ rating.jsp (평가)
```

#### Supplier 화면 흐름
```
portal.jsp (Supplier 선택)
  ↓
supplierDashboard.jsp (Supplier 메인)
  ├─ supplierPart.jsp (부품 목록)
  │   ├─ supplierPartEdit.jsp (CREATE 모드)
  │   └─ supplierPartEdit.jsp (EDIT 모드)
  ├─ supplierRfqList.jsp (RFQ 접수 목록)
  ├─ supplierQuoteList.jsp (견적 작성)
  ├─ supplierOrderList.jsp (수주 현황)
  │   └─ shipmentDetail.jsp (출하 상세 + 배송추적)
  └─ supplierHistoryList.jsp (거래 이력)
```

### 3.2 Business Logic Layer (JSP + JavaScript)

#### 배송 추적 로직 (receivingDetail.jsp / shipmentDetail.jsp)
```javascript
// 1. DeliveryAPI 호출
fetch('/Project04/receivingDetail.jsp?apiAction=tracking&trackingNo=...&courierCode=...')
  .then(response => response.json())
  .then(data => {
    // 2. 배송 정보 테이블 표시
    displayTrackingTable(data.events);
    
    // 3. 각 배송 지점에 대해 Directions API 호출
    getDirectionsAndDraw(map, startPoint, endPoint, color);
  });

// 4. 지도에 마커 표시 (SVG)
drawCheckMarker(map, location);    // 배송완료
drawPinMarker(map, location);      // 배송중
drawPulseMarker(map, location);    // 현재위치

// 5. 범례 표시
displayLegend(map);
```

#### 부품 이미지 처리
```javascript
// 이미지 선택 → Base64 변환 → 저장
convertImagesToBase64()
  .then(imageArray => {
    // Base64 이미지 배열을 파이프로 구분하여 저장
    submitForm(); // pipe-separated 형식: img1|img2|...
  });
```

### 3.3 Persistence Layer (db.jsp, 설계안의 DBUtil 역할)

```java
public class DBUtil {
  // DB 연결 획득
  public static Connection getConnection() {
    // 드라이버 로드
    // 연결 생성
    // try-with-resources로 자동 정리
  }
  
  // PreparedStatement로 SQL 주입 방지
  PreparedStatement pstmt = conn.prepareStatement(query);
  pstmt.setString(1, value);
  
  // 결과 처리
  ResultSet rs = pstmt.executeQuery();
  while (rs.next()) { ... }
}
```

---

## 4. 데이터 처리 흐름

### 4.1 RFQ 작성 흐름
```
rfq.jsp (UI)
  ↓
JavaScript: 부품 선택 → 수량/가격/납기 입력
  ↓
JavaScript: form.submit() 호출
  ↓
JSP: request.getParameter() 로 값 수신
  ↓
JSP: INSERT INTO RFQ (sql)
  ↓
DBUtil: PreparedStatement 실행
  ↓
MySQL: RFQ 테이블에 INSERT
  ↓
JSP: "RFQ가 생성되었습니다" 메시지
```

### 4.2 배송 추적 흐름
```
receivingDetail.jsp (UI)
  ↓
JavaScript: "배송 현황 조회" 버튼 클릭
  ↓
JavaScript: fetch(/Project04/receivingDetail.jsp?apiAction=tracking&...)
  ↓
JSP: apiAction=tracking 인 경우 처리
  ↓
JSP: DeliveryAPI 호출
  └─ POST /tracking/trace
  └─ JSON: {"items": [{"courierCode": "...", "trackingNumber": "..."}]}
  ↓
JSP: 응답 결과 (events 배열) JSON으로 반환
  ↓
JavaScript: displayTrackingTable(events)
  ↓
JavaScript: 각 배송 지점의 경로에 대해 Directions API 호출
  ├─ GET /map-direction-15/v1/driving?start=...&goal=...
  ↓
JavaScript: Naver Map 렌더링
  ├─ Polyline 그리기 (경로)
  ├─ 마커 표시 (지점)
  └─ 범례 표시
```

---

## 5. 외부 API 연동

### 5.1 DeliveryAPI
- **엔드포인트**: `https://api.deliveryapi.co.kr/tracking/trace`
- **인증**: Basic Auth (API Key + Secret)
- **요청**: POST JSON
  ```json
  {
    "items": [{
      "courierCode": "cjgls",
      "trackingNumber": "12345678"
    }]
  }
  ```
- **응답**: 배송 상태 배열 (events)
- **처리**: receivingDetail.jsp의 JSP scriptlet에서 처리

### 5.2 Naver Maps Directions API
- **엔드포인트**: `https://maps.apigw.ntruss.com/map-direction-15/v1/driving`
- **인증**: x-ncp-apigw-api-key-id + x-ncp-apigw-api-key
- **요청**: GET
  ```
  ?start=37.5000,126.9000&goal=37.6000,126.8000&option=trafast
  ```
- **응답**: route[0].path (좌표 배열)
- **처리**: receivingDetail.jsp의 JavaScript에서 처리

---

## 6. 보안 아키텍처

### 6.1 SQL 보안
```java
// ❌ SQL 인젝션 취약
String query = "SELECT * FROM PARTS WHERE part_name = '" + partName + "'";

// ✅ PreparedStatement 사용
String query = "SELECT * FROM PARTS WHERE part_name = ?";
pstmt = conn.prepareStatement(query);
pstmt.setString(1, partName);
```

### 6.2 파일 업로드 보안
- 파일 크기 제한: 10MB 이하
- 파일 확장자 검증: .jpg, .png, .gif만 허용
- Base64 인코딩으로 DB 저장

### 6.3 역할 기반 접근 제어 (RBAC)
```javascript
// JSP에서 역할 확인
<%
  String role = request.getParameter("role");
  if ("buyer".equals(role)) {
    // Buyer 화면만 표시
  } else if ("supplier".equals(role)) {
    // Supplier 화면만 표시
  }
%>
```

---

## 7. 성능 최적화

### 7.1 쿼리 최적화
- **인덱싱**: part_name, part_number, supplier_id 등에 인덱스
- **페이지네이션**: LIMIT/OFFSET으로 50,000건 분할 조회
- **SELECT 최소화**: 필요한 컬럼만 선택

### 7.2 캐싱 전략
- **정적 파일**: CSS/JS는 브라우저 캐시 활용
- **부품 데이터**: 자주 조회하지만 변경 적음 → 디스크 캐시 고려

---

**마지막 업데이트**: 2026-10-06 / 구현 현황 기반 완전 재작성
