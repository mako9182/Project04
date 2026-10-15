<%@ page contentType="text/html; charset=UTF-8" %>
<%
String currentPage = request.getServletPath().substring(request.getServletPath().lastIndexOf("/")+1);
%>
<header class="navbar-buyer">
  <div class="navbar-logo">
    <div class="navbar-icon">B</div>
    <div class="navbar-title">
      <span class="navbar-title-main">자동차 부품 B2B Open Market</span>
      <span class="navbar-title-sub">Buyer System v1.0</span>
    </div>
  </div>

  <div class="navbar-right">
    <div class="navbar-status">
      <span class="navbar-status-dot"></span>
      <span><b>시스템 운영중</b></span>
    </div>
    <div class="navbar-user">
      <div class="navbar-user-avatar">B</div>
      <div class="navbar-user-label"><b>Buyer</b></div>
    </div>
  </div>
</header>

<nav class="navbar-nav">
  <a href="buyerDashboard.jsp" class="<%= currentPage.equals("buyerDashboard.jsp") ? "active" : "" %>">📊 대시보드</a>
  <a href="buyer.jsp" class="<%= currentPage.equals("buyer.jsp") ? "active" : "" %>">🏢 회사정보</a>
  <a href="partSearch.jsp" class="<%= currentPage.equals("partSearch.jsp") ? "active" : "" %>">🔍 부품검색</a>
  <a href="rfq.jsp" class="<%= currentPage.equals("rfq.jsp") ? "active" : "" %>">📝 RFQ</a>
  <a href="buyerRfqList.jsp" class="<%= currentPage.equals("buyerRfqList.jsp") ? "active" : "" %>">📋 RFQ 현황</a>
  <a href="quoteCompare.jsp" class="<%= currentPage.equals("quoteCompare.jsp") ? "active" : "" %>">💰 견적 비교</a>
  <a href="purchaseOrder.jsp" class="<%= currentPage.equals("purchaseOrder.jsp") ? "active" : "" %>">📦 발주</a>
  <a href="buyerPoList.jsp" class="<%= currentPage.equals("buyerPoList.jsp") ? "active" : "" %>">✓ 발주현황</a>
  <a href="receivingList.jsp" class="<%= currentPage.equals("receivingList.jsp") ? "active" : "" %>">📥 입고</a>
  <a href="inspectionList.jsp" class="<%= currentPage.equals("inspectionList.jsp") ? "active" : "" %>">🔎 검수</a>
  <a href="claimList.jsp" class="<%= currentPage.equals("claimList.jsp") ? "active" : "" %>">⚠️ 클레임</a>
  <a href="ratingList.jsp" class="<%= currentPage.equals("ratingList.jsp") ? "active" : "" %>">⭐ 평가</a>
  <a href="logout.jsp" class="nav-logout">🚪 로그아웃</a>
</nav>
