<%@ page contentType="text/html; charset=UTF-8" %>
<%
String currentPage = request.getServletPath().substring(request.getServletPath().lastIndexOf("/")+1);
%>
<header class="navbar-supplier">
  <div class="navbar-logo">
    <div class="navbar-icon-supplier">S</div>
    <div class="navbar-title">
      <span class="navbar-title-main">자동차 부품 B2B Open Market</span>
      <span class="navbar-title-sub-supplier">Supplier System v1.0</span>
    </div>
  </div>

  <div class="navbar-right">
    <div class="navbar-status">
      <span class="navbar-status-dot"></span>
      <span><b>시스템 운영중</b></span>
    </div>
    <div class="navbar-user">
      <div class="navbar-user-avatar-supplier">S</div>
      <div class="navbar-user-label-supplier"><b>Supplier</b></div>
    </div>
  </div>
</header>

<nav class="navbar-nav">
  <a href="supplierDashboard.jsp" class="<%= currentPage.equals("supplierDashboard.jsp") ? "active" : "" %>">📊 대시보드</a>
  <a href="supplier.jsp" class="<%= currentPage.equals("supplier.jsp") ? "active" : "" %>">🏢 회사정보</a>
  <a href="part.jsp" class="<%= currentPage.equals("part.jsp") ? "active" : "" %>">🆕 신규 부품</a>
  <a href="supplierPart.jsp" class="<%= currentPage.equals("supplierPart.jsp") ? "active" : "" %>">📚 등록 부품</a>
  <a href="supplierRfqList.jsp" class="<%= currentPage.equals("supplierRfqList.jsp") ? "active" : "" %>">📬 RFQ 접수</a>
  <a href="quote.jsp" class="<%= currentPage.equals("quote.jsp") ? "active" : "" %>">💹 견적 작성</a>
  <a href="supplierQuoteList.jsp" class="<%= currentPage.equals("supplierQuoteList.jsp") ? "active" : "" %>">📊 견적 현황</a>
  <a href="supplierOrderList.jsp" class="<%= currentPage.equals("supplierOrderList.jsp") ? "active" : "" %>">✓ 수주현황</a>
  <a href="supplierShipmentList.jsp" class="<%= currentPage.equals("supplierShipmentList.jsp") ? "active" : "" %>">📦 출하 현황</a>
  <a href="supplierClaimList.jsp" class="<%= currentPage.equals("supplierClaimList.jsp") ? "active" : "" %>">⚠️ 받은 클레임</a>
  <a href="supplierRatingList.jsp" class="<%= currentPage.equals("supplierRatingList.jsp") ? "active" : "" %>">⭐ 받은 평가</a>
  <a href="supplierHistory.jsp" class="<%= currentPage.equals("supplierHistory.jsp") ? "active" : "" %>">📜 거래이력</a>
  <a href="logout.jsp" class="nav-logout">🚪 로그아웃</a>
</nav>
