<%--
2026-09-08 - Project04 - Buyer PO 발주 화면
파일 위치: Project04/purchaseOrder.jsp
기능: 발주(PO) 작성, Quote 기반 생성, PO 조회
역할: Buyer 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%@ page import="java.sql.*" %>
<%
request.setCharacterEncoding("UTF-8");
String msg="",err="";
String quoteId = request.getParameter("quote_id");
String poId = request.getParameter("po_id");
String pageMode = (poId != null && !poId.isEmpty()) ? "view" : "create";
boolean isReadOnly = false;

// 조회 데이터
String buyerId = "", supplierId = "", partId = "", orderQty = "", unitPrice = "", totalAmount = "";
String requestedDeliveryDate = "", deliveryAddress = "", paymentTerms = "", note = "";
String shipmentFromAddress = "", shipmentToAddress = "";

// DELETE 처리
if ("delete".equals(request.getParameter("action"))) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT COUNT(*) as cnt FROM shipments WHERE po_id = ?");
    p.setString(1, poId);
    r = p.executeQuery();
    if(r.next() && r.getInt("cnt") > 0) {
      err = "❌ 배송중인 발주는 삭제할 수 없습니다.";
    } else {
      r.close();
      p.close();
      p = c.prepareStatement("DELETE FROM purchase_orders WHERE po_id = ?");
      p.setString(1, poId);
      p.executeUpdate();
      response.sendRedirect("buyerPoList.jsp");
      return;
    }
  } catch(Exception e) {
    err = "❌ 삭제 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
}

if("POST".equalsIgnoreCase(request.getMethod())){
  Connection c=null;
  PreparedStatement p=null;
  try{
    c=getConnection();
    // PO Number 자동 생성 (PO + 타임스탐프)
    String generatedPoId = "PO" + System.currentTimeMillis();
    p=c.prepareStatement("INSERT INTO purchase_orders(po_id,buyer_id,supplier_id,quote_id,part_id,order_qty,unit_price,total_amount,requested_delivery_date,delivery_address,payment_terms,note,order_status) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)");
    p.setString(1, generatedPoId);
    p.setString(2,request.getParameter("buyer_id"));
    p.setString(3,request.getParameter("supplier_id"));
    p.setString(4,request.getParameter("quote_id"));
    p.setString(5,request.getParameter("part_id"));
    String v6=request.getParameter("order_qty");
    if(v6==null||v6.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v6));
    String v7=request.getParameter("unit_price");
    if(v7==null||v7.isBlank())p.setNull(7,Types.DECIMAL);else p.setBigDecimal(7,new java.math.BigDecimal(v7));
    String v8=request.getParameter("total_amount");
    if(v8==null||v8.isBlank())p.setNull(8,Types.DECIMAL);else p.setBigDecimal(8,new java.math.BigDecimal(v8));
    String v9=request.getParameter("requested_delivery_date");
    if(v9==null||v9.isBlank())p.setNull(9,Types.DATE);else p.setDate(9,Date.valueOf(v9));
    p.setString(10,request.getParameter("delivery_address"));
    p.setString(11,request.getParameter("payment_terms"));
    p.setString(12,request.getParameter("note"));
    p.setString(13,request.getParameter("order_status"));
    p.executeUpdate();
    msg="PO가 성공적으로 발주되었습니다.";
    response.sendRedirect("buyerPoList.jsp");
    return;
  }catch(Exception e){err=e.toString();}finally{close(p,c);}
}

// Quote 기반 PO 생성 모드: Quote 데이터 로드
if (quoteId != null && !quoteId.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT q.supplier_id, q.quote_price, q.supply_qty, q.supply_date, r.buyer_id, r.part_id FROM quotes q JOIN rfq r ON q.rfq_id = r.rfq_id WHERE q.quote_id = ?");
    p.setString(1, quoteId);
    r = p.executeQuery();
    if(r.next()) {
      supplierId = r.getString(1);
      unitPrice = r.getBigDecimal(2) + "";
      orderQty = r.getInt(3) + "";
      requestedDeliveryDate = r.getDate(4) + "";
      buyerId = r.getString(5);
      partId = r.getString(6);
      totalAmount = (Long.parseLong(unitPrice.split("\\.")[0]) * Long.parseLong(orderQty)) + "";
      isReadOnly = false;
    }
  } catch(Exception e) {
    err = "Quote 조회 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
}

// PO 조회 모드: PO 데이터 로드
if ("view".equals(pageMode)) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT buyer_id, supplier_id, quote_id, part_id, order_qty, unit_price, total_amount, requested_delivery_date, delivery_address, payment_terms, note FROM purchase_orders WHERE po_id = ?");
    p.setString(1, poId);
    r = p.executeQuery();
    if(r.next()) {
      buyerId = r.getString(1);
      supplierId = r.getString(2);
      quoteId = r.getString(3);
      partId = r.getString(4);
      orderQty = r.getInt(5) + "";
      unitPrice = r.getBigDecimal(6) + "";
      totalAmount = r.getBigDecimal(7) + "";
      requestedDeliveryDate = r.getDate(8) + "";
      deliveryAddress = r.getString(9);
      paymentTerms = r.getString(10);
      note = r.getString(11);
      isReadOnly = true;
    }
    r.close(); p.close();

    // shipment이 있으면 그 주소 정보를 로드
    p = c.prepareStatement("SELECT shipment_from_address, shipment_to_address FROM shipments WHERE po_id = ? LIMIT 1");
    p.setString(1, poId);
    r = p.executeQuery();
    if(r.next()) {
      shipmentFromAddress = r.getString(1) != null ? r.getString(1) : "";
      shipmentToAddress = r.getString(2) != null ? r.getString(2) : "";
    }
  } catch(Exception e) {
    err = "PO 조회 실패: " + e.getMessage();
  } finally {
    close(r, p, c);
  }
}
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>PO 발주</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>

  <div class="container">
    <div class="form-panel">
      <h3><%=isReadOnly ? "📋 PO 상세" : "📦 PO 발주 작성"%></h3>

      <%if(!msg.equals("")){%>
      <div class="alert-success">✓ <%=msg%></div>
      <%}%>
      <%if(!err.equals("")){%>
      <div class="alert-error">✗ 오류: <%=err%></div>
      <%}%>

      <div class="info-box" style="<%=isReadOnly ? "background: #eff6ff; border: 1px solid #bfdbfe; color: #1e40af;" : ""%>">
        <b><%=isReadOnly ? "ℹ️ 이미 발주된 PO입니다." : "발주 정보"%></b>
        <%if(!isReadOnly){%>완전한 발주 정보를 입력하세요. 수량과 단가로부터 총금액이 자동 계산됩니다.<%}%>
      </div>

      <form method="post">
        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">기본 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>PO Number (자동 생성)</label>
              <input type="text" name="po_id" value="<%="view".equals(pageMode) ? poId : ""%>" readonly style="background: #f0f4f9; color: #64748b;" placeholder="발주 확정 시 자동으로 번호가 생성됩니다">
              <small style="font-size: 11px; color: #94a3b8; margin-top: 4px;">※ 발주 확정 후 PO 번호가 자동으로 부여됩니다</small>
            </div>
            <div class="form-group">
              <label>발주상태</label>
              <input type="text" name="order_status" value="발주" readonly style="background: #f0f4f9;">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>Buyer ID (구매사)</label>
              <input type="text" name="buyer_id" value="<%=buyerId%>" readonly style="background: #f0f4f9; color: #64748b;">
              <small style="font-size: 11px; color: #94a3b8; margin-top: 4px;">※ 로그인 정보에서 자동 입력</small>
            </div>
            <div class="form-group">
              <label>Supplier ID (공급사)</label>
              <input type="text" name="supplier_id" value="<%=supplierId%>" readonly style="background: #f0f4f9; color: #64748b;">
              <small style="font-size: 11px; color: #94a3b8; margin-top: 4px;">※ 견적에서 자동 입력</small>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>Quote ID (견적번호)</label>
              <input type="text" name="quote_id" value="<%=quoteId%>" readonly style="background: #f0f4f9; color: #64748b;">
              <small style="font-size: 11px; color: #94a3b8; margin-top: 4px;">※ 견적 비교에서 자동으로 전달됨</small>
            </div>
            <div class="form-group">
              <label>Part ID (부품번호)</label>
              <input type="text" name="part_id" value="<%=partId%>" readonly style="background: #f0f4f9; color: #64748b;">
              <small style="font-size: 11px; color: #94a3b8; margin-top: 4px;">※ 견적에서 자동으로 전달됨</small>
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">주문 수량 및 가격</h4>
          <div class="form-row">
            <div class="form-group">
              <label>발주수량 (EA) *</label>
              <input type="number" name="order_qty" value="<%=orderQty%>" <%=isReadOnly ? "readonly" : ""%> required step="1" min="1">
            </div>
            <div class="form-group">
              <label>발주단가 (₩) *</label>
              <input type="number" name="unit_price" value="<%=unitPrice%>" <%=isReadOnly ? "readonly" : ""%> required step="0.01" min="0">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>총금액 (₩) *</label>
              <input type="number" name="total_amount" value="<%=totalAmount%>" <%=isReadOnly ? "readonly" : ""%> required step="0.01" min="0" style="font-weight: 600; background: #f9fafb;">
            </div>
          </div>
        </div>

        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #2c70b5; padding-left: 12px;">납품 정보</h4>
          <div class="form-row">
            <div class="form-group">
              <label>요청납기일 *</label>
              <input type="date" name="requested_delivery_date" value="<%=requestedDeliveryDate%>" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
            <div class="form-group">
              <label>결제조건</label>
              <input type="text" name="payment_terms" value="<%=paymentTerms%>" placeholder="예: 월말결제, 선금 10%" <%=isReadOnly ? "readonly" : ""%>>
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>납품주소</label>
              <input type="text" name="delivery_address" value="<%=deliveryAddress%>" placeholder="배송지 주소" <%=isReadOnly ? "readonly" : ""%>>
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>특이사항 / 메모</label>
              <textarea name="note" placeholder="특별 지시사항이나 추가 정보를 입력하세요." <%=isReadOnly ? "readonly" : ""%>><%=note%></textarea>
            </div>
          </div>
        </div>

        <%if(isReadOnly && !shipmentFromAddress.isEmpty()) {%>
        <div class="form-section">
          <h4 style="margin: 0 0 16px 0; font-size: 14px; font-weight: 600; color: #213247; border-left: 3px solid #10b981; padding-left: 12px;">배송 주소</h4>
          <div class="form-row">
            <div class="form-group">
              <label>출발지 주소 (공급업체)</label>
              <input type="text" value="<%=shipmentFromAddress%>" readonly style="background: #f0f4f9; color: #64748b;">
            </div>
            <div class="form-group">
              <label>도착지 주소 (구매처)</label>
              <input type="text" value="<%=shipmentToAddress%>" readonly style="background: #f0f4f9; color: #64748b;">
            </div>
          </div>
        </div>
        <%}%>

        <div class="action-bar right">
          <%if(isReadOnly) {%>
            <button type="button" class="btn btn-secondary" onclick="location.href='buyerPoList.jsp'">← 돌아가기</button>
            <button type="button" class="btn btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='purchaseOrder.jsp?po_id=<%=poId%>&action=delete'; }">🗑️ 삭제</button>
          <%} else {%>
            <button type="button" class="btn btn-secondary" onclick="location.href='buyerPoList.jsp'">취소</button>
            <button type="submit" class="btn btn-primary">발주 확정</button>
          <%}%>
        </div>
      </form>
    </div>
  </div>

  <style>
    input[readonly], textarea[readonly] { background: #f1f5f9 !important; color: #64748b !important; cursor: not-allowed; }
  </style>

  <script>
    // 수량 × 단가 = 총금액 자동 계산
    const orderQty = document.querySelector('input[name="order_qty"]');
    const unitPrice = document.querySelector('input[name="unit_price"]');
    const totalAmount = document.querySelector('input[name="total_amount"]');

    function calculateTotal() {
      if (orderQty.value && unitPrice.value && !orderQty.readOnly) {
        totalAmount.value = (parseFloat(orderQty.value) * parseFloat(unitPrice.value)).toFixed(0);
      }
    }

    orderQty.addEventListener('change', calculateTotal);
    unitPrice.addEventListener('change', calculateTotal);
  </script>
</body>
</html>