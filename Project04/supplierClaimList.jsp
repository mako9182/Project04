<%--
2026-09-15 - Project04 - Supplier 클레임 현황 목록
파일 위치: Project04/supplierClaimList.jsp
기능: Supplier가 받은 클레임 현황 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 클레임 현황</title>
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
    .badge-접수 { background: #e0e7ff; color: #3730a3; }
    .badge-진행중 { background: #fef3c7; color: #92400e; }
    .badge-해결 { background: #d1fae5; color: #065f46; }
    .badge-미회신 { background: #f1f5f9; color: #475569; }
    .badge-검토중 { background: #fef3c7; color: #92400e; }
    .badge-교환예정 { background: #e0e7ff; color: #3730a3; }
    .badge-반품예정 { background: #fee2e2; color: #991b1b; }
    .badge-환불예정 { background: #fce7f3; color: #9d174d; }
    .badge-해결됨 { background: #d1fae5; color: #065f46; }
    .btn { padding: 6px 12px; border: none; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-primary { background: #357b66; color: white; }
    .btn-primary:hover { background: #2d6952; }
    .action-cell { display: flex; gap: 6px; justify-content: center; width: 100%; }
    .info-box { background: #ecf7f4; border: 1px solid #a7e6d7; border-radius: 8px; padding: 12px; margin-bottom: 20px; color: #0d5e4f; font-size: 13px; }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div>
        <h1 class="page-title">⚠️ 받은 클레임</h1>
        <p class="page-desc">구매업체로부터 받은 클레임을 확인합니다.</p>
      </div>
    </div>

    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          클레임 목록
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Claim ID</th>
              <th>PO ID</th>
              <th>클레임 유형</th>
              <th>내용</th>
              <th>접수일</th>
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
              String sql = "SELECT cl.claim_id, cl.po_id, cl.claim_type, cl.claim_content, cl.created_date, cl.claim_status, cl.response_status FROM claims cl WHERE cl.supplier_id = ? ORDER BY cl.claim_id DESC";
              p = c.prepareStatement(sql, ResultSet.TYPE_SCROLL_INSENSITIVE, ResultSet.CONCUR_READ_ONLY);
              p.setString(1, supplierId);
              r = p.executeQuery();
              if (!r.first()) {
            %>
              <tr>
                <td colspan="7" style="text-align: center; color: #999; padding: 40px;">
                  📭 클레임 데이터가 없습니다.
                </td>
              </tr>
            <%
              } else {
                r.beforeFirst();
                while (r.next()) {
            %>
              <tr>
                <td><strong><%= r.getString("claim_id") %></strong></td>
                <td><%= r.getString("po_id") %></td>
                <td><%= r.getString("claim_type") %></td>
                <td style="max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;"><%= r.getString("claim_content") != null ? r.getString("claim_content") : "-" %></td>
                <td><%= r.getObject("created_date") != null ? r.getObject("created_date") : "-" %></td>
                <td>
                  <% String respSt = r.getString("response_status"); if (respSt == null || respSt.isEmpty()) respSt = "미회신"; %><span class="badge badge-<%= respSt %>"><%= respSt %></span>
                </td>
                <td>
                  <div class="action-cell">
                    <a href="supplierClaimDetail.jsp?claim_id=<%= r.getString("claim_id") %>" class="btn btn-primary">상세</a>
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
