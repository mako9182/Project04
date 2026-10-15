<%--
2026-09-15 - Project04 - Supplier 평가 현황 목록
파일 위치: Project04/supplierRatingList.jsp
기능: Supplier가 받은 평가 현황 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 평가 현황</title>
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
    .star { color: #fbbf24; font-size: 14px; }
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
        <h1 class="page-title">⭐ 받은 평가</h1>
        <p class="page-desc">구매업체로부터 받은 평가를 확인합니다.</p>
      </div>
    </div>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          평가 목록
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Rating ID</th>
              <th>PO ID</th>
              <th style="text-align: center;">가격</th>
              <th style="text-align: center;">품질</th>
              <th style="text-align: center;">납기</th>
              <th style="text-align: center;">응답성</th>
              <th style="text-align: center;">종합점수</th>
              <th>의견</th>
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
              String sql = "SELECT rt.rating_id, rt.po_id, rt.price_score, rt.quality_score, rt.delivery_score, rt.response_score, rt.overall_score, rt.comment FROM supplier_ratings rt WHERE rt.supplier_id = ? ORDER BY rt.rating_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, supplierId);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="8" style="text-align: center; color: #999; padding: 40px;">
                  📭 평가 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
            %>
              <tr>
                <td><strong><%= r.getString("rating_id") %></strong></td>
                <td><%= r.getString("po_id") %></td>
                <td style="text-align: center;"><%= String.format("%.1f", r.getDouble("price_score")) %> <span class="star">★</span></td>
                <td style="text-align: center;"><%= String.format("%.1f", r.getDouble("quality_score")) %> <span class="star">★</span></td>
                <td style="text-align: center;"><%= String.format("%.1f", r.getDouble("delivery_score")) %> <span class="star">★</span></td>
                <td style="text-align: center;"><%= String.format("%.1f", r.getDouble("response_score")) %> <span class="star">★</span></td>
                <td style="text-align: center; font-weight: 700;"><%= String.format("%.1f", r.getDouble("overall_score")) %> <span class="star">★</span></td>
                <td style="max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;"><%= r.getString("comment") != null ? r.getString("comment") : "-" %></td>
                <td>
                  <div class="action-cell">
                    <a href="supplierRatingDetail.jsp?rating_id=<%= r.getString("rating_id") %>" class="btn btn-primary">상세</a>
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
</body>
</html>
