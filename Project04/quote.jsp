<%--
2026-09-08 - Project04 - Supplier 견적 제출
파일 위치: Project04/quote.jsp
기능: 견적 작성, 조회, 수정
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<script>
function generateQuoteId() {
    const quoteId = "QT" + Date.now();
    document.querySelector('input[name="quote_id"]').value = quoteId;
    document.getElementById('quoteIdDisplay').value = quoteId;
}
</script>
<%
request.setCharacterEncoding("UTF-8");
String supplierId = (String)session.getAttribute("id");
String quoteId = request.getParameter("quote_id");
String rfqId = request.getParameter("rfq_id");
String pageMode = "create";
String msg = "", err = "";
boolean redirectAfterSave = false;

// quote_id는 신규 작성 시에도 JS(generateQuoteId)가 미리 채워 넣기 때문에,
// POST에서 신규/수정을 구분할 때는 quote_id 유무가 아니라
// 폼을 처음 그릴 때 결정된 form_mode 값을 그대로 써야 한다.
String formMode = request.getParameter("form_mode");

String quotePrice = "", supplyQty = "", supplyDate = "", moq = "", shippingCost = "";
String paymentTerms = "", validUntil = "", note = "";

if (quoteId != null && !quoteId.isEmpty()) {
    pageMode = "edit";
    Connection c = null;
    PreparedStatement p = null;
    ResultSet r = null;
    try {
        c = getConnection();
        p = c.prepareStatement("SELECT quote_id, rfq_id, quote_price, supply_qty, supply_date, moq, shipping_cost, payment_terms, valid_until, note FROM quotes WHERE quote_id = ? AND supplier_id = ?");
        p.setString(1, quoteId);
        p.setString(2, supplierId);
        r = p.executeQuery();
        if (r.next()) {
            rfqId = r.getString("rfq_id");
            quotePrice = r.getObject("quote_price") != null ? r.getObject("quote_price").toString() : "";
            supplyQty = r.getObject("supply_qty") != null ? r.getObject("supply_qty").toString() : "";
            supplyDate = r.getObject("supply_date") != null ? r.getObject("supply_date").toString() : "";
            moq = r.getObject("moq") != null ? r.getObject("moq").toString() : "";
            shippingCost = r.getObject("shipping_cost") != null ? r.getObject("shipping_cost").toString() : "";
            paymentTerms = r.getString("payment_terms") != null ? r.getString("payment_terms") : "";
            validUntil = r.getObject("valid_until") != null ? r.getObject("valid_until").toString() : "";
            note = r.getString("note") != null ? r.getString("note") : "";
        }
    } catch (Exception e) {
        err = e.toString();
    } finally {
        close(r, p, c);
    }
}

if ("POST".equalsIgnoreCase(request.getMethod())) {
    // quote_id로 재판정하지 않고, 폼을 처음 그렸을 때의 모드(form_mode)를 그대로 신뢰한다.
    if (formMode != null && !formMode.isEmpty()) {
        pageMode = formMode;
    }
    Connection c = null;
    PreparedStatement p = null;
    try {
        c = getConnection();
        if ("edit".equals(pageMode)) {
            p = c.prepareStatement("UPDATE quotes SET quote_price=?, supply_qty=?, supply_date=?, moq=?, shipping_cost=?, payment_terms=?, valid_until=?, note=? WHERE quote_id=? AND supplier_id=?");
            String v1 = request.getParameter("quote_price");
            if (v1 == null || v1.isBlank()) p.setNull(1, Types.DECIMAL);
            else p.setBigDecimal(1, new java.math.BigDecimal(v1));
            String v2 = request.getParameter("supply_qty");
            if (v2 == null || v2.isBlank()) p.setNull(2, Types.DECIMAL);
            else p.setBigDecimal(2, new java.math.BigDecimal(v2));
            String v3 = request.getParameter("supply_date");
            if (v3 == null || v3.isBlank()) p.setNull(3, Types.DATE);
            else p.setDate(3, Date.valueOf(v3));
            String v4 = request.getParameter("moq");
            if (v4 == null || v4.isBlank()) p.setNull(4, Types.DECIMAL);
            else p.setBigDecimal(4, new java.math.BigDecimal(v4));
            String v5 = request.getParameter("shipping_cost");
            if (v5 == null || v5.isBlank()) p.setNull(5, Types.DECIMAL);
            else p.setBigDecimal(5, new java.math.BigDecimal(v5));
            p.setString(6, request.getParameter("payment_terms"));
            String v7 = request.getParameter("valid_until");
            if (v7 == null || v7.isBlank()) p.setNull(7, Types.DATE);
            else p.setDate(7, Date.valueOf(v7));
            p.setString(8, request.getParameter("note"));
            p.setString(9, quoteId);
            p.setString(10, supplierId);
            int updatedRows = p.executeUpdate();
            if (updatedRows > 0) {
                msg = "견적이 수정되었습니다.";
                redirectAfterSave = true;
            } else {
                err = "수정할 견적을 찾을 수 없습니다. (quote_id 또는 권한을 확인하세요)";
            }
        } else {
            String newQuoteId = "QT" + System.currentTimeMillis();
            p = c.prepareStatement("INSERT INTO quotes(quote_id,rfq_id,supplier_id,quote_price,supply_qty,supply_date,moq,shipping_cost,payment_terms,valid_until,note,status) VALUES(?,?,?,?,?,?,?,?,?,?,?,?)");
            p.setString(1, newQuoteId);
            p.setString(2, request.getParameter("rfq_id"));
            p.setString(3, supplierId);
            String v4 = request.getParameter("quote_price");
            if (v4 == null || v4.isBlank()) p.setNull(4, Types.DECIMAL);
            else p.setBigDecimal(4, new java.math.BigDecimal(v4));
            String v5 = request.getParameter("supply_qty");
            if (v5 == null || v5.isBlank()) p.setNull(5, Types.DECIMAL);
            else p.setBigDecimal(5, new java.math.BigDecimal(v5));
            String v6 = request.getParameter("supply_date");
            if (v6 == null || v6.isBlank()) p.setNull(6, Types.DATE);
            else p.setDate(6, Date.valueOf(v6));
            String v7 = request.getParameter("moq");
            if (v7 == null || v7.isBlank()) p.setNull(7, Types.DECIMAL);
            else p.setBigDecimal(7, new java.math.BigDecimal(v7));
            String v8 = request.getParameter("shipping_cost");
            if (v8 == null || v8.isBlank()) p.setNull(8, Types.DECIMAL);
            else p.setBigDecimal(8, new java.math.BigDecimal(v8));
            p.setString(9, request.getParameter("payment_terms"));
            String v10 = request.getParameter("valid_until");
            if (v10 == null || v10.isBlank()) p.setNull(10, Types.DATE);
            else p.setDate(10, Date.valueOf(v10));
            p.setString(11, request.getParameter("note"));
            p.setString(12, "제출");
            p.executeUpdate();
            msg = "견적이 저장되었습니다.";
            redirectAfterSave = true;
        }
    } catch (Exception e) {
        err = e.toString();
    } finally {
        close(p, c);
    }
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier 견적 제출</title>
    <link rel="stylesheet" href="style.css">
</head>
<body <% if ("create".equals(pageMode)) { %>onload="generateQuoteId()"<% } %>>
<%@ include file="supplierHeader.jsp" %>

<div class="container">
    <div class="info-box">
        <b>📋 <% if ("edit".equals(pageMode)) { %>견적 수정<% } else { %>견적 제출<% } %></b>
        <% if ("edit".equals(pageMode)) { %>
        작성된 견적을 수정합니다. 변경할 항목을 수정하고 저장하세요.
        <% } else { %>
        RFQ에 대한 견적을 제출합니다. 견적단가, 공급가능수량, 납기일 등을 입력하세요.
        <% } %>
    </div>

    <% if (!msg.equals("")) { %>
    <div class="alert-success">✓ <%= msg %></div>
    <% } %>

    <% if (!err.equals("")) { %>
    <div class="alert-error">✗ <%= err %></div>
    <% } %>

    <div class="form-panel">
        <h3>견적 정보 입력</h3>

        <form method="post">
            <input type="hidden" name="supplier_id" value="<%= supplierId %>">
            <input type="hidden" name="quote_id" value="<%= quoteId %>">
            <input type="hidden" name="form_mode" value="<%= pageMode %>">
            <div class="form-section">
                <div class="form-row">
                    <div class="form-group">
                        <label>Quote ID *</label>
                        <input type="text" id="quoteIdDisplay" value="<%= quoteId %>" disabled style="background: #f0f0f0;">
                    </div>
                    <div class="form-group">
                        <label>RFQ ID *</label>
                        <select name="rfq_id" required <% if ("edit".equals(pageMode)) { %>disabled<% } %>>
                            <option value="">-- RFQ를 선택하세요 --</option>
                            <%
                            Connection c2 = null;
                            PreparedStatement p2 = null;
                            ResultSet r2 = null;
                            try {
                                c2 = getConnection();
                                p2 = c2.prepareStatement(
                                    "SELECT rf.rfq_id, pt.part_name, rf.request_qty, rf.desired_delivery_date " +
                                    "FROM rfq rf " +
                                    "JOIN parts pt ON rf.part_id = pt.part_id " +
                                    "WHERE rf.status = 'RFQ진행' " +
                                    "ORDER BY rf.rfq_id DESC"
                                );
                                r2 = p2.executeQuery();
                                while (r2.next()) {
                                    String currentRfqId = r2.getString("rfq_id");
                                    String isSelected = (rfqId != null && rfqId.equals(currentRfqId)) ? "selected" : "";
                            %>
                            <option value="<%= currentRfqId %>" <%= isSelected %>>
                                <%= currentRfqId %> - <%= r2.getString("part_name") %> (<%= r2.getInt("request_qty") %>EA)
                            </option>
                            <%
                                }
                            } catch (Exception e) {
                            } finally {
                                close(r2, p2, c2);
                            }
                            %>
                        </select>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>공급사</label>
                        <input type="text" value="<%= supplierId %>" disabled style="background: #f0f0f0;">
                    </div>
                    <div class="form-group">
                        <label>견적상태</label>
                        <input type="text" value="제출" disabled style="background: #f0f0f0;">
                    </div>
                </div>
            </div>

            <div class="form-section">
                <h4 style="margin: 0 0 16px; font-size: 14px; font-weight: 600; color: #213247;">가격 및 수량</h4>

                <div class="form-row">
                    <div class="form-group">
                        <label>견적단가 (KRW) *</label>
                        <input type="number" name="quote_price" step="0.01" value="<%= quotePrice %>" required>
                    </div>
                    <div class="form-group">
                        <label>공급가능수량 *</label>
                        <input type="number" name="supply_qty" step="0.01" value="<%= supplyQty %>" required>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>MOQ (최소주문량)</label>
                        <input type="number" name="moq" step="0.01" value="<%= moq %>">
                    </div>
                    <div class="form-group">
                        <label>운송비</label>
                        <input type="number" name="shipping_cost" step="0.01" value="<%= shippingCost %>">
                    </div>
                </div>
            </div>

            <div class="form-section">
                <h4 style="margin: 0 0 16px; font-size: 14px; font-weight: 600; color: #213247;">납기 및 조건</h4>

                <div class="form-row">
                    <div class="form-group">
                        <label>공급가능일 *</label>
                        <input type="date" name="supply_date" value="<%= supplyDate %>" required>
                    </div>
                    <div class="form-group">
                        <label>견적유효기간</label>
                        <input type="date" name="valid_until" value="<%= validUntil %>">
                    </div>
                </div>

                <div class="form-row full">
                    <div class="form-group">
                        <label>결제조건</label>
                        <input type="text" name="payment_terms" placeholder="예: 월말결제, 선금 30%, 후금 70%" value="<%= paymentTerms %>">
                    </div>
                </div>

                <div class="form-row full">
                    <div class="form-group">
                        <label>비고</label>
                        <textarea name="note" placeholder="추가 사항을 입력하세요"><%= note %></textarea>
                    </div>
                </div>
            </div>

            <div class="action-bar right">
                <button type="submit" class="btn-supplier">💾 <% if ("edit".equals(pageMode)) { %>견적 수정<% } else { %>견적 저장<% } %></button>
                <button type="button" class="btn-secondary" onclick="location.href='supplierQuoteList.jsp'">취소</button>
            </div>
        </form>
    </div>
</div>


<% if (redirectAfterSave) { %>
<script>
    alert("<%= msg %>");
    location.href = "supplierQuoteList.jsp";
</script>
<% } %>

</body>
</html>
