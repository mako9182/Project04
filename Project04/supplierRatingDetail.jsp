<%--
2026-09-15 - Project04 - Supplier 평가 상세 조회 화면
파일 위치: Project04/supplierRatingDetail.jsp
기능: Supplier이 자신에 대한 평가를 확인하고 확정
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String supplierId = (String) session.getAttribute("id");
if (supplierId == null) {
  response.sendRedirect("supplierLogin.jsp");
  return;
}

String ratingId = request.getParameter("rating_id");
String msg = "", err = "";
String poId = "", priceScore = "", qualityScore = "", deliveryScore = "", responseScore = "", overallScore = "", comment = "", ratingStatus = "";

// 평가 확정 처리
if ("POST".equalsIgnoreCase(request.getMethod())) {
  Connection c = null;
  PreparedStatement p = null;
  try {
    c = getConnection();
    p = c.prepareStatement("UPDATE supplier_ratings SET rating_status=? WHERE rating_id=? AND supplier_id=?");
    p.setString(1, "확정");
    p.setString(2, ratingId);
    p.setString(3, supplierId);
    p.executeUpdate();
    response.sendRedirect("supplierRatingList.jsp");
    return;
  } catch (Exception e) {
    err = "❌ 확정 실패: " + e.getMessage();
  } finally {
    close(p, c);
  }
}

// 평가 조회
if (ratingId != null && !ratingId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT po_id, price_score, quality_score, delivery_score, response_score, overall_score, comment, rating_status FROM supplier_ratings WHERE rating_id = ? AND supplier_id = ?");
    p.setString(1, ratingId);
    p.setString(2, supplierId);
    r = p.executeQuery();
    if (r.next()) {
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
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>평가 상세</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>⭐ 평가 상세 조회</h3>

      <%if(!msg.equals("")){%>
      <div class="alert-success">✓ <%=msg%></div>
      <%}%>
      <%if(!err.equals("")){%>
      <div class="alert-error">✗ 오류: <%=err%></div>
      <%}%>

      <div class="info-box">
        <b>평가 정보</b>
        구매처(Buyer)에서 작성한 평가입니다. 확인 후 "평가 확정" 버튼으로 수락하시면 이후 수정할 수 없습니다.
      </div>

      <form method="post">
        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #357b66; padding-left: 12px;">평가 기본 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>PO ID</label>
              <input type="text" value="<%= poId %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>평가 상태</label>
              <input type="text" value="<%= ratingStatus %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #357b66; padding-left: 12px;">평가 점수</h4>
          <div class="form-row">
            <div class="form-group">
              <label>💰 가격 경쟁력</label>
              <input type="number" value="<%= priceScore %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>🏆 품질 수준</label>
              <input type="number" value="<%= qualityScore %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>🚚 납기 준수율</label>
              <input type="number" value="<%= deliveryScore %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>📞 고객 대응</label>
              <input type="number" value="<%= responseScore %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>종합점수</label>
              <input type="number" value="<%= overallScore %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #357b66; padding-left: 12px;">평가 의견</h4>
          <textarea disabled style="background: #f0f0f0; min-height: 120px;"><%= comment %></textarea>
        </div>

        <div class="action-bar right">
          <button type="button" class="btn btn-secondary" onclick="location.href='supplierRatingList.jsp'">목록으로</button>
          <% if ("진행중".equals(ratingStatus)) { %>
          <button type="submit" class="btn btn-primary">평가 확정</button>
          <% } else { %>
          <p style="color: #999; font-size: 13px; margin: 0;">확정된 평가입니다.</p>
          <% } %>
        </div>
      </form>
    </div>
  </div>
</body>
</html>
