# 자동차 부품 B2B Open Market - UI 입력-프로세스-출력 분석

**파일 위치**: `docs/Project04_UI입력출력프로세스분석.md`
**작성일**: 2026-10-15
**버전**: v1.1
**설명**: 현재 Project04 JSP 화면별 입력 필드, 처리 방식, 출력, 사용 테이블 정리 (Buyer/Supplier 구조)

---

## 확인 기준

- 입력 필드는 각 JSP의 `name=` 속성을 기준으로 적었습니다.
- 사용 테이블은 각 JSP의 SQL 문을 기준으로 적었습니다.
- 확인하지 못한 항목은 각 절에 "확인 필요"로 표시했습니다.

---

## 1. 인증 UI

### 1.1 portal.jsp - 역할 선택
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | Buyer / Supplier 선택 후 해당 로그인 화면으로 이동 |
| **출력** | buyerLogin.jsp 또는 supplierLogin.jsp 이동 |

### 1.2 buyerLogin.jsp / supplierLogin.jsp - 로그인
| 항목 | 내용 |
|---|---|
| **입력** | id, password, role (role은 buyer 또는 supplier로 고정) |
| **프로세스** | loginProcess.jsp에서 역할에 따라 buyers 또는 suppliers 테이블의 password를 PreparedStatement로 조회하고, 일치하면 세션에 role, id 저장. 비밀번호는 평문 비교 |
| **출력** | 성공 시 buyerDashboard.jsp 또는 supplierDashboard.jsp로 이동, 실패 시 로그인 화면으로 복귀 (error 파라미터) |
| **관련 테이블** | buyers, suppliers |

### 1.3 signup.jsp / signupProcess.jsp - 회원가입
| 항목 | 내용 |
|---|---|
| **입력** | id, password, password_confirm, company_name, business_no, representative, manager_name, department, phone, email, address, company_intro, homepage, role (공급사는 certifications 추가) |
| **프로세스** | 아이디 중복 확인(COUNT), 역할에 따라 buyers 또는 suppliers에 INSERT |
| **출력** | 가입 완료 후 로그인 화면으로 이동 |
| **관련 테이블** | buyers, suppliers |

---

## 2. Buyer(구매사) 화면

### 2.1 buyerDashboard.jsp - 대시보드
| 항목 | 내용 |
|---|---|
| **입력** | 없음 (세션의 사용자 ID 사용) |
| **프로세스** | rfq, quotes, purchase_orders, receivings, shipments, claims, parts에서 KPI 집계 |
| **출력** | KPI 카드(진행 중 RFQ, 접수된 견적, 진행 중 발주, 입고 대기, 미결 클레임), 최근 거래 목록 |
| **관련 테이블** | rfq, quotes, purchase_orders, receivings, shipments, claims, parts |
| **주의** | 세션 사용자 ID를 SQL 문자열에 직접 이어 붙임. PreparedStatement 적용 필요 (점검 중) |

### 2.2 partSearch.jsp - 부품 통합검색
| 항목 | 내용 |
|---|---|
| **입력** | q (검색어: 부품명, Part No., OEM No.), price (최대 가격), lead (최대 리드타임) |
| **프로세스** | parts와 supplier_parts 조건 검색 |
| **출력** | Part No., OEM No., 부품명, 카테고리, 차량 유형, 공급업체 수 |
| **관련 테이블** | parts, supplier_parts |

### 2.3 partDetail.jsp - 부품 상세
| 항목 | 내용 |
|---|---|
| **입력** | part_id (URL 파라미터) |
| **프로세스** | 부품 정보와 공급사별 판매 조건 조회 |
| **출력** | 부품 상세 정보, 공급사별 가격 비교 |
| **관련 테이블** | parts, supplier_parts, suppliers |

### 2.4 rfq.jsp - RFQ 작성
| 항목 | 내용 |
|---|---|
| **입력** | part_id, part_name, part_number, request_qty, unit, target_price, desired_delivery_date, delivery_location, required_spec, quote_deadline, vehicle_types |
| **프로세스** | 로그인한 Buyer ID와 함께 rfq에 INSERT |
| **출력** | 등록 완료 메시지, buyerRfqList.jsp 이동 |
| **관련 테이블** | rfq (화면에서 quotes, suppliers도 조회) |
| **확인 필요** | 폼 필드명 vehicle_types와 rfq 테이블 컬럼명 vehicle_type이 다름. 코드에서 매핑 여부 확인 필요 |

### 2.5 buyerRfqList.jsp - RFQ 현황
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 로그인한 Buyer의 RFQ 목록 조회 |
| **출력** | RFQ ID, 부품명, 요청 수량, 견적 건수, 상태, 예상 진행 |
| **관련 테이블** | rfq |

### 2.6 rfqQuoteCompare.jsp - RFQ별 견적 비교
| 항목 | 내용 |
|---|---|
| **입력** | rfq_id (URL 파라미터) |
| **프로세스** | RFQ 정보와 해당 RFQ의 견적 목록 조회 |
| **출력** | 공급사별 단가, 공급 수량, 공급일, MOQ, 배송비 비교 |
| **관련 테이블** | rfq, quotes, suppliers, parts, supplier_parts |

### 2.7 quoteCompare.jsp - 견적 비교
| 항목 | 내용 |
|---|---|
| **입력** | RFQ 선택 |
| **프로세스** | RFQ별 견적 목록 조회 |
| **출력** | 견적 목록 비교 표 |
| **관련 테이블** | rfq, quotes, parts |

### 2.8 purchaseOrder.jsp - 발주 작성
| 항목 | 내용 |
|---|---|
| **입력** | quote_id, supplier_id, part_id, order_qty, unit_price, total_amount, requested_delivery_date, delivery_address, payment_terms, note, order_status |
| **프로세스** | 선택한 견적 정보를 기반으로 purchase_orders에 INSERT |
| **출력** | 발주 완료 메시지, buyerPoList.jsp 이동 |
| **관련 테이블** | purchase_orders (화면에서 quotes, rfq, shipments도 조회) |
| **확인 필요** | total_amount 계산 위치(화면 스크립트 또는 서버)는 코드에서 추가 확인 필요 |

### 2.9 buyerPoList.jsp - 발주 현황
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 로그인한 Buyer의 발주 목록 조회 |
| **출력** | 발주 목록, 발주 상태 |
| **관련 테이블** | purchase_orders |

---

## 3. Supplier(공급사) 화면

### 3.1 supplierDashboard.jsp - 대시보드
| 항목 | 내용 |
|---|---|
| **입력** | 없음 (세션의 사용자 ID 사용) |
| **프로세스** | quotes, purchase_orders, shipments, rfq, supplier_ratings, parts에서 KPI 집계 |
| **출력** | 견적 건수, 수주 건수, 출하 건수, 평균 평점, 최근 거래 목록 |
| **관련 테이블** | quotes, purchase_orders, shipments, rfq, supplier_ratings, parts |
| **주의** | 세션 사용자 ID를 SQL 문자열에 직접 이어 붙임. PreparedStatement 적용 필요 (점검 중) |

### 3.2 part.jsp - 신규 부품 등록
| 항목 | 내용 |
|---|---|
| **입력** | part_number, part_name, oem_part_no, category, sub_category, vehicle_maker, vehicle_model, model_year, engine_model, vehicle_types, specification, material, weight_kg, part_image, drawing_file, sale_price, currency, moq, inventory_qty, safety_stock, daily_capacity, lead_time_days, price_valid_until, production_available, rating |
| **프로세스** | parts와 supplier_parts에 INSERT |
| **출력** | 등록 완료 메시지 |
| **관련 테이블** | parts, supplier_parts |
| **확인 필요** | vehicle_types 폼 필드와 vehicle_type 컬럼명 차이 확인 필요. rating 필드의 용도 확인 필요 |

### 3.3 supplierPartEdit.jsp - 등록 부품 수정
| 항목 | 내용 |
|---|---|
| **입력** | part.jsp와 같은 필드 + part_id, supplier_part_id, 유지할 이미지/도면 인덱스 (keptImageIndexes, keptDrawingIndexes) |
| **프로세스** | parts, supplier_parts UPDATE. 이미지와 도면은 Base64로 변환 후 저장 |
| **출력** | 수정 완료 메시지, supplierParts.jsp 이동 |
| **관련 테이블** | parts, supplier_parts |

### 3.4 supplierParts.jsp / supplierPart.jsp / supplierPartDetail.jsp - 등록 부품 목록·상세
| 항목 | 내용 |
|---|---|
| **입력** | 없음 (상세는 part_id URL 파라미터) |
| **프로세스** | 로그인한 Supplier가 등록한 부품 목록과 상세 조회 |
| **출력** | 부품 목록, 상세 화면(읽기 전용) |
| **관련 테이블** | parts, supplier_parts, suppliers |
| **확인 필요** | supplierParts.jsp와 supplierPart.jsp의 역할 차이 확인 필요 (두 파일 모두 메뉴에서 연결됨) |

### 3.5 supplierRfqList.jsp - RFQ 접수
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 취급 부품에 대해 접수된 RFQ 목록 조회 |
| **출력** | RFQ 목록, 견적 작성 화면 이동 |
| **관련 테이블** | rfq, quotes |

### 3.6 quote.jsp - 견적 작성
| 항목 | 내용 |
|---|---|
| **입력** | form_mode, rfq_id, quote_id, supplier_id, quote_price, supply_qty, supply_date, moq, shipping_cost, payment_terms, valid_until, note |
| **프로세스** | 견적 INSERT (form_mode에 따라 신규/수정 구분) |
| **출력** | 견적 제출 완료 메시지, supplierQuoteList.jsp 이동 |
| **관련 테이블** | quotes (화면에서 rfq, parts도 조회) |

### 3.7 supplierQuoteList.jsp - 견적 현황
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 제출한 견적과 수주 여부 조회 |
| **출력** | 견적 목록, 상태 |
| **관련 테이블** | quotes, purchase_orders |

### 3.8 supplierOrderList.jsp / supplierOrderDetail.jsp - 수주 현황·상세
| 항목 | 내용 |
|---|---|
| **입력** | 없음 (상세는 PO ID URL 파라미터) |
| **프로세스** | 수주된 발주 목록과 상세 조회 |
| **출력** | 수주 목록, 발주 상세 (발주자, 부품, 수량, 금액) |
| **관련 테이블** | purchase_orders, quotes, buyers, parts |

### 3.9 shipment.jsp - 출하 등록
| 항목 | 내용 |
|---|---|
| **입력** | po_id, shipment_qty, shipment_date, carrier (택배사 선택), carrier_custom (직접 입력), tracking_no, eta, shipment_status, shipment_from_address, shipment_to_address |
| **프로세스** | shipments에 INSERT |
| **출력** | 출하 등록 완료 메시지 |
| **관련 테이블** | shipments (화면에서 purchase_orders, receivings, buyers, suppliers도 조회) |

### 3.10 shipmentDetail.jsp - 출하 상세·배송 추적
| 항목 | 내용 |
|---|---|
| **입력** | shipment_id (URL 파라미터). 배송 조회 버튼 입력: 송장번호, 택배사 |
| **프로세스** | 출하 정보 조회 후 DeliveryAPI로 배송 상태 조회, Naver Maps Directions로 경로 조회 |
| **출력** | 배송 이벤트 표(상태, 시간, 위치, 메모), 지도(경로, 마커, 범례) |
| **관련 테이블** | shipments, purchase_orders, parts, buyers, suppliers |
| **외부 API** | DeliveryAPI(배송 조회), Naver Maps(지도·경로). 키는 .env에서 읽음 |

### 3.11 supplierShipmentList.jsp - 출하 현황
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 출하 목록 조회 |
| **출력** | 출하 목록, 상태 |
| **관련 테이블** | shipments, purchase_orders |

---

## 4. 입고·검수 UI (Buyer)

### 4.1 receivingList.jsp - 입고 목록
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 발주별 입고 기록 조회 |
| **출력** | 입고 목록 (발주 ID, 입고 수량, 상태) |
| **관련 테이블** | purchase_orders, receivings |

### 4.2 receiving.jsp - 입고 등록
| 항목 | 내용 |
|---|---|
| **입력** | po_id, actual_receiving_date, receiving_qty, receiving_status |
| **프로세스** | receivings에 INSERT |
| **출력** | 입고 등록 완료 메시지 |
| **관련 테이블** | receivings (화면에서 purchase_orders, shipments, inspections도 조회) |

### 4.3 receivingDetail.jsp - 입고 상세·배송 추적
| 항목 | 내용 |
|---|---|
| **입력** | receiving_id (URL 파라미터). 배송 조회 버튼 입력: 송장번호, 택배사 |
| **프로세스** | shipmentDetail.jsp와 같은 배송 추적 기능 |
| **출력** | 배송 이벤트 표, 지도(경로, 마커, 범례) |
| **관련 테이블** | receivings, shipments, purchase_orders, parts, suppliers |
| **외부 API** | DeliveryAPI, Naver Maps (주소 좌표 변환은 서버 프록시 apiAction=geocode 경유) |

### 4.4 inspection.jsp - 검수 입력
| 항목 | 내용 |
|---|---|
| **입력** | receiving_id, inspection_result, pass_qty, defect_qty, inspection_note |
| **프로세스** | inspections에 INSERT |
| **출력** | 검수 결과 저장 완료 메시지 |
| **관련 테이블** | inspections (화면에서 receivings, purchase_orders도 조회) |

### 4.5 inspectionList.jsp - 검수 목록
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 검수 기록 조회 |
| **출력** | 검수 목록 (입고 ID, 합격 수량, 불량 수량, 결과) |
| **관련 테이블** | inspections, receivings, purchase_orders |

---

## 5. 평가·클레임 UI

### 5.1 rating.jsp - 협력사 평가 입력 (Buyer)
| 항목 | 내용 |
|---|---|
| **입력** | po_id, supplier_id, price_score, quality_score, delivery_score, response_score, overall_score, comment |
| **프로세스** | supplier_ratings에 INSERT |
| **출력** | 평가 저장 완료 메시지 |
| **관련 테이블** | supplier_ratings |
| **확인 필요** | overall_score를 입력 필드로 받는지, 항목 점수로 계산하는지 확인 필요 |

### 5.2 ratingList.jsp - 평가 목록 (Buyer) / supplierRatingList.jsp, supplierRatingDetail.jsp - 받은 평가 (Supplier)
| 항목 | 내용 |
|---|---|
| **입력** | 없음 |
| **프로세스** | 평가 목록과 상세 조회 |
| **출력** | 평가 목록, 항목별 점수, 코멘트 |
| **관련 테이블** | supplier_ratings, suppliers |

### 5.3 rating_ex.jsp - 평가 보조 화면
| 항목 | 내용 |
|---|---|
| **확인 필요** | 화면 용도 확인 필요 (supplier_ratings 저장 처리를 포함) |

### 5.4 claim.jsp - 클레임 등록 (Buyer)
| 항목 | 내용 |
|---|---|
| **입력** | po_id, supplier_id, claim_type, claim_content, created_date |
| **프로세스** | claims에 INSERT |
| **출력** | 클레임 등록 완료 메시지, claimList.jsp 이동 |
| **관련 테이블** | claims (화면에서 purchase_orders, quotes도 조회) |

### 5.5 claimList.jsp - 클레임 목록 (Buyer)
| 항목 | 내용 |
|---|---|
| **입력** | 상태 변경 값 (claim_status), 삭제 요청 (action=delete) |
| **프로세스** | claims 조회, 상태 UPDATE, 삭제 |
| **출력** | 클레임 목록 (발주 ID, 공급사, 유형, 상태) |
| **관련 테이블** | claims, purchase_orders, suppliers |

### 5.6 supplierClaimList.jsp / supplierClaimDetail.jsp - 클레임 응답 (Supplier)
| 항목 | 내용 |
|---|---|
| **입력** | supplier_response, response_date, response_status |
| **프로세스** | 받은 클레임 목록과 상세 조회, claims UPDATE로 응답 저장 |
| **출력** | 응답 저장 완료 메시지 |
| **관련 테이블** | claims |

---

## 6. 관리 도구 UI

### 6.1 init.jsp - DB 생성
| 항목 | 내용 |
|---|---|
| **입력** | action (create: DB 생성, execute: SQL 파일 import) |
| **프로세스** | create: CREATE DATABASE 후 `Project04/DB`의 autoparts_b2b_*.sql에서 CREATE TABLE 실행. execute: 같은 파일들을 mysql 명령으로 import |
| **출력** | 생성·import 결과 목록 |
| **관련 테이블** | 12개 테이블 전체 |

### 6.2 initDb.jsp / resetDb.jsp - 거래 데이터 초기화
| 항목 | 내용 |
|---|---|
| **입력** | mode (full: 회사 계정 포함 삭제, progress: 거래 데이터만 삭제) |
| **프로세스** | 거래 테이블 DELETE (외래키가 없어 순서는 관례 기준) |
| **출력** | 초기화 결과 메시지 |
| **관련 테이블** | 거래 테이블 전체, full 모드에서 buyers, suppliers |

### 6.3 importParts.jsp - 부품 일괄 import
| 항목 | 내용 |
|---|---|
| **입력** | 없음 (`Project04/insert_parts.sql` 파일 읽기) |
| **프로세스** | SQL 파일을 줄 단위로 실행 |
| **출력** | 완료 메시지, 현재 parts 건수 |
| **관련 테이블** | parts |

---

## 7. 공통 UI

| 파일 | 역할 |
|---|---|
| header.jsp | 공통 헤더 |
| buyerHeader.jsp | Buyer 메뉴 (대시보드, 회사정보, 부품검색, RFQ, RFQ 현황, 견적 비교, 발주, 발주현황, 입고, 검수, 클레임, 평가) |
| supplierHeader.jsp | Supplier 메뉴 (대시보드, 회사정보, 신규 부품, 등록 부품, RFQ 접수, 견적 작성, 견적 현황, 수주현황, 출하 현황, 받은 클레임, 받은 평가, 거래이력) |
| db.jsp | `getConnection()`, `close()` 공통 함수 (DB 계정은 env.jsp의 envGet으로 읽음) |
| env.jsp | `.env` 또는 환경 변수에서 값 읽기 |
| style.css | 공통 스타일 (Buyer 파랑, Supplier 초록) |

---

## 8. 데이터베이스 관계 요약

- 테이블 12개: buyers, suppliers, parts, supplier_parts, rfq, quotes, purchase_orders, shipments, receivings, inspections, claims, supplier_ratings
- 거래 흐름: rfq → quotes → purchase_orders → shipments → receivings → inspections → claims / supplier_ratings
- 테이블 간 연결은 ID 컬럼으로 하며, SQL 파일에 외래키(FK) 제약은 정의되어 있지 않습니다.

---

## 9. 요약

- Buyer 화면: 부품 검색, RFQ, 견적 비교, 발주, 입고, 검수, 클레임, 평가
- Supplier 화면: 부품 등록, RFQ 접수, 견적 작성, 수주, 출하, 클레임 응답, 받은 평가, 거래이력
- 확인 필요 항목: vehicle_types 필드명, rating의 overall_score 계산, rating_ex.jsp 용도, supplierParts와 supplierPart의 차이, purchaseOrder의 total_amount 계산 위치

---

**마지막 업데이트**: 2026-10-15
