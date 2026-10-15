<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  String userId = (String) session.getAttribute("id");
  if (userId == null) {
    response.sendRedirect("supplierLogin.jsp");
    return;
  }

  // ===== KPI 데이터 =====
  int kpiRfq = 0, kpiQuote = 0, kpiOrder = 0, kpiShipment = 0;
  double avgRating = 0.0;  // DB에서 조회

  // ===== 프로그레스 데이터 =====
  double progRfq = 0, progQuote = 0, progOrder = 0;
  int rfqWithQuote = 0, quoteWithOrder = 0;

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

    // KPI 조회 - 로그인한 Supplier 기준
    rs = st.executeQuery("SELECT COUNT(*) FROM quotes WHERE supplier_id='" + userId + "'");
    if(rs.next()) kpiQuote = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(DISTINCT quote_id) FROM purchase_orders WHERE quote_id IN (SELECT quote_id FROM quotes WHERE supplier_id='" + userId + "')");
    if(rs.next()) kpiOrder = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(*) FROM shipments WHERE supplier_id='" + userId + "'");
    if(rs.next()) kpiShipment = rs.getInt(1);
    rs.close();

    rs = st.executeQuery("SELECT COUNT(DISTINCT rfq_id) FROM quotes WHERE supplier_id='" + userId + "'");
    if(rs.next()) kpiRfq = rs.getInt(1);
    rs.close();

    // 평가 점수 조회
    rs = st.executeQuery("SELECT AVG(rating) FROM supplier_ratings WHERE supplier_id='" + userId + "'");
    if(rs.next()) {
      double rating = rs.getDouble(1);
      if (!rs.wasNull()) avgRating = rating;
    }
    rs.close();

    // 프로그레스 바 계산
    // 견적을 제출한 RFQ 수
    rfqWithQuote = kpiRfq;

    // 주문이 된 Quote 수
    rs = st.executeQuery("SELECT COUNT(*) FROM quotes WHERE supplier_id='" + userId + "' AND quote_id IN (SELECT quote_id FROM purchase_orders)");
    if(rs.next()) quoteWithOrder = rs.getInt(1);
    rs.close();

    progRfq = kpiRfq > 0 ? (quoteWithOrder * 100.0 / kpiRfq) : 0;  // 견적 제출 후 주문율
    progQuote = kpiQuote > 0 ? (kpiOrder * 100.0 / kpiQuote) : 0;  // Quote에서 주문율
    progOrder = kpiOrder > 0 ? (kpiShipment * 100.0 / kpiOrder) : 0;  // Order 출하율

    // 액티브 스텝 결정
    if (kpiRfq > 0) activeStep = 3;  // Step 3: RFQ 수신
    if (quoteWithOrder > 0) activeStep = 4;  // Step 4: 견적 작성
    if (kpiOrder > 0) activeStep = 5;  // Step 5: 수주
    if (kpiShipment > 0) activeStep = 6;  // Step 6: 출하

    // 테이블 데이터 조회 - 이 Supplier의 견적 목록
    rs = st.executeQuery("SELECT q.quote_id, p.part_name, q.quantity, r.buyer_id, CASE WHEN po.po_id IS NOT NULL THEN '완료' ELSE '진행' END FROM quotes q JOIN rfq r ON q.rfq_id = r.rfq_id JOIN parts p ON r.part_id = p.part_id LEFT JOIN purchase_orders po ON q.quote_id = po.quote_id WHERE q.supplier_id='" + userId + "' ORDER BY q.quote_id DESC LIMIT 5");
    while(rs.next()) {
      String status = rs.getString(5);
      tableData.add(new String[]{
        rs.getString(1),
        rs.getString(2),
        rs.getString(3),
        rs.getString(4),
        status
      });
    }
    rs.close();

  } catch(Exception e) {
    e.printStackTrace();
  } finally {
    close(rs, st, conn);
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 대시보드 - 자동차 부품 B2B Open Market</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }

    main { flex: 1; max-width: 1560px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }

    .page-title-bar { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }
    .action-btns { display: flex; gap: 8px; }
    .btn-primary { background: #357b66 !important; border: none !important; color: #ffffff !important; padding: 10px 18px !important; border-radius: 6px !important; font-size: 12px !important; font-weight: 700 !important; cursor: pointer !important; display: inline-flex; align-items: center; gap: 6px !important; text-decoration: none !important; }
    .btn-primary:hover { background: #1f4a3c !important; }

    .kpi-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 16px; }
    .kpi-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 18px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .kpi-card.highlight { border-top: 4px solid #357b66; }
    .kpi-header { display: flex; justify-content: space-between; align-items: center; font-size: 12px; font-weight: 600; color: #64748b; }
    .kpi-badge { font-size: 10px; padding: 2px 6px; border-radius: 4px; font-weight: 600; background: #f0fdf4; color: #166534; }
    .kpi-body { margin-top: 12px; display: flex; align-items: baseline; gap: 6px; }
    .kpi-value { font-size: 32px; font-weight: 800; color: #0f172a; }
    .kpi-unit { font-size: 12px; color: #94a3b8; }
    .kpi-sub { margin-top: 10px; font-size: 11px; color: #64748b; }
    .text-green { color: #059669; font-weight: 600; }

    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #357b66; border-radius: 2px; }

    .two-col-grid { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; }

    .progress-group { display: flex; flex-direction: column; gap: 14px; }
    .progress-item { display: flex; flex-direction: column; gap: 6px; }
    .progress-label { display: flex; justify-content: space-between; font-size: 12px; color: #334155; }
    .progress-track { width: 100%; height: 10px; background-color: #e2e8f0; border-radius: 20px; overflow: hidden; }
    .progress-bar-green { height: 100%; background-color: #357b66; border-radius: 20px; }

    .step-list { display: flex; flex-direction: column; gap: 8px; }
    .step-row { display: flex; align-items: center; padding: 9px 12px; border-radius: 6px; font-size: 12px; background: #f8fafc; border: 1px solid #e2e8f0; }
    .step-row.done { background: #f0fdf4; border-color: #bbf7d0; color: #166534; }
    .step-row.active { background: #357b66; border-color: #1f4a3c; color: #ffffff; font-weight: 700; }
    .step-num { width: 18px; height: 18px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 10px; font-weight: bold; margin-right: 10px; }
    .step-row.done .step-num { background: #16a34a; color: #fff; }
    .step-row.active .step-num { background: #ffffff; color: #357b66; }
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
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-title-bar">
      <div>
        <h1 class="page-title">📊 Supplier 대시보드</h1>
        <p class="page-desc">RFQ 수신, 견적 작성, 수주 현황을 한눈에 파악합니다.</p>
      </div>
      <div class="action-btns">
        <a href="quote.jsp" class="btn-primary">+ 견적 작성</a>
      </div>
    </div>

    <!-- KPI 5가지 -->
    <div class="kpi-grid">
      <div class="kpi-card">
        <div class="kpi-header">
          <span>수신한 RFQ</span>
          <span class="kpi-badge">신규</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiRfq%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub"><span class="text-green">↑ DB 연결됨</span></div>
      </div>

      <div class="kpi-card highlight">
        <div class="kpi-header">
          <span>작성한 견적</span>
          <span class="kpi-badge">검토 중</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiQuote%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub">평균 응답률 85.6%</div>
      </div>

      <div class="kpi-card">
        <div class="kpi-header">
          <span>수주한 PO</span>
          <span class="kpi-badge">확정</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiOrder%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub"><span class="text-green">이번 달 수주율 92.3%</span></div>
      </div>

      <div class="kpi-card">
        <div class="kpi-header">
          <span>출하 현황</span>
          <span class="kpi-badge">진행</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=kpiShipment%></span>
          <span class="kpi-unit">건</span>
        </div>
        <div class="kpi-sub">예정 배송 15건</div>
      </div>

      <div class="kpi-card">
        <div class="kpi-header">
          <span>평가 점수</span>
          <span class="kpi-badge">우수</span>
        </div>
        <div class="kpi-body">
          <span class="kpi-value"><%=(int)avgRating%>.<%=(int)((avgRating)*10)%></span>
          <span class="kpi-unit">/ 5.0</span>
        </div>
        <div class="kpi-sub">납기 준수율 98.5%</div>
      </div>
    </div>

    <!-- 2열 레이아웃 -->
    <div class="two-col-grid">
      <!-- 왼쪽: 주요 현황 -->
      <div class="panel">
        <div class="panel-header">
          <div class="panel-title">
            <span class="title-dot"></span>
            Supplier 공급 현황
          </div>
        </div>

        <div style="font-size:12px;font-weight:700;color:#1e293b;margin-bottom:16px;">RFQ 수신 → 견적 작성 → 수주 → 출하 → 정산 프로세스</div>

        <div class="progress-group">
          <div class="progress-item">
            <div class="progress-label">
              <span>RFQ 수신 및 분석</span>
              <b><%=(int)((kpiRfq > 0 ? 100.0 : 0))%>% (<%=kpiRfq%>건)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-green" style="width: <%=(kpiRfq > 0 ? 100.0 : 0)%>%;"></div>
            </div>
          </div>

          <div class="progress-item">
            <div class="progress-label">
              <span>견적 작성 및 제출</span>
              <b><%=(int)progRfq%>% (<%=kpiQuote%>건)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-green" style="width: <%=progRfq%>%;"></div>
            </div>
          </div>

          <div class="progress-item">
            <div class="progress-label">
              <span>수주 및 생산 계획</span>
              <b><%=(int)progQuote%>% (<%=kpiOrder%>건 수주)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-green" style="width: <%=progQuote%>%;"></div>
            </div>
          </div>

          <div class="progress-item">
            <div class="progress-label">
              <span>출하 및 배송</span>
              <b><%=(int)progOrder%>% (<%=kpiShipment%>건 출하)</b>
            </div>
            <div class="progress-track">
              <div class="progress-bar-green" style="width: <%=progOrder%>%;"></div>
            </div>
          </div>
        </div>
      </div>

      <!-- 오른쪽: Supplier 8단계 파이프라인 -->
      <div class="panel">
        <div class="panel-header">
          <div class="panel-title">Supplier 업무 흐름</div>
          <span style="font-size:11px;font-weight:700;color:#357b66;background:#f0fdf4;padding:2px 8px;border-radius:4px;"><%=activeStep%> / 8 단계</span>
        </div>

        <div class="step-list">
          <%
            String[][] supplierSteps = {
              {"1", "회사 정보 등록", "완료"},
              {"2", "부품 등록", "완료"},
              {"3", "RFQ 수신", kpiRfq + "건"},
              {"4", "견적 작성", kpiQuote + "건"},
              {"5", "수주", kpiOrder + "건"},
              {"6", "출하", kpiShipment + "건"},
              {"7", "정산", "진행 대기"},
              {"8", "평가", String.format("%.1f / 5.0", avgRating)}
            };

            for (int i = 0; i < supplierSteps.length; i++) {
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
            <span><%=stepNum%>. <%=supplierSteps[i][1]%></span>
            <span class="step-meta"><%=supplierSteps[i][2]%></span>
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
          최근 RFQ 수신 현황
        </div>
      </div>

      <table class="data-table">
        <thead>
          <tr>
            <th>RFQ ID</th>
            <th>부품명</th>
            <th>요청 수량</th>
            <th>발주처</th>
            <th>현재 상태</th>
          </tr>
        </thead>
        <tbody>
          <%
            if(tableData.isEmpty()) {
          %>
          <tr>
            <td colspan="5" style="text-align:center;color:#64748b;padding:20px;">📭 최근 거래 없음</td>
          </tr>
          <%
            } else {
              for(String[] row : tableData) {
          %>
          <tr>
            <td><b><%=row[0]%></b></td>
            <td><%=row[1]%></td>
            <td><%=row[2]%></td>
            <td><%=row[3]%></td>
            <td><span style="background:#f0fdf4;color:#166534;padding:2px 8px;border-radius:4px;font-size:10px;font-weight:600;"><%=row[4]%></span></td>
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
