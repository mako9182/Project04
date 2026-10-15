<%--
2026-09-29 - Project04 - Buyer 입고 관리 화면 (배송 추적 기능 추가)
파일 위치: Project04/receiving.jsp
기능: 입고 접수, 입고일/수량/상태 기록, 배송 경로 추적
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
String receivingId = request.getParameter("receiving_id");
String poId = "", shipmentQty = "", shipmentDate = "", receivingStatus = "";

if (receivingId != null && !receivingId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT po_id, actual_receiving_date, receiving_qty, receiving_status FROM receivings WHERE receiving_id = ?");
    p.setString(1, receivingId);
    r = p.executeQuery();
    if (r.next()) {
      poId = r.getString("po_id");
      shipmentDate = r.getObject("actual_receiving_date") != null ? r.getObject("actual_receiving_date").toString() : "";
      shipmentQty = r.getObject("receiving_qty") != null ? r.getObject("receiving_qty").toString() : "";
      receivingStatus = r.getString("receiving_status") != null ? r.getString("receiving_status") : "";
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
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT COUNT(*) as cnt FROM inspections WHERE receiving_id = ?");
    p.setString(1, receivingId);
    r = p.executeQuery();
    if(r.next() && r.getInt("cnt") > 0) {
      err = "❌ 검수된 입고는 삭제할 수 없습니다.";
    } else {
      r.close(); p.close();
      p = c.prepareStatement("DELETE FROM receivings WHERE receiving_id = ?");
      p.setString(1, receivingId);
      p.executeUpdate();
      response.sendRedirect("receivingList.jsp");
      return;
    }
  } catch(Exception e) {
    err = "❌ 삭제 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
}

if("POST".equalsIgnoreCase(request.getMethod())){
  Connection c=null;
  PreparedStatement p=null;
  try{
    c=getConnection();
    String v3=request.getParameter("actual_receiving_date");
    String v4=request.getParameter("receiving_qty");

    if(receivingId != null && !receivingId.isEmpty()) {
      String newStatus = request.getParameter("receiving_status");
      p=c.prepareStatement("UPDATE receivings SET po_id=?, actual_receiving_date=?, receiving_qty=?, receiving_status=? WHERE receiving_id=?");
      p.setString(1,request.getParameter("po_id"));
      if(v3==null||v3.isBlank())p.setNull(2,Types.DATE);else p.setDate(2,Date.valueOf(v3));
      if(v4==null||v4.isBlank())p.setNull(3,Types.DECIMAL);else p.setBigDecimal(3,new java.math.BigDecimal(v4));
      p.setString(4,newStatus);
      p.setString(5,receivingId);
      p.executeUpdate();
      p.close();

      if("입고완료".equals(newStatus)) {
        String poId2 = request.getParameter("po_id");
        p=c.prepareStatement("UPDATE shipments SET shipment_status=? WHERE po_id=?");
        p.setString(1,"배송완료");
        p.setString(2,poId2);
        p.executeUpdate();
        p.close();

        p=c.prepareStatement("UPDATE purchase_orders SET order_status=? WHERE po_id=?");
        p.setString(1,"완료");
        p.setString(2,poId2);
        p.executeUpdate();
      }
    } else {
      String newReceivingId = "REC" + System.currentTimeMillis();
      p=c.prepareStatement("INSERT INTO receivings(receiving_id,po_id,actual_receiving_date,receiving_qty,receiving_status) VALUES(?,?,?,?,?)");
      p.setString(1,newReceivingId);
      p.setString(2,request.getParameter("po_id"));
      if(v3==null||v3.isBlank())p.setNull(3,Types.DATE);else p.setDate(3,Date.valueOf(v3));
      if(v4==null||v4.isBlank())p.setNull(4,Types.DECIMAL);else p.setBigDecimal(4,new java.math.BigDecimal(v4));
      p.setString(5,request.getParameter("receiving_status"));
      p.executeUpdate();
      p.close();

      String newInspectionId = "INS" + System.currentTimeMillis();
      p=c.prepareStatement("INSERT INTO inspections(inspection_id,receiving_id,pass_qty,defect_qty,inspection_result,inspection_note) VALUES(?,?,?,?,?,?)");
      p.setString(1,newInspectionId);
      p.setString(2,newReceivingId);
      if(v4==null||v4.isBlank())p.setNull(3,Types.DECIMAL);else p.setBigDecimal(3,new java.math.BigDecimal(v4));
      p.setNull(4,Types.DECIMAL);
      p.setString(5,"");
      p.setString(6,"");
      p.executeUpdate();
    }

    response.sendRedirect("receivingList.jsp");
    return;
  }catch(Exception e){err=e.toString();}finally{close(p,c);}
}
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>입고 관리</title>
  <link rel="stylesheet" href="style.css">
  <style>
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>📥 입고 접수</h3>

      <%if(!msg.equals("")){%>
      <div class="alert-success">✓ <%=msg%></div>
      <%}%>
      <%if(!err.equals("")){%>
      <div class="alert-error">✗ 오류: <%=err%></div>
      <%}%>

      <div class="info-box">
        <b>입고 정보 기록</b>
        배송된 부품의 입고일, 수량, 상태를 정확하게 기록하세요. 입고 후 검수 프로세스가 진행됩니다.
      </div>

      <form method="post">
        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">입고 기본 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>Receiving ID</label>
              <input type="text" value="<%= receivingId != null ? receivingId : "자동 생성" %>" disabled style="background: #f0f0f0;">
            </div>
            <div class="form-group">
              <label>PO Number *</label>
              <input type="text" name="po_id" value="<%= poId %>" required>
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">입고 현황</h4>
          <div class="form-row">
            <div class="form-group">
              <label>실제입고일 *</label>
              <input type="date" name="actual_receiving_date" value="<%= shipmentDate %>" required>
            </div>
            <div class="form-group">
              <label>입고수량 (EA) *</label>
              <input type="number" name="receiving_qty" value="<%= shipmentQty %>" required step="1" min="1">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>입고상태 *</label>
              <select name="receiving_status" required style="width: 100%;">
                <option value="">-- 선택하세요 --</option>
                <option value="대기중" <%= "대기중".equals(receivingStatus) ? "selected" : "" %>>대기중</option>
                <option value="입고완료" <%= "입고완료".equals(receivingStatus) ? "selected" : "" %>>입고완료</option>
                <option value="부분입고" <%= "부분입고".equals(receivingStatus) ? "selected" : "" %>>부분입고</option>
                <option value="입고반려" <%= "입고반려".equals(receivingStatus) ? "selected" : "" %>>입고반려</option>
              </select>
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">입고 검사 기준</h4>
          <div style="background: #f0f9ff; border-left: 4px solid #0ea5e9; border-radius: 4px; padding: 12px 16px; font-size: 13px; color: #164e63;">
            <div style="margin-bottom: 8px;"><strong>입고 후 다음 단계:</strong></div>
            <ul style="margin: 0; padding-left: 20px; font-size: 12px;">
              <li>입고 수량 확인</li>
              <li>부품 외관 검사</li>
              <li>포장 상태 점검</li>
              <li>검수 프로세스 진행</li>
            </ul>
          </div>
        </div>

        <div class="action-bar right">
          <button type="button" class="btn btn-secondary" onclick="location.href='receivingList.jsp'">취소</button>
          <button type="submit" class="btn btn-primary">입고 등록</button>
          <%if(receivingId != null && !receivingId.isEmpty()) {%>
          <button type="button" class="btn btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='receiving.jsp?receiving_id=<%=receivingId%>&action=delete'; }">🗑️ 삭제</button>
          <%}%>
        </div>
      </form>

    </div>
  </div>

  <script>
    function loadShipmentInfo(shipmentId) {
      if (shipmentId) {
        location.href = '?shipment_id=' + shipmentId;
      }
    }
  </script>
</body>
</html>