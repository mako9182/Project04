<%--
2026-09-15 - Project04 - Buyer 입고 현황 목록
파일 위치: Project04/receivingList.jsp
기능: Buyer의 입고 현황 조회
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
String buyerId = (String) session.getAttribute("id");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Buyer 입고 현황</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1380px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #2c70b5; border-radius: 2px; }
    .table-wrapper { background: white; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
    table { width: 100%; border-collapse: collapse; }
    th { background: #f1f5f9; padding: 12px; text-align: center; font-weight: 700; color: #0f172a; border-bottom: 1px solid #e2e8f0; }
    td { padding: 12px; border-bottom: 1px solid #e2e8f0; text-align: center; }
    tr:hover { background: #f9fafb; }
    tbody tr { cursor: pointer; }
    .badge { display: inline-block; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
    .badge-진행중 { background: #fef3c7; color: #92400e; }
    .badge-완료 { background: #d1fae5; color: #065f46; }
    .btn { padding: 6px 12px; border: none; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-primary { background: #2c70b5; color: white; }
    .btn-primary:hover { background: #1f4a81; }
    .action-cell { display: flex; gap: 6px; justify-content: center; width: 100%; }
    .info-box { background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 12px; margin-bottom: 20px; color: #1e40af; font-size: 13px; }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <main>
    <div class="page-header">
      <h1 class="page-title">📥 입고 현황</h1>
      <p class="page-desc">배송받은 부품의 입고 기록을 조회합니다. (Buyer ID: <%= buyerId %>)</p>
    </div>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          입고 목록
        </div>
        <a href="receiving.jsp" class="btn btn-primary">➕ 새 입고 작성</a>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Receiving ID</th>
              <th>PO ID</th>
              <th>입고일</th>
              <th style="text-align: right;">입고수량</th>
              <th>상태</th>
              <th>배송 상태</th>
              <th>검수</th>
            </tr>
          </thead>
          <tbody>
            <%
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            try {
              c = getConnection();
              String sql = "SELECT rec.receiving_id, rec.po_id, rec.actual_receiving_date, rec.receiving_qty, rec.receiving_status, (SELECT s.shipment_status FROM shipments s WHERE s.po_id = rec.po_id ORDER BY s.shipment_id DESC LIMIT 1) AS shipment_status FROM receivings rec JOIN purchase_orders po ON rec.po_id = po.po_id WHERE po.buyer_id = ? ORDER BY rec.receiving_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, buyerId);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="7" style="text-align: center; color: #999; padding: 40px;">
                  📭 입고 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
            %>
              <tr onclick="location.href='receivingDetail.jsp?receiving_id=<%= r.getString("receiving_id") %>'">
                <td><strong><%= r.getString("receiving_id") %></strong></td>
                <td><%= r.getString("po_id") %></td>
                <td><%= r.getObject("actual_receiving_date") != null ? r.getObject("actual_receiving_date") : "-" %></td>
                <td style="text-align: right;"><%= r.getObject("receiving_qty") != null ? String.format("%,d", r.getLong("receiving_qty")) : "-" %></td>
                <td>
                  <span class="badge badge-<%=r.getString("receiving_status")%>"><%= r.getString("receiving_status") %></span>
                </td>
                <td><%= r.getString("shipment_status") != null ? r.getString("shipment_status") : "-" %></td>
                <td onclick="event.stopPropagation();">
                  <% if ("배송완료".equals(r.getString("shipment_status"))) { %>
                  <a href="inspection.jsp?receiving_id=<%= r.getString("receiving_id") %>" class="btn btn-primary" style="padding: 4px 10px; font-size: 12px;">검수</a>
                  <% } else { %>-<% } %>
                </td>
              </tr>
            <%
                }
              }
            } catch (Exception e) {
            %>
              <tr>
                <td colspan="7" style="text-align: center; color: #dc2626; padding: 20px;">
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
