<%--
2026-09-22 - Project04 - Supplier 출하 현황 상세
파일 위치: Project04/shipmentDetail.jsp
기능: 출하 현황 상세 조회 (읽기 전용)
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%@ page import="java.net.HttpURLConnection" %>
<%@ page import="java.net.URL" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.io.BufferedReader" %>
<%@ page import="java.io.InputStreamReader" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%
request.setCharacterEncoding("UTF-8");

// ──── Naver API 인증 정보 ────
final String NAVER_CLIENT_ID     = envGet("NAVER_CLIENT_ID");
final String NAVER_MAP_CLIENT_ID = envGet("NAVER_MAP_CLIENT_ID");
final String NAVER_CLIENT_SECRET = envGet("NAVER_CLIENT_SECRET");

// ──── DeliveryAPI 인증 정보 ────
final String DELIVERY_API_KEY    = envGet("DELIVERY_API_KEY");
final String DELIVERY_API_SECRET = envGet("DELIVERY_API_SECRET");

// ──── API 프록시 처리 ────
String apiAction = request.getParameter("apiAction");

// ──── Directions API 프록시 처리 ────
if ("directions".equals(apiAction)) {
    response.setContentType("application/json; charset=UTF-8");
    String start = request.getParameter("start");
    String goal = request.getParameter("goal");

    if (start == null || goal == null || start.trim().isEmpty() || goal.trim().isEmpty()) {
        response.setStatus(400);
        out.print("{\"error\":true,\"message\":\"start/goal 파라미터가 필요합니다.\"}");
        return;
    }

    HttpURLConnection conn = null;
    BufferedReader reader = null;
    try {
        String endpoint = "https://maps.apigw.ntruss.com/map-direction-15/v1/driving";
        String query = "start=" + start + "&goal=" + goal + "&option=trafast";
        URL url = new URL(endpoint + "?" + query);
        conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");
        conn.setRequestProperty("x-ncp-apigw-api-key-id", NAVER_CLIENT_ID);
        conn.setRequestProperty("x-ncp-apigw-api-key", NAVER_CLIENT_SECRET);
        conn.setRequestProperty("Accept", "application/json");

        int status = conn.getResponseCode();
        response.setStatus(status);
        reader = new BufferedReader(new InputStreamReader(
            status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream(),
            StandardCharsets.UTF_8));
        StringBuilder body = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) body.append(line);
        out.print(body.toString());
        return;
    } catch (Exception e) {
        response.setStatus(500);
        out.print("{\"error\":true,\"message\":\"" + e.getMessage().replace("\"","\\\"") + "\"}");
        return;
    } finally {
        try { if (reader != null) reader.close(); } catch(Exception e) {}
        try { if (conn != null) conn.disconnect(); } catch(Exception e) {}
    }
}

// ──── 택배 조회 프록시 처리 ────
if ("tracking".equals(apiAction)) {
    response.setContentType("application/json; charset=UTF-8");
    String trackingNo = request.getParameter("trackingNo");
    String courierCode = request.getParameter("courierCode");

    if (trackingNo == null || trackingNo.trim().isEmpty()) {
        response.setStatus(400);
        out.print("{\"error\":true,\"message\":\"송장번호가 필요합니다.\"}");
        return;
    }
    if (courierCode == null || courierCode.trim().isEmpty()) courierCode = "lotte";

    HttpURLConnection conn = null;
    BufferedReader reader  = null;
    java.io.OutputStream os = null;
    try {
        String endpoint = "https://api.deliveryapi.co.kr/tracking/trace";
        URL url = new URL(endpoint);
        conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");

        // Basic Auth 헤더 생성 (RFC 7617)
        String auth = DELIVERY_API_KEY + ":" + DELIVERY_API_SECRET;
        String encodedAuth = Base64.getEncoder().encodeToString(auth.getBytes(StandardCharsets.UTF_8));
        conn.setRequestProperty("Authorization", "Basic " + encodedAuth);

        conn.setDoOutput(true);
        conn.setConnectTimeout(10000);
        conn.setReadTimeout(10000);

        String jsonPayload = "{\"items\":[{\"courierCode\":\"" + courierCode + "\",\"trackingNumber\":\"" + trackingNo + "\"}]}";
        os = conn.getOutputStream();
        os.write(jsonPayload.getBytes(StandardCharsets.UTF_8));
        os.flush();

        int status = conn.getResponseCode();
        reader = new BufferedReader(new InputStreamReader(
            status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream(),
            StandardCharsets.UTF_8));
        StringBuilder body = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) body.append(line);

        response.setStatus(status);
        out.print(body.toString());
        return;
    } catch (Exception e) {
        response.setStatus(500);
        out.print("{\"error\":true,\"message\":\"" + e.getMessage() + "\"}");
        return;
    } finally {
        try { if (os != null) os.close(); } catch(Exception e) {}
        try { if (reader != null) reader.close(); } catch(Exception e) {}
        try { if (conn != null) conn.disconnect(); } catch(Exception e) {}
    }
}

// ──── 지오코딩 프록시 처리 ────
if ("geocode".equals(apiAction)) {
    response.setContentType("application/json; charset=UTF-8");
    String query = request.getParameter("query");
    if (query == null || query.trim().isEmpty()) {
        response.setStatus(400);
        out.print("{\"error\":true,\"message\":\"주소가 필요합니다.\"}");
        return;
    }

    HttpURLConnection conn = null;
    BufferedReader reader = null;
    try {
        URL url = new URL("http://openapi.naver.com/v1/map/geocode?query=" + java.net.URLEncoder.encode(query, "UTF-8"));
        conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");
        conn.setRequestProperty("X-NCP-APIGW-API-KEY-ID", NAVER_CLIENT_ID);
        conn.setRequestProperty("X-NCP-APIGW-API-KEY", NAVER_CLIENT_SECRET);
        conn.setConnectTimeout(10000);
        conn.setReadTimeout(10000);

        int status = conn.getResponseCode();
        response.setStatus(status);
        reader = new BufferedReader(new InputStreamReader(
            status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream(),
            StandardCharsets.UTF_8));
        StringBuilder body = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) body.append(line);
        out.print(body.toString());
        return;
    } catch (Exception e) {
        response.setStatus(500);
        out.print("{\"error\":true,\"message\":\"지오코딩 조회 중 오류가 발생했습니다.\"}");
        return;
    } finally {
        try { if (reader != null) reader.close(); } catch(Exception e) {}
        try { if (conn != null) conn.disconnect(); } catch(Exception e) {}
    }
}

String supplierId = (String) session.getAttribute("id");
String shipmentId = request.getParameter("shipment_id");
String poId = "", shipmentQty = "", shipmentDate = "", carrier = "", trackingNo = "";
String eta = "", shipmentStatus = "", partName = "", buyerName = "", supplierAddress = "", buyerAddress = "";
String shipmentFromAddress = "", shipmentToAddress = "";

if(shipmentId == null || shipmentId.isEmpty()) {
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>출하 조회</title></head>
<body><p>출하 정보를 찾을 수 없습니다.</p></body>
</html>
<%
return;
}

Connection c = null;
PreparedStatement p = null;
ResultSet r = null;
try {
  c = getConnection();
  p = c.prepareStatement("SELECT s.po_id, s.shipment_qty, s.shipment_date, s.carrier, s.tracking_no, s.eta, s.shipment_status, pt.part_name, b.company_name, sup.address, b.address, s.shipment_from_address, s.shipment_to_address FROM shipments s JOIN purchase_orders po ON s.po_id = po.po_id JOIN parts pt ON po.part_id = pt.part_id JOIN buyers b ON po.buyer_id = b.buyer_id JOIN suppliers sup ON po.supplier_id = sup.supplier_id WHERE s.shipment_id = ? AND po.supplier_id = ?");
  p.setString(1, shipmentId);
  p.setString(2, supplierId);
  r = p.executeQuery();
  if(r.next()) {
    poId = r.getString(1) != null ? r.getString(1) : "";
    shipmentQty = r.getObject(2) != null ? String.format("%,d", r.getLong(2)) : "";
    shipmentDate = r.getObject(3) != null ? r.getObject(3).toString() : "";
    carrier = r.getString(4) != null ? r.getString(4) : "";
    trackingNo = r.getString(5) != null ? r.getString(5) : "";
    eta = r.getObject(6) != null ? r.getObject(6).toString() : "";
    shipmentStatus = r.getString(7) != null ? r.getString(7) : "";
    partName = r.getString(8) != null ? r.getString(8) : "";
    buyerName = r.getString(9) != null ? r.getString(9) : "";
    supplierAddress = r.getString(10) != null ? r.getString(10) : "";
    buyerAddress = r.getString(11) != null ? r.getString(11) : "";
    shipmentFromAddress = r.getString(12) != null ? r.getString(12) : supplierAddress;
    shipmentToAddress = r.getString(13) != null ? r.getString(13) : buyerAddress;
  }
  r.close(); p.close();
} catch(Exception e) {
  System.out.println("출하 조회 오류: " + e.toString());
} finally {
  close(r, p, c);
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= shipmentId %> - 출하 상세</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1000px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 24px; font-weight: 800; color: #0f172a; }
    .breadcrumb { font-size: 12px; color: #64748b; margin-top: 8px; }
    .breadcrumb a { color: #357b66; text-decoration: none; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 28px; margin-bottom: 32px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-title { font-size: 14px; font-weight: 700; color: #ffffff; background: #357b66; margin: -28px -28px 20px -28px; padding: 14px 28px; border-radius: 10px 10px 0 0; }
    .info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
    .info-row { display: flex; flex-direction: column; margin-bottom: 18px; padding-bottom: 12px; border-bottom: 1px solid #f1f5f9; }
    .info-row:last-child { border-bottom: none; }
    .info-label { font-size: 12px; font-weight: 600; color: #64748b; margin-bottom: 4px; }
    .info-value { font-size: 14px; color: #1e293b; font-weight: 500; }
    .status-badge { display: inline-block; background: #f0fdf4; color: #166534; padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: 600; }
    .action-btn { padding: 10px 16px; background: #357b66; color: white; border: none; border-radius: 6px; cursor: pointer; font-size: 12px; text-decoration: none; display: inline-block; margin-right: 8px; margin-top: 20px; }
    .action-btn:hover { background: #2d6952; }
    .tracking-info { margin-top: 15px; padding: 15px; background: white; border: 1px solid #ddd; border-radius: 6px; }
    .tracking-table { width: 100%; margin-top: 10px; border-collapse: collapse; font-size: 13px; }
    .tracking-table th, .tracking-table td { padding: 10px; text-align: left; border-bottom: 1px solid #eee; }
    .tracking-table th { background: #f0f4f9; font-weight: bold; color: #357b66; }
    .tracking-table tr:hover { background: #fafbfc; }
    .tracking-btn { padding: 10px 20px; background: #357b66; color: white; border: none; border-radius: 4px; cursor: pointer; margin-top: 10px; }
    .tracking-btn:hover { background: #2d6952; }
    .status-badge-delivered { background: #d1fae5; color: #065f46; }
    .status-badge-transit { background: #bfdbfe; color: #1e40af; }
    .status-badge-return { background: #fee2e2; color: #b91c1c; }

    /* 펄스 애니메이션 */
    @keyframes pulse {
      0% {
        transform: scale(1);
        opacity: 0.8;
      }
      50% {
        opacity: 0.4;
      }
      100% {
        transform: scale(1.3);
        opacity: 0;
      }
    }

    .pulse-marker {
      position: absolute;
      border-radius: 50%;
      background: #dc2626;
      border: 2px solid #dc2626;
      animation: pulse 1.5s ease-out infinite;
      pointer-events: none;
    }
  </style>
  <!-- Naver Maps API -->
  <script type="text/javascript" src="//oapi.map.naver.com/openapi/v3/maps.js?ncpKeyId=<%= NAVER_MAP_CLIENT_ID %>"></script>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div class="breadcrumb">
        <a href="<%= "history".equals(request.getParameter("from")) ? "supplierHistory.jsp" : "supplierShipmentList.jsp" %>"><%= "history".equals(request.getParameter("from")) ? "거래이력" : "출하 현황" %></a> / <%= shipmentId %>
      </div>
      <h1 class="page-title"><%= shipmentId %> - 출하 상세</h1>
    </div>

    <!-- 기본 정보 -->
    <div class="panel">
      <div class="panel-title">📋 기본 정보</div>
      <div class="info-grid">
        <div>
          <div class="info-row">
            <div class="info-label">출하 ID</div>
            <div class="info-value"><strong><%= shipmentId %></strong></div>
          </div>
          <div class="info-row">
            <div class="info-label">PO ID</div>
            <div class="info-value"><%= poId %></div>
          </div>
          <div class="info-row">
            <div class="info-label">부품명</div>
            <div class="info-value"><%= partName %></div>
          </div>
        </div>
        <div>
          <div class="info-row">
            <div class="info-label">출하 상태</div>
            <div class="info-value"><span class="status-badge"><%= shipmentStatus %></span></div>
          </div>
          <div class="info-row">
            <div class="info-label">발주처</div>
            <div class="info-value"><%= buyerName %></div>
          </div>
        </div>
      </div>
    </div>

    <!-- 출하 정보 -->
    <div class="panel">
      <div class="panel-title">📦 출하 정보</div>
      <div class="info-grid">
        <div>
          <div class="info-row">
            <div class="info-label">출하 수량</div>
            <div class="info-value"><strong><%= shipmentQty %> EA</strong></div>
          </div>
          <div class="info-row">
            <div class="info-label">출하일</div>
            <div class="info-value"><%= shipmentDate.isEmpty() ? "-" : shipmentDate %></div>
          </div>
          <div class="info-row">
            <div class="info-label">송장번호</div>
            <div class="info-value"><%= trackingNo.isEmpty() ? "-" : trackingNo %></div>
          </div>
        </div>
        <div>
          <div class="info-row">
            <div class="info-label">운송사</div>
            <div class="info-value">
              <%
                String carrierDisplay = "-";
                if (!carrier.isEmpty()) {
                  switch(carrier.toLowerCase()) {
                    case "lotte": carrierDisplay = "롯데택배"; break;
                    case "cj": carrierDisplay = "CJ대한통운"; break;
                    case "hanjin": carrierDisplay = "한진택배"; break;
                    case "gs": carrierDisplay = "GS택배"; break;
                    case "epost": carrierDisplay = "우체국"; break;
                    case "dhl": carrierDisplay = "DHL"; break;
                    case "fedex": carrierDisplay = "페덱스"; break;
                    case "ups": carrierDisplay = "UPS"; break;
                    default: carrierDisplay = carrier;
                  }
                }
              %>
              <%= carrierDisplay %>
            </div>
          </div>
          <div class="info-row">
            <div class="info-label">예상 도착일</div>
            <div class="info-value"><%= eta.isEmpty() ? "-" : eta %></div>
          </div>
        </div>
      </div>
    </div>

    <!-- 배송 현황 조회 -->
    <div class="panel">
      <div class="panel-title">📦 배송 현황 조회</div>
      <div style="background: #f9f9f9; padding: 16px; border-radius: 8px;">
        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
          <div>
            <label style="display: block; margin-bottom: 6px; font-weight: bold; font-size: 13px;">송장번호</label>
            <input type="text" id="trackingNoInput" placeholder="송장번호 입력" value="<%= trackingNo %>" style="width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px;">
          </div>
          <div>
            <label style="display: block; margin-bottom: 6px; font-weight: bold; font-size: 13px;">택배사</label>
            <div style="display: flex; gap: 8px;">
              <select id="courierSelect" style="flex: 1; padding: 8px; border: 1px solid #ccc; border-radius: 4px;">
                <option value="" <%= "".equals(carrier) || carrier == null || carrier.isEmpty() ? "selected" : "" %>>직접 입력</option>
                <option value="lotte" <%= "lotte".equals(carrier) ? "selected" : "" %>>롯데택배</option>
                <option value="cj" <%= "cj".equals(carrier) ? "selected" : "" %>>CJ대한통운</option>
                <option value="hanjin" <%= "hanjin".equals(carrier) ? "selected" : "" %>>한진택배</option>
                <option value="gs" <%= "gs".equals(carrier) ? "selected" : "" %>>GS택배</option>
                <option value="epost" <%= "epost".equals(carrier) ? "selected" : "" %>>우체국</option>
                <option value="dhl" <%= "dhl".equals(carrier) ? "selected" : "" %>>DHL</option>
                <option value="fedex" <%= "fedex".equals(carrier) ? "selected" : "" %>>페덱스</option>
                <option value="ups" <%= "ups".equals(carrier) ? "selected" : "" %>>UPS</option>
              </select>
              <input type="text" id="courierInputOther" placeholder="기타 택배사" style="flex: 1; padding: 8px; border: 1px solid #ccc; border-radius: 4px; display: none;">
            </div>
          </div>
        </div>
        <div style="display: flex; gap: 10px;">
          <button type="button" class="tracking-btn" onclick="trackingShipment()">📍 배송 현황 조회</button>
          <button type="button" class="tracking-btn" style="background: #9c27b0;" onclick="testTrackingDummy()">🧪 더미 테스트</button>
        </div>
        <div id="trackingInfo" class="tracking-info" style="display: none;">
          <h4 style="margin-top: 0; color: #357b66;">배송 추적 정보</h4>
          <table class="tracking-table">
            <thead>
              <tr>
                <th>상태</th>
                <th>시간</th>
                <th>위치</th>
                <th>메모</th>
              </tr>
            </thead>
            <tbody id="trackingBody"></tbody>
          </table>
          <!-- 배송 경로 지도 -->
          <div id="trackingMap" style="position: relative; width: 100%; height: 400px; margin-top: 16px; border-radius: 6px; border: 1px solid #ccc; display: none;">
            <!-- 범례 -->
            <div style="position: absolute; top: 12px; right: 12px; background: white; border: 1px solid #ddd; border-radius: 6px; padding: 12px; z-index: 100; box-shadow: 0 2px 8px rgba(0,0,0,0.1); font-size: 12px;">
              <div style="font-weight: bold; margin-bottom: 8px; border-bottom: 1px solid #eee; padding-bottom: 6px;">범례</div>

              <div style="display: flex; align-items: center; margin-bottom: 8px; gap: 8px;">
                <div style="width: 20px; height: 3px; background: #10b981;"></div>
                <span>배송완료</span>
              </div>

              <div style="display: flex; align-items: center; margin-bottom: 8px; gap: 8px;">
                <div style="width: 20px; height: 3px; background: #2c70b5;"></div>
                <span>배송중</span>
              </div>

              <div style="display: flex; align-items: center; margin-bottom: 8px; gap: 8px;">
                <svg width="16" height="16" viewBox="0 0 16 16" style="flex-shrink: 0;">
                  <circle cx="8" cy="8" r="7" fill="#10b981" stroke="#059669" stroke-width="1"/>
                  <path d="M6 8l2 2 4-4" stroke="white" stroke-width="1.5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
                </svg>
                <span>배송완료 지점</span>
              </div>

              <div style="display: flex; align-items: center; margin-bottom: 8px; gap: 8px;">
                <svg width="16" height="16" viewBox="0 0 16 16" style="flex-shrink: 0;">
                  <path d="M8 2c-2.76 0-5 2.24-5 5 0 3 5 8 5 8s5-5 5-8c0-2.76-2.24-5-5-5z" fill="#2c70b5" stroke="#1e40af" stroke-width="0.5"/>
                  <circle cx="8" cy="7" r="2" fill="white"/>
                </svg>
                <span>배송중 지점</span>
              </div>

              <div style="display: flex; align-items: center; gap: 8px;">
                <svg width="16" height="16" viewBox="0 0 16 16" style="flex-shrink: 0;">
                  <circle cx="8" cy="8" r="6" fill="#dc2626" opacity="0.3"/>
                  <circle cx="8" cy="8" r="4" fill="#dc2626"/>
                  <circle cx="8" cy="8" r="4" fill="none" stroke="#dc2626" stroke-width="1" opacity="0.3">
                    <animate attributeName="r" from="4" to="6" dur="1.5s" repeatCount="indefinite" />
                    <animate attributeName="opacity" from="0.6" to="0" dur="1.5s" repeatCount="indefinite" />
                  </circle>
                </svg>
                <span>현재위치</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 액션 버튼 -->
    <div style="text-align: center;">
      <a href="<%= "history".equals(request.getParameter("from")) ? "supplierHistory.jsp" : "supplierShipmentList.jsp" %>" class="action-btn">목록으로</a>
    </div>
  </main>

  <script>
    // 택배사 "직접 입력" 선택 시 입력칸 표시
    document.getElementById('courierSelect').addEventListener('change', function() {
        var inputOther = document.getElementById('courierInputOther');
        if (this.value === '') {
            inputOther.style.display = 'block';
            inputOther.focus();
        } else {
            inputOther.style.display = 'none';
            inputOther.value = '';
        }
    });

    // 배송 현황 조회
    function trackingShipment() {
        var trackingNo = document.getElementById('trackingNoInput').value;
        var courierSelect = document.getElementById('courierSelect').value;
        var courierCode = courierSelect || document.getElementById('courierInputOther').value;

        console.log('송장번호:', trackingNo);
        console.log('택배사:', courierCode);

        if (!trackingNo || trackingNo.trim() === '') {
            alert('송장번호를 입력해주세요.');
            return;
        }

        if (!courierCode || courierCode.trim() === '') {
            alert('택배사를 선택하거나 입력해주세요.');
            return;
        }

        var url = '/Project04/shipmentDetail.jsp?apiAction=tracking&trackingNo=' + encodeURIComponent(trackingNo) + '&courierCode=' + encodeURIComponent(courierCode) + '&shipment_id=<%= shipmentId %>';
        console.log('요청 URL:', url);

        fetch(url)
            .then(response => {
                console.log('응답 상태:', response.status);
                if (response.status === 404) {
                    return response.text().then(() => {
                        throw new Error('유효하지 않은 송장번호이거나 택배사명입니다.');
                    });
                }
                if (!response.ok) {
                    throw new Error(`조회 실패 (상태: ${response.status})`);
                }
                return response.text();
            })
            .then(text => {
                try {
                    const data = JSON.parse(text);
                    console.log('응답 데이터:', data);
                    displayTrackingInfo(data, trackingNo);
                } catch (e) {
                    console.error('JSON 파싱 오류:', e);
                    throw new Error('배송 정보 처리 중 오류가 발생했습니다.');
                }
            })
            .catch(error => {
                console.error('배송 조회 오류:', error.message);
                var trackingBody = document.getElementById('trackingBody');
                if (trackingBody) {
                    trackingBody.innerHTML = '<tr><td colspan="4" style="text-align: center; color: #dc2626; padding: 20px; background: #fee2e2; border-radius: 6px;">❌ ' + error.message + '</td></tr>';
                    document.getElementById('trackingInfo').style.display = 'block';
                }

                // 에러가 나도 지도는 기본 상태로 표시
                showEmptyMap();
            });
    }

    function displayTrackingInfo(data, trackingNo) {
        if (data.error) {
            alert('배송 정보를 찾을 수 없습니다: ' + (data.message || '알 수 없는 오류'));
            return;
        }

        var tbody = document.getElementById('trackingBody');
        tbody.innerHTML = '';

        var hasData = false;
        var events = null;

        // data.data[0].events 배열에 배송 이력이 있음
        if (data.data && data.data.length > 0 && data.data[0].events) {
            events = data.data[0].events;
            data.data[0].events.forEach(function(event) {
                var statusClass = '';
                if (event.status === 'delivered') statusClass = 'status-badge-delivered';
                else if (event.status === 'transit') statusClass = 'status-badge-transit';
                else if (event.status === 'returned') statusClass = 'status-badge-return';

                var row = document.createElement('tr');
                row.innerHTML = '<td><span class="status-badge ' + statusClass + '">' + (event.statusText || event.status) + '</span></td>'
                    + '<td>' + (event.time || '-') + '</td>'
                    + '<td>' + (event.location || '-') + '</td>'
                    + '<td>' + (event.description || '-') + '</td>';
                tbody.appendChild(row);
                hasData = true;
            });
        } else {
            tbody.innerHTML = '<tr><td colspan="4" style="text-align: center; color: #999;">조회 결과가 없습니다.</td></tr>';
        }

        if (hasData && events) {
            // 배송 경로를 지도에 표시
            var currentLoc = data.currentLocation || null;
            displayTrackingMap(events, currentLoc);
        }

        document.getElementById('trackingInfo').style.display = 'block';
    }

    // 현재 위치 좌표 (오버라이드 가능)
    var currentLocationOverride = null;

    // Naver Maps에 배송 경로 표시
    function displayTrackingMap(events, currentLocation) {
        if (!events || events.length === 0) return;

        var mapContainer = document.getElementById('trackingMap');
        mapContainer.style.display = 'block';

        var locations = [];
        var processedCount = 0;

        // 현재 위치 저장
        currentLocationOverride = currentLocation || null;

        // 모든 이벤트의 위치를 처리 (좌표가 있으면 지오코딩 스킵)
        events.forEach(function(event, index) {
            if (event.latitude && event.longitude) {
                // 좌표가 이미 있으면 바로 사용
                locations.push({lat: event.latitude, lng: event.longitude, location: event.location, time: event.time, status: event.status});
                processedCount++;
            } else if (event.location) {
                // 좌표가 없으면 지오코딩
                geocodeLocation(event.location, function(lat, lng) {
                    locations.push({lat: lat, lng: lng, location: event.location, time: event.time, status: event.status});
                    processedCount++;

                    if (processedCount === events.length) {
                        initializeMap(locations, currentLocationOverride);
                    }
                });
                return;
            } else {
                processedCount++;
            }

            // 모든 처리가 완료되면 지도 표시
            if (processedCount === events.length) {
                initializeMap(locations, currentLocationOverride);
            }
        });
    }

    // Naver 지오코딩 API로 주소를 좌표로 변환
    function geocodeLocation(address, callback) {
        var encodedAddress = encodeURIComponent(address);
        var url = '/Project04/shipmentDetail.jsp?apiAction=geocode&query=' + encodedAddress;

        fetch(url, {
            method: 'GET'
        })
        .then(response => response.json())
        .then(data => {
            if (data.addresses && data.addresses.length > 0) {
                var result = data.addresses[0];
                callback(parseFloat(result.y), parseFloat(result.x));
            } else {
                callback(37.5665, 126.9780);
            }
        })
        .catch(error => {
            console.error('지오코딩 오류:', error);
            callback(37.5665, 126.9780);
        });
    }

    // Naver Maps 초기화 및 마커 표시
    function initializeMap(locations, currentLocation) {
        if (locations.length === 0) {
            locations = [{lat: 37.5665, lng: 126.9780}];
        }

        var mapContainer = document.getElementById('trackingMap');

        // 현재 위치 결정
        var centerLocation = currentLocation || locations[locations.length - 1];
        var mapOptions = {
            center: new naver.maps.LatLng(centerLocation.lat, centerLocation.lng),
            zoom: 12
        };

        var map = new naver.maps.Map(mapContainer, mapOptions);

        // 마지막 "배송완료" 지점까지의 위치 찾기
        var lastCompletedIndex = -1;
        locations.forEach(function(loc, index) {
            if (loc.status && loc.status.includes('배송완료')) {
                lastCompletedIndex = index;
            }
        });

        // Directions API로 도로 경로 표시
        if (locations.length > 1) {
            // 완료된 경로 (초록색)
            if (lastCompletedIndex >= 0 && lastCompletedIndex > 0) {
                for (var i = 0; i < lastCompletedIndex; i++) {
                    var start = locations[i].lng + ',' + locations[i].lat;
                    var goal = locations[i + 1].lng + ',' + locations[i + 1].lat;
                    getDirectionsAndDraw(map, start, goal, '#10b981', 0.8);
                }
            }

            // 진행 중/예정 경로 (파란색)
            if (lastCompletedIndex < locations.length - 1) {
                var startIdx = lastCompletedIndex >= 0 ? lastCompletedIndex : 0;
                for (var i = startIdx; i < locations.length - 1; i++) {
                    var start = locations[i].lng + ',' + locations[i].lat;
                    var goal = locations[i + 1].lng + ',' + locations[i + 1].lat;
                    getDirectionsAndDraw(map, start, goal, '#2c70b5', 0.7);
                }
            }
        }

        // 마커 표시 (배송완료 지점만, 초록색)
        locations.forEach(function(loc, index) {
            var title = loc.location + ' (' + loc.time + ')';
            var isCompleted = loc.status && loc.status.includes('배송완료');

            // 배송완료: 초록 원 + 체크 표시
            if (isCompleted) {
                var checkIcon = {
                    content: '<svg width="25" height="25" viewBox="0 0 50 50">' +
                        '<circle cx="25" cy="25" r="22" fill="#10b981" stroke="#059669" stroke-width="2"/>' +
                        '<path d="M15 25 L22 32 L35 18" stroke="white" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>' +
                        '</svg>',
                    anchor: [12.5, 12.5]
                };

                var marker = new naver.maps.Marker({
                    position: new naver.maps.LatLng(loc.lat, loc.lng),
                    map: map,
                    icon: checkIcon,
                    title: title,
                    zIndex: 100
                });
            } else {
                // 배송중/예정: 마커만
                var marker = new naver.maps.Marker({
                    position: new naver.maps.LatLng(loc.lat, loc.lng),
                    map: map,
                    title: title,
                    zIndex: 100
                });
            }
        });

        // 현재 위치 표시 (펄스 마커)
        if (currentLocation) {
            var pulseIcon = {
                content: '<svg width="50" height="50" viewBox="0 0 50 50">' +
                    '<circle cx="25" cy="25" r="5" fill="#dc2626"/>' +
                    '<circle cx="25" cy="25" r="8" fill="none" stroke="#dc2626" stroke-width="2">' +
                    '<animate attributeName="r" values="8;20;8" dur="1.5s" repeatCount="indefinite"/>' +
                    '<animate attributeName="opacity" values="1;0;1" dur="1.5s" repeatCount="indefinite"/>' +
                    '</circle>' +
                    '</svg>',
                anchor: [25, 25]
            };

            var pulseMarker = new naver.maps.Marker({
                position: new naver.maps.LatLng(currentLocation.lat, currentLocation.lng),
                map: map,
                icon: pulseIcon,
                title: '📍 현재 위치',
                zIndex: 1000
            });
        }
    }

    function getDirectionsAndDraw(map, start, goal, color, opacity) {
        var url = '/Project04/shipmentDetail.jsp?apiAction=directions&start=' + encodeURIComponent(start) + '&goal=' + encodeURIComponent(goal);

        fetch(url)
            .then(response => response.json())
            .then(data => {
                if (data.route && data.route.trafast && data.route.trafast[0]) {
                    var path = data.route.trafast[0].path;
                    var polylinePath = path.map(coord => new naver.maps.LatLng(coord[1], coord[0]));

                    var polyline = new naver.maps.Polyline({
                        path: polylinePath,
                        map: map,
                        strokeColor: color,
                        strokeWeight: 4,
                        strokeOpacity: opacity
                    });
                }
            })
            .catch(error => {
                console.error('Directions API 오류:', error);
            });
    }

    // 에러 발생 시 빈 지도만 표시
    function showEmptyMap() {
        var mapContainer = document.getElementById('trackingMap');
        if (!mapContainer) return;

        mapContainer.style.display = 'block';
        document.getElementById('trackingInfo').style.display = 'block';

        // 서울 중심 위치
        var mapOptions = {
            center: new naver.maps.LatLng(37.5665, 126.9780),
            zoom: 10
        };

        var map = new naver.maps.Map(mapContainer, mapOptions);

        // 기본 마커 표시
        var marker = new naver.maps.Marker({
            position: new naver.maps.LatLng(37.5665, 126.9780),
            map: map,
            title: '배송 정보를 조회해주세요'
        });
    }

    // 테스트용 더미 데이터 (좌표 포함)
    function testTrackingDummy() {
        var dummyData = {
            data: [{
                events: [
                    {
                        status: '배송완료',
                        statusText: '배송완료',
                        time: '2026-09-30 10:15:00',
                        location: '경기도 성남시 분당구',
                        locationName: '경기도 성남시 분당구',
                        description: '배송 출발',
                        latitude: 37.3391,
                        longitude: 127.1145
                    },
                    {
                        status: '배송완료',
                        statusText: '배송완료',
                        time: '2026-09-30 14:30:00',
                        location: '서울시 송파구',
                        locationName: '서울시 송파구',
                        description: '배송 진행 중',
                        latitude: 37.5150,
                        longitude: 127.1065
                    },
                    {
                        status: '배송중',
                        statusText: '배송중',
                        time: '2026-09-30 18:00:00',
                        location: '서울시 강남구 강남역',
                        locationName: '서울시 강남구 강남역',
                        description: '배송 예정',
                        latitude: 37.4979,
                        longitude: 127.0276
                    }
                ]
            }]
        };

        // 현재 위치 지정 (송파와 강남 사이)
        dummyData.currentLocation = {
            lat: 37.5065,
            lng: 127.0670
        };

        console.log('더미 테스트 시작:', dummyData);
        displayTrackingInfo(dummyData, 'TEST-DUMMY-001');
    }
  </script>
</body>
</html>
