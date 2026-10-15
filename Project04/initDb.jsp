<%--
2026-09-22 - Project04 - DB 초기화
파일 위치: Project04/initDb.jsp
기능: 두 가지 모드의 DB 초기화
  1. 전체 초기화: 회사 계정 삭제, 거래 데이터 삭제, 부품은 5003개 유지
  2. 진행상태만 초기화: 회사 계정 유지, 거래 데이터만 삭제, 부품은 5003개 유지
역할: 관리자 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String msg = "", err = "";
String mode = request.getParameter("mode");

if("full".equals(mode) && "POST".equalsIgnoreCase(request.getMethod())) {
  Connection c = null;
  Statement s = null;
  try {
    c = getConnection();
    s = c.createStatement();

    // 거래 데이터 삭제 (순서 중요: FK 관계 때문)
    s.executeUpdate("DELETE FROM supplier_ratings");
    s.executeUpdate("DELETE FROM claims");
    s.executeUpdate("DELETE FROM inspections");
    s.executeUpdate("DELETE FROM receivings");
    s.executeUpdate("DELETE FROM shipments");
    s.executeUpdate("DELETE FROM purchase_orders");
    s.executeUpdate("DELETE FROM quotes");
    s.executeUpdate("DELETE FROM rfq");
    s.executeUpdate("DELETE FROM supplier_parts");

    // 회사 계정 삭제
    s.executeUpdate("DELETE FROM suppliers");
    s.executeUpdate("DELETE FROM buyers");

    // 부품은 유지 (5003개)

    msg = "✓ 전체 초기화 완료! 부품 5003개는 미등록 상태로 유지되었습니다.";
  } catch(Exception e) {
    err = "✗ 전체 초기화 실패: " + e.toString();
  } finally {
    close(s, c);
  }
} else if("progress".equals(mode) && "POST".equalsIgnoreCase(request.getMethod())) {
  Connection c = null;
  Statement s = null;
  try {
    c = getConnection();
    s = c.createStatement();

    // 거래 데이터만 삭제 (순서 중요: FK 관계 때문)
    s.executeUpdate("DELETE FROM supplier_ratings");
    s.executeUpdate("DELETE FROM claims");
    s.executeUpdate("DELETE FROM inspections");
    s.executeUpdate("DELETE FROM receivings");
    s.executeUpdate("DELETE FROM shipments");
    s.executeUpdate("DELETE FROM purchase_orders");
    s.executeUpdate("DELETE FROM quotes");
    s.executeUpdate("DELETE FROM rfq");
    s.executeUpdate("DELETE FROM supplier_parts");

    // 회사 계정과 부품은 유지

    msg = "✓ 진행 상태 초기화 완료! 회사 계정과 부품 5003개는 유지되었습니다.";
  } catch(Exception e) {
    err = "✗ 진행 상태 초기화 실패: " + e.toString();
  } finally {
    close(s, c);
  }
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DB 초기화</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 800px; width: 100%; margin: 40px auto; padding: 24px; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 30px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
    h1 { font-size: 28px; font-weight: 800; margin-bottom: 20px; color: #0f172a; }
    .alert { padding: 16px; border-radius: 8px; margin-bottom: 24px; }
    .alert-success { background: #d1fae5; border: 1px solid #6ee7b7; color: #065f46; }
    .alert-error { background: #fee2e2; border: 1px solid #fecaca; color: #991b1b; }
    .init-options { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 24px; }
    .init-card { border: 2px solid #e2e8f0; border-radius: 10px; padding: 20px; }
    .init-card:hover { border-color: #cbd5e1; background: #f9fafb; }
    .init-card h3 { margin-bottom: 12px; color: #0f172a; }
    .init-card p { font-size: 13px; color: #64748b; line-height: 1.6; margin-bottom: 16px; }
    .btn { padding: 10px 16px; border: none; border-radius: 6px; cursor: pointer; font-size: 13px; font-weight: 700; text-decoration: none; display: inline-block; }
    .btn-full { background: #dc2626; color: white; }
    .btn-full:hover { background: #b91c1c; }
    .btn-progress { background: #2c70b5; color: white; }
    .btn-progress:hover { background: #1f4a81; }
    .warning { background: #fef3c7; border: 1px solid #fcd34d; border-left: 4px solid #f59e0b; padding: 16px; border-radius: 6px; color: #78350f; font-size: 13px; line-height: 1.6; }
  </style>
</head>
<body>
  <%@ include file="header.jsp" %>

  <main>
    <div class="panel">
      <h1>🔄 DB 초기화</h1>

      <% if (!msg.isEmpty()) { %>
      <div class="alert alert-success"><%= msg %></div>
      <% } %>

      <% if (!err.isEmpty()) { %>
      <div class="alert alert-error"><%= err %></div>
      <% } %>

      <div class="warning">
        ⚠️ <strong>주의:</strong> 초기화는 거래 데이터를 삭제합니다. 신중하게 선택하세요.
      </div>

      <div class="init-options">
        <!-- 전체 초기화 -->
        <div class="init-card">
          <h3>1️⃣ 전체 초기화</h3>
          <p>
            • 회사 계정 삭제 ❌<br>
            • 거래 데이터 삭제 ❌<br>
            • 부품 5003개 유지 ✅
          </p>
          <form method="post">
            <input type="hidden" name="mode" value="full">
            <button type="submit" class="btn btn-full" onclick="return confirm('전체 초기화하시겠습니까?\n\n• 모든 회사 계정이 삭제됩니다.\n• 모든 거래 데이터가 삭제됩니다.\n• 부품은 5003개가 미등록 상태로 유지됩니다.');">전체 초기화</button>
          </form>
        </div>

        <!-- 진행 상태만 초기화 -->
        <div class="init-card">
          <h3>2️⃣ 진행 상태만 초기화</h3>
          <p>
            • 회사 계정 유지 ✅<br>
            • 거래 데이터 삭제 ❌<br>
            • 부품 5003개 유지 ✅
          </p>
          <form method="post">
            <input type="hidden" name="mode" value="progress">
            <button type="submit" class="btn btn-progress" onclick="return confirm('진행 상태를 초기화하시겠습니까?\n\n• 회사 계정은 유지됩니다.\n• 모든 거래 데이터가 삭제됩니다.\n• 부품은 5003개가 미등록 상태로 유지됩니다.');">진행 상태 초기화</button>
          </form>
        </div>
      </div>

      <div style="margin-top: 24px; padding-top: 24px; border-top: 1px solid #e2e8f0; font-size: 12px; color: #64748b;">
        <strong>초기화 범위:</strong><br>
        삭제 대상: RFQ, 견적, PO, 출하, 입고, 검수, 클레임, 평가, 공급 부품 등록 정보
      </div>
    </div>
  </main>
</body>
</html>
