<%--
2026-09-08 - Project04 - Buyer 품질검수 화면
파일 위치: Project04/inspection.jsp
기능: 품질검수 결과 기록 (합격/불량 수량, 검사 결과)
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
String inspectionId = request.getParameter("inspection_id");
String receivingId = request.getParameter("receiving_id");
String receivingQty = "", passQty = "", defectQty = "", inspectionResult = "", inspectionNote = "";

if ((inspectionId == null || inspectionId.isEmpty()) && receivingId != null && !receivingId.isEmpty()) {
  Connection cf = null;
  PreparedStatement pf = null;
  ResultSet rf = null;
  try {
    cf = getConnection();
    pf = cf.prepareStatement("SELECT inspection_id FROM inspections WHERE receiving_id = ? ORDER BY inspection_id DESC LIMIT 1");
    pf.setString(1, receivingId);
    rf = pf.executeQuery();
    if (rf.next()) inspectionId = rf.getString("inspection_id");
  } catch (Exception e) {
    err = "검수 조회 실패: " + e.getMessage();
  } finally {
    close(rf, pf, cf);
  }
}

if (inspectionId != null && !inspectionId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT receiving_id, pass_qty, defect_qty, inspection_result, inspection_note FROM inspections WHERE inspection_id = ?");
    p.setString(1, inspectionId);
    r = p.executeQuery();
    if (r.next()) {
      receivingId = r.getString("receiving_id");
      passQty = r.getObject("pass_qty") != null ? r.getObject("pass_qty").toString() : "";
      defectQty = r.getObject("defect_qty") != null ? r.getObject("defect_qty").toString() : "";
      inspectionResult = r.getString("inspection_result") != null ? r.getString("inspection_result") : "";
      inspectionNote = r.getString("inspection_note") != null ? r.getString("inspection_note") : "";
    }
  } catch (Exception e) {
    err = "검수 정보 로드 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
} else if (receivingId != null && !receivingId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT receiving_qty FROM receivings WHERE receiving_id = ?");
    p.setString(1, receivingId);
    r = p.executeQuery();
    if (r.next()) {
      receivingQty = r.getObject("receiving_qty") != null ? r.getObject("receiving_qty").toString() : "";
    }
  } catch (Exception e) {
    err = "입고 정보 로드 실패: " + e.getMessage();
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
    p = c.prepareStatement("DELETE FROM inspections WHERE inspection_id = ?");
    p.setString(1, inspectionId);
    p.executeUpdate();
    response.sendRedirect("inspectionList.jsp");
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
    String v3=request.getParameter("pass_qty");
    String v4=request.getParameter("defect_qty");

    if(inspectionId != null && !inspectionId.isEmpty()) {
      p=c.prepareStatement("UPDATE inspections SET pass_qty=?, defect_qty=?, inspection_result=?, inspection_note=? WHERE inspection_id=?");
      if(v3==null||v3.isBlank())p.setNull(1,Types.DECIMAL);else p.setBigDecimal(1,new java.math.BigDecimal(v3));
      if(v4==null||v4.isBlank())p.setNull(2,Types.DECIMAL);else p.setBigDecimal(2,new java.math.BigDecimal(v4));
      p.setString(3,request.getParameter("inspection_result"));
      p.setString(4,request.getParameter("inspection_note"));
      p.setString(5,inspectionId);
      p.executeUpdate();
    } else {
      String newInspectionId = "INS" + System.currentTimeMillis();
      p=c.prepareStatement("INSERT INTO inspections(inspection_id,receiving_id,pass_qty,defect_qty,inspection_result,inspection_note) VALUES(?,?,?,?,?,?)");
      p.setString(1,newInspectionId);
      p.setString(2,request.getParameter("receiving_id"));
      if(v3==null||v3.isBlank())p.setNull(3,Types.DECIMAL);else p.setBigDecimal(3,new java.math.BigDecimal(v3));
      if(v4==null||v4.isBlank())p.setNull(4,Types.DECIMAL);else p.setBigDecimal(4,new java.math.BigDecimal(v4));
      p.setString(5,request.getParameter("inspection_result"));
      p.setString(6,request.getParameter("inspection_note"));
      p.executeUpdate();
    }
    String resultVal = request.getParameter("inspection_result");
    String recvStatus = "합격".equals(resultVal) ? "입고완료" : ("조건부".equals(resultVal) ? "부분입고" : "입고반려");
    p = c.prepareStatement("UPDATE receivings SET receiving_status=? WHERE receiving_id=?");
    p.setString(1, recvStatus);
    p.setString(2, request.getParameter("receiving_id"));
    p.executeUpdate();
    response.sendRedirect("inspectionList.jsp");
    return;
  }catch(Exception e){err=e.toString();}finally{close(p,c);}
}
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>품질검수</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>🔎 품질검수</h3>

      <%if(!msg.equals("")){%>
      <div class="alert-success">✓ <%=msg%></div>
      <%}%>
      <%if(!err.equals("")){%>
      <div class="alert-error">✗ 오류: <%=err%></div>
      <%}%>

      <div class="info-box">
        <b>검수 기준</b>
        입고된 부품의 합격/불량 수량을 정확히 기록하고, 검수 결과를 판정하세요. (합격, 조건부, 불합격)
      </div>

      <form method="post">
        <% if (inspectionId != null && !inspectionId.isEmpty()) { %>
        <input type="hidden" name="receiving_id" value="<%= receivingId %>">
        <% } %>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">입고 선택</h4>
          <div class="form-row">
            <div class="form-group" style="width: 100%;">
              <% if (inspectionId == null || inspectionId.isEmpty()) { %>
              <label>입고 선택 *</label>
              <select name="receiving_id" required>
                <option value="">-- 입고를 선택하세요 --</option>
                <%
                Connection c2 = null;
                PreparedStatement p2 = null;
                ResultSet r2 = null;
                try {
                  c2 = getConnection();
                  String sql = "SELECT rec.receiving_id, rec.po_id, rec.receiving_qty FROM receivings rec JOIN purchase_orders po ON rec.po_id = po.po_id WHERE po.buyer_id = ? AND NOT EXISTS (SELECT 1 FROM inspections ins WHERE ins.receiving_id = rec.receiving_id) ORDER BY rec.receiving_id DESC";
                  p2 = c2.prepareStatement(sql);
                  p2.setString(1, buyerId);
                  r2 = p2.executeQuery();
                  while (r2.next()) {
                %>
                <option value="<%= r2.getString("receiving_id") %>" <%= r2.getString("receiving_id").equals(receivingId) ? "selected" : "" %>><%= r2.getString("receiving_id") %> (PO: <%= r2.getString("po_id") %>, 수량: <%= r2.getObject("receiving_qty") %>)</option>
                <%
                  }
                } catch (Exception e) {
                } finally {
                  close(r2, p2, c2);
                }
                %>
              </select>
              <% } else { %>
              <label>입고 ID (수정 불가)</label>
              <input type="text" value="<%= receivingId %>" disabled style="background: #f0f0f0;">
              <% } %>
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">검수 기본 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>Inspection ID</label>
              <input type="text" value="<%= inspectionId != null ? inspectionId : "자동 생성" %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>Receiving ID</label>
              <input type="text" value="<%= receivingId != null ? receivingId : "" %>" disabled style="background: #f0f0f0;">
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #10b981; padding-left: 12px;">검수 결과</h4>
          <div class="form-row">
            <div class="form-group">
              <label>합격수량 (EA) *</label>
              <input type="number" name="pass_qty" value="<%= passQty %>" required step="1" min="0" style="border-left: 3px solid #10b981;">
            </div>
            <div class="form-group">
              <label>불량수량 (EA) *</label>
              <input type="number" name="defect_qty" value="<%= defectQty %>" required step="1" min="0" style="border-left: 3px solid #ef4444;">
            </div>
          </div>

          <div class="form-row full">
            <div style="background: #f0f9ff; border-radius: 4px; padding: 12px; font-size: 13px; color: #164e63; display: flex; justify-content: space-between; align-items: center;">
              <span><strong>합격률:</strong> <span id="passRate">0.0</span>%</span>
              <span><strong>불량률:</strong> <span id="defectRate">0.0</span>%</span>
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">검사 판정</h4>
          <div class="form-row full">
            <div class="form-group">
              <label>검사결과 *</label>
              <select name="inspection_result" required style="width: 100%;">
                <option value="">-- 선택하세요 --</option>
                <option value="합격" <%= "합격".equals(inspectionResult) ? "selected" : "" %>>✓ 합격 (100% 이상 동의)</option>
                <option value="조건부" <%= "조건부".equals(inspectionResult) ? "selected" : "" %>>⚠ 조건부 (90~99% 동의)</option>
                <option value="불합격" <%= "불합격".equals(inspectionResult) ? "selected" : "" %>>✗ 불합격 (90% 미만)</option>
              </select>
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>검수내용 / 부적합사항</label>
              <textarea name="inspection_note" placeholder="불량 사항, 개선 요청사항 등을 상세히 기록하세요."><%= inspectionNote %></textarea>
            </div>
          </div>
        </div>

        <div class="form-section">
          <div style="background: #fff0f0; border-left: 4px solid #ef4444; border-radius: 4px; padding: 12px 16px; font-size: 12px; color: #991b1b;">
            <strong>중요:</strong> 불합격 부품의 경우 공급업체에 즉시 연락하여 반품/교체를 요청하세요. 클레임 등록 페이지에서 클레임을 개설할 수 있습니다.
          </div>
        </div>

        <div class="action-bar right">
          <button type="button" class="btn btn-secondary" onclick="location.href='inspectionList.jsp'">취소</button>
          <button type="submit" class="btn btn-primary">검수 완료</button>
          <%if(inspectionId != null && !inspectionId.isEmpty()) {%>
          <button type="button" class="btn btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='inspection.jsp?inspection_id=<%=inspectionId%>&action=delete'; }">🗑️ 삭제</button>
          <%}%>
        </div>
      </form>
    </div>
  </div>

  <script>
    const passQty = document.querySelector('input[name="pass_qty"]');
    const defectQty = document.querySelector('input[name="defect_qty"]');
    const passRate = document.getElementById('passRate');
    const defectRate = document.getElementById('defectRate');

    function calculateRate() {
      const total = (parseFloat(passQty.value) || 0) + (parseFloat(defectQty.value) || 0);
      const pass = total > 0 ? ((parseFloat(passQty.value) || 0) / total * 100).toFixed(1) : "0.0";
      const defect = total > 0 ? ((parseFloat(defectQty.value) || 0) / total * 100).toFixed(1) : "0.0";
      passRate.textContent = pass;
      defectRate.textContent = defect;
    }

    passQty.addEventListener('change', calculateRate);
    defectQty.addEventListener('change', calculateRate);
    calculateRate();
  </script>
</body>
</html>