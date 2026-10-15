<%--
2026-09-22 - Project04 - Supplier 등록 부품 목록
파일 위치: Project04/supplierPart.jsp
기능: 등록된 부품 목록 조회 및 미등록 부품 표시
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String supplierId = (String)session.getAttribute("id");
if(supplierId == null || supplierId.isEmpty()) {
    response.sendRedirect("supplierLogin.jsp");
    return;
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 등록 부품</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1380px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 22px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); margin-bottom: 20px; }
    .panel-header { display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; margin-bottom: 16px; }
    .panel-title { font-size: 15px; font-weight: 700; color: #0f172a; display: flex; align-items: center; gap: 8px; }
    .title-dot { width: 8px; height: 8px; background: #357b66; border-radius: 2px; }
    .table-wrapper { background: white; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
    table { width: 100%; border-collapse: collapse; }
    th { background: #f1f5f9; padding: 12px; text-align: center; font-weight: 700; color: #0f172a; border-bottom: 1px solid #e2e8f0; }
    td { padding: 12px; border-bottom: 1px solid #e2e8f0; text-align: center; }
    tr:hover { background: #f9fafb; }
    .badge { display: inline-block; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 600; }
    .badge-registered { background: #d1fae5; color: #065f46; }
    .badge-available { background: #dbeafe; color: #1e40af; }
    .btn { padding: 6px 12px; border: none; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; }
    .btn-edit { background: #357b66; color: white; }
    .btn-edit:hover { background: #2d6952; }
    .btn-register { background: #2c70b5; color: white; }
    .btn-register:hover { background: #1f4a81; }
    .action-cell { display: flex; gap: 6px; justify-content: center; width: 100%; }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div>
        <h1 class="page-title">📦 등록 부품 관리</h1>
        <p class="page-desc">현재 등록된 부품과 등록 가능한 부품을 관리합니다. (Supplier ID: <%= supplierId %>)</p>
      </div>
    </div>

    <!-- 등록된 부품 섹션 -->
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          ✅ 등록된 부품
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>부품번호</th>
              <th>부품명</th>
              <th>카테고리</th>
              <th>차량유형</th>
              <th style="text-align: right;">판매단가</th>
              <th>재고</th>
              <th>상태</th>
              <th>작업</th>
            </tr>
          </thead>
          <tbody>
            <%
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            int registeredCount = 0;
            try {
              c = getConnection();
              String sql = "SELECT sp.supplier_part_id, pt.part_number, pt.part_name, pt.category, pt.vehicle_type, sp.sale_price, sp.inventory_qty FROM supplier_parts sp JOIN parts pt ON sp.part_id = pt.part_id WHERE sp.supplier_id = ? ORDER BY pt.part_id DESC";
              p = c.prepareStatement(sql);
              p.setString(1, supplierId);
              r = p.executeQuery();

              while (r.next()) {
                registeredCount++;
            %>
              <tr style="cursor: pointer;" onclick="location.href='supplierPartDetail.jsp?supplier_part_id=<%= r.getString(1) %>'" onmouseover="this.style.backgroundColor='#f0fdf4'" onmouseout="this.style.backgroundColor=''">
                <td><strong><%= r.getString(2) %></strong></td>
                <td><%= r.getString(3) %></td>
                <td><%= r.getString(4) %></td>
                <td><%= r.getString(5) %></td>
                <td style="text-align: right;">₩<%= r.getObject(6) != null ? String.format("%,d", r.getLong(6)) : "-" %></td>
                <td><%= r.getObject(7) != null ? String.format("%,d", r.getLong(7)) : "0" %> EA</td>
                <td><span class="badge badge-registered">등록됨</span></td>
                <td onclick="event.stopPropagation()">
                  <div class="action-cell">
                    <a href="supplierPartEdit.jsp?supplier_part_id=<%= r.getString(1) %>" class="btn btn-edit">✏️ 수정</a>
                  </div>
                </td>
              </tr>
            <%
              }
              if (registeredCount == 0) {
            %>
              <tr>
                <td colspan="8" style="text-align: center; color: #999; padding: 40px;">
                  📭 등록된 부품이 없습니다.
                </td>
              </tr>
            <%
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
              close(r, p, null);
            }
            %>
          </tbody>
        </table>
      </div>
      <p style="color: #64748b; font-size: 12px; margin-top: 12px;">총 <strong><%= registeredCount %></strong>개 부품 등록됨</p>
    </div>

    <!-- 미등록 부품 섹션 -->
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">
          <span class="title-dot"></span>
          🆕 등록 가능한 부품 (신규)
        </div>
      </div>

      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>부품번호</th>
              <th>부품명</th>
              <th>카테고리</th>
              <th>차량유형</th>
              <th>상태</th>
              <th>작업</th>
            </tr>
          </thead>
          <tbody>
            <%
            p = null;
            r = null;
            int availableCount = 0;
            int pageNum = 1;
            String pageStr = request.getParameter("page");
            if (pageStr != null && !pageStr.isEmpty()) {
              try { pageNum = Integer.parseInt(pageStr); } catch (Exception e) { pageNum = 1; }
            }
            if (pageNum < 1) pageNum = 1;
            int offset = (pageNum - 1) * 100;

            try {
              c = getConnection();
              String sql = "SELECT p.part_id, p.part_number, p.part_name, p.category, p.vehicle_type FROM parts p WHERE p.part_id NOT IN (SELECT DISTINCT part_id FROM supplier_parts WHERE supplier_id = ?) ORDER BY p.part_id ASC LIMIT 100 OFFSET ?";
              p = c.prepareStatement(sql);
              p.setString(1, supplierId);
              p.setInt(2, offset);
              r = p.executeQuery();

              while (r.next()) {
                availableCount++;
            %>
              <tr>
                <td><strong><%= r.getString(2) %></strong></td>
                <td><%= r.getString(3) %></td>
                <td><%= r.getString(4) %></td>
                <td><%= r.getString(5) %></td>
                <td><span class="badge badge-available">미등록</span></td>
                <td onclick="event.stopPropagation()">
                  <div class="action-cell">
                    <a href="supplierPartEdit.jsp?part_id=<%= r.getString(1) %>" class="btn btn-register">➕ 등록하기</a>
                  </div>
                </td>
              </tr>
            <%
              }
              if (availableCount == 0) {
            %>
              <tr>
                <td colspan="6" style="text-align: center; color: #999; padding: 40px;">
                  ✅ 모든 부품이 등록되었습니다!
                </td>
              </tr>
            <%
              }
            } catch (Exception e) {
            %>
              <tr>
                <td colspan="6" style="text-align: center; color: #dc2626; padding: 20px;">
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
      <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 20px; padding-top: 16px; border-top: 1px solid #f1f5f9;">
        <p style="color: #64748b; font-size: 12px;">등록 가능한 부품: <strong><%= availableCount > 0 ? "페이지 " + pageNum : "0" %></strong>개 표시 (페이지당 최대 100개)</p>
        <div style="display: flex; gap: 8px;">
          <% if (pageNum > 1) { %>
            <a href="?page=<%= pageNum - 1 %>" style="padding: 8px 12px; background: #357b66; color: white; border-radius: 6px; text-decoration: none; font-size: 12px; font-weight: 700;">◀ 이전</a>
          <% } %>
          <span style="padding: 8px 12px; background: #f1f5f9; border-radius: 6px; font-size: 12px; font-weight: 700;">페이지 <%= pageNum %></span>
          <% if (availableCount == 100) { %>
            <a href="?page=<%= pageNum + 1 %>" style="padding: 8px 12px; background: #357b66; color: white; border-radius: 6px; text-decoration: none; font-size: 12px; font-weight: 700;">다음 ▶</a>
          <% } %>
        </div>
      </div>
    </div>
  </main>
</body>
</html>
