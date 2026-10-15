<%--
2026-09-15 - Project04 - Supplier 수주 현황 목록
파일 위치: Project04/supplierOrderList.jsp
기능: Supplier의 수주 현황 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 수주 현황</title>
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
    .badge-진행중 { background: #fef3c7; color: #92400e; }
    .badge-완료 { background: #d1fae5; color: #065f46; }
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
      <h1 class="page-title">✓ 수주 현황</h1>
      <p class="page-desc">발주 확정된 부품의 수주 현황을 관리합니다.</p>
    </div>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          수주 목록
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>PO ID</th>
              <th>Quote ID</th>
              <th style="text-align: right;">수주수량</th>
              <th style="text-align: right;">수주금액</th>
              <th>발주일</th>
              <th>상태</th>
              <th>작업</th>
            </tr>
          </thead>
          <tbody>
            <%
            String supplierId = (String) session.getAttribute("id");
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            try {
              c = getConnection();
              String sql = "SELECT po.po_id, po.quote_id, po.order_qty, po.total_amount, po.requested_delivery_date, po.order_status FROM purchase_orders po JOIN quotes q ON po.quote_id = q.quote_id WHERE q.supplier_id = ? ORDER BY po.po_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, supplierId);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="7" style="text-align: center; color: #999; padding: 40px;">
                  📭 수주 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
            %>
              <tr style="cursor: pointer;" onclick="location.href='supplierOrderDetail.jsp?po_id=<%= r.getString("po_id") %>'" onmouseover="this.style.backgroundColor='#f0fdf4'" onmouseout="this.style.backgroundColor=''">
                <td><strong><%= r.getString("po_id") %></strong></td>
                <td><%= r.getString("quote_id") %></td>
                <td style="text-align: right;"><%= r.getObject("order_qty") != null ? String.format("%,d", r.getLong("order_qty")) : "-" %></td>
                <td style="text-align: right;"><%= r.getObject("total_amount") != null ? String.format("%,d", r.getLong("total_amount")) : "-" %></td>
                <td><%= r.getObject("requested_delivery_date") != null ? r.getObject("requested_delivery_date") : "-" %></td>
                <td>
                  <span class="badge badge-<%=r.getString("order_status")%>"><%= r.getString("order_status") %></span>
                </td>
                <td onclick="event.stopPropagation()">
                  <div class="action-cell">
                    <a href="shipment.jsp?po_id=<%= r.getString("po_id") %>" class="btn btn-primary">출하</a>
                  </div>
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
