<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");

String msg = "", err = "";
String shipmentId = request.getParameter("shipment_id");
String paramPoId = request.getParameter("po_id");
String pageMode = (shipmentId != null && !shipmentId.isEmpty()) ? "edit" : "create";
String poId = (paramPoId != null) ? paramPoId : "", shipmentQty = "", shipmentDate = "", carrier = "", trackingNo = "", eta = "", shipmentStatus = "";
String shipmentFromAddress = "", shipmentToAddress = "";

// 신규 생성 시 더미 데이터 제공
if ("create".equals(pageMode)) {
  carrier = "CJ Logistics";
  trackingNo = "TRK" + System.currentTimeMillis();
  shipmentStatus = "배송중";

  // PO에서 supplier/buyer 주소 자동 로드
  if (poId != null && !poId.isEmpty()) {
    Connection c = null;
    PreparedStatement p = null;
    ResultSet r = null;
    try {
      c = getConnection();
      p = c.prepareStatement("SELECT s.address as supplier_address, b.address as buyer_address FROM purchase_orders po JOIN suppliers s ON po.supplier_id = s.supplier_id JOIN buyers b ON po.buyer_id = b.buyer_id WHERE po.po_id = ?");
      p.setString(1, poId);
      r = p.executeQuery();
      if (r.next()) {
        shipmentFromAddress = r.getString("supplier_address") != null ? r.getString("supplier_address") : "";
        shipmentToAddress = r.getString("buyer_address") != null ? r.getString("buyer_address") : "";
      }
    } catch (Exception e) {
      err = "주소 로드 실패: " + e.getMessage();
    } finally {
      close(r, p, c);
    }
  }
}

if ("edit".equals(pageMode)) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT po_id, shipment_qty, shipment_date, carrier, tracking_no, eta, shipment_status, shipment_from_address, shipment_to_address FROM shipments WHERE shipment_id = ?");
    p.setString(1, shipmentId);
    r = p.executeQuery();
    if (r.next()) {
      poId = r.getString("po_id");
      shipmentQty = r.getObject("shipment_qty") != null ? r.getObject("shipment_qty").toString() : "";
      shipmentDate = r.getObject("shipment_date") != null ? r.getObject("shipment_date").toString() : "";
      carrier = r.getString("carrier") != null ? r.getString("carrier") : "";
      trackingNo = r.getString("tracking_no") != null ? r.getString("tracking_no") : "";
      eta = r.getObject("eta") != null ? r.getObject("eta").toString() : "";
      shipmentStatus = r.getString("shipment_status") != null ? r.getString("shipment_status") : "";
      shipmentFromAddress = r.getString("shipment_from_address") != null ? r.getString("shipment_from_address") : "";
      shipmentToAddress = r.getString("shipment_to_address") != null ? r.getString("shipment_to_address") : "";
    }
  } catch (Exception e) {
    err = "데이터 로드 실패: " + e.getMessage();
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
    p = c.prepareStatement("SELECT COUNT(*) as cnt FROM receivings WHERE receiving_id IN (SELECT receiving_id FROM receivings WHERE po_id = (SELECT po_id FROM shipments WHERE shipment_id = ?))");
    p.setString(1, shipmentId);
    r = p.executeQuery();
    if(r.next() && r.getInt("cnt") > 0) {
      err = "❌ 입고된 배송은 삭제할 수 없습니다.";
    } else {
      r.close(); p.close();
      p = c.prepareStatement("DELETE FROM shipments WHERE shipment_id = ?");
      p.setString(1, shipmentId);
      p.executeUpdate();
      response.sendRedirect("supplierOrderList.jsp");
      return;
    }
  } catch(Exception e) {
    err = "❌ 삭제 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
}

if("POST".equalsIgnoreCase(request.getMethod())){
  Connection c = null;
  PreparedStatement p = null;
  try {
    c = getConnection();
    poId = request.getParameter("po_id");
    String fromAddr = request.getParameter("shipment_from_address");
    String toAddr = request.getParameter("shipment_to_address");

    if ("edit".equals(pageMode)) {
      p = c.prepareStatement("UPDATE shipments SET po_id=?, shipment_qty=?, shipment_date=?, carrier=?, tracking_no=?, eta=?, shipment_status=?, shipment_from_address=?, shipment_to_address=? WHERE shipment_id=?");
      p.setString(1, poId);
      String v2 = request.getParameter("shipment_qty");
      if(v2 == null || v2.isBlank()) p.setNull(2, Types.DECIMAL);
      else p.setBigDecimal(2, new java.math.BigDecimal(v2));
      String v3 = request.getParameter("shipment_date");
      if(v3 == null || v3.isBlank()) p.setNull(3, Types.DATE);
      else p.setDate(3, Date.valueOf(v3));
      p.setString(4, request.getParameter("carrier"));
      p.setString(5, request.getParameter("tracking_no"));
      String v6 = request.getParameter("eta");
      if(v6 == null || v6.isBlank()) p.setNull(6, Types.DATE);
      else p.setDate(6, Date.valueOf(v6));
      p.setString(7, request.getParameter("shipment_status"));
      p.setString(8, fromAddr);
      p.setString(9, toAddr);
      p.setString(10, shipmentId);
      p.executeUpdate();
    } else {
      String newShipmentId = "SHP" + System.currentTimeMillis();
      p = c.prepareStatement("INSERT INTO shipments(shipment_id,po_id,shipment_qty,shipment_date,carrier,tracking_no,eta,shipment_status,shipment_from_address,shipment_to_address) VALUES(?,?,?,?,?,?,?,?,?,?)");
      p.setString(1, newShipmentId);
      p.setString(2, poId);
      String v3 = request.getParameter("shipment_qty");
      if(v3 == null || v3.isBlank()) p.setNull(3, Types.DECIMAL);
      else p.setBigDecimal(3, new java.math.BigDecimal(v3));
      String v4 = request.getParameter("shipment_date");
      if(v4 == null || v4.isBlank()) p.setNull(4, Types.DATE);
      else p.setDate(4, Date.valueOf(v4));
      p.setString(5, request.getParameter("carrier"));
      p.setString(6, request.getParameter("tracking_no"));
      String v7 = request.getParameter("eta");
      if(v7 == null || v7.isBlank()) p.setNull(7, Types.DATE);
      else p.setDate(7, Date.valueOf(v7));
      p.setString(8, request.getParameter("shipment_status"));
      p.setString(9, fromAddr);
      p.setString(10, toAddr);
      p.executeUpdate();
      p.close();

      // 자동으로 receiving 생성
      String newReceivingId = "REC" + System.currentTimeMillis();
      p = c.prepareStatement("INSERT INTO receivings(receiving_id,po_id,actual_receiving_date,receiving_qty,receiving_status) VALUES(?,?,?,?,?)");
      p.setString(1, newReceivingId);
      p.setString(2, poId);
      p.setDate(3, new java.sql.Date(System.currentTimeMillis()));
      if(v3 == null || v3.isBlank()) p.setNull(4, Types.DECIMAL);
      else p.setBigDecimal(4, new java.math.BigDecimal(v3));
      p.setString(5, "대기중");
      p.executeUpdate();
      response.sendRedirect("supplierShipmentList.jsp");
      return;
    }
    response.sendRedirect("supplierShipmentList.jsp");
    return;
  } catch(Exception e) {
    err = "❌ 저장 실패: " + e.toString();
  } finally {
    close(p, c);
  }
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier 배송관리</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<%@ include file="supplierHeader.jsp" %>
<div class="container">
    <% if (!msg.equals("")) { %>
    <div class="alert-success" style="background: #d1fae5; color: #065f46; padding: 15px; border-radius: 6px; margin-bottom: 20px; border-left: 4px solid #10b981;"><%=msg%></div>
    <% } %>
    <% if (!err.equals("")) { %>
    <div class="alert-error" style="background: #fee2e2; color: #b91c1c; padding: 15px; border-radius: 6px; margin-bottom: 20px; border-left: 4px solid #dc2626;"><%=err%></div>
    <% } %>
    <div class="card">
        <h2><% if ("edit".equals(pageMode)) { %>🚚 출하 수정<% } else { %>🚚 출하 등록<% } %></h2>
        <form method="post">
            <div class="form">
                <label>Shipment ID</label>
                <div><input type="text" value="<%= shipmentId != null && !shipmentId.isEmpty() ? shipmentId : "자동 생성" %>" disabled style="background: #f0f0f0;"></div>
                <% if ("edit".equals(pageMode)) { %>
                <input type="hidden" name="shipment_id" value="<%= shipmentId %>">
                <% } %>

                <label>PO ID</label>
                <div><input type="text" name="po_id" value="<%= poId %>" required></div>

                <label>출하수량</label>
                <div><input type="number" name="shipment_qty" value="<%= shipmentQty %>" step="0.01"></div>

                <label>출하일</label>
                <div><input type="date" name="shipment_date" value="<%= shipmentDate %>"></div>

                <label>운송업체 *</label>
                <div style="display: flex; gap: 8px;">
                  <select id="carrierSelect" name="carrier" style="flex: 1; padding: 8px; border: 1px solid #ccc; border-radius: 4px;" required>
                    <option value="">-- 선택하세요 --</option>
                    <option value="lotte" <%= "lotte".equals(carrier) || "롯데택배".equals(carrier) ? "selected" : "" %>>롯데택배</option>
                    <option value="cj" <%= "cj".equals(carrier) || "CJ대한통운".equals(carrier) ? "selected" : "" %>>CJ대한통운</option>
                    <option value="hanjin" <%= "hanjin".equals(carrier) || "한진택배".equals(carrier) ? "selected" : "" %>>한진택배</option>
                    <option value="gs" <%= "gs".equals(carrier) || "GS택배".equals(carrier) ? "selected" : "" %>>GS택배</option>
                    <option value="epost" <%= "epost".equals(carrier) || "우체국".equals(carrier) ? "selected" : "" %>>우체국</option>
                    <option value="dhl" <%= "dhl".equals(carrier) || "DHL".equals(carrier) ? "selected" : "" %>>DHL</option>
                    <option value="fedex" <%= "fedex".equals(carrier) || "페덱스".equals(carrier) ? "selected" : "" %>>페덱스</option>
                    <option value="ups" <%= "ups".equals(carrier) || "UPS".equals(carrier) ? "selected" : "" %>>UPS</option>
                    <option value="">직접 입력</option>
                  </select>
                  <input type="text" id="carrierInputOther" name="carrier_custom" placeholder="기타 택배사" style="flex: 1; padding: 8px; border: 1px solid #ccc; border-radius: 4px; display: none;">
                </div>

                <label>송장번호 *</label>
                <div><input type="text" name="tracking_no" value="<%= trackingNo %>" placeholder="예: TRK1234567890" required></div>

                <label>예상도착일</label>
                <div><input type="date" name="eta" value="<%= eta %>"></div>

                <label>출하상태 *</label>
                <div><select name="shipment_status" required style="padding: 8px; border: 1px solid #ccc; border-radius: 4px;">
                  <option value="">-- 선택하세요 --</option>
                  <option value="배송중" <%= "배송중".equals(shipmentStatus) ? "selected" : "" %>>배송중</option>
                  <option value="배송완료" <%= "배송완료".equals(shipmentStatus) ? "selected" : "" %>>배송완료</option>
                </select></div>

                <input type="hidden" id="shipment_from_address_hidden" name="shipment_from_address" value="<%= shipmentFromAddress %>">
                <input type="hidden" id="shipment_to_address_hidden" name="shipment_to_address" value="<%= shipmentToAddress %>">
            </div>
            <div class="actions">
                <button type="submit" style="background: #357b66; color: white; padding: 10px 20px; border: none; border-radius: 6px; cursor: pointer;">💾 저장</button>
                <button type="button" onclick="location.href='supplierShipmentList.jsp'" style="background: #e2e8f0; color: #475569; padding: 10px 20px; border: none; border-radius: 6px; cursor: pointer;">취소</button>
                <% if ("edit".equals(pageMode)) { %>
                <button type="button" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='shipment.jsp?shipment_id=<%= shipmentId %>&action=delete'; }" style="background: #dc2626; color: white; padding: 10px 20px; border: none; border-radius: 6px; cursor: pointer;">🗑️ 삭제</button>
                <% } %>
            </div>
        </form>

    </div>
</div>

<script>
    // 운송업체 드롭다운: "직접 입력" 선택 시 텍스트 입력 표시
    document.getElementById('carrierSelect').addEventListener('change', function() {
        var inputOther = document.getElementById('carrierInputOther');
        if (this.value === '') {
            inputOther.style.display = 'block';
            inputOther.focus();
        } else {
            inputOther.style.display = 'none';
            inputOther.value = '';
        }
    });

    // 폼 submit 전 운송업체 값 처리
    document.querySelector('form').addEventListener('submit', function(e) {
        var carrierSelect = document.getElementById('carrierSelect');
        var carrierInputOther = document.getElementById('carrierInputOther');

        // "직접 입력" 선택 시 custom 입력값을 carrier에 할당
        if (carrierSelect.value === '') {
            if (!carrierInputOther.value || carrierInputOther.value.trim() === '') {
                alert('운송업체를 선택하거나 입력해주세요.');
                e.preventDefault();
                return false;
            }
            carrierSelect.value = carrierInputOther.value;
        }
    });
</script>
</body>
</html>
