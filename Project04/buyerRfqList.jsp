<%--
2026-09-15 - Project04 - Buyer RFQ 현황 목록
파일 위치: Project04/buyerRfqList.jsp
기능: Buyer가 작성한 RFQ 목록 조회
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Buyer RFQ 현황</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }

    main { flex: 1; max-width: 1380px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }

    .page-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }

    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #2c70b5; border-radius: 2px; }

    .search-panel { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin-bottom: 20px; }
    .search-field { display: flex; flex-direction: column; gap: 6px; }
    .search-field label { font-size: 12px; font-weight: 700; color: #0f172a; }
    .search-field input, .search-field select { padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; }
    .search-field input:focus, .search-field select:focus { outline: none; border-color: #2c70b5; }

    .table-wrapper { background: white; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
    table { width: 100%; border-collapse: collapse; }
    th { background: #f1f5f9; padding: 12px; text-align: center; font-weight: 700; color: #0f172a; border-bottom: 1px solid #e2e8f0; }
    td { padding: 12px; border-bottom: 1px solid #e2e8f0; text-align: center; }
    tr:hover { background: #f9fafb; }

    .badge { display: inline-block; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
    .badge-primary { background: #eff6ff; color: #1d4ed8; }
    .badge-success { background: #d1fae5; color: #065f46; }
    .badge-warning { background: #fef3c7; color: #92400e; }

    .btn { padding: 6px 12px; border: none; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-primary { background: #2c70b5; color: white; }
    .btn-primary:hover { background: #1f4a81; }
    .btn-secondary { background: #e2e8f0; color: #475569; }
    .btn-secondary:hover { background: #cbd5e1; }

    .action-cell { display: flex; gap: 6px; justify-content: center; width: 100%; }
    .action-bar { display: flex; gap: 8px; padding-top: 20px; border-top: 1px solid #e2e8f0; }
    .action-bar.right { justify-content: flex-end; }

    .info-box { background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 12px; margin-bottom: 20px; color: #1e40af; font-size: 13px; }

    @media (max-width: 1024px) {
      .search-panel { grid-template-columns: repeat(2, 1fr); }
    }

    @media (max-width: 768px) {
      .search-panel { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <main>
    <div class="page-header">
      <div>
        <h1 class="page-title">📋 RFQ 현황</h1>
        <p class="page-desc">작성하신 수요 요청(RFQ)의 현황을 조회합니다. 공급업체로부터 견적을 받을 수 있습니다.</p>
      </div>
    </div>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          RFQ 목록
        </div>
        <a href="rfq.jsp" class="btn btn-primary">➕ 새 RFQ 작성</a>
      </div>

      <div class="search-panel">
        <div class="search-field">
          <label>부품명</label>
          <input type="text" placeholder="부품명으로 검색" id="searchPart">
        </div>
        <div class="search-field">
          <label>상태</label>
          <select id="searchStatus">
            <option value="">전체</option>
            <option value="RFQ진행">진행</option>
            <option value="견적수신">견적수신</option>
            <option value="발주">발주</option>
          </select>
        </div>
        <div class="search-field" style="justify-content: flex-end; padding-top: 20px; gap: 8px;">
          <button class="btn btn-primary" onclick="applyFilter()">🔍 검색</button>
          <button class="btn btn-secondary" onclick="resetFilter()">초기화</button>
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>RFQ ID</th>
              <th>부품명</th>
              <th style="text-align: right;">요청수량</th>
              <th style="text-align: right;">목표단가</th>
              <th>희망납기</th>
              <th>견적마감</th>
              <th>상태</th>
              <th>작업</th>
            </tr>
          </thead>
          <tbody>
            <%
            String buyerId = (String) session.getAttribute("id");
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            try {
              c = getConnection();
              String sql = "SELECT rfq_id, part_name, request_qty, target_price, desired_delivery_date, quote_deadline, status FROM rfq WHERE buyer_id = ? ORDER BY rfq_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, buyerId);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="8" style="text-align: center; color: #999; padding: 40px;">
                  📭 RFQ 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
                  String status = r.getString("status");
                  String badgeClass = "badge-primary";
                  if ("견적수신".equals(status)) badgeClass = "badge-success";
                  else if ("발주".equals(status)) badgeClass = "badge-warning";
            %>
              <tr>
                <td><strong><%= r.getString("rfq_id") %></strong></td>
                <td><%= r.getString("part_name") %></td>
                <td style="text-align: right;"><%= String.format("%,d", r.getLong("request_qty")) %></td>
                <td style="text-align: right;">
                  <% try { %>
                    <%= String.format("%,d", r.getLong("target_price")) %>
                  <% } catch (Exception e) { %>
                    -
                  <% } %>
                </td>
                <td><%= r.getObject("desired_delivery_date") != null ? r.getObject("desired_delivery_date") : "-" %></td>
                <td><%= r.getObject("quote_deadline") != null ? r.getObject("quote_deadline") : "-" %></td>
                <td>
                  <span class="badge <%= badgeClass %>"><%= status %></span>
                </td>
                <td>
                  <div class="action-cell">
                    <a href="rfq.jsp?rfq_id=<%= r.getString("rfq_id") %>" class="btn btn-primary">상세</a>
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
      document.getElementById("searchPart").value = "";
      document.getElementById("searchStatus").value = "";
    }
  </script>
</body>
</html>
