# 자동차 부품 B2B Open Market - 아키텍처 결정 기록 (ADR)

**파일 위치**: `docs/Project04_ADR_v1.0_260527.md`  
**작성일**: 2026-10-06 (최종 업데이트)
**버전**: v1.1 (Project04 기준)
**설명**: 자동차 부품 B2B Open Market의 주요 기술 결정사항 (JSP, Tomcat, MySQL, DeliveryAPI 등)

---

## ADR 개요

이 문서는 Project04 프로젝트의 중요한 아키텍처 결정사항들을 기록한다. 각 결정에는 배경, 대안, 근거가 포함되어 있다.

---

## ADR-001: 웹 프레임워크 선택 - Java JSP

### 상황
- 학생 프로젝트로 빠른 개발 필요
- 기존 Tomcat 9.0 환경 구성
- 중소 규모 팀 (1명의 AI 에이전트)

### 대안 검토

| 프레임워크 | 장점 | 단점 | 평가 |
|-----------|------|------|------|
| **Java JSP** | 빠른 학습, 기존 환경 활용 | 레거시 기술, 확장성 제한 | ✅ 선택 |
| Spring Boot | 현대적 아키텍처, 커뮤니티 | 학습곡선, 설정 복잡 | △ 고려 |
| Django | 빠른 프로토타이핑 | Python, 성능 | ✗ 제외 |
| Node.js | 모던 스택 | 학습 필요 | ✗ 제외 |

### 결정
**JSP 선택**

### 근거
1. 기존 Tomcat 9.0 환경 활용 (추가 설정 불필요)
2. 간단한 CRUD 작업에 충분
3. 학생 프로젝트의 빠른 개발 가능
4. 향후 Spring으로 마이그레이션 가능한 구조 (계층 분리)

### 영향
- 개발 속도 증가 (빠른 JSP 파일 작성)
- 확장성 제약 (향후 마이크로서비스 전환 시 리팩토링 필요)
- 팀 규모 제약 (소수 인원만 관리 가능)

---

## ADR-002: 데이터베이스 선택 - MySQL 8.0

### 상황
- 관계형 데이터 모델 필요
- ACID 트랜잭션 지원 필요
- 기존 MySQL 환경 구성

### 대안 검토

| DB | 장점 | 단점 | 평가 |
|----|------|------|------|
| **MySQL** | 기존 환경, 안정성, 성능 | 확장성 제한 | ✅ 선택 |
| PostgreSQL | 고급 기능, 확장성 | 학습 필요 | △ 고려 |
| MongoDB | 유연한 스키마 | ACID 약함 | ✗ 제외 |

### 결정
**MySQL 8.0 선택**

### 근거
1. 기존 환경 활용 (추가 라이선스/설정 불필요)
2. 14개 테이블의 명확한 관계 정의 가능
3. 트랜잭션 지원 (입찰 승인, 배송 생성 등)
4. 인덱싱 전략 수립 용이 (성능 최적화)

### 영향
- 안정적인 데이터 관리
- 수평 확장 시 샤딩 고려 필요 (향후)
- 1-2년 내 마이그레이션 불필요

---

## ADR-003: 계층 구조 - 4계층 모델

### 상황
- 복잡한 비즈니스 로직 존재 (GA, 평가 자동화, 배송 추적)
- 코드 재사용성과 유지보수성 필요
- 팀 규모가 작음

### 대안 검토

| 구조 | 계층 수 | 장점 | 단점 |
|------|--------|------|------|
| **4계층** | Presentation, Business, Persistence, Data | 관심사 분리, 재사용성 | 복잡도 |
| 3계층 | Presentation, Business, Data | 간단함 | 유지보수 어려움 |
| 마이크로서비스 | 6+ 계층 | 확장성, 독립 배포 | 오버엔지니어링 |

### 결정
**4계층 모델 선택**

### 근거
1. 비즈니스 로직의 명확한 분리 (GA, 위험도 평가, 자동 계산)
2. 데이터 접근 계층 추상화 (구현: db.jsp의 getConnection)
3. 테스트 용이 (계층별 단위 테스트)
4. 향후 Spring 마이그레이션 용이

### 영향
- 코드 조직화 개선
- 개발자가 관심 계층에 집중 가능
- 초기 개발 속도는 약간 느림 (구조 설계)

---

## ADR-004: 부품 검색 - FULLTEXT vs LIKE

### 상황
- 부품 데이터 50,000건
- 사용자가 2글자 이상 입력할 때 검색
- 응답 시간 < 1초 필요

### 대안 검토

| 방식 | 응답시간 | 정확도 | 구현 복잡도 |
|------|---------|--------|-----------|
| **FULLTEXT** | < 100ms | 중간 | 중간 | 
| LIKE | 100-500ms | 높음 | 낮음 |
| Elasticsearch | < 50ms | 높음 | 높음 |

### 결정
**LIKE (prefix) 사용, FULLTEXT 고려**

### 근거
1. LIKE 구현이 간단하고 충분한 성능
2. MySQL 기본 기능 활용 (추가 라이브러리 불필요)
3. 필요시 FULLTEXT로 전환 가능 (ALTER TABLE)

### SQL
```sql
-- 기본: LIKE (prefix)
SELECT * FROM parts_db WHERE part_name LIKE CONCAT(?, '%') LIMIT 20;

-- 향후: FULLTEXT
CREATE FULLTEXT INDEX idx_part_name_fulltext ON parts_db(part_name);
SELECT * FROM parts_db WHERE MATCH(part_name) AGAINST(? IN BOOLEAN MODE) LIMIT 20;
```

### 영향
- 빠른 검색 응답 (1초 이내)
- 데이터 증가 시 (100,000건) FULLTEXT 전환 가능

---

## ADR-005: 권한 관리 - RBAC (Role-Based Access Control)

### 상황
- 3가지 역할 (Admin, SCM, Vendor)
- 역할별로 화면/기능 접근 제약 필요

### 대안 검토

| 방식 | 유연성 | 복잡도 | 관리성 |
|------|--------|--------|--------|
| **RBAC** | 중간 | 낮음 | 높음 |
| ABAC | 높음 | 높음 | 낮음 |
| ACL | 중간 | 중간 | 중간 |

### 결정
**RBAC 선택**

### 근거
1. 3가지 역할로 충분 (확장성 고려)
2. JSP에서 쉽게 구현 가능
   ```jsp
   <%
     String role = (String) session.getAttribute("role");
     if (!"admin".equals(role)) {
       response.sendRedirect("error.jsp");
       return;
     }
   %>
   ```
3. 데이터 행 수준 제어 가능 (Vendor는 자신의 데이터만)

### 영향
- 간단한 권한 체계 유지
- 향후 더 복잡한 권한 필요 시 ABAC로 전환

---

## ADR-006: 배송 경로 조회 - Naver Maps API

### 상황
- 한국 내 배송만 (협력사-현대자동차)
- 실시간 경로, 거리, 시간 필요
- 오류 처리 방안 필요

### 대안 검토

| API | 커버리지 | 비용 | 응답 | 선택 |
|-----|---------|------|------|------|
| **Naver Maps** | 한국 최고 | 무료 | 빠름 | ✅ |
| Kakao Maps | 한국 | 무료 | 빠름 | △ |
| Google Maps | 전세계 | 유료 | 빠름 | ✗ |
| 자체 DB | 제한적 | 개발 필요 | 느림 | ✗ |

### 결정
**Naver Maps API + 기본 경로 제시 (오류 처리)**

### 근거
1. 한국 배송에 최적화 (현대자동차 사례)
2. 무료 사용 가능 (개인 개발자/학생)
3. 한국 최고의 정확도와 속도
4. 오류 시 대체 방안: 직선거리 + 예상 시간 계산

### 오류 처리

```java
try {
  // Naver Maps API 호출
  response = callNaverMapsAPI(start, end);
} catch (Exception e) {
  // 기본 경로 제시
  distance = calculateDirectDistance(start, end);
  duration = distance / 60; // 시속 60km 기준
  message = "경로 조회 불가. 예상 거리: " + distance + "km";
}
```

### 영향
- 실시간 배송 추적 가능
- API 할당량 모니터링 필요
- 비인터넷 환경에서는 기본 경로만 제시

---

## ADR-007: 이미지 저장 - DB BLOB vs File System

### 상황
- 발주 부품 이미지 (다중)
- 협력사 인증서 (사업자등록증, 법인등록증)
- 이미지 크기: 개당 5MB 이하

### 대안 검토

| 방식 | 관리 | 성능 | 백업 | 용량 |
|------|------|------|------|------|
| **BLOB** | 간단 | 느림 | 자동 | 제약 |
| File System | 복잡 | 빠름 | 수동 | 무제약 |
| CDN | 복잡 | 매우빠름 | 자동 | 무제약 |

### 결정
**DB BLOB 저장 (향후 File System 고려)**

### 근거
1. 학생 프로젝트 규모에 적합 (이미지 수 < 1000)
2. 구현 단순 (별도 파일 시스템 관리 불필요)
3. DB 백업으로 자동 보호
4. 향후 파일시스템이나 S3로 마이그레이션 가능

### SQL
```sql
-- bid_images 테이블
CREATE TABLE bid_images (
  image_id INT PRIMARY KEY AUTO_INCREMENT,
  bid_id INT NOT NULL,
  image_data MEDIUMBLOB,      -- 이미지 바이너리
  image_type VARCHAR(50),     -- MIME 타입
  sort_order INT DEFAULT 0
);
```

### 향후 고려
- 이미지 수 > 10,000일 경우 File System 전환
- CDN 도입 (캐싱 및 전송 속도 개선)

---

## ADR-008: 입찰 자동 승인 규칙

### 상황
- 입찰 건수 많음 (월 200+)
- SCM의 수동 검토 시간 부족
- 명확한 기준 필요

### 대안 검토

| 방식 | 승인속도 | 안정성 | 관리성 |
|------|---------|--------|--------|
| **자동 + 수동** | 빠름 | 중간 | 높음 |
| 전자동 | 매우빠름 | 낮음 | 낮음 |
| 전수동 | 느림 | 높음 | 낮음 |

### 결정
**자동 승인 (Low 위험도) + 수동 검토 (Medium/High)**

### 근거
```
IF (위험도 == "Low") AND (생산능력 >= 발주량)
  THEN 자동 승인
  ELSE SCM 수동 검토
```

1. Low 위험도 협력사는 자동 승인 (신뢰성 높음)
2. Medium/High는 SCM이 GA 추천 참고하여 의사결정
3. 위험도 기준: (delay_risk + defect_rate) / 2 < 0.3

### 영향
- 입찰 승인 시간 70% 단축 (추정)
- SCM은 위험 케이스에만 집중
- 명확한 감시 기록 유지

---

## ADR-009: 협력사 평가 자동 계산

### 상황
- 월간 평가 필요 (수작업 시 오류 위험)
- 납기율과 품질율 기반 계산
- 일관성 있는 등급 결정 필요

### 대안 검토

| 방식 | 일관성 | 속도 | 유연성 |
|------|--------|------|--------|
| **자동 계산** | 높음 | 빠름 | 중간 |
| 반자동 (SCM 입력) | 중간 | 느림 | 높음 |
| 수동 | 낮음 | 매우느림 | 매우높음 |

### 결정
**자동 계산 (배치 작업) + SCM 수동 조정 가능**

### 근거
```
매월 말 00:00 자동 실행:
  delivery_rate = 정시배송 / 전체배송
  quality_rate = 합격부품 / 전체납품
  total_score = delivery_rate × 0.5 + quality_rate × 0.5
  grade = 점수 기반 (A+: 95~100, A: 90~94, ...)
```

1. 일관된 평가 기준 (인적 오류 제거)
2. 신속한 처리 (월말 자동 계산)
3. 투명한 기준 (협력사도 이해 가능)

### 영향
- 평가 신뢰성 향상
- 협력사 불만 감소
- 데이터 기반 의사결정 가능

---

## ADR-010: 유전 알고리즘 (GA) 적용

### 상황
- 최적 협력사 선택이 복잡 (가격, 납기, 품질, 생산능력)
- SCM의 의사결정 지원 필요
- 무게는 교수님이 결정

### 대안 검토

| 방식 | 최적성 | 복잡도 | 이해도 |
|------|--------|--------|--------|
| **GA** | 높음 | 높음 | 낮음 |
| 규칙 기반 | 중간 | 낮음 | 높음 |
| SCM 주관식 | 낮음 | 낮음 | 매우높음 |

### 결정
**GA 제공 (선택 사항, SCM이 GA 결과 참고하여 최종 결정)**

### 근거
1. 교수님 프로젝트 요구사항 (GA 구현)
2. SCM의 의사결정 지원 (추천값 제공)
3. 최적화 효과 검증 가능 (TCO 절감 측정)

### GA 구성
```
- 모집단: 입찰 협력사 (n명)
- 적합도: w1×가격 + w2×납기 + w3×품질 + w4×생산능력
- 가중치: 교수님 정의 예정
- 세대: 20~30
- 수렴: 적합도 개선 < 1% 또는 세대 도달
```

### 영향
- 협력사 선택 최적화 (TCO 15% 절감 목표)
- SCM은 GA 추천을 참고하여 최종 결정
- 자동 승인이 아닌 "추천" 제공

---

## ADR-011: PreparedStatement 의무 사용

### 상황
- SQL 인젝션 공격 위험
- 개발자 보안 의식 강화 필요

### 결정
**모든 JDBC 코드에서 PreparedStatement 필수 사용**

### 근거
```java
// 나쁜 예 (SQL 인젝션 취약)
String query = "SELECT * FROM users WHERE user_id = '" + userId + "'";
stmt.executeQuery(query);

// 좋은 예 (안전)
String query = "SELECT * FROM users WHERE user_id = ?";
PreparedStatement pstmt = conn.prepareStatement(query);
pstmt.setString(1, userId);
pstmt.executeQuery();
```

1. 매개변수화된 쿼리로 인젝션 방지
2. 자동 escaping 처리
3. 성능 개선 (쿼리 캐싱)

### 영향
- 보안 강화
- 개발 속도 약간 증가 (setString 등)
- 코드 리뷰 시 PreparedStatement 검사

---

## ADR-012: 로깅 레벨 - INFO

### 상황
- 개발 중 디버깅 필요
- 프로덕션 로그 오버헤드 최소화 필요

### 대안 검토

| 레벨 | 로그량 | 성능 | 유용성 |
|------|--------|------|--------|
| DEBUG | 많음 | 영향 큼 | 높음 |
| **INFO** | 중간 | 영향 작음 | 중간 |
| WARN | 적음 | 영향 없음 | 낮음 |

### 결정
**INFO 레벨 기본 (개발 중 필요시 DEBUG)**

### 근거
1. 주요 이벤트 기록 (발주, 입찰, 배송, 평가)
2. 성능 영향 최소 (불필요한 로그 제거)
3. 문제 추적 가능

### 예시
```
[INFO] 2026-05-27 10:30:45 - BID CREATED: bid_id=123, user=admin
[INFO] 2026-05-27 11:15:22 - BID_APPLICATION APPROVED: app_id=456, vendor=2
[INFO] 2026-05-27 12:00:05 - DELIVERY UPDATED: delivery_id=789, status=IN_TRANSIT
[WARN] 2026-05-27 13:45:10 - NAVER_MAPS_API ERROR: timeout
[ERROR] 2026-05-27 14:20:33 - DATABASE ERROR: SQLException
```

---

## 결론

Project04의 주요 기술 결정사항 12가지를 문서화했다. 각 결정은 학생 프로젝트의 특성을 고려하면서도 프로덕션 품질을 목표로 하였다. 향후 확장 시 마이그레이션 경로를 염두에 두었다.

**핵심 결정**:
1. JSP + MySQL 기반 빠른 개발
2. 4계층 구조 (재사용성 및 유지보수)
3. RBAC 권한 관리 (간단하면서 충분)
4. 자동화 (자동 승인, 자동 평가, 자동 정산)
5. 보안 우선 (PreparedStatement, HTTPS)

**향후 고려사항**:
- Spring Boot로 마이그레이션 (확장성)
- File System 또는 S3로 이미지 저장 (대용량 대비)
- Redis 캐싱 (성능 개선)
- Elasticsearch (부품 검색 고도화)
