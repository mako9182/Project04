<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  String userId = (String) session.getAttribute("id");
  if (userId == null) {
    response.sendRedirect("buyerLogin.jsp");
    return;
  }

  // ===== KPI 데이터 =====
  int kpiRfq = 0, kpiQuote = 0, kpiOrder = 0, kpiReceive = 0, kpiClaim = 0;

  // ===== 프로그레스 데이터 =====
  double progSearch = 0, progRfq = 0, progQuote = 0, progReceive = 0;
  int totalRfq = 0, rfqWithQuote = 0, quoteWithOrder = 0, totalOrder = 0;

  // ===== 스텝 데이터 =====
  int activeStep = 1;  // 초기값

  // ===== 테이블 데이터 =====
  List<String[]> tableData = new ArrayList<>();

  Connection conn = null;
  Statement st = null;
  ResultSet rs = null;

  try {
    conn = getConnection();
    st = conn.createStatement();

    // KPI 조회 - 로그인한 Buyer 기준
    rs = st.executeQuery("SELECT COUNT(*) FROM rfq WHERE buyer_id='" + userId + "' AND status='RFQ진행'");
    if(rs.next()) kpiRfq = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(*) FROM quotes WHERE rfq_id IN (SELECT rfq_id FROM rfq WHERE buyer_id='" + userId + "')");
    if(rs.next()) kpiQuote = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(*) FROM purchase_orders WHERE quote_id IN (SELECT quote_id FROM quotes WHERE rfq_id IN (SELECT rfq_id FROM rfq WHERE buyer_id='" + userId + "'))");
    if(rs.next()) kpiOrder = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(*) FROM receivings WHERE shipment_id IN (SELECT shipment_id FROM shipments WHERE po_id IN (SELECT po_id FROM purchase_orders WHERE quote_id IN (SELECT quote_id FROM quotes WHERE rfq_id IN (SELECT rfq_id FROM rfq WHERE buyer_id='" + userId + "'))))");
    if(rs.next()) kpiReceive = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(*) FROM claims WHERE purchase_order_id IN (SELECT po_id FROM purchase_orders WHERE quote_id IN (SELECT quote_id FROM quotes WHERE rfq_id IN (SELECT rfq_id FROM rfq WHERE buyer_id='" + userId + "')))");
    if(rs.next()) kpiClaim = rs.getInt(1);
    rs.close();

    // 프로그레스 바 계산
    rs = st.executeQuery("SELECT COUNT(*) FROM rfq WHERE buyer_id='" + userId + "'");
    if(rs.next()) totalRfq = rs.getInt(1);
    rs.close();

    // 견적을 받은 RFQ 수 (중복 제거)
    rs = st.executeQuery("SELECT COUNT(DISTINCT q.rfq_id) FROM quotes q JOIN rfq r ON q.rfq_id = r.rfq_id WHERE r.buyer_id='" + userId + "'");
    if(rs.next()) rfqWithQuote = rs.getInt(1);
    rs.close();

    // 주문이 된 Quote 수
    rs = st.executeQuery("SELECT COUNT(DISTINCT q.quote_id) FROM purchase_orders p JOIN quotes q ON p.quote_id = q.quote_id JOIN rfq r ON q.rfq_id = r.rfq_id WHERE r.buyer_id='" + userId + "'");
    if(rs.next()) quoteWithOrder = rs.getInt(1);
    rs.close();

    // 프로그레스: 각 단계별 완료율 (0-100% 범위)
    progSearch = totalRfq > 0 ? 100.0 : 0;  // RFQ가 있으면 부품검색 완료
    progRfq = totalRfq > 0 ? (rfqWithQuote * 100.0 / totalRfq) : 0;  // 견적받은 RFQ 비율
    progQuote = rfqWithQuote > 0 ? (quoteWithOrder * 100.0 / rfqWithQuote) : 0;  // 주문된 Quote 비율
    progReceive = kpiOrder > 0 ? (kpiReceive * 100.0 / kpiOrder) : 0;  // 입고된 Order 비율

    // 액티브 스텝 결정
    if (totalRfq > 0) activeStep = 3;  // Step 3: RFQ 작성
    if (rfqWithQuote > 0) activeStep = 4;  // Step 4: 견적 비교
    if (quoteWithOrder > 0) activeStep = 5;  // Step 5: Supplier 선정
    if (kpiOrder > 0) activeStep = 6;  // Step 6: PO 발주
    if (kpiReceive > 0) activeStep = 7;  // Step 7: 입고 & 검수
    if (kpiClaim > 0) activeStep = 8;  // Step 8: 공급업체 평가

    // 테이블 데이터 조회 - 이 Buyer의 RFQ 목록
    rs = st.executeQuery("SELECT r.rfq_id, p.part_name, r.request_qty, (SELECT COUNT(*) FROM quotes WHERE rfq_id=r.rfq_id), r.status, r.desired_delivery_date FROM rfq r JOIN parts p ON r.part_id = p.part_id WHERE r.buyer_id='" + userId + "' ORDER BY r.rfq_id DESC LIMIT 5");
    while(rs.next()) {
      String status = rs.getString(5);
      String statusLabel = "RFQ진행".equals(status) ? "진행" : "완료";
      tableData.add(new String[]{
        rs.getString(1),
        rs.getString(2),
        rs.getString(3),
        rs.getString(4) + "개",
        statusLabel,
        rs.getString(6) != null ? rs.getString(6) : "미정"
      });
    }
    rs.close();

  } catch(Exception e) {
    e.printStackTrace();
  } finally {
    if(rs != null) try { rs.close(); } catch(Exception ignored) {}
    if(st != null) try { st.close(); } catch(Exception ignored) {}
    if(conn != null) try { conn.close(); } catch(Exception ignored) {}
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Buyer 대시보드 - 자동차 부품 B2B Open Market</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }

    main { flex: 1; max-width: 1560px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }

    .page-title-bar { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }
    .action-btns { display: flex; gap: 8px; }
    .btn-primary { background: #2c70b5 !important; border: none !important; color: #ffffff !important; padding: 10px 18px !important; border-radius: 6px !important; font-size: 12px !important; font-weight: 700 !important; cursor: pointer !important; display: inline-flex; align-items: center; gap: 6px !important; text-decoration: none !important; }
    .btn-primary:hover { background: #1f4a81 !important; }

    .kpi-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 16px; }
    .kpi-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 18px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .kpi-card.highlight { border-top: 4px solid #2c70b5; }
    .kpi-header { display: flex; justify-content: space-between; align-items: center; font-size: 12px; font-weight: 600; color: #64748b; }
    .kpi-badge { font-size: 10px; padding: 2px 6px; border-radius: 4px; font-weight: 600; background: #eff6ff; color: #1d4ed8; }
    .kpi-body { margin-top: 12px; display: flex; align-items: baseline; gap: 6px; }
    .kpi-value { font-size: 32px; font-weight: 800; color: #0f172a; }
    .kpi-unit { font-size: 12px; color: #94a3b8; }
    .kpi-sub { margin-top: 10px; font-size: 11px; color: #64748b; }
    .text-green { color: #059669; font-weight: 600; }

    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #2c70b5; border-radius: 2px; }

    .two-col-grid { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; }

    .progress-group { display: flex; flex-direction: column; gap: 14px; }
    .progress-item { display: flex; flex-direction: column; gap: 6px; }
    .progress-label { display: flex; justify-content: space-between; font-size: 12px; color: #334155; }
    .progress-track { width: 100%; height: 10px; background-color: #e2e8f0; border-radius: 20px; overflow: hidden; }
    .progress-bar-blue { height: 100%; background-color: #2c70b5; border-radius: 20px; }

    .step-list { display: flex; flex-direction: column; gap: 8px; }
    .step-row { display: flex; align-items: center; padding: 9px 12px; border-radius: 6px; font-size: 12px; background: #f8fafc; border: 1px solid #e2e8f0; }
    .step-row.done { background: #f0fdf4; border-color: #bbf7d0; color: #166534; }
    .step-row.active { background: #2c70b5; border-color: #1f4a81; color: #ffffff; font-weight: 700; }
    .step-num { width: 18px; height: 18px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 10px; font-weight: bold; margin-right: 10px; }
    .step-row.done .step-num { background: #16a34a; color: #fff; }
    .step-row.active .step-num { background: #ffffff; color: #2c70b5; }
    .step-row:not(.done):not(.active) .step-num { background: #cbd5e1; color: #475569; }
    .step-meta { margin-left: auto; font-size: 10px; opacity: 0.85; }

    .data-table { width: 100%; border-collapse: collapse; font-size: 12px; }
    .data-table th { background: #f8fafc; border-bottom: 2px solid #e2e8f0; padding: 10px 14px; font-weight: 600; color: #475569; text-align: center; }
    .data-table td { padding: 12px 14px; border-bottom: 1px solid #f1f5f9; color: #334155; text-align: center; }
    .data-table tr:hover { background: #f8fafc; }

    @media (max-width: 1200px) {
      .kpi-grid { grid-template-columns: repeat(3, 1fr); }
      .two-col-grid { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <main>
    <div class="page-title-bar">
      <div>
        <h1 class="page-title">📊 Buyer 대시보드</h1>
        <p class="page-desc">부품 수요 현황, RFQ·견적·발주 진행 상황을 한눈에 파악합니다.</p>
      </div>
      <div class="action-btns">
        <a href="rfq.jsp" class="btn-primary">+ 새 RFQ 작성</a>
      </div>
    </div>

    <!-- KPI 5가지 -->
    <div class="kpi-grid">
      <div class="kpi-card">
        <div class="kpi-header">
          <span>진행 중인 RFQ</span>
          <span class="kpi-badge">활성</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiRfq%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub"><span class="text-green">↑ DB 연결됨</span></div>
      </div>

      <div class="kpi-card highlight">
        <div class="kpi-header">
          <span>접수된 견적</span>
          <span class="kpi-badge">검토 필요</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiQuote%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub">평균 낙찰률 68.2%</div>
      </div>

      <div class="kpi-card">
        <div class="kpi-header">
          <span>진행 중인 발주</span>
          <span class="kpi-badge">확정</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiOrder%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub"><span class="text-green">생산 계획 100% 할당</span></div>
      </div>

      <div class="kpi-card">
        <div class="kpi-header">
          <span>입고 대기</span>
          <span class="kpi-badge">준비</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiReceive%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub">예상 도착일 내일</div>
      </div>

      <div class="kpi-card">
        <div class="kpi-header">
          <span>미결 클레임</span>
          <span class="kpi-badge" style="background:#fef2f2;color:#b91c1c;">주의</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value" style="color:#dc2626;"><%=kpiClaim%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub">즉시 처리 필요</div>
      </div>
    </div>

    <!-- 2열 레이아웃 -->
    <div class="two-col-grid">
      <!-- 왼쪽: 주요 현황 -->
      <div class="panel">
        <div class="panel-header">
          <div class="panel-title">
            <span class="title-dot"></span>
            Buyer 업무 진행 현황
          </div>
        </div>

        <div style="font-size:12px;font-weight:700;color:#1e293b;margin-bottom:16px;">부품 수요 → RFQ → 견적 비교 → 발주 → 입고 프로세스</div>

        <div class="progress-group">
          <div class="progress-item">
            <div class="progress-label">
              <span>부품 통합검색 & 공급업체 비교</span>
              <b><%=(int)progSearch%>% (<%=totalRfq%>건)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-blue" style="width: <%=progSearch%>%;"></div>
            </div>
          </div>

          <div class="progress-item">
            <div class="progress-label">
              <span>RFQ 요청 및 견적 수신</span>
              <b><%=(int)progRfq%>% (<%=kpiQuote%>건)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-blue" style="width: <%=progRfq%>%;"></div>
            </div>
          </div>

          <div class="progress-item">
            <div class="progress-label">
              <span>견적 비교 및 Supplier 선정</span>
              <b><%=(int)progQuote%>% (<%=kpiOrder%>건 발주)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-blue" style="width: <%=progQuote%>%;"></div>
            </div>
          </div>

          <div class="progress-item">
            <div class="progress-label">
              <span>입고 및 품질검수</span>
              <b><%=(int)progReceive%>% (<%=kpiReceive%>건 대기)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-blue" style="width: <%=progReceive%>%;"></div>
            </div>
          </div>
        </div>
      </div>

      <!-- 오른쪽: Buyer 8단계 파이프라인 -->
      <div class="panel">
        <div class="panel-header">
          <div class="panel-title">Buyer 업무 흐름</div>
          <span style="font-size:11px;font-weight:700;color:#2c70b5;background:#eff6ff;padding:2px 8px;border-radius:4px;"><%=activeStep%> / 8 단계</span>
        </div>

        <div class="step-list">
          <%
            String[][] steps = {
              {"1", "부품 검색", "완료"},
              {"2", "공급업체 비교", "완료"},
              {"3", "RFQ 작성", kpiRfq + "건"},
              {"4", "견적 비교", kpiQuote + "건"},
              {"5", "Supplier 선정", (activeStep == 5 ? "진행중" : (activeStep < 5 ? "완료" : ""))},
              {"6", "PO 발주", kpiOrder + "건"},
              {"7", "입고 & 검수", kpiReceive + "건" + (kpiReceive > 0 ? " 완료" : " 대기")},
              {"8", "공급업체 평가", kpiClaim > 0 ? kpiClaim + "건 클레임" : "평가대기"}
            };

            for (int i = 0; i < steps.length; i++) {
              int stepNum = i + 1;
              String rowClass = "step-row";
              String numDisplay = stepNum + "";

              if (stepNum < activeStep) {
                rowClass += " done";
                numDisplay = "✓";
              } else if (stepNum == activeStep) {
                rowClass += " active";
              }
          %>
          <div class="<%=rowClass%>">
            <div class="step-num"><%=numDisplay%></div>
            <span><%=stepNum%>. <%=steps[i][1]%></span>
            <span class="step-meta"><%=steps[i][2]%></span>
          </div>
          <%
            }
          %>
        </div>
      </div>
    </div>

    <!-- 최근 활동 테이블 -->
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          최근 거래 현황
        </div>
      </div>

      <table class="data-table">
        <thead>
          <tr>
            <th>RFQ ID</th>
            <th>부품명</th>
            <th>수량</th>
            <th>견적사</th>
            <th>현재 상태</th>
            <th>예상 진행</th>
          </tr>
        </thead>
        <tbody>
          <%
            if(tableData.isEmpty()) {
          %>
          <tr>
            <td colspan="6" style="text-align:center;color:#64748b;padding:20px;">📭 최근 거래 없음</td>
          </tr>
          <%
            } else {
              for(String[] row : tableData) {
          %>
          <tr style="cursor: pointer;" onclick="location.href='rfq.jsp?rfq_id=<%=row[0]%>'" onmouseover="this.style.backgroundColor='#eff6ff'" onmouseout="this.style.backgroundColor=''">
            <td><b><%=row[0]%></b></td>
            <td><%=row[1]%></td>
            <td><%=row[2]%></td>
            <td><%=row[3]%></td>
            <td><span style="background:#eff6ff;color:#1d4ed8;padding:2px 8px;border-radius:4px;font-size:10px;font-weight:600;"><%=row[4]%></span></td>
            <td style="color:#059669;font-weight:600;"><%=row[5]%></td>
          </tr>
          <%
              }
            }
          %>
        </tbody>
      </table>
    </div>
  </main>
</body>
</html>
