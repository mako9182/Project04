<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
  String role = request.getParameter("role");
  String id = request.getParameter("id");
  String password = request.getParameter("password");

  if (role == null || id == null || password == null) {
    String loginPage = role != null && role.equals("buyer") ? "buyerLogin.jsp" : "supplierLogin.jsp";
    response.sendRedirect(loginPage + "?error=" + role);
    return;
  }

  Connection conn = null;
  PreparedStatement ps = null;
  ResultSet rs = null;

  try {
    conn = getConnection();
    String table = role.equals("buyer") ? "buyers" : "suppliers";
    String idColumn = role.equals("buyer") ? "buyer_id" : "supplier_id";

    String sql = "SELECT password FROM " + table + " WHERE " + idColumn + " = ?";
    ps = conn.prepareStatement(sql);
    ps.setString(1, id);
    rs = ps.executeQuery();

    if (rs.next()) {
      String storedPassword = rs.getString("password");

      // 비밀번호 확인 (간단 비교, 실무에서는 암호화 필수)
      if (password.equals(storedPassword)) {
        // 세션 생성
        session.setAttribute("role", role);
        session.setAttribute("id", id);
        session.setAttribute("userId", role.equals("buyer") ? id : id);

        // 대시보드로 리다이렉트
        String redirectUrl = role.equals("buyer") ? "buyerDashboard.jsp" : "supplierDashboard.jsp";
        response.sendRedirect(redirectUrl);
        return;
      }
    }

    // 실패
    String loginPage = role.equals("buyer") ? "buyerLogin.jsp" : "supplierLogin.jsp";
    response.sendRedirect(loginPage + "?error=" + role);

  } catch (Exception e) {
    e.printStackTrace();
    String loginPage = role.equals("buyer") ? "buyerLogin.jsp" : "supplierLogin.jsp";
    response.sendRedirect(loginPage + "?error=" + role);
  } finally {
    close(rs, ps, conn);
  }
%>
