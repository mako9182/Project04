<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%@ page import="java.sql.*" %>
<%
  String userId = (String) session.getAttribute("id");
  if (userId == null) {
    response.sendRedirect("supplierLogin.jsp");
    return;
  }

  String msg = "", err = "";
  if ("POST".equalsIgnoreCase(request.getMethod())) {
    request.setCharacterEncoding("UTF-8");
    Connection c = null;
    PreparedStatement p = null;
    try {
      c = getConnection();
      p = c.prepareStatement("UPDATE suppliers SET company_name=?, representative=?, address=?, manager_name=?, phone=?, email=?, company_intro=?, homepage=?, certifications=?, contact_type=? WHERE supplier_id=?");
      p.setString(1, request.getParameter("company_name"));
      p.setString(2, request.getParameter("representative"));
      p.setString(3, request.getParameter("address"));
      p.setString(4, request.getParameter("manager_name"));
      p.setString(5, request.getParameter("phone"));
      p.setString(6, request.getParameter("email"));
      p.setString(7, request.getParameter("company_intro"));
      p.setString(8, request.getParameter("homepage"));
      p.setString(9, request.getParameter("certifications"));
      p.setString(10, request.getParameter("contact_type"));
      p.setString(11, userId);
      p.executeUpdate();
      msg = "✅ 회사정보가 저장되었습니다.";
    } catch(Exception e) {
      err = "❌ 저장 실패: " + e.getMessage();
    } finally {
      close(p, c);
    }
  }

  // 회사정보 조회
  String companyName = "", representative = "", address = "", businessNo = "", managerName = "", phone = "", email = "", companyIntro = "", homepage = "", certifications = "", contactType = "본사";
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT company_name, business_no, representative, address, manager_name, phone, email, company_intro, homepage, certifications, contact_type FROM suppliers WHERE supplier_id=?");
    p.setString(1, userId);
    r = p.executeQuery();
    if(r.next()) {
      companyName = r.getString(1) == null ? "" : r.getString(1);
      businessNo = r.getString(2) == null ? "" : r.getString(2);
      representative = r.getString(3) == null ? "" : r.getString(3);
      address = r.getString(4) == null ? "" : r.getString(4);
      managerName = r.getString(5) == null ? "" : r.getString(5);
      phone = r.getString(6) == null ? "" : r.getString(6);
      email = r.getString(7) == null ? "" : r.getString(7);
      companyIntro = r.getString(8) == null ? "" : r.getString(8);
      homepage = r.getString(9) == null ? "" : r.getString(9);
      certifications = r.getString(10) == null ? "" : r.getString(10);
      contactType = r.getString(11) == null ? "본사" : r.getString(11);
    }
  } catch(Exception e) {
    err = "조회 실패";
  } finally {
    close(r, p, c);
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>회사정보 - Supplier</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }

    main { flex: 1; max-width: 1560px; width: 100%; margin: 0 auto; padding: 24px; display: flex; flex-direction: column; gap: 20px; }

    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; }
    .page-title { font-size: 22px; font-weight: 800; color: #0f172a; }

    .alert { padding: 12px 14px; border-radius: 8px; margin-bottom: 20px; font-size: 13px; font-weight: 500; }
    .alert-success { background: #d1fae5; border: 1px solid #6ee7b7; color: #065f46; }
    .alert-error { background: #fee2e2; border: 1px solid #fecaca; color: #991b1b; }

    .form-panel { background: white; border: 1px solid #e2e8f0; border-radius: 10px; padding: 32px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }

    .form-section { margin-bottom: 32px; }
    .form-section-title { font-size: 14px; font-weight: 700; color: #0f172a; margin-bottom: 16px; padding-bottom: 12px; border-bottom: 1px solid #e2e8f0; }

    .form-group { margin-bottom: 16px; }
    .form-label { display: block; font-size: 12px; font-weight: 700; color: #0f172a; margin-bottom: 6px; }
    .form-input { width: 100%; padding: 11px 13px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; background: white; }
    .form-input:focus { outline: none; border-color: #357b66; box-shadow: 0 0 0 3px rgba(53, 123, 102, 0.1); }
    .form-input:disabled { background: #f1f5f9; color: #94a3b8; }

    .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }

    .form-actions { display: flex; gap: 12px; margin-top: 32px; padding-top: 32px; border-top: 1px solid #e2e8f0; }

    .btn { padding: 11px 24px; border: none; border-radius: 8px; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; }
    .btn-primary { background: #357b66; color: white; }
    .btn-primary:hover { background: #1f4a3c; }
    .btn-secondary { background: white; color: #475569; border: 1px solid #cbd5e1; }
    .btn-secondary:hover { background: #f1f5f9; }

    .info-box { background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 12px 14px; font-size: 12px; color: #166534; margin-bottom: 20px; }

    @media (max-width: 768px) {
      .form-row { grid-template-columns: 1fr; }
      .form-actions { flex-direction: column; }
      .btn { width: 100%; }
    }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <h1 class="page-title">🏢 회사정보 관리</h1>
    </div>

    <% if (!msg.equals("")) { %>
      <div class="alert alert-success"><%=msg%></div>
    <% } %>
    <% if (!err.equals("")) { %>
      <div class="alert alert-error"><%=err%></div>
    <% } %>

    <div class="form-panel">
      <div class="info-box">
        ℹ️ 공급업체 기본정보를 관리합니다. 정보를 최신으로 유지하세요.
      </div>

      <form method="post">
        <div class="form-section">
          <div class="form-section-title">기본 정보</div>

          <div class="form-group">
            <label class="form-label">Supplier ID (읽기전용)</label>
            <input type="text" class="form-input" value="<%=userId%>" disabled>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">회사명</label>
              <input type="text" name="company_name" class="form-input" value="<%=companyName%>" required>
            </div>
            <div class="form-group">
              <label class="form-label">사업자번호 (읽기전용)</label>
              <input type="text" class="form-input" value="<%=businessNo%>" disabled>
            </div>
          </div>

          <div class="form-group">
            <label class="form-label">주소</label>
            <input type="text" name="address" class="form-input" value="<%=address%>" required>
          </div>
        </div>

        <div class="form-section">
          <div class="form-section-title">담당자 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">대표자명</label>
              <input type="text" name="representative" class="form-input" value="<%=representative%>">
            </div>
            <div class="form-group">
              <label class="form-label">담당자명</label>
              <input type="text" name="manager_name" class="form-input" value="<%=managerName%>" required>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">담당자 구분 <span style="color: #dc2626;">*</span></label>
              <select name="contact_type" class="form-input" required>
                <option value="본사" <%= "본사".equals(contactType) ? "selected" : "" %>>본사</option>
                <option value="지사" <%= "지사".equals(contactType) ? "selected" : "" %>>지사</option>
                <option value="공장" <%= "공장".equals(contactType) ? "selected" : "" %>>공장</option>
              </select>
            </div>
            <div class="form-group"></div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">전화번호</label>
              <input type="tel" name="phone" class="form-input" value="<%=phone%>" required>
            </div>
            <div class="form-group">
              <label class="form-label">이메일</label>
              <input type="email" name="email" class="form-input" value="<%=email%>" required>
            </div>
          </div>
        </div>

        <div class="form-section">
          <div class="form-section-title">추가 정보</div>

          <div class="form-group">
            <label class="form-label">회사소개</label>
            <input type="text" name="company_intro" class="form-input" placeholder="회사에 대한 간단한 설명" value="<%=companyIntro%>">
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">홈페이지</label>
              <input type="url" name="homepage" class="form-input" placeholder="http://example.com" value="<%=homepage%>">
            </div>
            <div class="form-group">
              <label class="form-label">보유 인증</label>
              <input type="text" name="certifications" class="form-input" placeholder="IATF16949, ISO9001 등" value="<%=certifications%>">
            </div>
          </div>
        </div>

        <div class="form-actions">
          <button type="submit" class="btn btn-primary">💾 저장</button>
          <button type="button" class="btn btn-secondary" onclick="history.back()">취소</button>
        </div>
      </form>
    </div>
  </main>
</body>
</html>
