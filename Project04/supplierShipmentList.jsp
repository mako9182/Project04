<%--
2026-09-15 - Project04 - Supplier 출하 현황 목록
파일 위치: Project04/supplierShipmentList.jsp
기능: Supplier가 출하한 현황 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
String supplierId = (String) session.getAttribute("id");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 출하 현황</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1380px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #357b66; border-radius: 2px; }
    .table-wrapper { background: white; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
    table { width: 100%; border-collapse: collapse; }
    th { background: #f1f5f9; padding: 12px; text-align: center; font-weight: 700; color: #0f172a; border-bottom: 1px solid #e2e8f0; }
    td { padding: 12px; border-bottom: 1px solid #e2e8f0; text-align: center; }
    tr:hover { background: #f9fafb; }
    .badge { display: inline-block; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
    .badge-배송중 { background: #fef3c7; color: #92400e; }
    .badge-배송완료 { background: #d1fae5; color: #065f46; }
    .badge-배송예정 { background: #e0e7ff; color: #3730a3; }
    .btn { padding: 6px 12px; border: none; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-primary { background: #357b66; color: white; }
    .btn-primary:hover { background: #2d6952; }
    .action-cell { display: flex; gap: 6px; justify-content: center; width: 100%; }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div>
        <h1 class="page-title">📦 출하 현황</h1>
        <p class="page-desc">발주된 제품의 출하 현황을 확인합니다. (Supplier ID: <%= supplierId %>)</p>
      </div>
    </div>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          출하 목록
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>출하ID</th>
              <th>PO ID</th>
              <th style="text-align: right;">출하수량</th>
              <th>출하일</th>
              <th>운송사</th>
              <th>추적번호</th>
              <th>예상도착일</th>
              <th>상태</th>
              <th>작업</th>
            </tr>
          </thead>
          <tbody>
            <%
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            try {
              c = getConnection();
              String sql = "SELECT s.shipment_id, s.po_id, s.shipment_qty, s.shipment_date, s.carrier, s.tracking_no, s.eta, s.shipment_status FROM shipments s JOIN purchase_orders po ON s.po_id = po.po_id WHERE po.supplier_id = ? ORDER BY s.shipment_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, supplierId);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="9" style="text-align: center; color: #999; padding: 40px;">
                  📭 출하 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
            %>
              <tr style="cursor: pointer;" onclick="location.href='shipmentDetail.jsp?shipment_id=<%= r.getString("shipment_id") %>'" onmouseover="this.style.backgroundColor='#f0fdf4'" onmouseout="this.style.backgroundColor=''">
                <td><strong><%= r.getString("shipment_id") %></strong></td>
                <td><%= r.getString("po_id") %></td>
                <td style="text-align: right;"><%= r.getInt("shipment_qty") %></td>
                <td><%= r.getObject("shipment_date") != null ? r.getObject("shipment_date") : "-" %></td>
                <td>
                  <%
                    String carrierCode = r.getString("carrier");
                    String carrierDisplay = "-";
                    if (carrierCode != null && !carrierCode.isEmpty()) {
                      switch(carrierCode.toLowerCase()) {
                        case "lotte": carrierDisplay = "롯데택배"; break;
                        case "cj": carrierDisplay = "CJ대한통운"; break;
                        case "hanjin": carrierDisplay = "한진택배"; break;
                        case "gs": carrierDisplay = "GS택배"; break;
                        case "epost": carrierDisplay = "우체국"; break;
                        case "dhl": carrierDisplay = "DHL"; break;
                        case "fedex": carrierDisplay = "페덱스"; break;
                        case "ups": carrierDisplay = "UPS"; break;
                        default: carrierDisplay = carrierCode;
                      }
                    }
                  %>
                  <%= carrierDisplay %>
                </td>
                <td><%= r.getString("tracking_no") != null ? r.getString("tracking_no") : "-" %></td>
                <td><%= r.getObject("eta") != null ? r.getObject("eta") : "-" %></td>
                <td>
                  <span class="badge badge-<%= r.getString("shipment_status") %>"><%= r.getString("shipment_status") %></span>
                </td>
                <td onclick="event.stopPropagation()">
                  <div class="action-cell">
                    <% if (!"배송완료".equals(r.getString("shipment_status"))) { %>
                    <a href="shipment.jsp?shipment_id=<%= r.getString("shipment_id") %>" class="btn btn-primary">수정</a>
                    <% } else { %>
                    <span style="color: #999; font-size: 12px;">완료됨</span>
                    <% } %>
                  </div>
                </td>
              </tr>
            <%
                }
              }
            } catch (Exception e) {
            %>
              <tr>
                <td colspan="9" style="text-align: center; color: #dc2626; padding: 20px;">
                  ✗ 오류: <%= e.getMessage() %>
                </td>
              </tr>
            <%
            } finally {
              close(r, p, c);
            }
            %>
          </tbody>
        </table>
      </div>
    </div>
  </main>
</body>
</html>
