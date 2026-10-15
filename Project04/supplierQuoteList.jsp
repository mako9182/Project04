<%--
2026-09-15 - Project04 - Supplier 견적 현황 목록
파일 위치: Project04/supplierQuoteList.jsp
기능: Supplier의 제출한 견적 현황 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
String supplierId = (String) session.getAttribute("id");
String msg = "", err = "";
if ("delete".equals(request.getParameter("action"))) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    String quoteId = request.getParameter("quote_id");
    p = c.prepareStatement("SELECT COUNT(*) as cnt FROM purchase_orders po WHERE po.quote_id = ?");
    p.setString(1, quoteId);
    r = p.executeQuery();
    if(r.next() && r.getInt("cnt") > 0) {
      err = "❌ 발주로 선정된 견적은 삭제할 수 없습니다.";
    } else {
      r.close(); p.close();
      p = c.prepareStatement("DELETE FROM quotes WHERE quote_id = ? AND supplier_id = ?");
      p.setString(1, quoteId);
      p.setString(2, supplierId);
      p.executeUpdate();
      msg = "✅ 견적이 삭제되었습니다.";
    }
  } catch(Exception e) {
    err = "❌ 삭제 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 견적 현황</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }

    main { flex: 1; max-width: 1380px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }

    .page-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }

    .alert { padding: 12px 14px; border-radius: 8px; margin-bottom: 20px; font-size: 13px; font-weight: 500; }
    .alert-success { background: #d1fae5; border: 1px solid #6ee7b7; color: #065f46; }
    .alert-error { background: #fee2e2; border: 1px solid #fecaca; color: #991b1b; }

    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #357b66; border-radius: 2px; }

    .search-panel { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 20px; }
    .search-field { display: flex; flex-direction: column; gap: 6px; }
    .search-field label { font-size: 12px; font-weight: 700; color: #0f172a; }
    .search-field input, .search-field select { padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; }
    .search-field input:focus, .search-field select:focus { outline: none; border-color: #357b66; }

    .table-wrapper { background: white; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
    table { width: 100%; border-collapse: collapse; }
    th { background: #f1f5f9; padding: 12px; text-align: center; font-weight: 700; color: #0f172a; border-bottom: 1px solid #e2e8f0; }
    td { padding: 12px; border-bottom: 1px solid #e2e8f0; text-align: center; }
    tr:hover { background: #f9fafb; }

    .badge { display: inline-block; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
    .badge-primary { background: #eff6ff; color: #1d4ed8; }
    .badge-warning { background: #fef3c7; color: #92400e; }
    .badge-success { background: #d1fae5; color: #065f46; }
    .badge-danger { background: #fee2e2; color: #991b1b; }

    .btn { padding: 6px 12px; border: none; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-supplier { background: #357b66; color: white; }
    .btn-supplier:hover { background: #2d6952; }
    .btn-secondary { background: #e2e8f0; color: #475569; }
    .btn-secondary:hover { background: #cbd5e1; }
    .btn-primary { background: #357b66; color: white; }
    .btn-primary:hover { background: #2d6952; }
    .btn-danger { background: #dc2626; color: white; }
    .btn-danger:hover { background: #b91c1c; }

    .action-cell { display: flex; gap: 6px; justify-content: center; width: 100%; }
    .info-box { background: #ecf7f4; border: 1px solid #a7e6d7; border-radius: 8px; padding: 12px; margin-bottom: 20px; color: #0d5e4f; font-size: 13px; }

    @media (max-width: 1024px) {
      .search-panel { grid-template-columns: repeat(2, 1fr); }
    }

    @media (max-width: 768px) {
      .search-panel { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div>
        <h1 class="page-title">📊 견적 현황</h1>
        <p class="page-desc">제출하신 견적들의 현황을 조회합니다. 구매업체의 선택 여부와 수주 가능성을 확인할 수 있습니다.</p>
      </div>
    </div>

    <% if (!msg.equals("")) { %>
    <div class="alert alert-success"><%=msg%></div>
    <% } %>
    <% if (!err.equals("")) { %>
    <div class="alert alert-error"><%=err%></div>
    <% } %>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          견적 목록
        </div>
        <a href="quote.jsp" class="btn btn-primary">➕ 새 견적 작성</a>
      </div>

      <div class="search-panel">
        <div class="search-field">
          <label>RFQ ID</label>
          <input type="text" placeholder="RFQ ID 검색" id="searchRfq">
        </div>
        <div class="search-field">
          <label>견적상태</label>
          <select id="searchStatus">
            <option value="">전체</option>
            <option value="제출">제출</option>
            <option value="검토중">검토중</option>
            <option value="선택됨">선택됨</option>
            <option value="미선택">미선택</option>
          </select>
        </div>
        <div class="search-field">
          <label>유효기간</label>
          <select id="searchValidity">
            <option value="">전체</option>
            <option value="유효">유효</option>
            <option value="만료">만료</option>
          </select>
        </div>
        <div class="search-field" style="justify-content: flex-end; padding-top: 20px; gap: 8px;">
          <button class="btn btn-supplier" onclick="applyFilter()">🔍 검색</button>
          <button class="btn btn-secondary" onclick="resetFilter()">초기화</button>
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Quote ID</th>
              <th>RFQ ID</th>
              <th style="text-align: right;">단가</th>
              <th style="text-align: right;">공급수량</th>
              <th>공급일</th>
              <th>유효기간</th>
              <th>상태</th>
              <th>작업</th>
            </tr>
          </thead>
          <tbody>
            <%
            String supplier = (String) session.getAttribute("id");
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            try {
              c = getConnection();
              String sql = "SELECT quote_id, rfq_id, quote_price, supply_qty, supply_date, valid_until, status FROM quotes WHERE supplier_id = ? ORDER BY quote_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, supplier);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="8" style="text-align: center; color: #999; padding: 40px;">
                  📭 견적 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
                  String status = r.getString("status");
                  String badgeClass = "badge-primary";
                  if ("검토중".equals(status)) badgeClass = "badge-warning";
                  else if ("선택됨".equals(status)) badgeClass = "badge-success";
                  else if ("미선택".equals(status)) badgeClass = "badge-danger";
            %>
              <tr>
                <td><strong><%= r.getString("quote_id") %></strong></td>
                <td><%= r.getString("rfq_id") %></td>
                <td style="text-align: right;">
                  <% try { %>
                    <%= String.format("%,d", r.getLong("quote_price")) %>
                  <% } catch (Exception e) { %>
                    -
                  <% } %>
                </td>
                <td style="text-align: right;">
                  <% try { %>
                    <%= String.format("%,d", r.getLong("supply_qty")) %>
                  <% } catch (Exception e) { %>
                    -
                  <% } %>
                </td>
                <td><%= r.getObject("supply_date") != null ? r.getObject("supply_date") : "-" %></td>
                <td><%= r.getObject("valid_until") != null ? r.getObject("valid_until") : "-" %></td>
                <td>
                  <span class="badge <%= badgeClass %>"><%= status %></span>
                </td>
                <td>
                  <div class="action-cell">
                    <a href="quote.jsp?quote_id=<%= r.getString("quote_id") %>" class="btn btn-primary">수정</a>
                    <a href="?action=delete&quote_id=<%= r.getString("quote_id") %>" class="btn btn-danger" onclick="return confirm('정말 삭제하시겠습니까?');">삭제</a>
                  </div>
                </td>
              </tr>
            <%
                }
              }
            } catch (Exception e) {
            %>
              <tr>
                <td colspan="8" style="text-align: center; color: #dc2626; padding: 20px;">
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

  <script>
    function applyFilter() {
      console.log("필터 적용됨");
    }

    function resetFilter() {
      document.getElementById("searchRfq").value = "";
      document.getElementById("searchStatus").value = "";
      document.getElementById("searchValidity").value = "";
    }
  </script>
</body>
</html>
