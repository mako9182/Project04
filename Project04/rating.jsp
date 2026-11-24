<%--
2026-09-08 - Project04 - Buyer 공급업체 평가 화면 (업그레이드)
파일 위치: Project04/rating.jsp
기능: 공급업체 평가 (가격, 품질, 납기, 대응 점수) - 게이지 바, 종합점수 카드, 실시간 업데이트
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%
String buyerId = (String) session.getAttribute("id");
if (buyerId == null) {
  response.sendRedirect("buyerLogin.jsp");
  return;
}

request.setCharacterEncoding("UTF-8");
String msg="",err="";
String ratingId = request.getParameter("rating_id");
String supplierId = "", poId = "", priceScore = "", qualityScore = "", deliveryScore = "", responseScore = "", overallScore = "", comment = "", ratingStatus = "";

// ratingId가 있으면 기존 평가 데이터 로드
if (ratingId != null && !ratingId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT supplier_id, po_id, price_score, quality_score, delivery_score, response_score, overall_score, comment, rating_status FROM supplier_ratings WHERE rating_id = ? AND buyer_id = ?");
    p.setString(1, ratingId);
    p.setString(2, buyerId);
    r = p.executeQuery();
    if (r.next()) {
      supplierId = r.getString("supplier_id") != null ? r.getString("supplier_id") : "";
      poId = r.getString("po_id") != null ? r.getString("po_id") : "";
      priceScore = r.getObject("price_score") != null ? r.getObject("price_score").toString() : "";
      qualityScore = r.getObject("quality_score") != null ? r.getObject("quality_score").toString() : "";
      deliveryScore = r.getObject("delivery_score") != null ? r.getObject("delivery_score").toString() : "";
      responseScore = r.getObject("response_score") != null ? r.getObject("response_score").toString() : "";
      overallScore = r.getObject("overall_score") != null ? r.getObject("overall_score").toString() : "";
      comment = r.getString("comment") != null ? r.getString("comment") : "";
      ratingStatus = r.getString("rating_status") != null ? r.getString("rating_status") : "";
    }
  } catch (Exception e) {
  } finally {
    close(r, p, c);
  }
}

// DELETE 처리
if (ratingId == null) {
    if (request.getParameter("supplier_id") != null) supplierId = request.getParameter("supplier_id");
    if (request.getParameter("po_id") != null) poId = request.getParameter("po_id");
}

if ("delete".equals(request.getParameter("action"))) {
  if ("확정".equals(ratingStatus)) {
    err = "❌ 확정된 평가는 삭제할 수 없습니다.";
  } else {
    Connection c = null;
    PreparedStatement p = null;
    try {
      c = getConnection();
      p = c.prepareStatement("DELETE FROM supplier_ratings WHERE rating_id = ?");
      p.setString(1, ratingId);
      p.executeUpdate();
      response.sendRedirect("ratingList.jsp");
      return;
    } catch(Exception e) {
      err = "❌ 삭제 실패: " + e.getMessage();
    } finally {
      close(p, c);
    }
  }
}

if("POST".equalsIgnoreCase(request.getMethod())){
  Connection c=null;
  PreparedStatement p=null;
  try{
    c=getConnection();
    String v5=request.getParameter("price_score");
    String v6=request.getParameter("quality_score");
    String v7=request.getParameter("delivery_score");
    String v8=request.getParameter("response_score");
    String v9=request.getParameter("overall_score");

    if (ratingId != null && !ratingId.isEmpty()) {
      // UPDATE - 기존 평가 수정 (확정되지 않은 경우에만)
      if ("확정".equals(ratingStatus)) {
        err = "❌ 확정된 평가는 수정할 수 없습니다.";
      } else {
        p=c.prepareStatement("UPDATE supplier_ratings SET supplier_id=?, po_id=?, price_score=?, quality_score=?, delivery_score=?, response_score=?, overall_score=?, comment=? WHERE rating_id=? AND buyer_id=?");
        p.setString(1,request.getParameter("supplier_id"));
        p.setString(2,request.getParameter("po_id"));
        if(v5==null||v5.isBlank())p.setNull(3,Types.DECIMAL);else p.setBigDecimal(3,new java.math.BigDecimal(v5));
        if(v6==null||v6.isBlank())p.setNull(4,Types.DECIMAL);else p.setBigDecimal(4,new java.math.BigDecimal(v6));
        if(v7==null||v7.isBlank())p.setNull(5,Types.DECIMAL);else p.setBigDecimal(5,new java.math.BigDecimal(v7));
        if(v8==null||v8.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v8));
        if(v9==null||v9.isBlank())p.setNull(7,Types.DECIMAL);else p.setBigDecimal(7,new java.math.BigDecimal(v9));
        p.setString(8,request.getParameter("comment"));
        p.setString(9,ratingId);
        p.setString(10,buyerId);
        p.executeUpdate();
        msg="공급업체 평가가 수정되었습니다. (ID: " + ratingId + ")";
      }
    } else {
      // INSERT - 새로운 평가 생성
      String newRatingId = "RATE" + System.currentTimeMillis();
      p=c.prepareStatement("INSERT INTO supplier_ratings(rating_id,buyer_id,supplier_id,po_id,price_score,quality_score,delivery_score,response_score,overall_score,comment) VALUES(?,?,?,?,?,?,?,?,?,?)");
      p.setString(1, newRatingId);
      p.setString(2, buyerId);
      p.setString(3,request.getParameter("supplier_id"));
      p.setString(4,request.getParameter("po_id"));
      if(v5==null||v5.isBlank())p.setNull(5,Types.DECIMAL);else p.setBigDecimal(5,new java.math.BigDecimal(v5));
      if(v6==null||v6.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v6));
      if(v7==null||v7.isBlank())p.setNull(7,Types.DECIMAL);else p.setBigDecimal(7,new java.math.BigDecimal(v7));
      if(v8==null||v8.isBlank())p.setNull(8,Types.DECIMAL);else p.setBigDecimal(8,new java.math.BigDecimal(v8));
      if(v9==null||v9.isBlank())p.setNull(9,Types.DECIMAL);else p.setBigDecimal(9,new java.math.BigDecimal(v9));
      p.setString(10,request.getParameter("comment"));
      p.executeUpdate();
      msg="공급업체 평가가 성공적으로 저장되었습니다. (ID: " + newRatingId + ")";
    }
    response.sendRedirect("ratingList.jsp");
    return;
  }catch(Exception e){err=e.toString();}finally{close(p,c);}
}
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>공급업체 평가</title>
  <link rel="stylesheet" href="style.css">
  <style>
    :root {
      --primary-blue: #2c70b5;
      --dark-blue: #1e5a99;
      --light-blue: #e3f2fd;
      --border-gray: #d9e2ec;
      --text-dark: #1f2937;
      --text-sub: #6b7280;
      --bg-light: #f8fafc;
      --success-green: #10b981;
      --success-light: #d1fae5;
      --warning-orange: #f59e0b;
      --warning-light: #fef3c7;
      --error-red: #ef4444;
      --error-light: #fee2e2;
    }

    * {
      box-sizing: border-box;
    }

    body {
      margin: 0;
      background: var(--bg-light);
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', sans-serif;
      color: var(--text-dark);
    }

    /* Page Layout */
    .page-container {
      min-height: 100vh;
      display: flex;
      flex-direction: column;
    }

    .page-header {
      background: #f8fafc;
      padding: 32px 24px 24px;
      border-bottom: 1px solid var(--border-gray);
    }

    .header-content {
      max-width: 1200px;
      margin: 0 auto;
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 24px;
      flex-wrap: wrap;
    }

    .header-left h2 {
      margin: 0 0 8px 0;
      font-size: 28px;
      font-weight: 700;
      color: var(--text-dark);
    }

    .header-left p {
      margin: 0;
      font-size: 14px;
      color: var(--text-sub);
    }

    .overall-card {
      background: white;
      border: 1px solid var(--border-gray);
      border-radius: 12px;
      padding: 16px 24px;
      box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
      min-width: 180px;
      text-align: center;
    }

    .overall-card .label {
      font-size: 12px;
      font-weight: 600;
      color: var(--text-sub);
      text-transform: uppercase;
      letter-spacing: 0.5px;
      margin-bottom: 8px;
    }

    .overall-card .score {
      font-size: 36px;
      font-weight: 800;
      color: var(--success-green);
      line-height: 1;
      margin-bottom: 8px;
    }

    .overall-card .stars {
      font-size: 16px;
      letter-spacing: 2px;
    }

    /* Content Container */
    .page-main {
      max-width: 1200px;
      margin: 32px auto 60px;
      padding: 0 24px;
      width: 100%;
    }

    /* Card Panel */
    .card {
      background: white;
      border: 1px solid var(--border-gray);
      border-radius: 16px;
      padding: 32px;
      box-shadow: 0 4px 16px rgba(0, 0, 0, 0.04);
    }

    /* Alerts */
    .alert {
      display: flex;
      align-items: center;
      gap: 12px;
      padding: 12px 16px;
      border-radius: 8px;
      font-size: 13px;
      font-weight: 600;
      margin-bottom: 20px;
    }

    .alert-success {
      background: var(--success-light);
      color: var(--success-green);
      border-left: 4px solid var(--success-green);
    }

    .alert-error {
      background: var(--error-light);
      color: var(--error-red);
      border-left: 4px solid var(--error-red);
    }

    /* Section Title */
    .section-title {
      font-size: 14px;
      font-weight: 700;
      color: var(--text-dark);
      margin: 28px 0 16px 0;
      padding-left: 12px;
      border-left: 4px solid var(--primary-blue);
      display: flex;
      align-items: center;
      gap: 8px;
    }

    .section-title:first-child {
      margin-top: 0;
    }

    /* Form Layout */
    .form-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
      gap: 16px 20px;
      margin-bottom: 24px;
    }

    .form-group {
      display: flex;
      flex-direction: column;
      gap: 6px;
    }

    .form-group label {
      font-size: 12px;
      font-weight: 700;
      color: var(--text-sub);
      text-transform: uppercase;
      letter-spacing: 0.3px;
    }

    .form-group input {
      padding: 10px 12px;
      border: 1.5px solid var(--border-gray);
      border-radius: 8px;
      font-size: 14px;
      color: var(--text-dark);
      background: white;
      transition: all 0.15s ease;
    }

    .form-group input:focus {
      outline: none;
      border-color: var(--primary-blue);
      background: white;
      box-shadow: 0 0 0 4px rgba(44, 112, 181, 0.1);
    }

    .form-group input[type="text"][readonly] {
      background: #f3f4f6;
      color: var(--text-sub);
    }

    /* Score Fields Grid */
    .score-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
      gap: 16px;
      margin-bottom: 24px;
    }

    .score-field {
      background: white;
      border: 1.5px solid var(--border-gray);
      border-radius: 12px;
      padding: 16px;
      transition: all 0.15s ease;
    }

    .score-field:hover {
      border-color: var(--primary-blue);
      box-shadow: 0 4px 12px rgba(44, 112, 181, 0.08);
    }

    .score-field.highlight {
      background: var(--success-light);
      border-color: var(--success-green);
    }

    .score-field-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 12px;
      gap: 8px;
    }

    .score-field-label {
      font-size: 13px;
      font-weight: 700;
      color: var(--text-dark);
    }

    .score-field-value {
      font-size: 16px;
      font-weight: 800;
      color: var(--primary-blue);
      min-width: 40px;
      text-align: right;
    }

    .score-field.highlight .score-field-value {
      color: var(--success-green);
    }

    .score-input-group {
      display: flex;
      gap: 8px;
      margin-bottom: 10px;
    }

    .score-input-group input {
      flex: 1;
      padding: 8px 10px;
      border: 1.5px solid var(--border-gray);
      border-radius: 6px;
      font-size: 14px;
      font-weight: 600;
      color: var(--text-dark);
      background: white;
      text-align: center;
    }

    .score-input-group input:focus {
      outline: none;
      border-color: var(--primary-blue);
      box-shadow: 0 0 0 4px rgba(44, 112, 181, 0.1);
    }

    /* Gauge Bar */
    .gauge-bar {
      height: 6px;
      background: #e5e7eb;
      border-radius: 3px;
      overflow: hidden;
      margin-bottom: 8px;
    }

    .gauge-fill {
      height: 100%;
      background: linear-gradient(90deg, #3b82f6, var(--primary-blue));
      border-radius: 3px;
      transition: width 0.2s ease;
      width: 0%;
    }

    .score-field.highlight .gauge-fill {
      background: linear-gradient(90deg, #34d399, var(--success-green));
    }

    .score-criteria {
      font-size: 11px;
      color: var(--text-sub);
      line-height: 1.4;
      margin-top: 8px;
    }

    /* Comment Section */
    .comment-section {
      margin-bottom: 24px;
    }

    .comment-section textarea {
      width: 100%;
      min-height: 100px;
      padding: 12px;
      border: 1.5px solid var(--border-gray);
      border-radius: 8px;
      font-size: 14px;
      font-family: inherit;
      color: var(--text-dark);
      resize: vertical;
      transition: all 0.15s ease;
    }

    .comment-section textarea:focus {
      outline: none;
      border-color: var(--primary-blue);
      box-shadow: 0 0 0 4px rgba(44, 112, 181, 0.1);
    }

    /* Info Box */
    .info-box {
      background: var(--light-blue);
      border-left: 4px solid var(--primary-blue);
      border-radius: 8px;
      padding: 12px 16px;
      font-size: 13px;
      color: #1e40af;
      margin-bottom: 20px;
      line-height: 1.5;
    }

    .info-box strong {
      font-weight: 700;
    }

    .rating-criteria {
      background: var(--warning-light);
      border-left: 4px solid var(--warning-orange);
      border-radius: 8px;
      padding: 12px 16px;
      font-size: 12px;
      color: #854d0e;
      margin-bottom: 24px;
      line-height: 1.6;
    }

    .rating-criteria strong {
      font-weight: 700;
    }

    .rating-criteria div {
      margin-top: 6px;
    }

    /* Action Buttons */
    .action-buttons {
      display: flex;
      justify-content: flex-end;
      gap: 10px;
      margin-top: 28px;
      padding-top: 20px;
      border-top: 1px solid var(--border-gray);
    }

    button {
      padding: 11px 24px;
      border: none;
      border-radius: 8px;
      font-size: 14px;
      font-weight: 600;
      cursor: pointer;
      transition: all 0.15s ease;
    }

    .btn-primary {
      background: linear-gradient(135deg, var(--primary-blue) 0%, var(--dark-blue) 100%);
      color: white;
      box-shadow: 0 4px 12px rgba(44, 112, 181, 0.3);
    }

    .btn-primary:hover {
      transform: translateY(-2px);
      box-shadow: 0 6px 16px rgba(44, 112, 181, 0.4);
    }

    .btn-primary:active {
      transform: translateY(0);
    }

    .btn-secondary {
      background: white;
      color: var(--text-dark);
      border: 1.5px solid var(--border-gray);
    }

    .btn-secondary:hover {
      background: var(--bg-light);
      border-color: var(--primary-blue);
      color: var(--primary-blue);
    }

    /* Responsive */
    @media (max-width: 768px) {
      .header-content {
        flex-direction: column;
      }

      .overall-card {
        width: 100%;
      }

      .page-main {
        margin: 24px auto 40px;
      }

      .card {
        padding: 20px;
      }

      .score-grid {
        grid-template-columns: 1fr;
      }

      .form-grid {
        grid-template-columns: 1fr;
      }

      .action-buttons {
        flex-direction: column-reverse;
      }

      button {
        width: 100%;
      }
    }

    @media (max-width: 480px) {
      .page-header {
        padding: 20px 16px 16px;
      }

      .header-left h2 {
        font-size: 20px;
      }

      .card {
        padding: 16px;
      }

      .section-title {
        font-size: 13px;
        margin: 20px 0 12px 0;
      }
    }
  </style>
</head>
<body>
  <div class="page-container">
    <%@ include file="buyerHeader.jsp" %>

    <!-- Page Header -->
    <div class="page-header">
      <div class="header-content">
        <div class="header-left">
          <h2>공급업체 평가</h2>
          <p>발주 건에 대한 공급업체의 가격·품질·납기·대응 역량을 평가하고 기록합니다.</p>
        </div>
        <div class="overall-card">
          <div class="label">종합점수</div>
          <div class="score" id="overallDisplay">0.0</div>
          <div class="stars" id="starsDisplay">☆☆☆☆☆</div>
        </div>
      </div>
    </div>

    <!-- Main Content -->
    <div class="page-main">
      <div class="card">
        <!-- Alerts -->
        <%if(!msg.equals("")){%>
        <div class="alert alert-success">
          <span>✓</span>
          <span><%=msg%></span>
        </div>
        <%}%>
        <%if(!err.equals("")){%>
        <div class="alert alert-error">
          <span>⚠</span>
          <span><%=err%></span>
        </div>
        <%}%>

        <!-- Info Box -->
        <div class="info-box">
          <strong>평가 기준</strong><br>
          거래 경험을 바탕으로 공급업체의 4가지 항목을 5점 만점으로 평가해주세요. 평가 결과는 향후 거래 신뢰도에 반영됩니다.
        </div>

        <form method="post" id="ratingForm">
          <!-- 평가 기본 정보 -->
          <div class="section-title">평가 기본 정보</div>
          <div class="form-grid">
            <div class="form-group">
              <label>Supplier ID</label>
              <input type="text" name="supplier_id" value="<%= supplierId %>" required>
            </div>
            <div class="form-group">
              <label>PO Number</label>
              <input type="text" name="po_id" value="<%= poId %>" required>
            </div>
          </div>

          <!-- 평가 점수 -->
          <div class="section-title">평가 점수 (5점 만점)</div>
          <div class="score-grid">
            <!-- 가격 -->
            <div class="score-field">
              <div class="score-field-header">
                <span class="score-field-label">💰 가격 경쟁력</span>
                <span class="score-field-value" id="priceDisplay">0</span>
              </div>
              <div class="score-input-group">
                <input type="number" name="price_score" id="price_score" class="score-input" min="0" max="5" step="0.1" value="<%= priceScore %>" placeholder="0~5">
              </div>
              <div class="gauge-bar">
                <div class="gauge-fill" id="priceGauge"></div>
              </div>
              <div class="score-criteria">1점: 매우 비쌈 | 3점: 평균 | 5점: 저가</div>
            </div>

            <!-- 품질 -->
            <div class="score-field">
              <div class="score-field-header">
                <span class="score-field-label">🏆 품질 수준</span>
                <span class="score-field-value" id="qualityDisplay">0</span>
              </div>
              <div class="score-input-group">
                <input type="number" name="quality_score" id="quality_score" class="score-input" min="0" max="5" step="0.1" value="<%= qualityScore %>" placeholder="0~5">
              </div>
              <div class="gauge-bar">
                <div class="gauge-fill" id="qualityGauge"></div>
              </div>
              <div class="score-criteria">1점: 불량 많음 | 3점: 평균 | 5점: 우수</div>
            </div>

            <!-- 납기 -->
            <div class="score-field">
              <div class="score-field-header">
                <span class="score-field-label">🚚 납기 준수율</span>
                <span class="score-field-value" id="deliveryDisplay">0</span>
              </div>
              <div class="score-input-group">
                <input type="number" name="delivery_score" id="delivery_score" class="score-input" min="0" max="5" step="0.1" value="<%= deliveryScore %>" placeholder="0~5">
              </div>
              <div class="gauge-bar">
                <div class="gauge-fill" id="deliveryGauge"></div>
              </div>
              <div class="score-criteria">1점: 자주 지연 | 3점: 평균 | 5점: 항상 준수</div>
            </div>

            <!-- 대응 -->
            <div class="score-field">
              <div class="score-field-header">
                <span class="score-field-label">📞 고객 대응</span>
                <span class="score-field-value" id="responseDisplay">0</span>
              </div>
              <div class="score-input-group">
                <input type="number" name="response_score" id="response_score" class="score-input" min="0" max="5" step="0.1" value="<%= responseScore %>" placeholder="0~5">
              </div>
              <div class="gauge-bar">
                <div class="gauge-fill" id="responseGauge"></div>
              </div>
              <div class="score-criteria">1점: 응답 느림 | 3점: 평균 | 5점: 신속</div>
            </div>
          </div>

          <!-- 종합 점수 -->
          <div class="section-title">종합 평가</div>
          <div class="score-grid" style="grid-template-columns: 1fr;">
            <div class="score-field highlight">
              <div class="score-field-header">
                <span class="score-field-label">종합점수</span>
                <span class="score-field-value" id="overallInputDisplay">0.0</span>
              </div>
              <div class="score-input-group">
                <input type="number" name="overall_score" id="overall_score" class="score-input" min="0" max="5" step="0.1" value="<%= overallScore %>" readonly placeholder="자동 계산">
              </div>
              <div class="gauge-bar">
                <div class="gauge-fill" id="overallGauge"></div>
              </div>
              <div style="font-size: 11px; color: var(--success-green); margin-top: 8px; font-weight: 600;">
                ★★★★★ (4.5~5.0): 최우수 | ★★★★☆ (3.5~4.4): 우수 | ★★★☆☆ (2.5~3.4): 보통
              </div>
            </div>
          </div>

          <!-- 평가 의견 -->
          <div class="section-title">평가 의견</div>
          <div class="comment-section">
            <textarea name="comment" placeholder="공급업체의 강점, 개선할 점, 추가 의견 등을 자유롭게 작성해주세요."><%= comment %></textarea>
          </div>

          <!-- 등급 기준 -->
          <div class="rating-criteria">
            <strong>평가 등급 기준:</strong>
            <div>★★★★★ (4.5~5.0): 최우수 공급업체 - 차기 거래 우선 대상</div>
            <div>★★★★☆ (3.5~4.4): 우수 공급업체 - 일반적 거래 가능</div>
            <div>★★★☆☆ (2.5~3.4): 보통 공급업체 - 개선 필요</div>
            <div>★★☆☆☆ (1.5~2.4): 미흡 공급업체 - 주의 필요</div>
            <div>★☆☆☆☆ (1.0~1.4): 부적절 공급업체 - 거래 재검토</div>
          </div>

          <!-- Action Buttons -->
          <div class="action-buttons">
            <button type="button" class="btn-secondary" onclick="location.href='ratingList.jsp'">취소</button>
            <% if (!"확정".equals(ratingStatus)) { %>
            <button type="submit" class="btn-primary">평가 저장</button>
            <%if(ratingId != null && !ratingId.isEmpty()) {%>
            <button type="button" class="btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='rating.jsp?rating_id=<%=ratingId%>&action=delete'; }" style="background: #dc2626; color: white; padding: 10px 20px; border: none; border-radius: 6px; cursor: pointer;">🗑️ 삭제</button>
            <%}%>
            <% } %>
            <% if ("확정".equals(ratingStatus)) { %>
            <p style="color: #999; font-size: 13px; margin: 0;">Supplier에서 확정한 평가입니다.</p>
            <% } %>
          </div>
        </form>
      </div>
    </div>
  </div>

  <script>
    // 점수 입력 필드들
    const scoreInputs = {
      price: document.getElementById('price_score'),
      quality: document.getElementById('quality_score'),
      delivery: document.getElementById('delivery_score'),
      response: document.getElementById('response_score'),
      overall: document.getElementById('overall_score')
    };

    // 점수 표시 요소들
    const scoreDisplays = {
      price: document.getElementById('priceDisplay'),
      quality: document.getElementById('qualityDisplay'),
      delivery: document.getElementById('deliveryDisplay'),
      response: document.getElementById('responseDisplay'),
      overall: document.getElementById('overallInputDisplay'),
      headerOverall: document.getElementById('overallDisplay'),
      stars: document.getElementById('starsDisplay')
    };

    // 게이지 바
    const gauges = {
      price: document.getElementById('priceGauge'),
      quality: document.getElementById('qualityGauge'),
      delivery: document.getElementById('deliveryGauge'),
      response: document.getElementById('responseGauge'),
      overall: document.getElementById('overallGauge')
    };

    // 점수 입력 시 이벤트
    scoreInputs.price.addEventListener('input', updateScores);
    scoreInputs.quality.addEventListener('input', updateScores);
    scoreInputs.delivery.addEventListener('input', updateScores);
    scoreInputs.response.addEventListener('input', updateScores);

    function updateScores() {
      // 각 점수 표시 업데이트
      updateScoreDisplay('price');
      updateScoreDisplay('quality');
      updateScoreDisplay('delivery');
      updateScoreDisplay('response');

      // 종합점수 자동 계산
      calculateOverallScore();
    }

    function updateScoreDisplay(type) {
      const value = parseFloat(scoreInputs[type].value) || 0;
      scoreDisplays[type].textContent = value.toFixed(1);

      // 게이지 바 업데이트
      const percentage = (value / 5) * 100;
      gauges[type].style.width = percentage + '%';
    }

    function calculateOverallScore() {
      const price = parseFloat(scoreInputs.price.value) || 0;
      const quality = parseFloat(scoreInputs.quality.value) || 0;
      const delivery = parseFloat(scoreInputs.delivery.value) || 0;
      const response = parseFloat(scoreInputs.response.value) || 0;

      if (price && quality && delivery && response) {
        const overall = ((price + quality + delivery + response) / 4).toFixed(1);
        scoreInputs.overall.value = overall;

        // 종합점수 표시 업데이트
        scoreDisplays.overall.textContent = overall;
        scoreDisplays.headerOverall.textContent = overall;

        // 게이지 바 업데이트
        const percentage = (parseFloat(overall) / 5) * 100;
        gauges.overall.style.width = percentage + '%';

        // 별 표시 업데이트
        updateStars(parseFloat(overall));
      }
    }

    function updateStars(score) {
      let stars = '';
      const fullStars = Math.floor(score);
      const hasHalf = score % 1 >= 0.5;

      for (let i = 0; i < fullStars; i++) {
        stars += '★';
      }
      if (hasHalf && fullStars < 5) {
        stars += '☆';
      }
      for (let i = fullStars + (hasHalf ? 1 : 0); i < 5; i++) {
        stars += '☆';
      }

      scoreDisplays.stars.textContent = stars;
    }

    // 페이지 로드 시 초기화
    window.addEventListener('load', function() {
      updateScores();
    });
  </script>
</body>
</html>
