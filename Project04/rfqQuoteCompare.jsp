<%--
2026-09-22 - Project04 - Buyer RFQ별 견적 비교
파일 위치: Project04/rfqQuoteCompare.jsp
기능: 특정 RFQ의 견적 비교 (기본 + AI 모드)
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  String buyerId = (String) session.getAttribute("id");
  if (buyerId == null) {
    response.sendRedirect("buyerLogin.jsp");
    return;
  }

  String rfqId = request.getParameter("rfq_id");
  String aiMode = request.getParameter("ai_mode");
  boolean useAiCompare = "true".equals(aiMode);
%>

<%!
  public class Quote {
    String quoteId, supplierName, supplyDate;
    int price, supplyQty, moq, shippingCost, stock;
    double rating;
    double aiScore = 0;

    Quote(String qid, String sn, int p, int qty, String sd, int m, int sc, int stk, double rt) {
      quoteId=qid; supplierName=sn; price=p; supplyQty=qty; supplyDate=sd; moq=m; shippingCost=sc;
      stock=stk; rating=rt;
    }
  }
%>

<%
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  List<Quote> quotes = new ArrayList<Quote>();
  String partName = "", partNumber = "";
  int requestQty = 0;

  try {
    c = getConnection();

    // RFQ 정보 조회
    p = c.prepareStatement(
      "SELECT pt.part_name, pt.part_number, rf.request_qty " +
      "FROM rfq rf JOIN parts pt ON rf.part_id = pt.part_id " +
      "WHERE rf.rfq_id = ? AND rf.buyer_id = ?"
    );
    p.setString(1, rfqId);
    p.setString(2, buyerId);
    r = p.executeQuery();

    if (r.next()) {
      partName = r.getString("part_name");
      partNumber = r.getString("part_number");
      requestQty = r.getInt("request_qty");
    }
    r.close();
    p.close();

    // Quote 데이터 조회 (해당 RFQ의 부품에 대한 공급사 재고/평점도 함께 조회)
    p = c.prepareStatement(
      "SELECT q.quote_id, s.company_name, q.quote_price, q.supply_qty, q.supply_date, q.moq, q.shipping_cost, " +
      "       COALESCE(sp.inventory_qty, q.supply_qty) as stock_qty, COALESCE(sp.rating, 0) as supplier_rating " +
      "FROM quotes q " +
      "JOIN suppliers s ON q.supplier_id = s.supplier_id " +
      "JOIN rfq rq ON rq.rfq_id = q.rfq_id " +
      "LEFT JOIN supplier_parts sp ON sp.supplier_id = q.supplier_id AND sp.part_id = rq.part_id " +
      "WHERE q.rfq_id = ? " +
      "ORDER BY q.quote_id",
      ResultSet.TYPE_SCROLL_INSENSITIVE,
      ResultSet.CONCUR_READ_ONLY
    );
    p.setString(1, rfqId);
    r = p.executeQuery();

    while (r.next()) {
      quotes.add(new Quote(
        r.getString(1), r.getString(2), r.getInt(3), r.getInt(4),
        r.getString(5), r.getInt(6), r.getInt(7),
        r.getInt("stock_qty"), r.getDouble("supplier_rating")
      ));
    }

    // AI 모드면 AI 점수 계산
    if (useAiCompare && quotes.size() > 0) {
      int minPrice = quotes.get(0).price, maxPrice = quotes.get(0).price;
      int minDeliv = 999, maxDeliv = 0;

      for(Quote q : quotes) {
        if(q.price < minPrice) minPrice = q.price;
        if(q.price > maxPrice) maxPrice = q.price;
        int days = (int)java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now(), java.time.LocalDate.parse(q.supplyDate));
        if(days < minDeliv) minDeliv = days;
        if(days > maxDeliv) maxDeliv = days;
      }

      for(Quote q : quotes) {
        // 가격 점수: 낮을수록 높은 점수
        double priceScore = (maxPrice == minPrice) ? 100 : 100.0 * (maxPrice - q.price) / (maxPrice - minPrice);

        // 납기 점수: 공급가능일이 빠를수록 높은 점수
        int days = (int)java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now(), java.time.LocalDate.parse(q.supplyDate));
        double delivScore = (maxDeliv == minDeliv) ? 100 : 100.0 * (maxDeliv - days) / (maxDeliv - minDeliv);

        // 재고 점수: 발주수량(requestQty) 이상 보유하면 100점, 아니면 비율로 계산
        double stockScore = (q.stock >= requestQty) ? 100 : ((double)q.stock / requestQty) * 100;
        if (stockScore > 100) stockScore = 100;

        // MOQ 적합성: MOQ가 발주수량 이하면 100점, 초과하면 비율로 감점
        double moqScore = (q.moq <= requestQty) ? 100 : (requestQty * 1.0 / q.moq) * 100;

        // 업체 평점: 5점 만점 -> 100점 환산
        double ratingScore = (q.rating / 5.0) * 100;

        q.aiScore = priceScore * 0.30 + delivScore * 0.25 + stockScore * 0.20 + ratingScore * 0.15 + moqScore * 0.10;
      }

      Collections.sort(quotes, (a, b) -> Double.compare(b.aiScore, a.aiScore));
    } else {
      Collections.sort(quotes, (a, b) -> a.price - b.price);
    }
%>

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>견적 비교</title>
  <link rel="stylesheet" href="style.css">
  <style>
    .ai-badge {
      display: inline-block;
      background: #dcfce7;
      color: #166534;
      padding: 4px 12px;
      border-radius: 4px;
      font-size: 12px;
      font-weight: 600;
      margin-left: 10px;
    }
    .best-row {
      background: #fff8dc !important;
    }
    .ai-score {
      font-weight: bold;
      color: #2c70b5;
      font-size: 16px;
    }

    /* 테이블 글씨 가운데 정렬 */
    .comparison-table th, .comparison-table td {
      text-align: center;
    }

    /* 모달 스타일 */
    .modal {
      display: none;
      position: fixed;
      z-index: 1000;
      left: 0;
      top: 0;
      width: 100%;
      height: 100%;
      background-color: rgba(0, 0, 0, 0.7);
      animation: fadeIn 0.3s;
    }

    .modal.show {
      display: flex !important;
    }

    @keyframes fadeIn {
      from { opacity: 0; }
      to { opacity: 1; }
    }

    .modal-content {
      background-color: #ffffff;
      margin: auto;
      max-width: 1200px;
      width: 95%;
      border-radius: 12px;
      padding: 50px;
      box-shadow: 0 10px 40px rgba(0,0,0,0.2);
      max-height: 90vh;
      overflow-y: auto;
    }

    .modal-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 30px;
      border-bottom: 3px solid #2c70b5;
      padding-bottom: 20px;
    }

    .modal-title {
      font-size: 22px;
      font-weight: 800;
      color: #0f172a;
    }

    .close-btn {
      font-size: 32px;
      font-weight: bold;
      color: #94a3b8;
      cursor: pointer;
      background: none;
      border: none;
      padding: 0;
      width: 40px;
      height: 40px;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: all 0.2s;
    }

    .close-btn:hover {
      color: #dc2626;
      background: #fee2e2;
      border-radius: 50%;
    }

    .modal-info-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 24px;
      margin-bottom: 24px;
    }

    .modal-info-row {
      display: flex;
      flex-direction: column;
      gap: 8px;
      padding: 14px;
      background: #f8fafc;
      border-radius: 8px;
      border-left: 4px solid #2c70b5;
    }

    .modal-info-full {
      grid-column: 1 / -1;
    }

    .modal-label {
      font-weight: 700;
      color: #64748b;
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }

    .modal-value {
      color: #0f172a;
      font-weight: 600;
      font-size: 16px;
    }

    .modal-action-buttons {
      display: flex;
      gap: 12px;
      margin-top: 30px;
      padding-top: 24px;
      border-top: 2px solid #e2e8f0;
    }

    .modal-action-buttons .btn {
      flex: 1;
      padding: 14px 20px;
      border: none;
      border-radius: 8px;
      cursor: pointer;
      font-weight: 700;
      font-size: 14px;
      transition: all 0.2s;
    }

    .btn-select {
      background: #2c70b5;
      color: white;
    }

    .btn-select:hover {
      background: #1f4a81;
      box-shadow: 0 4px 12px rgba(44, 112, 181, 0.3);
    }

    .btn-close-modal {
      background: #e2e8f0;
      color: #475569;
    }

    .btn-close-modal:hover {
      background: #cbd5e1;
    }

    .row-clickable {
      cursor: pointer;
    }

    .row-clickable:hover {
      background-color: #f0f9ff !important;
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>📊 견적 비교 - <%= partName %>
        <% if (useAiCompare) { %>
        <span class="ai-badge">🤖 AI 모드</span>
        <% } %>
      </h3>

      <div class="info-box">
        <b>부품 정보</b>
        <%= partNumber %> | 발주수량: <%= requestQty %> EA
      </div>

      <% if (useAiCompare) { %>
      <div class="info-box" style="background:#eef4ff; border:1px solid #c7d9ff; color:#1e3a8a;">
        <b>🤖 AI 추천점수 계산식</b>
        AI 점수 = 가격 30% + 납기 25% + 재고 20% + 업체평점 15% + MOQ 적합성 10%
      </div>
      <% } %>

      <% if (quotes.size() == 0) { %>
        <div class="alert-info">조회된 견적이 없습니다.</div>
      <% } else { %>

      <div style="margin-bottom: 20px; display: flex; gap: 10px;">
        <a href="rfqQuoteCompare.jsp?rfq_id=<%= rfqId %>" class="btn btn-primary" style="padding: 8px 16px; background: #2c70b5; color: white; border: none; border-radius: 6px; text-decoration: none;">
          📋 기본 비교
        </a>
        <a href="rfqQuoteCompare.jsp?rfq_id=<%= rfqId %>&ai_mode=true" class="btn btn-success" style="padding: 8px 16px; background: #10b981; color: white; border: none; border-radius: 6px; text-decoration: none;">
          🤖 AI 사용 비교
        </a>
      </div>

      <div class="table-wrapper">
        <table class="comparison-table">
          <thead>
            <tr>
              <th style="width: 6%;">순위</th>
              <th style="width: 10%;">견적ID</th>
              <th style="width: 13%;">공급업체</th>
              <th style="width: 11%;">단가 (₩)</th>
              <th style="width: 9%;">공급수량</th>
              <th style="width: 11%;">공급가능일</th>
              <th style="width: 7%;">MOQ</th>
              <th style="width: 11%;">운송비 (₩)</th>
              <% if (useAiCompare) { %>
              <th style="width: 8%;">AI 점수</th>
              <% } %>
              <th style="width: 7%;">선정</th>
            </tr>
          </thead>
          <tbody>
            <%
              int rank = 1;
              for (Quote q : quotes) {
                String rowClass = (useAiCompare && rank == 1) ? "best-row" : "";
            %>
            <tr class="<%= rowClass %> row-clickable" onclick="openQuoteDetail('<%= q.quoteId %>', '<%= q.supplierName %>', <%= q.price %>, <%= q.supplyQty %>, '<%= q.supplyDate %>', <%= q.moq %>, <%= q.shippingCost %>, <%= q.stock %>, <%= q.rating %><% if(useAiCompare) { %>, <%= q.aiScore %><% } %>)">
              <td><strong><%= rank %></strong></td>
              <td><strong><%= q.quoteId %></strong></td>
              <td><%= q.supplierName %></td>
              <td><%= String.format("%,d", q.price) %></td>
              <td><%= q.supplyQty %> EA</td>
              <td><%= q.supplyDate %></td>
              <td><%= q.moq %> EA</td>
              <td><%= String.format("%,d", q.shippingCost) %></td>
              <% if (useAiCompare) { %>
              <td class="ai-score"><%= String.format("%.1f", q.aiScore) %>점</td>
              <% } %>
              <td onclick="event.stopPropagation();"><a class="btn btn-primary" href="purchaseOrder.jsp?quote_id=<%= q.quoteId %>" style="display: inline-block; padding: 6px 12px; text-decoration: none;">선정</a></td>
            </tr>
            <%
              rank++;
              }
            %>
          </tbody>
        </table>
      </div>

      <% } %>

      <div style="margin-top: 20px;">
        <a href="quoteCompare.jsp" class="btn btn-secondary" style="padding: 8px 16px; background: #6b7280; color: white; border: none; border-radius: 6px; text-decoration: none;">
          ← 목록으로
        </a>
      </div>

      <%
        r.close();
    p.close();
    } catch(Exception e) {
      %>
      <div class="alert-error">
        <b>오류:</b> <%= e.getMessage() %>
      </div>
      <%
        } finally {
          close(r,p,c);
        }
      %>
    </div>
  </div>

  <!-- 견적 상세 모달 -->
  <div id="quoteModal" class="modal">
    <div class="modal-content">
      <div class="modal-header">
        <h2 class="modal-title">📋 견적 상세 정보</h2>
        <button class="close-btn" onclick="closeQuoteDetail()">&times;</button>
      </div>

      <div class="modal-info-grid">
        <div class="modal-info-row">
          <span class="modal-label">견적 ID</span>
          <span class="modal-value" id="modalQuoteId">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">공급업체</span>
          <span class="modal-value" id="modalSupplier">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">단가</span>
          <span class="modal-value" id="modalPrice">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">공급수량</span>
          <span class="modal-value" id="modalQty">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">공급가능일</span>
          <span class="modal-value" id="modalDelivery">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">MOQ</span>
          <span class="modal-value" id="modalMoq">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">운송비</span>
          <span class="modal-value" id="modalShipping">-</span>
        </div>

        <div class="modal-info-row">
          <span class="modal-label">현재재고</span>
          <span class="modal-value" id="modalStock">-</span>
        </div>

        <div class="modal-info-row modal-info-full">
          <span class="modal-label">공급업체 평점</span>
          <span class="modal-value" id="modalRating">-</span>
        </div>

        <div id="modalAiScore" class="modal-info-row modal-info-full" style="display: none; background: #eff6ff; border-left-color: #10b981;">
          <span class="modal-label">🤖 AI 추천점수</span>
          <span class="modal-value" id="modalAi" style="color: #059669; font-size: 20px;">-</span>
        </div>
      </div>

      <div class="modal-action-buttons">
        <button class="btn btn-select" onclick="selectQuote()">✓ 이 견적으로 발주</button>
        <button class="btn btn-close-modal" onclick="closeQuoteDetail()">취소</button>
      </div>
    </div>
  </div>

  <script>
    let currentQuoteId = null;

    function openQuoteDetail(quoteId, supplier, price, qty, delivery, moq, shipping, stock, rating) {
      currentQuoteId = quoteId;

      document.getElementById('modalQuoteId').textContent = quoteId;
      document.getElementById('modalSupplier').textContent = supplier;
      document.getElementById('modalPrice').textContent = Number(price).toLocaleString() + ' ₩';
      document.getElementById('modalQty').textContent = qty + ' EA';
      document.getElementById('modalDelivery').textContent = delivery;
      document.getElementById('modalMoq').textContent = moq + ' EA';
      document.getElementById('modalShipping').textContent = Number(shipping).toLocaleString() + ' ₩';
      document.getElementById('modalStock').textContent = stock + ' EA';
      document.getElementById('modalRating').textContent = '⭐ ' + rating.toFixed(1);

      // AI 점수 표시 (함수 인자가 더 있으면 AI 모드)
      const aiScore = arguments[9];
      if(aiScore !== undefined) {
        document.getElementById('modalAiScore').style.display = 'block';
        document.getElementById('modalAi').textContent = aiScore.toFixed(1) + '점';
      } else {
        document.getElementById('modalAiScore').style.display = 'none';
      }

      document.getElementById('quoteModal').classList.add('show');
    }

    function closeQuoteDetail() {
      document.getElementById('quoteModal').classList.remove('show');
      currentQuoteId = null;
    }

    function selectQuote() {
      if(currentQuoteId) {
        window.location.href = 'purchaseOrder.jsp?quote_id=' + currentQuoteId;
      }
    }

    // 모달 배경 클릭 시 닫기
    document.getElementById('quoteModal').addEventListener('click', function(e) {
      if(e.target === this) {
        closeQuoteDetail();
      }
    });

    // ESC 키로 모달 닫기
    document.addEventListener('keydown', function(e) {
      if(e.key === 'Escape') {
        closeQuoteDetail();
      }
    });
  </script>
</body>
</html>
