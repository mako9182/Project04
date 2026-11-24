<%--
2026-09-29 - Project04 - 부품별 공급업체 리스트
파일 위치: Project04/partDetail.jsp
기능: 선택한 부품을 공급하는 모든 공급업체 리스트 표시
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String partId = request.getParameter("part_id");
String partNumber = "", partName = "", category = "", vehicleType = "";
int supplierCount = 0;

if(partId == null || partId.isEmpty()) {
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>부품 조회</title></head>
<body><p>부품을 찾을 수 없습니다.</p></body>
</html>
<%
return;
}

Connection c = null;
PreparedStatement p = null;
ResultSet r = null;
try {
  c = getConnection();
  p = c.prepareStatement("SELECT part_number, part_name, category, vehicle_type FROM parts WHERE part_id=?");
  p.setString(1, partId);
  r = p.executeQuery();
  if(r.next()) {
    partNumber = r.getString(1) != null ? r.getString(1) : "";
    partName = r.getString(2) != null ? r.getString(2) : "";
    category = r.getString(3) != null ? r.getString(3) : "";
    vehicleType = r.getString(4) != null ? r.getString(4) : "";
  }
  r.close();
  p.close();
  p = c.prepareStatement("SELECT COUNT(*) FROM supplier_parts WHERE part_id=?");
  p.setString(1, partId);
  r = p.executeQuery();
  if(r.next()) supplierCount = r.getInt(1);
  r.close();
  p.close();
} catch(Exception e) {
  System.out.println("부품 조회 오류: " + e.toString());
} finally {
  close(r, p, c);
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= partName %> - 공급업체</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1200px; width: 100%; margin: 0 auto; padding: 24px; }

    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 24px; font-weight: 800; color: #0f172a; }
    .breadcrumb { font-size: 12px; color: #64748b; margin-top: 8px; }
    .breadcrumb a { color: #2c70b5; text-decoration: none; cursor: pointer; }

    .part-info { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .part-info-grid { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 24px; }
    .info-item { display: flex; flex-direction: column; }
    .info-label { font-size: 12px; font-weight: 700; color: #64748b; margin-bottom: 4px; }
    .info-value { font-size: 16px; font-weight: 600; color: #0f172a; }

    .suppliers-panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-title { font-size: 14px; font-weight: 700; color: #213247; margin-bottom: 16px; border-left: 3px solid #2c70b5; padding-left: 12px; }

    .suppliers-table { width: 100%; border-collapse: collapse; font-size: 12px; }
    .suppliers-table th { background: #f8fafc; border-bottom: 2px solid #e2e8f0; padding: 12px; font-weight: 700; color: #475569; text-align: center; }
    .suppliers-table td { padding: 12px; border-bottom: 1px solid #f1f5f9; color: #334155; text-align: center; }
    .suppliers-table tbody tr { cursor: pointer; transition: background 0.2s; }
    .suppliers-table tbody tr:hover { background: #f0fdf4; }

    .badge { display: inline-block; padding: 2px 8px; border-radius: 4px; font-size: 10px; font-weight: 600; }
    .badge-price { background: #eff6ff; color: #1d4ed8; }
    .badge-moq { background: #fef3c7; color: #92400e; }
    .badge-rating { background: #dbeafe; color: #1e40af; }

    .empty-state { text-align: center; padding: 40px 20px; color: #64748b; }
    .empty-state-icon { font-size: 48px; margin-bottom: 12px; }

    .action-bar { display: flex; gap: 8px; margin-top: 20px; justify-content: space-between; }
    .btn { padding: 10px 20px; border: none; border-radius: 6px; font-size: 13px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; transition: all 0.2s; }
    .btn-primary { background: #2c70b5; color: white; }
    .btn-primary:hover { background: #1f4a81; }
    .btn-secondary { background: #6b7280; color: white; }
    .btn-secondary:hover { background: #4b5563; }

    @media (max-width: 1000px) {
      .part-info-grid { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>
  <main>
    <div class="page-header">
      <h1 class="page-title">🏭 공급업체 현황</h1>
      <div class="breadcrumb">
        <a onclick="location.href='partSearch.jsp'">부품검색</a> / <strong><%= partName %></strong>
      </div>
    </div>

    <div class="part-info">
      <div class="part-info-grid">
        <div class="info-item">
          <div class="info-label">부품번호</div>
          <div class="info-value"><%= partNumber %></div>
        </div>
        <div class="info-item">
          <div class="info-label">부품명</div>
          <div class="info-value"><%= partName %></div>
        </div>
        <div class="info-item">
          <div class="info-label">카테고리</div>
          <div class="info-value"><%= category %></div>
        </div>
      </div>
    </div>

    <div class="suppliers-panel">
      <div class="panel-title">📊 공급업체 <%= supplierCount %>개</div>

      <table class="suppliers-table">
        <thead>
          <tr>
            <th>공급업체</th>
            <th>단가</th>
            <th>MOQ</th>
            <th>납기(일)</th>
            <th>재고</th>
            <th>일일 용량</th>
            <th>평점</th>
          </tr>
        </thead>
        <tbody>
          <%
            Connection c2 = null;
            PreparedStatement p2 = null;
            ResultSet r2 = null;
            int count = 0;
            try {
              c2 = getConnection();
              p2 = c2.prepareStatement("SELECT sp.supplier_part_id, s.company_name, sp.sale_price, sp.moq, sp.lead_time_days, sp.inventory_qty, sp.daily_capacity, sp.rating FROM supplier_parts sp JOIN suppliers s ON sp.supplier_id=s.supplier_id WHERE sp.part_id=? ORDER BY sp.rating DESC, sp.sale_price ASC");
              p2.setString(1, partId);
              r2 = p2.executeQuery();

              while(r2.next()) {
                count++;
                String supplierPartId = r2.getString(1);
                String supplierName = r2.getString(2);
                String price = r2.getObject(3) != null ? String.format("%,d", r2.getLong(3)) : "미정";
                String moq = r2.getObject(4) != null ? r2.getString(4) : "-";
                String leadTime = r2.getObject(5) != null ? r2.getString(5) : "-";
                String inventory = r2.getObject(6) != null ? r2.getString(6) : "0";
                String capacity = r2.getObject(7) != null ? r2.getString(7) : "-";
                String rating = r2.getObject(8) != null ? String.format("%.1f", r2.getDouble(8)) : "-";
          %>
          <tr onclick="location.href='supplierPartDetail.jsp?supplier_part_id=<%= supplierPartId %>'">
            <td><strong><%= supplierName %></strong></td>
            <td><span class="badge badge-price">₩<%= price %></span></td>
            <td><span class="badge badge-moq"><%= moq %></span></td>
            <td><%= leadTime %></td>
            <td><%= inventory %> EA</td>
            <td><%= capacity %>/일</td>
            <td><span class="badge badge-rating">⭐ <%= rating %></span></td>
          </tr>
          <%
              }
              supplierCount = count;

              if(count == 0) {
          %>
          <tr>
            <td colspan="7">
              <div class="empty-state">
                <div class="empty-state-icon">📭</div>
                <div>이 부품을 공급하는 업체가 없습니다.</div>
              </div>
            </td>
          </tr>
          <%
              }
            } catch(Exception e) {
          %>
          <tr>
            <td colspan="7" style="color: #dc2626;">오류: <%= e.toString() %></td>
          </tr>
          <%
            } finally {
              close(r2, p2, c2);
            }
          %>
        </tbody>
      </table>

      <div class="action-bar">
        <a href="rfq.jsp?part_id=<%= partId %>&part_name=<%= java.net.URLEncoder.encode(partName, "UTF-8") %>&part_number=<%= partNumber %>&vehicle_type=<%= vehicleType %>" class="btn btn-primary">📋 RFQ 작성</a>
        <button class="btn btn-secondary" onclick="location.href='partSearch.jsp'">← 부품검색으로 돌아가기</button>
      </div>
    </div>
  </main>
</body>
</html>
