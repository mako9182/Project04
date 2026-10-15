<%--
2026-09-22 - Project04 - 부품 대량 import
파일 위치: Project04/importParts.jsp
기능: HMC SCM 부품 DB (50,000개)를 Project04로 import
역할: 관리자 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String msg = "", err = "";
int importCount = 0;

if ("POST".equalsIgnoreCase(request.getMethod())) {
    Connection c = null;
    Statement stmt = null;
    try {
        c = getConnection();
        stmt = c.createStatement();

        String sqlFilePath = application.getRealPath("/Project04/insert_parts.sql");
        java.io.BufferedReader reader = new java.io.BufferedReader(new java.io.FileReader(sqlFilePath));
        StringBuilder sqlContent = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            if (!line.trim().startsWith("--")) {
                sqlContent.append(line).append(" ");
            }
        }
        reader.close();

        String fullSql = sqlContent.toString().trim();
        if (fullSql.endsWith(";")) {
            fullSql = fullSql.substring(0, fullSql.length() - 1);
        }

        if (fullSql.contains("INSERT INTO")) {
            stmt.executeUpdate(fullSql);
            msg = "✓ 부품 import 완료! insert_parts.sql 파일의 모든 부품이 추가되었습니다.";
        } else {
            err = "INSERT 문을 찾을 수 없습니다.";
        }

    } catch (Exception e) {
        err = "import 오류: " + e.toString();
    } finally {
        close(stmt, c);
    }
}

int totalCount = 0;
try {
    Connection c = getConnection();
    PreparedStatement p = c.prepareStatement("SELECT COUNT(*) as cnt FROM parts");
    ResultSet r = p.executeQuery();
    if (r.next()) {
        totalCount = r.getInt("cnt");
    }
    close(r, p, c);
} catch (Exception e) {
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>부품 import</title>
    <link rel="stylesheet" href="style.css">
    <style>
        body { background: #f5f5f5; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
        .container { max-width: 800px; margin: 40px auto; padding: 24px; }
        .panel { background: white; border-radius: 10px; padding: 30px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        h2 { color: #213247; margin-bottom: 20px; }
        .info-box { background: #e7f3ff; border-left: 4px solid #2c70b5; padding: 16px; margin-bottom: 24px; border-radius: 4px; }
        .info-box p { color: #0c3d7a; margin: 0; line-height: 1.6; }
        .status { padding: 16px; margin-bottom: 20px; border-radius: 6px; }
        .status-success { background: #d1fae5; color: #065f46; }
        .status-error { background: #fee2e2; color: #991b1b; }
        .stat { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 24px; }
        .stat-item { background: #f9fafb; padding: 16px; border-radius: 8px; border-left: 3px solid #357b66; }
        .stat-label { font-size: 12px; color: #64748b; font-weight: 600; }
        .stat-value { font-size: 28px; font-weight: 700; color: #0f172a; margin-top: 8px; }
        button { background: #357b66; color: white; border: none; padding: 12px 24px; border-radius: 6px; cursor: pointer; font-size: 14px; font-weight: 600; }
        button:hover { background: #2d6952; }
        .note { background: #fef3c7; border-left: 4px solid #92400e; padding: 12px; margin-top: 20px; border-radius: 4px; color: #78350f; font-size: 13px; }
    </style>
</head>
<body>
<div class="container">
    <div class="panel">
        <h2>📦 부품 대량 import</h2>

        <div class="info-box">
            <p>
                <strong>HMC SCM 부품 데이터베이스</strong>에서 50,000개 부품을 Project04로 import합니다.<br>
                기존 부품 데이터는 유지되며, 새로운 부품만 추가됩니다.
            </p>
        </div>

        <% if (!msg.isEmpty()) { %>
        <div class="status status-success">
            ✓ <%= msg %>
        </div>
        <% } %>

        <% if (!err.isEmpty()) { %>
        <div class="status status-error">
            ✗ <%= err %>
        </div>
        <% } %>

        <div class="stat">
            <div class="stat-item">
                <div class="stat-label">현재 부품 수</div>
                <div class="stat-value"><%= totalCount %></div>
            </div>
            <div class="stat-item">
                <div class="stat-label">추가될 부품 수</div>
                <div class="stat-value">~3,260</div>
            </div>
        </div>

        <form method="POST">
            <button type="submit">🚀 부품 import 시작</button>
        </form>

        <div class="note">
            💡 <strong>참고:</strong> Import 완료 후 parts 테이블에 대략 3,260개 부품이 추가될 예정입니다.
            데이터에는 부품번호, 부품명(한글), 카테고리, 차량 유형 등이 포함됩니다.
        </div>
    </div>
</div>
</body>
</html>
