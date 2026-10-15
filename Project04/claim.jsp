<%--
2026-09-08 - Project04 - Buyer 클레임 등록 화면
파일 위치: Project04/claim.jsp
기능: 품질/납기 클레임 접수 및 추적
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String buyerId = (String) session.getAttribute("id");
if (buyerId == null) {
  response.sendRedirect("buyerLogin.jsp");
  return;
}
String msg="",err="";
String claimId = request.getParameter("claim_id");
String selectedPoId = request.getParameter("po_id");
String selectedSupplierId = "";
String claimType = "", claimContent = "", claimStatus = "", createdDate = "";
String supplierResponse = "", responseDate = "", responseStatus = "";

// claimId가 있으면 기존 클레임 조회
if (claimId != null && !claimId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT po_id, supplier_id, claim_type, claim_content, claim_status, created_date FROM claims WHERE claim_id = ?");
    p.setString(1, claimId);
    r = p.executeQuery();
    if (r.next()) {
      selectedPoId = r.getString("po_id");
      selectedSupplierId = r.getString("supplier_id");
      claimType = r.getString("claim_type") != null ? r.getString("claim_type") : "";
      claimContent = r.getString("claim_content") != null ? r.getString("claim_content") : "";
      claimStatus = r.getString("claim_status") != null ? r.getString("claim_status") : "";
      createdDate = r.getObject("created_date") != null ? r.getObject("created_date").toString() : "";
    }
    r.close(); p.close();

    // supplier 대응 정보 조회
    p = c.prepareStatement("SELECT supplier_response, response_date, response_status FROM claims WHERE claim_id = ?");
    p.setString(1, claimId);
    r = p.executeQuery();
    if (r.next()) {
      supplierResponse = r.getString("supplier_response") != null ? r.getString("supplier_response") : "";
      responseDate = r.getObject("response_date") != null ? r.getObject("response_date").toString() : "";
      responseStatus = r.getString("response_status") != null ? r.getString("response_status") : "";
    }
  } catch (Exception e) {
  } finally {
    close(r, p, c);
  }
}
// PO 선택 시 supplier_id 로드
else if (selectedPoId != null && !selectedPoId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT supplier_id FROM quotes WHERE quote_id IN (SELECT quote_id FROM purchase_orders WHERE po_id = ?)");
    p.setString(1, selectedPoId);
    r = p.executeQuery();
    if (r.next()) {
      selectedSupplierId = r.getString("supplier_id");
    }
  } catch (Exception e) {
  } finally {
    close(r, p, c);
  }
}

// DELETE 처리
if ("delete".equals(request.getParameter("action"))) {
  Connection c = null;
  PreparedStatement p = null;
  try {
    c = getConnection();
    p = c.prepareStatement("DELETE FROM claims WHERE claim_id = ?");
    p.setString(1, claimId);
    p.executeUpdate();
    response.sendRedirect("claimList.jsp");
    return;
  } catch(Exception e) {
    err = "❌ 삭제 실패: " + e.getMessage();
  } finally {
    close(p, c);
  }
}

if("POST".equalsIgnoreCase(request.getMethod())){
  Connection c=null;
  PreparedStatement p=null;
  try{
    c=getConnection();

    if (claimId != null && !claimId.isEmpty()) {
      // 기존 클레임 수정 (처리상태만 수정 가능)
      p=c.prepareStatement("UPDATE claims SET claim_status=? WHERE claim_id=?");
      p.setString(1, request.getParameter("claim_status"));
      p.setString(2, claimId);
      p.executeUpdate();
    } else {
      // 새로운 클레임 생성
      String newClaimId = "CLM" + System.currentTimeMillis();
      p=c.prepareStatement("INSERT INTO claims(claim_id,po_id,supplier_id,buyer_id,claim_type,claim_content,claim_status,created_date) VALUES(?,?,?,?,?,?,?,?)");
      p.setString(1, newClaimId);
      p.setString(2, request.getParameter("po_id"));
      p.setString(3, request.getParameter("supplier_id"));
      p.setString(4, buyerId);
      p.setString(5, request.getParameter("claim_type"));
      p.setString(6, request.getParameter("claim_content"));
      p.setString(7, "접수");
      String v8=request.getParameter("created_date");
      if(v8==null||v8.isBlank())p.setNull(8,Types.DATE);else p.setDate(8,Date.valueOf(v8));
      p.executeUpdate();
    }

    response.sendRedirect("claimList.jsp");
    return;
  }catch(Exception e){err=e.toString();}finally{close(p,c);}
}
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>클레임 접수</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>⚠️ 품질·납기 클레임</h3>

      <%if(!msg.equals("")){%>
      <div class="alert-success">✓ <%=msg%></div>
      <%}%>
      <%if(!err.equals("")){%>
      <div class="alert-error">✗ 오류: <%=err%></div>
      <%}%>

      <div class="info-box">
        <b>클레임 등록 안내</b>
        품질 문제나 납기 지연 등의 사항이 발생하면 신속하게 클레임을 등록하세요. 등록된 클레임은 공급업체에 자동으로 통보되며, 협력 회복 프로세스가 진행됩니다.
      </div>

      <form method="post">
        <input type="hidden" name="supplier_id" value="<%= selectedSupplierId %>">

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">클레임 기본 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>등록일 *</label>
              <input type="date" name="created_date" value="<%= createdDate != null && !createdDate.isEmpty() ? createdDate : java.time.LocalDate.now() %>" required <%= claimId != null && !claimId.isEmpty() ? "disabled" : "" %> style="<%= claimId != null && !claimId.isEmpty() ? "background: #f0f0f0;" : "" %>">
            </div>
            <div class="form-group">
              <label>PO Number *</label>
              <% if (claimId != null && !claimId.isEmpty()) { %>
              <input type="text" value="<%= selectedPoId %>" disabled style="background: #f0f0f0;">
              <% } else { %>
              <select name="po_id" required onchange="location.href='?po_id=' + this.value;">
                <option value="">-- PO를 선택하세요 --</option>
                <%
                Connection c2 = null;
                PreparedStatement p2 = null;
                ResultSet r2 = null;
                try {
                  c2 = getConnection();
                  String sql = "SELECT po.po_id FROM purchase_orders po JOIN quotes q ON po.quote_id = q.quote_id ORDER BY po.po_id DESC";
                  p2 = c2.prepareStatement(sql);
                  r2 = p2.executeQuery();
                  while (r2.next()) {
                    String poId = r2.getString("po_id");
                %>
                <option value="<%= poId %>" <%= selectedPoId != null && selectedPoId.equals(poId) ? "selected" : "" %>><%= poId %></option>
                <%
                  }
                } catch (Exception e) {
                } finally {
                  close(r2, p2, c2);
                }
                %>
              </select>
              <% } %>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>공급업체 ID</label>
              <input type="text" value="<%= selectedSupplierId %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #ef4444; padding-left: 12px;">클레임 내용</h4>
          <div class="form-row full">
            <div class="form-group">
              <label>클레임 유형 *</label>
              <select name="claim_type" required style="width: 100%;" <%= claimId != null && !claimId.isEmpty() ? "disabled" : "" %>>
                <option value="">-- 선택하세요 --</option>
                <option value="품질" <%= "품질".equals(claimType) ? "selected" : "" %>>품질 문제 (불량, 결함, 변형 등)</option>
                <option value="납기" <%= "납기".equals(claimType) ? "selected" : "" %>>납기 지연 (배송 지연, 부분 배송)</option>
                <option value="수량" <%= "수량".equals(claimType) ? "selected" : "" %>>수량 부족 (발주량 미달)</option>
                <option value="기타" <%= "기타".equals(claimType) ? "selected" : "" %>>기타 사항</option>
              </select>
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>클레임 내용 *</label>
              <textarea name="claim_content" required placeholder="구체적인 문제 상황, 발생일시, 수량 등을 상세히 기록하세요." <%= claimId != null && !claimId.isEmpty() ? "disabled" : "" %> style="<%= claimId != null && !claimId.isEmpty() ? "background: #f0f0f0;" : "" %>"><%= claimContent %></textarea>
            </div>
          </div>
        </div>


        <% if (claimId != null && !claimId.isEmpty() && !supplierResponse.isEmpty()) { %>
        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #357b66; padding-left: 12px;">공급업체 대응</h4>
          <div class="form-row">
            <div class="form-group">
              <label>대응 날짜</label>
              <input type="text" value="<%= responseDate %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>대응 상태</label>
              <input type="text" value="<%= responseStatus %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
          <div class="form-row full">
            <div class="form-group">
              <label>대응 내용</label>
              <textarea disabled style="background: #f0f0f0; min-height: 100px;"><%= supplierResponse %></textarea>
            </div>
          </div>
        </div>
        <% } %>

        <div class="form-section">
          <div style="background: #fef3c7; border-left: 4px solid #f59e0b; border-radius: 4px; padding: 12px 16px; font-size: 12px; color: #92400e;">
            <strong>알림:</strong> 클레임은 공식 기록으로 남으며, 향후 공급업체 평가에 영향을 미칩니다. 정확한 정보 기록을 부탁드립니다.
          </div>
        </div>

        <div class="action-bar right">
          <button type="button" class="btn btn-secondary" onclick="location.href='claimList.jsp'">취소</button>
          <% if (!"해결".equals(claimStatus)) { %>
          <button type="submit" class="btn btn-primary"><%= claimId != null && !claimId.isEmpty() ? "수정" : "클레임 등록" %></button>
          <% } %>
          <%if(claimId != null && !claimId.isEmpty()) {%>
          <button type="button" class="btn btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='claim.jsp?claim_id=<%=claimId%>&action=delete'; }">🗑️ 삭제</button>
          <%}%>
        </div>
      </form>
    </div>
  </div>
</body>
</html>
