<%--
2026-09-22 - Project04 - Buyer 견적 비교 목록
파일 위치: Project04/quoteCompare.jsp
기능: RFQ 목록 조회, 각 RFQ별 견적 비교 페이지로 이동
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>견적 비교</title>
  <link rel="stylesheet" href="style.css">
  <style>
    .rfq-card {
      background: white;
      border: 1px solid #e2e8f0;
      border-radius: 8px;
      padding: 20px;
      margin-bottom: 16px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      transition: all 0.3s;
    }
    .rfq-card:hover {
      box-shadow: 0 4px 12px rgba(0,0,0,0.1);
      border-color: #2c70b5;
    }
    .rfq-info {
      flex: 1;
    }
    .rfq-title {
      font-size: 16px;
      font-weight: 700;
      color: #0f172a;
      margin-bottom: 8px;
    }
    .rfq-detail {
      font-size: 13px;
      color: #64748b;
      line-height: 1.6;
    }
    .rfq-actions {
      display: flex;
      gap: 8px;
      margin-left: 20px;
    }
    .rfq-badge {
      display: inline-block;
      background: #e0f2fe;
      color: #0369a1;
      padding: 4px 12px;
      border-radius: 4px;
      font-size: 12px;
      font-weight: 600;
      margin-top: 8px;
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3>📊 공급자 견적 비교</h3>

      <div class="info-box">
        <b>견적 비교 안내</b>
        RFQ별로 공급업체 견적을 비교합니다. 각 RFQ를 선택하면 가격, 납기, MOQ 등을 기준으로 종합 평가하며, AI 모드에서는 자동 추천 공급업체를 제시합니다.
      </div>

      <%
        String buyerId = (String) session.getAttribute("id");
        Connection c = null;
        PreparedStatement p = null;
        ResultSet r = null;

        try {
          c = getConnection();
          p = c.prepareStatement(
            "SELECT rf.rfq_id, pt.part_name, pt.part_number, rf.request_qty, rf.unit, rf.quote_deadline, " +
            "       COUNT(q.quote_id) as quote_count, rf.status, " +
            "       (SELECT COUNT(*) FROM purchase_orders po JOIN quotes q2 ON po.quote_id = q2.quote_id WHERE q2.rfq_id = rf.rfq_id) as po_count " +
            "FROM rfq rf " +
            "JOIN parts pt ON rf.part_id = pt.part_id " +
            "LEFT JOIN quotes q ON rf.rfq_id = q.rfq_id " +
            "WHERE rf.buyer_id = ? " +
            "GROUP BY rf.rfq_id " +
            "ORDER BY rf.rfq_id DESC",
            ResultSet.TYPE_SCROLL_INSENSITIVE,
            ResultSet.CONCUR_READ_ONLY
          );
          p.setString(1, buyerId);
          r = p.executeQuery();

          if (!r.first()) {
      %>
            <% if ("buyer".equals(session.getAttribute("role"))) { %>
            <div class="alert-info">📭 RFQ가 없습니다. <a href="rfq.jsp">RFQ를 작성</a>해주세요.</div>
            <% } else { %>
            <div class="alert-info">⚠️ 바이어로 로그인되어 있지 않습니다. <a href="logout.jsp">로그아웃</a> 후 바이어로 다시 로그인해주세요.</div>
            <% } %>
      <%
          } else {
            r.beforeFirst();
            while (r.next()) {
              String rfqId = r.getString("rfq_id");
              String partName = r.getString("part_name");
              String partNumber = r.getString("part_number");
              int requestQty = r.getInt("request_qty");
              String unit = r.getString("unit");
              String deadline = r.getString("quote_deadline");
              int quoteCount = r.getInt("quote_count");
              int poCount = r.getInt("po_count");
              String status = r.getString("status");
      %>
            <div class="rfq-card">
              <div class="rfq-info">
                <div class="rfq-title">
                  <%= rfqId %> - <%= partName %>
                </div>
                <div class="rfq-detail">
                  <strong>부품번호:</strong> <%= partNumber %> |
                  <strong>발주수량:</strong> <%= requestQty %> <%= unit %> |
                  <strong>견적마감:</strong> <%= deadline %>
                  <div class="rfq-badge">
                    <%= quoteCount %>개 공급업체 견적 제출
                  </div>
                </div>
              </div>
              <div class="rfq-actions">
                <% if (poCount > 0) { %>
                <span style="color: #059669; font-weight: 700; font-size: 13px;">✔ 비교 완료 (발주됨)</span>
                <% } else if (quoteCount > 0) { %>
                <a href="rfqQuoteCompare.jsp?rfq_id=<%= rfqId %>" class="btn btn-primary" style="padding: 8px 16px; background: #2c70b5; color: white; border: none; border-radius: 6px; text-decoration: none; cursor: pointer;">
                  📊 비교
                </a>
                <% } else { %>
                <span style="color: #999; font-size: 12px;">견적 대기중</span>
                <% } %>
              </div>
            </div>
      <%
            }
          }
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
</body>
</html>
