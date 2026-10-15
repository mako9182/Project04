<%--
2026-09-22 - Project04 - Supplier 수주현황 상세
파일 위치: Project04/supplierOrderDetail.jsp
기능: 발주 상세 정보 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String supplierId = (String) session.getAttribute("id");
String poId = request.getParameter("po_id");
String poNumber = "", quoteId = "", orderQty = "", totalAmount = "", reqDeliveryDate = "", orderStatus = "";
String partId = "", partName = "", buyerId = "", buyerName = "";

if(poId == null || poId.isEmpty()) {
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>발주 조회</title></head>
<body><p>발주 정보를 찾을 수 없습니다.</p></body>
</html>
<%
return;
}

Connection c = null;
PreparedStatement p = null;
ResultSet r = null;
try {
  c = getConnection();
  p = c.prepareStatement("SELECT po.po_id, po.quote_id, po.order_qty, po.total_amount, po.requested_delivery_date, po.order_status, po.part_id, po.buyer_id, pt.part_name, b.company_name FROM purchase_orders po LEFT JOIN parts pt ON po.part_id = pt.part_id LEFT JOIN buyers b ON po.buyer_id = b.buyer_id WHERE po.po_id = ? AND (SELECT supplier_id FROM quotes WHERE quote_id = po.quote_id) = ?");
  p.setString(1, poId);
  p.setString(2, supplierId);
  r = p.executeQuery();
  if(r.next()) {
    poNumber = r.getString(1) != null ? r.getString(1) : "";
    quoteId = r.getString(2) != null ? r.getString(2) : "";
    orderQty = r.getObject(3) != null ? r.getObject(3).toString() : "";
    totalAmount = r.getObject(4) != null ? String.format("%,d", r.getLong(4)) : "";
    reqDeliveryDate = r.getObject(5) != null ? r.getObject(5).toString() : "";
    orderStatus = r.getString(6) != null ? r.getString(6) : "";
    partId = r.getString(7) != null ? r.getString(7) : "";
    buyerId = r.getString(8) != null ? r.getString(8) : "";
    partName = r.getString(9) != null ? r.getString(9) : "";
    buyerName = r.getString(10) != null ? r.getString(10) : "";
  }
  r.close(); p.close();
} catch(Exception e) {
  System.out.println("발주 조회 오류: " + e.toString());
} finally {
  close(r, p, c);
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= poNumber %> - 발주 상세</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1000px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 24px; font-weight: 800; color: #0f172a; }
    .breadcrumb { font-size: 12px; color: #64748b; margin-top: 8px; }
    .breadcrumb a { color: #357b66; text-decoration: none; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 28px; margin-bottom: 32px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-title { font-size: 14px; font-weight: 700; color: #ffffff; background: #357b66; margin: -28px -28px 20px -28px; padding: 14px 28px; border-radius: 10px 10px 0 0; }
    .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
    .info-row { display: flex; flex-direction: column; margin-bottom: 18px; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; }
    .info-row:last-child { border-bottom: none; }
    .info-label { font-size: 12px; font-weight: 600; color: #64748b; margin-bottom: 4px; }
    .info-value { font-size: 14px; color: #1e293b; font-weight: 500; }
    .status-badge { display: inline-block; background: #f0fdf4; color: #166534; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
    .action-btn { padding: 10px 16px; background: #357b66; color: white; border: none; border-radius: 6px; cursor: pointer; font-size: 12px; text-decoration: none; display: inline-block; margin-top: 20px; }
    .action-btn:hover { background: #2d6952; }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div class="breadcrumb">
        <a href="supplierOrderList.jsp">수주현황</a> / <%= poNumber %>
      </div>
      <h1 class="page-title"><%= poNumber %> - 발주 상세</h1>
    </div>

    <!-- 기본 정보 -->
    <div class="panel">
      <div class="panel-title">📋 발주 기본 정보</div>
      <div class="info-grid">
        <div>
          <div class="info-row">
            <div class="info-label">발주 ID</div>
            <div class="info-value"><strong><%= poNumber %></strong></div>
          </div>
          <div class="info-row">
            <div class="info-label">견적 ID</div>
            <div class="info-value"><%= quoteId %></div>
          </div>
          <div class="info-row">
            <div class="info-label">부품명</div>
            <div class="info-value"><%= partName %></div>
          </div>
        </div>
        <div>
          <div class="info-row">
            <div class="info-label">발주 상태</div>
            <div class="info-value"><span class="status-badge"><%= orderStatus %></span></div>
          </div>
          <div class="info-row">
            <div class="info-label">발주처</div>
            <div class="info-value"><%= buyerName %></div>
          </div>
          <div class="info-row">
            <div class="info-label">배송 예정일</div>
            <div class="info-value"><%= reqDeliveryDate %></div>
          </div>
        </div>
      </div>
    </div>

    <!-- 발주 수량 및 금액 -->
    <div class="panel">
      <div class="panel-title">📦 발주 수량 및 금액</div>
      <div class="info-grid">
        <div>
          <div class="info-row">
            <div class="info-label">발주 수량</div>
            <div class="info-value"><strong><%= orderQty %> EA</strong></div>
          </div>
        </div>
        <div>
          <div class="info-row">
            <div class="info-label">발주 총액</div>
            <div class="info-value"><strong style="font-size: 16px; color: #dc2626;">₩<%= totalAmount %></strong></div>
          </div>
        </div>
      </div>
    </div>

    <!-- 액션 버튼 -->
    <div style="text-align: center;">
      <a href="supplierOrderList.jsp" class="action-btn">목록으로</a>
    </div>
  </main>
</body>
</html>
