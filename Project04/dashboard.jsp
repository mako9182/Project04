<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Dashboard</title><link rel="stylesheet" href="style.css"></head><body><%@ include file="header.jsp" %>
<div class="container">
<div class="grid">
<div class="metric">진행 RFQ<b>12건</b></div><div class="metric">견적 접수<b>27건</b></div><div class="metric">진행 PO<b>8건</b></div>
<div class="metric">출하 대기<b>5건</b></div><div class="metric">품질 클레임<b>2건</b></div><div class="metric">등록 공급사<b>34개</b></div>
</div>
<div class="card"><h2>Transaction Chain</h2><div class="flow"><span class="step role">Supplier 부품등록</span>→<span class="step">가격·재고·Capacity</span>→<span class="step role">Buyer 검색·RFQ</span>→<span class="step role">Supplier 견적</span>→<span class="step role">Buyer 견적비교·PO</span>→<span class="step role">Supplier 출하</span>→<span class="step role">Buyer 입고·검수·평가</span></div></div>
<div class="card"><h2>핵심 공통 Key</h2><table><tr><th>Master</th><th>거래 Chain</th><th>의미</th></tr><tr><td>PART_ID</td><td>RFQ_ID → QUOTE_ID → PO_ID → SHIPMENT_ID</td><td>Buyer와 Supplier가 동일 거래를 공유</td></tr></table></div>
</div></body></html>