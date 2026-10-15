<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
  request.setCharacterEncoding("UTF-8");

  String role = request.getParameter("role");
  String password = request.getParameter("password");
  String passwordConfirm = request.getParameter("password_confirm");

  // 비밀번호 일치 확인
  if (!password.equals(passwordConfirm)) {
    response.sendRedirect("signup.jsp?error=password_mismatch");
    return;
  }

  Connection conn = null;
  PreparedStatement ps = null;
  ResultSet rs = null;

  try {
    conn = getConnection();
    String table = role.equals("buyer") ? "buyers" : "suppliers";
    String idColumn = role.equals("buyer") ? "buyer_id" : "supplier_id";

    // 사용자 입력 ID
    String newId = request.getParameter("id");

    // ID 유효성 검사
    if (newId == null || newId.isEmpty() || !newId.matches("[a-zA-Z0-9]{4,20}")) {
      response.sendRedirect("signup.jsp?error=invalid_id");
      return;
    }

    // 중복 ID 확인
    String checkIdSql = "SELECT COUNT(*) as cnt FROM " + table + " WHERE " + idColumn + " = ?";
    ps = conn.prepareStatement(checkIdSql);
    ps.setString(1, newId);
    rs = ps.executeQuery();

    if (rs.next() && rs.getInt("cnt") > 0) {
      response.sendRedirect("signup.jsp?error=duplicate_id");
      return;
    }

    // 데이터 준비
    String companyName = request.getParameter("company_name");
    String businessNo = request.getParameter("business_no");
    String managerName = request.getParameter("manager_name");
    String phone = request.getParameter("phone");
    String email = request.getParameter("email");

    String insertSql;
    if (role.equals("buyer")) {
      String department = request.getParameter("department");
      insertSql = "INSERT INTO buyers (buyer_id, company_name, business_no, manager_name, department, phone, email, password) " +
                  "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
      ps = conn.prepareStatement(insertSql);
      ps.setString(1, newId);
      ps.setString(2, companyName);
      ps.setString(3, businessNo);
      ps.setString(4, managerName);
      ps.setString(5, department);
      ps.setString(6, phone);
      ps.setString(7, email);
      ps.setString(8, password);
    } else {
      String representative = request.getParameter("representative");
      String address = request.getParameter("address");
      String companyIntro = request.getParameter("company_intro");
      String homepage = request.getParameter("homepage");
      String certifications = request.getParameter("certifications");

      insertSql = "INSERT INTO suppliers (supplier_id, company_name, business_no, representative, address, manager_name, phone, email, company_intro, homepage, certifications, password) " +
                  "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
      ps = conn.prepareStatement(insertSql);
      ps.setString(1, newId);
      ps.setString(2, companyName);
      ps.setString(3, businessNo);
      ps.setString(4, representative);
      ps.setString(5, address);
      ps.setString(6, managerName);
      ps.setString(7, phone);
      ps.setString(8, email);
      ps.setString(9, companyIntro);
      ps.setString(10, homepage);
      ps.setString(11, certifications);
      ps.setString(12, password);
    }

    ps.executeUpdate();

    // 회원가입 성공 후 해당 로그인 페이지로 리다이렉트
    String redirectUrl = role.equals("buyer") ? "buyerLogin.jsp" : "supplierLogin.jsp";
    response.sendRedirect(redirectUrl + "?success=true");

  } catch (SQLException e) {
    e.printStackTrace();
    response.sendRedirect("signup.jsp?error=db_error");
  } catch (Exception e) {
    e.printStackTrace();
    response.sendRedirect("signup.jsp?error=unknown");
  } finally {
    close(rs, ps, conn);
  }
%>
