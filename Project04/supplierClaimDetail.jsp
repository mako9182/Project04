<%--
2026-09-15 - Project04 - Supplier 클레임 상세 조회 화면
파일 위치: Project04/supplierClaimDetail.jsp
기능: Supplier이 받은 클레임 상세 조회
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
String msg = "", err = "";
String claimId = request.getParameter("claim_id");
String poId = "", claimType = "", claimContent = "", claimStatus = "", createdDate = "";
String supplierResponse = "", responseDate = "", responseStatus = "";

// POST: supplier 대응 저장
if ("POST".equalsIgnoreCase(request.getMethod())) {
  Connection c = null;
  PreparedStatement p = null;
  try {
    c = getConnection();
    String v2 = request.getParameter("response_date");
    responseStatus = request.getParameter("response_status");

    // response_status를 claim_status로 매핑
    String claimStatusToUpdate = "";
    if ("검토중".equals(responseStatus)) {
      claimStatusToUpdate = "검토중";
    } else if ("교환예정".equals(responseStatus) || "반품예정".equals(responseStatus) || "환불예정".equals(responseStatus)) {
      claimStatusToUpdate = "회신대기";
    } else if ("해결됨".equals(responseStatus)) {
      claimStatusToUpdate = "해결";
    }

    p = c.prepareStatement("UPDATE claims SET supplier_response=?, response_date=?, response_status=?, claim_status=? WHERE claim_id=? AND supplier_id=?");
    p.setString(1, request.getParameter("supplier_response"));
    if (v2 == null || v2.isBlank()) p.setNull(2, Types.DATE);
    else p.setDate(2, Date.valueOf(v2));
    p.setString(3, responseStatus);
    p.setString(4, claimStatusToUpdate);
    p.setString(5, claimId);
    p.setString(6, supplierId);
    p.executeUpdate();
    response.sendRedirect("supplierClaimList.jsp");
    return;
  } catch (Exception e) {
    err = "❌ 저장 실패: " + e.getMessage();
  } finally {
    close(p, c);
  }
}

// 클레임 조회
if (claimId != null && !claimId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT po_id, claim_type, claim_content, claim_status, created_date FROM claims WHERE claim_id = ? AND supplier_id = ?");
    p.setString(1, claimId);
    p.setString(2, supplierId);
    r = p.executeQuery();
    if (r.next()) {
      poId = r.getString("po_id") != null ? r.getString("po_id") : "";
      claimType = r.getString("claim_type") != null ? r.getString("claim_type") : "";
      claimContent = r.getString("claim_content") != null ? r.getString("claim_content") : "";
      claimStatus = r.getString("claim_status") != null ? r.getString("claim_status") : "";
      createdDate = r.getObject("created_date") != null ? r.getObject("created_date").toString() : "";
    }
    r.close(); p.close();

    // supplier 대응 정보 조회 (ALTER 이후)
    try {
      p = c.prepareStatement("SELECT supplier_response, response_date, response_status FROM claims WHERE claim_id = ? AND supplier_id = ?");
      p.setString(1, claimId);
      p.setString(2, supplierId);
      r = p.executeQuery();
      if (r.next()) {
        supplierResponse = r.getString("supplier_response") != null ? r.getString("supplier_response") : "";
        responseDate = r.getObject("response_date") != null ? r.getObject("response_date").toString() : "";
        responseStatus = r.getString("response_status") != null ? r.getString("response_status") : "";
      }
    } catch (Exception ex) {
      // supplier_response 등 컬럼이 없을 경우 무시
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
  <title>클레임 상세</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>⚠️ 클레임 상세 조회</h3>

      <%if(!msg.equals("")){%>
      <div class="alert-success">✓ <%=msg%></div>
      <%}%>
      <%if(!err.equals("")){%>
      <div class="alert-error">✗ 오류: <%=err%></div>
      <%}%>

      <div class="info-box">
        <b>클레임 정보</b>
        바이어에서 등록한 클레임의 상세 내용을 확인하고 대응 내용을 입력하세요.
      </div>

      <form method="post">
        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #357b66; padding-left: 12px;">클레임 기본 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>클레임 ID</label>
              <input type="text" value="<%= claimId %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>PO Number</label>
              <input type="text" value="<%= poId %>" disabled style="background: #f0f0f0;">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>등록일</label>
              <input type="text" value="<%= createdDate %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>처리상태</label>
              <input type="text" value="<%= claimStatus %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #ef4444; padding-left: 12px;">클레임 내용</h4>
          <div class="form-row full">
            <div class="form-group">
              <label>클레임 유형</label>
              <input type="text" value="<%= claimType %>" disabled style="background: #f0f0f0;">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>클레임 내용</label>
              <textarea disabled style="background: #f0f0f0; min-height: 120px;"><%= claimContent %></textarea>
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #357b66; padding-left: 12px;">공급업체 대응</h4>
          <div class="form-row">
            <div class="form-group">
              <label>대응 날짜</label>
              <input type="date" name="response_date" value="<%= responseDate %>" style="border-left: 3px solid #357b66;">
            </div>
            <div class="form-group">
              <label>대응 상태</label>
              <select name="response_status" style="border-left: 3px solid #357b66;">
                <option value="">-- 선택하세요 --</option>
                <option value="검토중" <%= "검토중".equals(responseStatus) ? "selected" : "" %>>검토중</option>
                <option value="교환예정" <%= "교환예정".equals(responseStatus) ? "selected" : "" %>>교환예정</option>
                <option value="반품예정" <%= "반품예정".equals(responseStatus) ? "selected" : "" %>>반품예정</option>
                <option value="환불예정" <%= "환불예정".equals(responseStatus) ? "selected" : "" %>>환불예정</option>
                <option value="해결됨" <%= "해결됨".equals(responseStatus) ? "selected" : "" %>>해결됨</option>
              </select>
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>대응 내용</label>
              <textarea name="supplier_response" placeholder="클레임에 대한 대응 내용을 입력하세요. (교환 예정, 반품 처리, 개선 계획 등)"><%= supplierResponse %></textarea>
            </div>
          </div>
        </div>

        <div class="action-bar right">
          <button type="button" class="btn btn-secondary" onclick="location.href='supplierClaimList.jsp'">목록으로</button>
          <% if (!"해결".equals(claimStatus)) { %>
          <button type="submit" class="btn btn-primary">대응 저장</button>
          <% } else { %>
          <p style="color: #999; font-size: 13px; margin: 0;">해결된 클레임은 수정할 수 없습니다.</p>
          <% } %>
        </div>
      </form>
    </div>
  </div>
</body>
</html>
