<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%@ page import="java.sql.*, java.time.LocalDate, java.time.format.DateTimeFormatter" %>
<%
  request.setCharacterEncoding("UTF-8");
  String userId = (String) session.getAttribute("id");
  if (userId == null) {
    response.sendRedirect("buyerLogin.jsp");
    return;
  }

  String msg = "", err = "";
  String rfqId = request.getParameter("rfq_id");
  String pageMode = (rfqId != null && !rfqId.isEmpty()) ? "edit" : "create";

  // 조회 데이터
  String partId = request.getParameter("part_id") != null ? request.getParameter("part_id") : "";
  String partName = request.getParameter("part_name") != null ? request.getParameter("part_name") : "";
  String partNumber = request.getParameter("part_number") != null ? request.getParameter("part_number") : "";
  String vehicleType = request.getParameter("vehicle_type") != null ? request.getParameter("vehicle_type") : "내연";
  boolean vehicleTypeFixed = request.getParameter("vehicle_type") != null && !request.getParameter("vehicle_type").isEmpty();
  String requestQty = "", unit = "EA", targetPrice = "";
  String desiredDeliveryDate = "", deliveryLocation = "", requiredSpec = "", quoteDeadline = "";
  String quotePrice = "", supplierName = "";
  boolean hasQuote = false;
  boolean isReadOnly = false;

  // DELETE 처리
  if ("delete".equals(request.getParameter("action"))) {
    Connection c = null;
    PreparedStatement p = null;
    ResultSet r = null;
    try {
      c = getConnection();
      p = c.prepareStatement("SELECT COUNT(*) as cnt FROM quotes WHERE rfq_id = ?");
      p.setString(1, rfqId);
      r = p.executeQuery();
      if(r.next() && r.getInt("cnt") > 0) {
        err = "❌ 견적이 제출된 RFQ는 삭제할 수 없습니다.";
      } else {
        r.close(); p.close();
        p = c.prepareStatement("DELETE FROM rfq WHERE rfq_id = ?");
        p.setString(1, rfqId);
        p.executeUpdate();
        response.sendRedirect("buyerRfqList.jsp");
        return;
      }
    } catch(Exception e) {
      err = "❌ 삭제 실패: " + e.getMessage();
    } finally {
      close(r, p, c);
    }
  }

  if ("POST".equalsIgnoreCase(request.getMethod())) {
    Connection c = null;
    PreparedStatement p = null;
    try {
      c = getConnection();
      if ("create".equals(pageMode)) {
        String newRfqId = "RFQ" + System.currentTimeMillis();
        String partIdParam = request.getParameter("part_id");
        String vehicleTypeParam = vehicleTypeFixed ? vehicleType : (request.getParameter("vehicle_types") != null ? String.join(",", request.getParameterValues("vehicle_types")) : vehicleType);

        p = c.prepareStatement("INSERT INTO rfq(rfq_id, buyer_id, part_id, part_name, part_number, request_qty, unit, target_price, desired_delivery_date, delivery_location, required_spec, quote_deadline, vehicle_type, status) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
        p.setString(1, newRfqId);
        p.setString(2, userId);
        p.setString(3, partIdParam);
        p.setString(4, request.getParameter("part_name"));
        p.setString(5, request.getParameter("part_number"));
        p.setInt(6, Integer.parseInt(request.getParameter("request_qty")));
        p.setString(7, request.getParameter("unit"));
        p.setInt(8, Integer.parseInt(request.getParameter("target_price")));
        p.setString(9, request.getParameter("desired_delivery_date"));
        p.setString(10, request.getParameter("delivery_location"));
        p.setString(11, request.getParameter("required_spec"));
        p.setString(12, request.getParameter("quote_deadline"));
        p.setString(13, vehicleTypeParam);
        p.setString(14, "RFQ진행");
        p.executeUpdate();
        msg = "✅ RFQ가 작성되었습니다. (ID: " + newRfqId + ")";
        response.sendRedirect("buyerRfqList.jsp");
        return;
      } else if ("edit".equals(pageMode)) {
        String vehicleTypeParam = vehicleTypeFixed ? vehicleType : (request.getParameter("vehicle_types") != null ? String.join(",", request.getParameterValues("vehicle_types")) : vehicleType);

        p = c.prepareStatement("UPDATE rfq SET part_name=?, part_number=?, request_qty=?, unit=?, target_price=?, desired_delivery_date=?, delivery_location=?, required_spec=?, quote_deadline=?, vehicle_type=? WHERE rfq_id=?");
        p.setString(1, request.getParameter("part_name"));
        p.setString(2, request.getParameter("part_number"));
        p.setInt(3, Integer.parseInt(request.getParameter("request_qty")));
        p.setString(4, request.getParameter("unit"));
        p.setInt(5, Integer.parseInt(request.getParameter("target_price")));
        p.setString(6, request.getParameter("desired_delivery_date"));
        p.setString(7, request.getParameter("delivery_location"));
        p.setString(8, request.getParameter("required_spec"));
        p.setString(9, request.getParameter("quote_deadline"));
        p.setString(10, vehicleTypeParam);
        p.setString(11, rfqId);
        p.executeUpdate();
        msg = "✅ RFQ가 수정되었습니다.";
        response.sendRedirect("buyerRfqList.jsp");
        return;
      }
    } catch(Exception e) {
      err = "❌ 저장 실패: " + e.getMessage();
    } finally {
      close(p, c);
    }
  }

  // 편집/조회 모드: RFQ 정보 조회
  if ("edit".equals(pageMode)) {
    Connection c = null;
    PreparedStatement p = null;
    ResultSet r = null;
    try {
      c = getConnection();
      p = c.prepareStatement("SELECT part_id, part_name, part_number, request_qty, unit, target_price, desired_delivery_date, delivery_location, required_spec, quote_deadline, vehicle_type FROM rfq WHERE rfq_id = ?");
      p.setString(1, rfqId);
      r = p.executeQuery();
      if(r.next()) {
        partId = r.getString(1);
        partName = r.getString(2);
        partNumber = r.getString(3);
        requestQty = r.getInt(4) + "";
        unit = r.getString(5);
        targetPrice = r.getInt(6) + "";
        desiredDeliveryDate = r.getString(7);
        deliveryLocation = r.getString(8);
        requiredSpec = r.getString(9);
        quoteDeadline = r.getString(10);
        vehicleType = r.getString(11) != null ? r.getString(11) : "내연";
      }
      r.close(); p.close();

      // Quote 정보 조회
      p = c.prepareStatement("SELECT COUNT(*) as cnt FROM quotes WHERE rfq_id = ?");
      p.setString(1, rfqId);
      r = p.executeQuery();
      if(r.next() && r.getInt("cnt") > 0) {
        hasQuote = true;
        isReadOnly = true;
      }
      r.close(); p.close();

      // Quote 상세 정보 조회 (있을 경우 표시)
      if (hasQuote) {
        p = c.prepareStatement("SELECT q.quote_price, s.company_name FROM quotes q JOIN suppliers s ON q.supplier_id = s.supplier_id WHERE q.rfq_id = ? LIMIT 1");
        p.setString(1, rfqId);
        r = p.executeQuery();
        if(r.next()) {
          quotePrice = r.getInt(1) + "";
          supplierName = r.getString(2);
        }
      }
    } catch(Exception e) {
      err = "조회 실패: " + e.getMessage();
    } finally {
      close(r, p, c);
    }
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>RFQ 작성 - Buyer</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1200px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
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
    .form-input:focus { outline: none; border-color: #2c70b5; box-shadow: 0 0 0 3px rgba(44, 112, 181, 0.1); }
    .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
    .form-actions { display: flex; gap: 12px; margin-top: 32px; padding-top: 32px; border-top: 1px solid #e2e8f0; }
    .btn { padding: 11px 24px; border: none; border-radius: 8px; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; }
    .btn-primary { background: #2c70b5; color: white; }
    .btn-primary:hover { background: #1f4a81; }
    .btn-secondary { background: white; color: #475569; border: 1px solid #cbd5e1; }
    .btn-secondary:hover { background: #f1f5f9; }
    .info-box { background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 12px 14px; font-size: 12px; color: #1e40af; margin-bottom: 20px; }
    .form-input:disabled, .form-input[readonly] { background: #f1f5f9 !important; color: #64748b !important; cursor: not-allowed; }
    @media (max-width: 768px) {
      .form-row { grid-template-columns: 1fr; }
      .form-actions { flex-direction: column; }
      .btn { width: 100%; }
    }
  </style>
</head>
<body>
  <%@ include file="buyerHeader.jsp" %>
  <main>
    <div class="page-header">
      <h1 class="page-title"><%="edit".equals(pageMode) ? "📋 RFQ 편집" : "📝 RFQ 작성"%></h1>
    </div>

    <% if (!msg.equals("")) { %><div class="alert alert-success"><%=msg%></div><% } %>
    <% if (!err.equals("")) { %><div class="alert alert-error"><%=err%></div><% } %>

    <div class="form-panel">
      <div class="info-box"><%=isReadOnly ? "ℹ️ Supplier이 견적을 제출했으므로 RFQ를 수정할 수 없습니다." : "ℹ️ 부품 수요 요청(RFQ)을 작성 및 수정합니다."%></div>

      <form method="post">
        <div class="form-section">
          <div class="form-section-title">부품 정보</div>
          <div class="form-row full">
            <div class="form-group">
              <label class="form-label">차량 유형 <% if("create".equals(pageMode)) { %><span style="color: #dc2626;">*</span><% } %></label>
              <% if("create".equals(pageMode)) {
                String[] vTypesArray = vehicleType.split(",");
                java.util.Set<String> selectedVTypes = new java.util.HashSet<>(java.util.Arrays.asList(vTypesArray));
              %>
              <div style="border: 1px solid #cbd5e1; border-radius: 8px; padding: 12px; background: #fafafa;">
                <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px;">
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" name="vehicle_types" value="내연" <%= selectedVTypes.contains("내연") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>내연기관</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" name="vehicle_types" value="HEV" <%= selectedVTypes.contains("HEV") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>HEV</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" name="vehicle_types" value="PHEV" <%= selectedVTypes.contains("PHEV") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>PHEV</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" name="vehicle_types" value="전기" <%= selectedVTypes.contains("전기") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>전기차</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" name="vehicle_types" value="수소" <%= selectedVTypes.contains("수소") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>수소전기차</span>
                  </label>
                </div>
              </div>
              <% } else { %>
              <div style="padding: 10px 12px; background: #f0fdf4; border: 1px solid #cbd5e1; border-radius: 8px; font-weight: 600; color: #0f172a;">
                <% String[] vTypes = vehicleType.split(",");
                   for(String vt : vTypes) { %>
                  <span style="display: inline-block; background: #e0f2fe; color: #0369a1; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 600; margin-right: 6px;"><%= vt %></span>
                <% } %>
              </div>
              <% } %>
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">부품명</label>
              <input type="text" name="part_name" class="form-input" value="<%=partName%>" placeholder="Front Brake Pad" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
            <div class="form-group">
              <label class="form-label">Part Number</label>
              <input type="text" name="part_number" class="form-input" value="<%=partNumber%>" placeholder="BRK-001" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
          </div>
          <div class="form-group">
            <label class="form-label">Part ID</label>
            <input type="text" name="part_id" class="form-input" value="<%=partId%>" placeholder="BRK001" <%=isReadOnly ? "readonly" : ""%> required>
          </div>
        </div>

        <div class="form-section">
          <div class="form-section-title">요청 상세</div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">요청 수량</label>
              <input type="number" name="request_qty" class="form-input" value="<%=requestQty%>" placeholder="500" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
            <div class="form-group">
              <label class="form-label">단위</label>
              <input type="text" name="unit" class="form-input" value="<%=unit%>" placeholder="EA" <%=isReadOnly ? "readonly" : ""%>>
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">목표 단가</label>
              <input type="number" name="target_price" class="form-input" value="<%=targetPrice%>" placeholder="30000" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
            <div class="form-group">
              <label class="form-label">납품 장소</label>
              <input type="text" name="delivery_location" class="form-input" value="<%=deliveryLocation%>" placeholder="울산공장" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
          </div>
        </div>

        <div class="form-section">
          <div class="form-section-title">일정</div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">희망 납기일</label>
              <input type="date" name="desired_delivery_date" class="form-input" value="<%=desiredDeliveryDate%>" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
            <div class="form-group">
              <label class="form-label">견적 마감일</label>
              <input type="date" name="quote_deadline" class="form-input" value="<%=quoteDeadline%>" <%=isReadOnly ? "readonly" : ""%> required>
            </div>
          </div>
        </div>

        <div class="form-section">
          <div class="form-section-title">추가 요구사항</div>
          <div class="form-group">
            <label class="form-label">요구 사양</label>
            <input type="text" name="required_spec" class="form-input" value="<%=requiredSpec%>" placeholder="고성능, 방수 등" <%=isReadOnly ? "readonly" : ""%>>
          </div>
        </div>

        <%if (hasQuote && !quotePrice.isEmpty()) {%>
        <div class="form-section" style="background: #e8f8f1; border: 1px solid #a7f3d0; border-radius: 8px; padding: 16px; margin: 20px 0;">
          <div class="form-section-title" style="border-bottom: 1px solid #a7f3d0; margin-bottom: 16px;">✅ Supplier 견적 (읽기전용)</div>
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">공급업체명</label>
              <input type="text" class="form-input" value="<%=supplierName%>" readonly style="background: #f1f5f9; color: #94a3b8;">
            </div>
            <div class="form-group">
              <label class="form-label">견적 단가</label>
              <input type="text" class="form-input" value="<%=quotePrice%> 원" readonly style="background: #f1f5f9; color: #94a3b8;">
            </div>
          </div>
        </div>
        <%}%>

        <div class="form-actions">
          <%if ("create".equals(pageMode)) {%>
            <button type="submit" class="btn btn-primary">💾 RFQ 작성</button>
            <button type="button" class="btn btn-secondary" onclick="location.href='buyerRfqList.jsp'">취소</button>
          <%} else if (isReadOnly) {%>
            <button type="button" class="btn btn-secondary" onclick="location.href='buyerRfqList.jsp'">← 돌아가기</button>
          <%} else {%>
            <button type="submit" class="btn btn-primary">💾 수정 저장</button>
            <button type="button" class="btn btn-secondary" onclick="location.href='buyerRfqList.jsp'">취소</button>
            <button type="button" class="btn btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='rfq.jsp?rfq_id=<%=rfqId%>&action=delete'; }">🗑️ 삭제</button>
          <%}%>
        </div>
      </form>
    </div>
  </main>
</body>
</html>
