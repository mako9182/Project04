<%--
2026-09-08 - Project04 - Supplier 거래이력
파일 위치: Project04/supplierHistory.jsp
기능: Supplier의 거래 이력 조회 (출하, 입고, 검수 현황)
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier 거래이력</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<%@ include file="supplierHeader.jsp" %>

<div class="container">
    <div class="info-box">
        <b>📜 거래이력</b>
        구매업체로부터 수주한 모든 거래 내역을 조회하세요. 출하, 배송, 입고, 검수 현황을 한눈에 확인할 수 있습니다.
    </div>

    <div class="search-panel">
        <div>
            <label>Shipment ID</label>
            <input type="text" placeholder="Shipment ID 검색" id="searchShipment">
        </div>
        <div>
            <label>PO ID</label>
            <input type="text" placeholder="PO ID 검색" id="searchPo">
        </div>
        <div>
            <label>배송상태</label>
            <select id="searchStatus">
                <option value="">전체</option>
                <option value="준비">준비</option>
                <option value="배송중">배송중</option>
                <option value="배송완료">배송완료</option>
                <option value="입고">입고</option>
                <option value="완료">완료</option>
            </select>
        </div>
        <div>
            <button class="btn-supplier" onclick="applyFilter()">🔍 검색</button>
            <button class="btn-secondary" onclick="resetFilter()">초기화</button>
        </div>
    </div>

    <div class="table-wrapper">
        <table class="results-table">
            <thead>
                <tr>
                    <th>Shipment ID</th>
                    <th>발주(PO)</th>
                    <th>출하수량</th>
                    <th>출하일</th>
                    <th>운송업체</th>
                    <th>송장번호</th>
                    <th>ETA</th>
                    <th>배송상태</th>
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
                    String sql = "SELECT s.shipment_id,s.po_id,s.shipment_qty,s.shipment_date,s.carrier,s.tracking_no,s.eta,s.shipment_status FROM shipments s INNER JOIN purchase_orders po ON s.po_id = po.po_id WHERE po.supplier_id = ? ORDER BY s.shipment_date DESC";
                    p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
                    p.setString(1, supplierId);
                    r = p.executeQuery();
                    if (!r.first()) {
                %>
                        <tr>
                            <td colspan="9" style="text-align: center; color: #999; padding: 40px;">
                                📭 거래이력이 없습니다.
                            </td>
                        </tr>
                <%
                    } else {
                        r.beforeFirst();
                        while (r.next()) {
                            String status = r.getString("shipment_status");
                            String badgeClass = "badge-primary";
                            if ("배송중".equals(status)) badgeClass = "badge-warning";
                            else if ("배송완료".equals(status) || "입고".equals(status) || "완료".equals(status)) badgeClass = "badge-success";
                %>
                        <tr style="cursor: pointer;" onclick="location.href='shipment.jsp?id=<%= r.getString("shipment_id") %>'" onmouseover="this.style.backgroundColor='#f0fdf4'" onmouseout="this.style.backgroundColor=''">
                            <td><strong><%= r.getString("shipment_id") %></strong></td>
                            <td><%= r.getString("po_id") %></td>
                            <td style="text-align: right;">
                                <% try { %>
                                    <%= String.format("%,d", r.getLong("shipment_qty")) %>
                                <% } catch (Exception e) { %>
                                    -
                                <% } %>
                            </td>
                            <td><%= r.getObject("shipment_date") != null ? r.getObject("shipment_date") : "-" %></td>
                            <td><%= r.getString("carrier") != null && !r.getString("carrier").isEmpty() ? r.getString("carrier") : "-" %></td>
                            <td>
                                <% if (r.getString("tracking_no") != null && !r.getString("tracking_no").isEmpty()) { %>
                                    <code style="background: #f0f4f9; padding: 2px 6px; border-radius: 3px; font-size: 11px;">
                                        <%= r.getString("tracking_no") %>
                                    </code>
                                <% } else { %>
                                    -
                                <% } %>
                            </td>
                            <td><%= r.getObject("eta") != null ? r.getObject("eta") : "-" %></td>
                            <td>
                                <span class="badge <%= badgeClass %>"><%= status %></span>
                            </td>
                            <td onclick="event.stopPropagation()">
                                <div class="action-cell">
                                    <a href="shipment.jsp?id=<%= r.getString("shipment_id") %>" class="btn btn-supplier" style="font-size: 12px; padding: 6px 10px;">상세</a>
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

    <!-- 상세 거래 통계 -->
    <div class="grid" style="margin-top: 24px;">
        <div class="metric supplier">
            <div>📦 총 배송건수</div>
            <b>
                <%
                Connection c2 = null;
                PreparedStatement p2 = null;
                ResultSet r2 = null;
                try {
                    c2 = getConnection();
                    String sql2 = "SELECT COUNT(*) as cnt FROM shipments s INNER JOIN purchase_orders po ON s.po_id = po.po_id WHERE po.supplier_id = ?";
                    p2 = c2.prepareStatement(sql2);
                    p2.setString(1, supplierId);
                    r2 = p2.executeQuery();
                    if (r2.next()) {
                        out.print(r2.getString("cnt"));
                    }
                } catch (Exception e) {
                    out.print("0");
                } finally {
                    close(r2, p2, c2);
                }
                %>
            </b>
        </div>

        <div class="metric supplier">
            <div>✓ 배송완료</div>
            <b>
                <%
                Connection c3 = null;
                PreparedStatement p3 = null;
                ResultSet r3 = null;
                try {
                    c3 = getConnection();
                    String sql3 = "SELECT COUNT(*) as cnt FROM shipments s INNER JOIN purchase_orders po ON s.po_id = po.po_id WHERE po.supplier_id = ? AND (s.shipment_status='배송완료' OR s.shipment_status='입고' OR s.shipment_status='완료')";
                    p3 = c3.prepareStatement(sql3);
                    p3.setString(1, supplierId);
                    r3 = p3.executeQuery();
                    if (r3.next()) {
                        out.print(r3.getString("cnt"));
                    }
                } catch (Exception e) {
                    out.print("0");
                } finally {
                    close(r3, p3, c3);
                }
                %>
            </b>
        </div>

        <div class="metric supplier">
            <div>🚚 배송중</div>
            <b>
                <%
                Connection c4 = null;
                PreparedStatement p4 = null;
                ResultSet r4 = null;
                try {
                    c4 = getConnection();
                    String sql4 = "SELECT COUNT(*) as cnt FROM shipments s INNER JOIN purchase_orders po ON s.po_id = po.po_id WHERE po.supplier_id = ? AND s.shipment_status='배송중'";
                    p4 = c4.prepareStatement(sql4);
                    p4.setString(1, supplierId);
                    r4 = p4.executeQuery();
                    if (r4.next()) {
                        out.print(r4.getString("cnt"));
                    }
                } catch (Exception e) {
                    out.print("0");
                } finally {
                    close(r4, p4, c4);
                }
                %>
            </b>
        </div>

        <div class="metric supplier">
            <div>📋 총 배송수량</div>
            <b>
                <%
                Connection c5 = null;
                PreparedStatement p5 = null;
                ResultSet r5 = null;
                try {
                    c5 = getConnection();
                    String sql5 = "SELECT COALESCE(SUM(s.shipment_qty), 0) as total FROM shipments s INNER JOIN purchase_orders po ON s.po_id = po.po_id WHERE po.supplier_id = ?";
                    p5 = c5.prepareStatement(sql5);
                    p5.setString(1, supplierId);
                    r5 = p5.executeQuery();
                    if (r5.next()) {
                        out.print(String.format("%,d", r5.getLong("total")));
                    }
                } catch (Exception e) {
                    out.print("0");
                } finally {
                    close(r5, p5, c5);
                }
                %>
            </b>
        </div>
    </div>
</div>

<script>
function applyFilter() {
    console.log("필터 적용됨");
}

function resetFilter() {
    document.getElementById("searchShipment").value = "";
    document.getElementById("searchPo").value = "";
    document.getElementById("searchStatus").value = "";
    console.log("필터 초기화됨");
}
</script>

</body>
</html>
