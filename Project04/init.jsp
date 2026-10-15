<%--
2026-09-29 - Project04 - DB 자동 import
파일 위치: Project04/init.jsp
기능: DB 폴더의 모든 SQL 파일을 순서대로 MySQL 명령줄로 import
역할: 개발자 시스템 - DB 초기화용
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.io.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
List<String> results = new ArrayList<>();
String status = "idle";
String errorMsg = "";

if("create".equals(request.getParameter("action")) && "POST".equalsIgnoreCase(request.getMethod())) {
  status = "running";
  Connection c = null;
  Statement s = null;

  try {
    // MySQL 기본 연결 (데이터베이스 미지정)
    Class.forName("com.mysql.cj.jdbc.Driver");
    c = DriverManager.getConnection("jdbc:mysql://localhost:3306", envGet("DB_USER"), envGet("DB_PASSWORD"));
    s = c.createStatement();

    // autoparts_b2b 데이터베이스 생성
    s.executeUpdate("CREATE DATABASE IF NOT EXISTS autoparts_b2b DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    results.add("✓ DATABASE autoparts_b2b 생성 완료");

    // 데이터베이스 선택
    s.executeUpdate("USE autoparts_b2b");

    String[] dbFiles = {
      "autoparts_b2b_buyers.sql", "autoparts_b2b_suppliers.sql", "autoparts_b2b_parts.sql",
      "autoparts_b2b_supplier_parts.sql", "autoparts_b2b_rfq.sql", "autoparts_b2b_quotes.sql",
      "autoparts_b2b_purchase_orders.sql", "autoparts_b2b_shipments.sql", "autoparts_b2b_receivings.sql",
      "autoparts_b2b_inspections.sql", "autoparts_b2b_claims.sql", "autoparts_b2b_supplier_ratings.sql"
    };
    File dbFolder = new File(application.getRealPath("/Project04/DB"));
    java.util.regex.Pattern createPattern = java.util.regex.Pattern.compile("CREATE TABLE[\\s\\S]*?ENGINE=[^;]*;");
    List<String> tables = new ArrayList<>();
    for(String fileName : dbFiles) {
      String dump = new String(java.nio.file.Files.readAllBytes(new File(dbFolder, fileName).toPath()), "UTF-8");
      java.util.regex.Matcher m = createPattern.matcher(dump);
      if(m.find()) {
        tables.add(m.group().replaceFirst("CREATE TABLE", "CREATE TABLE IF NOT EXISTS").replaceFirst(";$", ""));
      }
    }

    int successCount = 0;
    for(String sql : tables) {
      try {
        s.executeUpdate(sql);
        String tableName = sql.substring(sql.indexOf('`') + 1, sql.indexOf('`', sql.indexOf('`') + 1));
        results.add("✓ TABLE " + tableName);
        successCount++;
      } catch(Exception e) {
        results.add("✗ " + e.getMessage());
      }
    }

    results.add("");
    results.add("====== 생성 완료 ======");
    results.add("테이블: " + successCount + "개 생성");
    status = "success";

  } catch(Exception e) {
    errorMsg = "DB 생성 오류: " + e.getMessage();
    results.add("✗ " + errorMsg);
    status = "error";
  } finally {
    try { if(s != null) s.close(); } catch(Exception e) {}
    try { if(c != null) c.close(); } catch(Exception e) {}
  }
}
else if("execute".equals(request.getParameter("action")) && "POST".equalsIgnoreCase(request.getMethod())) {
  status = "running";

  try {
    String basePath = application.getRealPath("/Project04/DB");
    File dbFolder = new File(basePath);

    if(!dbFolder.exists()) {
      results.add("✗ DB 폴더를 찾을 수 없습니다: " + basePath);
      status = "error";
    } else {
      String[] fileOrder = {
        "autoparts_b2b_buyers.sql",
        "autoparts_b2b_suppliers.sql",
        "autoparts_b2b_parts.sql",
        "autoparts_b2b_supplier_parts.sql",
        "autoparts_b2b_rfq.sql",
        "autoparts_b2b_quotes.sql",
        "autoparts_b2b_purchase_orders.sql",
        "autoparts_b2b_shipments.sql",
        "autoparts_b2b_receivings.sql",
        "autoparts_b2b_inspections.sql",
        "autoparts_b2b_claims.sql",
        "autoparts_b2b_supplier_ratings.sql"
      };

      int successCount = 0;
      int failCount = 0;

      for(String fileName : fileOrder) {
        File sqlFile = new File(dbFolder, fileName);
        if(!sqlFile.exists()) {
          results.add("⚠️  " + fileName + " - 파일 없음");
          continue;
        }

        try {
          ProcessBuilder pb = new ProcessBuilder(
            "C:\\Program Files\\MySQL\\MySQL Server 8.0\\bin\\mysql.exe",
            "-u", "root",
            "-p" + envGet("DB_PASSWORD"),
            "autoparts_b2b"
          );
          pb.redirectInput(sqlFile);

          Process proc = pb.start();

          BufferedReader errorReader = new BufferedReader(
            new InputStreamReader(proc.getErrorStream(), "UTF-8"));
          String line;
          StringBuilder errorLog = new StringBuilder();
          while((line = errorReader.readLine()) != null) {
            if(!line.isEmpty() && !line.contains("Using a password")) {
              errorLog.append(line).append("\n");
            }
          }

          int exitCode = proc.waitFor();

          if(exitCode == 0) {
            results.add("✓ " + fileName);
            successCount++;
          } else {
            String err = errorLog.toString().trim();
            if(err.isEmpty()) err = "Unknown error (exit code: " + exitCode + ")";
            results.add("✗ " + fileName + " - " + err);
            failCount++;
          }

        } catch(Exception e) {
          results.add("✗ " + fileName + " - " + e.getMessage());
          failCount++;
        }
      }

      results.add("");
      results.add("====== 최종 결과 ======");
      results.add("성공: " + successCount + "개, 실패: " + failCount + "개");
      status = failCount == 0 ? "success" : "partial";
    }

  } catch(Exception e) {
    errorMsg = "처리 오류: " + e.getMessage();
    results.add("✗ " + errorMsg);
    status = "error";
  }
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DB 자동 import</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
    body { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 20px; }
    .container { background: white; border-radius: 15px; box-shadow: 0 20px 60px rgba(0,0,0,0.3); width: 100%; max-width: 700px; overflow: hidden; }
    .header { background: #0f172a; color: white; padding: 40px 30px; text-align: center; }
    .header h1 { font-size: 32px; margin-bottom: 8px; }
    .header p { font-size: 14px; color: #cbd5e1; }
    .content { padding: 30px; }
    .form-group { margin-bottom: 24px; }
    .alert { padding: 16px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; }
    .alert-info { background: #dbeafe; border: 1px solid #93c5fd; color: #1e40af; }
    .alert-success { background: #dcfce7; border: 1px solid #86efac; color: #166534; }
    .alert-error { background: #fee2e2; border: 1px solid #fecaca; color: #991b1b; }
    .alert-warning { background: #fef3c7; border: 1px solid #fcd34d; color: #78350f; }
    .button { width: 100%; padding: 14px; border: none; border-radius: 8px; font-size: 16px; font-weight: 700; cursor: pointer; transition: all 0.3s; }
    .btn-primary { background: #667eea; color: white; }
    .btn-primary:hover { background: #5568d3; }
    .btn-primary:disabled { background: #cbd5e1; cursor: not-allowed; }
    .results { background: #f8f9fa; border: 1px solid #e2e8f0; border-radius: 8px; padding: 20px; margin-top: 20px; max-height: 400px; overflow-y: auto; }
    .result-item { font-family: 'Monaco', 'Courier New', monospace; font-size: 13px; padding: 6px 0; color: #334155; }
    .result-success { color: #059669; }
    .result-error { color: #dc2626; }
    .result-warning { color: #d97706; }
    .result-header { color: #0f172a; font-weight: bold; margin-top: 12px; }
    .info-box { background: #eff6ff; border-left: 4px solid #3b82f6; padding: 16px; border-radius: 6px; margin-bottom: 20px; font-size: 13px; color: #1e40af; }
    .info-box strong { display: block; margin-bottom: 8px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🗄️ DB 자동 import</h1>
      <p>Project04 데이터베이스 초기화</p>
    </div>

    <div class="content">
      <div class="info-box">
        <strong>📂 import 대상:</strong>
        Project04/DB 폴더의 SQL 파일 12개를 순서대로 MySQL로 실행합니다.
      </div>

      <% if("success".equals(status)) { %>
        <div class="alert alert-success">
          ✓ import 완료! 모든 SQL 파일이 성공적으로 실행되었습니다.
        </div>
      <% } else if("partial".equals(status)) { %>
        <div class="alert alert-warning">
          ⚠️ import 부분 완료 - 일부 파일에 오류가 발생했습니다. 아래 결과를 확인하세요.
        </div>
      <% } else if("error".equals(status)) { %>
        <div class="alert alert-error">
          ✗ import 실패 - <%= errorMsg %>
        </div>
      <% } %>

      <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 24px;">
        <div>
          <form method="post">
            <input type="hidden" name="action" value="create">
            <button type="submit" class="button btn-primary" onclick="return confirm('CREATE DATABASE autoparts_b2b를 실행하시겠습니까?');">
              🗄️ CREATE DATABASE
            </button>
          </form>
        </div>
        <div>
          <form method="post">
            <input type="hidden" name="action" value="execute">
            <button type="submit" class="button btn-primary" onclick="return confirm('DB를 import하시겠습니까?\n\n기존 데이터가 있으면 덮어씌워집니다.');">
              🚀 DB IMPORT
            </button>
          </form>
        </div>
      </div>

      <% if(!results.isEmpty()) { %>
      <div class="results">
        <% for(String result : results) {
          String className = "";
          if(result.startsWith("✓")) className = "result-success";
          else if(result.startsWith("✗")) className = "result-error";
          else if(result.startsWith("⚠️")) className = "result-warning";
          else if(result.contains("====") || result.contains("결과")) className = "result-header";
        %>
        <div class="result-item <%= className %>"><%= result %></div>
        <% } %>
      </div>
      <% } %>
    </div>
  </div>
</body>
</html>
