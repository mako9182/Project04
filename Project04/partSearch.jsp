<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%@ page import="java.sql.*, java.util.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>부품 검색 - 자동차 부품 B2B Open Market</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1560px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }

    .page-header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }

    .search-panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }

    .search-form { display: grid; grid-template-columns: 1fr 1fr 1fr auto; gap: 16px; align-items: flex-start; }

    .form-group { display: flex; flex-direction: column; gap: 6px; }
    .form-group label { font-size: 12px; font-weight: 700; color: #0f172a; }
    .form-group input, .form-group select { padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; background: white; }
    .form-group input:focus, .form-group select:focus { outline: none; border-color: #2c70b5; box-shadow: 0 0 0 3px rgba(44, 112, 181, 0.1); }

    .btn-search { background: #2c70b5 !important; color: white !important; padding: 10px 24px !important; border: none !important; border-radius: 8px !important; font-weight: 700 !important; cursor: pointer !important; white-space: nowrap; margin-top: 28px; }
    .btn-search:hover { background: #1f4a81 !important; }

    .results-panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }

    .results-table { width: 100%; border-collapse: collapse; font-size: 12px; }
    .results-table th { background: #f8fafc; border-bottom: 2px solid #e2e8f0; padding: 12px; font-weight: 700; color: #475569; text-align: center; }
    .results-table td { padding: 12px; border-bottom: 1px solid #f1f5f9; color: #334155; text-align: center; }
    .results-table tr:hover { background: #f8fafc; }

    .badge { display: inline-block; padding: 2px 8px; border-radius: 4px; font-size: 10px; font-weight: 600; }
    .badge-price { background: #eff6ff; color: #1d4ed8; }
    .badge-rating { background: #fef3c7; color: #92400e; }

    .btn-rfq { background: #2c70b5 !important; color: white !important; padding: 6px 12px !important; border: none !important; border-radius: 6px !important; font-size: 11px !important; font-weight: 700 !important; cursor: pointer !important; }
    .btn-rfq:hover { background: #1f4a81 !important; }

    .empty-state { text-align: center; padding: 40px 20px; color: #64748b; }
    .empty-state-icon { font-size: 48px; margin-bottom: 12px; }

    @media (max-width: 1200px) {
      .search-form { grid-template-columns: 1fr 1fr; }
      .results-table { font-size: 11px; }
      .results-table td, .results-table th { padding: 8px; }
    }

    @media (max-width: 768px) {
      .search-form { grid-template-columns: 1fr; }
      main { padding: 16px; }
      .results-table { display: block; overflow-x: auto; }
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>
  <main>
    <div class="page-header">
      <h1 class="page-title">🔍 부품 통합검색</h1>
    </div>

    <div class="search-panel">
      <form method="get" class="search-form">
        <div class="form-group">
          <label>검색어</label>
          <input type="text" name="q" placeholder="부품명 / Part No. / OEM No." value="<%=request.getParameter("q")==null?"":request.getParameter("q")%>">
        </div>
        <div class="form-group">
          <label>최대 Lead Time (일)</label>
          <input type="number" name="lead" min="1" placeholder="선택 안 함">
        </div>
        <div class="form-group">
          <label>최대 가격</label>
          <input type="number" name="price" min="0" placeholder="선택 안 함">
        </div>
        <button type="submit" class="btn-search">🔎 검색</button>
      </form>
    </div>

    <div class="results-panel">
      <table class="results-table">
        <thead>
          <tr>
            <th>Part No.</th>
            <th>OEM No.</th>
            <th>부품명</th>
            <th>카테고리</th>
            <th>차량유형</th>
            <th>공급업체</th>
          </tr>
        </thead>
        <tbody>
          <%
            Connection c = null;
            PreparedStatement p = null;
            ResultSet r = null;
            int count = 0;
            try {
              c = getConnection();
              String q = request.getParameter("q");
              if(q == null) q = "";

              String sql = "SELECT DISTINCT p.part_id, p.part_number, p.oem_part_no, p.part_name, p.category, p.vehicle_type, COUNT(sp.supplier_part_id) as supplier_count FROM parts p LEFT JOIN supplier_parts sp ON p.part_id=sp.part_id WHERE p.part_name LIKE ? OR p.part_number LIKE ? OR p.oem_part_no LIKE ? GROUP BY p.part_id ORDER BY p.part_id LIMIT 100";

              p = c.prepareStatement(sql);
              for(int i=1; i<=3; i++) p.setString(i, "%" + q + "%");
              r = p.executeQuery();

              while(r.next()) {
                count++;
                String partId = r.getString(1);
                String partNumber = r.getString(2);
                String oemNo = r.getString(3) != null ? r.getString(3) : "-";
                String partName = r.getString(4);
                String category = r.getString(5) != null ? r.getString(5) : "-";
                String vehicleType = r.getString(6) != null ? r.getString(6) : "-";
                int supplierCount = r.getInt(7);
          %>
          <tr style="cursor: pointer;" onclick="location.href='partDetail.jsp?part_id=<%=partId%>'" onmouseover="this.style.backgroundColor='#f0fdf4'" onmouseout="this.style.backgroundColor=''">
            <td><strong><%=partNumber%></strong></td>
            <td><%=oemNo%></td>
            <td><%=partName%></td>
            <td><%=category%></td>
            <td><%=vehicleType%></td>
            <td><span class="badge badge-price"><%=supplierCount%>개</span></td>
          </tr>
          <%
              }
              if(count == 0) {
          %>
          <tr>
            <td colspan="6">
              <div class="empty-state">
                <div class="empty-state-icon">📭</div>
                <div>검색 결과가 없습니다.</div>
              </div>
            </td>
          </tr>
          <%
              }
            } catch(Exception e) {
          %>
          <tr>
            <td colspan="6">
              <div class="empty-state">
                <div class="empty-state-icon">⚠️</div>
                <div>오류가 발생했습니다: <%=e.getMessage()%></div>
              </div>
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
  </main>
</body>
</html>
