<%--
2026-09-29 - Project04 - 부품 상세 조회 (공급업체별)
파일 위치: Project04/supplierPartDetail.jsp
기능: 공급업체별 부품 상세 정보 조회
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String supplierPartId = request.getParameter("supplier_part_id");
String partId = "", partNumber = "", partName = "", category = "", subCategory = "", vehicleType = "내연";
String partImage = "", drawingFile = "", specification = "", material = "", weightKg = "";
String oemPartNo = "", vehicleMaker = "", vehicleModel = "", modelYear = "", engineModel = "";
String supplierId = "", companyName = "", salePrice = "", moq = "", leadTime = "";
java.util.List<String> imageList = new java.util.ArrayList<>();
java.util.List<String> drawingList = new java.util.ArrayList<>();

if(supplierPartId == null || supplierPartId.isEmpty()) {
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>부품 조회</title></head>
<body><p>부품을 찾을 수 없습니다.</p></body>
</html>
<%
return;
}

Connection c = null;
PreparedStatement p = null;
ResultSet r = null;
try {
  c = getConnection();
  p = c.prepareStatement("SELECT pt.part_id, pt.part_number, pt.oem_part_no, pt.part_name, pt.category, pt.sub_category, pt.vehicle_type, pt.vehicle_maker, pt.vehicle_model, pt.model_year, pt.engine_model, pt.specification, pt.material, pt.weight_kg, pt.part_image, pt.drawing_file, sp.supplier_id, s.company_name, sp.sale_price, sp.moq, sp.lead_time_days FROM supplier_parts sp JOIN parts pt ON sp.part_id=pt.part_id JOIN suppliers s ON sp.supplier_id=s.supplier_id WHERE sp.supplier_part_id=?");
  p.setString(1, supplierPartId);
  r = p.executeQuery();
  if(r.next()) {
    partId = r.getString(1) != null ? r.getString(1) : "";
    partNumber = r.getString(2) != null ? r.getString(2) : "";
    oemPartNo = r.getString(3) != null ? r.getString(3) : "";
    partName = r.getString(4) != null ? r.getString(4) : "";
    category = r.getString(5) != null ? r.getString(5) : "";
    subCategory = r.getString(6) != null ? r.getString(6) : "";
    vehicleType = r.getString(7) != null ? r.getString(7) : "내연";
    vehicleMaker = r.getString(8) != null ? r.getString(8) : "";
    vehicleModel = r.getString(9) != null ? r.getString(9) : "";
    modelYear = r.getString(10) != null ? r.getString(10) : "";
    engineModel = r.getString(11) != null ? r.getString(11) : "";
    specification = r.getString(12) != null ? r.getString(12) : "";
    material = r.getString(13) != null ? r.getString(13) : "";
    weightKg = r.getString(14) != null ? r.getString(14) : "";
    partImage = r.getString(15) != null ? r.getString(15) : "";
    drawingFile = r.getString(16) != null ? r.getString(16) : "";
    supplierId = r.getString(17) != null ? r.getString(17) : "";
    companyName = r.getString(18) != null ? r.getString(18) : "";
    salePrice = r.getObject(19) != null ? r.getObject(19).toString() : "";
    moq = r.getObject(20) != null ? r.getObject(20).toString() : "";
    leadTime = r.getObject(21) != null ? r.getObject(21).toString() : "";

    // 이미지 파싱
    if(!partImage.isEmpty()) {
      String[] images = partImage.split("\\|");
      for(String img : images) {
        if(!img.isEmpty()) imageList.add(img);
      }
    }

    // 도면 파싱
    if(!drawingFile.isEmpty()) {
      String[] drawings = drawingFile.split("\\|");
      for(String dwg : drawings) {
        if(!dwg.isEmpty()) drawingList.add(dwg);
      }
    }
  }
  r.close(); p.close();
} catch(Exception e) {
  System.out.println("부품 조회 오류: " + e.toString());
} finally {
  close(r, p, c);
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= partName %> - 부품 상세</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 1000px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 24px; font-weight: 800; color: #0f172a; }
    .breadcrumb { font-size: 12px; color: #64748b; margin-top: 8px; }
    .breadcrumb a { color: #2c70b5; text-decoration: none; }
    .panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 24px; margin-bottom: 24px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .panel-title { font-size: 14px; font-weight: 700; color: #213247; margin-bottom: 16px; border-left: 3px solid #2c70b5; padding-left: 12px; }
    .image-box { background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 8px; padding: 16px; text-align: center; min-height: 280px; display: flex; align-items: center; justify-content: center; cursor: pointer; position: relative; }
    .image-box img { max-width: 100%; max-height: 260px; }
    .image-gallery { display: flex; gap: 8px; margin-top: 12px; overflow-x: auto; }
    .thumbnail { width: 60px; height: 60px; border: 2px solid #cbd5e1; border-radius: 6px; cursor: pointer; overflow: hidden; flex-shrink: 0; }
    .thumbnail img { width: 100%; height: 100%; object-fit: cover; }
    .thumbnail.active { border-color: #2c70b5; }
    .info-row { display: flex; flex-direction: column; margin-bottom: 16px; }
    .info-label { font-size: 12px; font-weight: 600; color: #64748b; margin-bottom: 4px; }
    .info-value { font-size: 14px; color: #1e293b; font-weight: 500; }
    .badge { display: inline-block; background: #e0f2fe; color: #0369a1; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 600; margin-right: 6px; }
    .supplier-table { width: 100%; border-collapse: collapse; margin-top: 16px; }
    .supplier-table th { background: #f1f5f9; padding: 12px; text-align: center; font-weight: 600; font-size: 12px; border-bottom: 1px solid #cbd5e1; }
    .supplier-table td { padding: 12px; border-bottom: 1px solid #e2e8f0; text-align: center; }
    .supplier-table tr:hover { background: #f8fafc; cursor: pointer; }
    .action-btn { padding: 10px 16px; background: #2c70b5; color: white; border: none; border-radius: 6px; cursor: pointer; font-size: 12px; text-decoration: none; display: inline-block; margin-top: 0; }
    .action-btn:hover { background: #1f4a81; }

    /* 모달 */
    .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; background-color: rgba(0,0,0,0.7); animation: fadeIn 0.3s; }
    .modal.show { display: flex; }
    @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
    .modal-content { position: relative; background-color: #ffffff; margin: auto; max-width: 90%; max-height: 90vh; border-radius: 8px; overflow: auto; display: flex; flex-direction: column; align-items: center; justify-content: center; }
    .modal-img { max-width: 100%; max-height: 80vh; object-fit: contain; }
    .close { position: absolute; right: 20px; top: 20px; font-size: 28px; font-weight: bold; color: #1e293b; cursor: pointer; background: #ffffff; border-radius: 50%; width: 40px; height: 40px; display: flex; align-items: center; justify-content: center; }
    .close:hover { background: #f1f5f9; }
    .modal-nav { position: absolute; bottom: 20px; color: #ffffff; font-size: 14px; font-weight: 600; }
    .modal-btn { position: absolute; top: 50%; transform: translateY(-50%); font-size: 24px; color: #ffffff; cursor: pointer; padding: 10px 16px; background: rgba(0,0,0,0.5); border: none; border-radius: 4px; }
    .modal-btn:hover { background: rgba(0,0,0,0.8); }
    .modal-prev { left: 20px; }
    .modal-next { right: 20px; }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <div class="breadcrumb">
        <a href="partSearch.jsp">부품 검색</a> / <%= partName %>
      </div>
      <h1 class="page-title"><%= partName %></h1>
    </div>

    <div class="content-grid">
      <!-- 부품 이미지 패널 -->
      <div class="panel">
        <div class="panel-title">📷 부품 이미지</div>
        <div class="image-box" onclick="openImageModal(0)" id="imageBox">
          <% if(!imageList.isEmpty()) { %>
            <img id="mainImage" src="<%= imageList.get(0) %>" alt="<%= partName %>" style="cursor: pointer;">
          <% } else { %>
            <span style="color: #94a3b8;">📷 이미지 없음</span>
          <% } %>
        </div>

        <!-- 이미지 갤러리 (여러 장일 때) -->
        <% if(imageList.size() > 1) { %>
        <div class="image-gallery">
          <% for(int i = 0; i < imageList.size(); i++) { %>
            <div class="thumbnail <%= (i == 0 ? "active" : "") %>" onclick="changeImage(<%= i %>)">
              <img src="<%= imageList.get(i) %>" alt="이미지 <%= i+1 %>">
            </div>
          <% } %>
        </div>
        <% } %>
      </div>

      <!-- 도면 파일 패널 -->
      <% if(!drawingList.isEmpty()) { %>
      <div class="panel">
        <div class="panel-title">📄 도면 파일</div>
        <div class="image-box" onclick="openDrawingModal(0)" id="drawingBox">
          <img id="mainDrawing" src="<%= drawingList.get(0) %>" alt="도면" style="cursor: pointer; max-height: 260px;">
        </div>

        <!-- 도면 갤러리 (여러 개일 때) -->
        <% if(drawingList.size() > 1) { %>
        <div class="image-gallery">
          <% for(int i = 0; i < drawingList.size(); i++) { %>
            <div class="thumbnail <%= (i == 0 ? "active" : "") %>" onclick="changeDrawing(<%= i %>)">
              <img src="<%= drawingList.get(i) %>" alt="도면 <%= i+1 %>">
            </div>
          <% } %>
        </div>
        <% } %>
      </div>
      <% } %>

      <!-- 정보 패널 -->
      <div class="panel">
        <div class="panel-title">📋 기본 정보</div>

        <div class="info-row">
          <div class="info-label">부품번호</div>
          <div class="info-value"><strong><%= partNumber %></strong></div>
        </div>

        <div class="info-row">
          <div class="info-label">OEM 번호</div>
          <div class="info-value"><%= oemPartNo.isEmpty() ? "-" : oemPartNo %></div>
        </div>

        <div class="info-row">
          <div class="info-label">카테고리</div>
          <div class="info-value">
            <%= category %>
            <% if(!subCategory.isEmpty()) { %>
            / <%= subCategory %>
            <% } %>
          </div>
        </div>

        <div class="info-row">
          <div class="info-label">차량 유형</div>
          <div class="info-value">
            <% String[] types = vehicleType.split(",");
               for(String t : types) { %>
              <span class="badge"><%= t %></span>
            <% } %>
          </div>
        </div>

        <% if(!vehicleMaker.isEmpty() || !vehicleModel.isEmpty()) { %>
        <div class="info-row">
          <div class="info-label">차량</div>
          <div class="info-value">
            <% if(!vehicleMaker.isEmpty()) { %>
              <%= vehicleMaker %>
              <% if(!vehicleModel.isEmpty()) { %>
                <%= vehicleModel %>
              <% } %>
            <% } %>
          </div>
        </div>
        <% } %>

        <% if(!material.isEmpty()) { %>
        <div class="info-row">
          <div class="info-label">재질</div>
          <div class="info-value"><%= material %></div>
        </div>
        <% } %>

        <% if(!weightKg.isEmpty()) { %>
        <div class="info-row">
          <div class="info-label">무게</div>
          <div class="info-value"><%= weightKg %> kg</div>
        </div>
        <% } %>

        <% if(!specification.isEmpty()) { %>
        <div style="margin-top: 16px; padding-top: 16px; border-top: 1px solid #e2e8f0;">
          <h4 style="font-size: 13px; font-weight: 700; margin-bottom: 8px;">상세 규격</h4>
          <div style="color: #475569; font-size: 12px; line-height: 1.6;">
            <%= specification %>
          </div>
        </div>
        <% } %>
      </div>
    </div>

    <!-- 공급업체 목록 -->
    <div class="panel">
      <div class="panel-title">🏢 공급업체 목록</div>
      <table class="supplier-table">
        <thead>
          <tr>
            <th>공급업체</th>
            <th>판매단가</th>
            <th>MOQ</th>
            <th>현재재고</th>
            <th>납기(일)</th>
            <th>평점</th>
          </tr>
        </thead>
        <tbody>
          <%
            try {
              c = getConnection();
              p = c.prepareStatement("SELECT sp.supplier_part_id, sp.supplier_id, sp.sale_price, sp.moq, sp.inventory_qty, sp.lead_time_days, sp.rating, s.company_name FROM supplier_parts sp JOIN suppliers s ON sp.supplier_id = s.supplier_id WHERE sp.part_id=? ORDER BY (sp.supplier_id = ?) DESC, sp.sale_price ASC");
              p.setString(1, partId);
              String viewerSupplierId = "supplier".equals(session.getAttribute("role")) ? (String) session.getAttribute("id") : null;
              p.setString(2, viewerSupplierId != null ? viewerSupplierId : "");
              r = p.executeQuery();
              boolean hasSupplier = false;
              while(r.next()) {
                hasSupplier = true;
          %>
          <%
                boolean isOwnRow = "supplier".equals(session.getAttribute("role"))
                    && r.getString("supplier_id") != null
                    && r.getString("supplier_id").equals(session.getAttribute("id"));
          %>
          <tr>
            <td><strong><%= r.getString("company_name") %></strong></td>
            <% if (isOwnRow) { %>
            <td><%= String.format("%,d", r.getLong("sale_price")) %></td>
            <td><%= String.format("%,d", r.getLong("moq")) %></td>
            <td><%= String.format("%,d", r.getLong("inventory_qty")) %></td>
            <td style="text-align: center;"><%= r.getLong("lead_time_days") %>일</td>
            <td style="text-align: center;">⭐ <%= String.format("%.1f", r.getDouble("rating")) %></td>
            <% } else { %>
            <td colspan="5" style="text-align: center; color: #94a3b8;">비공개</td>
            <% } %>
          </tr>
          <%
              }
              if(!hasSupplier) {
          %>
          <tr>
            <td colspan="6" style="text-align: center; color: #94a3b8; padding: 20px;">
              이 부품을 공급하는 업체가 없습니다.
            </td>
          </tr>
          <%
              }
              r.close(); p.close();
            } catch(Exception e) {
          %>
          <tr>
            <td colspan="6" style="text-align: center; color: #dc2626; padding: 20px;">
              오류: <%= e.getMessage() %>
            </td>
          </tr>
          <%
            } finally {
              close(r, p, c);
            }
          %>
        </tbody>
      </table>
    </div>
  </main>

  <!-- 부품 이미지 모달 -->
  <div id="imageModal" class="modal">
    <div class="modal-content">
      <span class="close" onclick="closeImageModal()">&times;</span>
      <% if(!imageList.isEmpty() && imageList.size() > 1) { %>
        <button class="modal-btn modal-prev" onclick="prevImage()">❮</button>
        <button class="modal-btn modal-next" onclick="nextImage()">❯</button>
      <% } %>
      <img id="modalImage" class="modal-img" src="" alt="<%= partName %>">
      <% if(!imageList.isEmpty() && imageList.size() > 1) { %>
      <div class="modal-nav" id="modalNav"></div>
      <% } %>
    </div>
  </div>

  <!-- 도면 파일 모달 -->
  <div id="drawingModal" class="modal">
    <div class="modal-content">
      <span class="close" onclick="closeDrawingModal()">&times;</span>
      <% if(!drawingList.isEmpty() && drawingList.size() > 1) { %>
        <button class="modal-btn modal-prev" onclick="prevDrawing()">❮</button>
        <button class="modal-btn modal-next" onclick="nextDrawing()">❯</button>
      <% } %>
      <img id="modalDrawing" class="modal-img" src="" alt="도면">
      <% if(!drawingList.isEmpty() && drawingList.size() > 1) { %>
      <div class="modal-nav" id="drawingModalNav"></div>
      <% } %>
    </div>
  </div>

  <script>
    // 부품 이미지 데이터
    const allImages = [
      <%
        for(int i = 0; i < imageList.size(); i++) {
          if(i > 0) out.print(",");
          out.print("'" + imageList.get(i).replaceAll("'", "\\'") + "'");
        }
      %>
    ];

    // 도면 파일 데이터
    const allDrawings = [
      <%
        for(int i = 0; i < drawingList.size(); i++) {
          if(i > 0) out.print(",");
          out.print("'" + drawingList.get(i).replaceAll("'", "\\'") + "'");
        }
      %>
    ];

    let currentImageIndex = 0;
    let currentDrawingIndex = 0;

    // ========== 부품 이미지 함수 ==========
    function changeImage(index) {
      currentImageIndex = index;
      if(allImages.length > 0) {
        document.getElementById('mainImage').src = allImages[index];
        document.querySelectorAll('#imageBox ~ .image-gallery .thumbnail').forEach((el, i) => {
          el.classList.toggle('active', i === index);
        });
      }
    }

    function openImageModal(index) {
      if(allImages.length === 0) return;
      currentImageIndex = index;
      document.getElementById('imageModal').classList.add('show');
      document.getElementById('modalImage').src = allImages[index];
      updateImageModalNav();
    }

    function closeImageModal() {
      document.getElementById('imageModal').classList.remove('show');
    }

    function prevImage() {
      currentImageIndex = (currentImageIndex - 1 + allImages.length) % allImages.length;
      document.getElementById('modalImage').src = allImages[currentImageIndex];
      updateImageModalNav();
    }

    function nextImage() {
      currentImageIndex = (currentImageIndex + 1) % allImages.length;
      document.getElementById('modalImage').src = allImages[currentImageIndex];
      updateImageModalNav();
    }

    function updateImageModalNav() {
      const nav = document.getElementById('modalNav');
      if(nav) nav.textContent = (currentImageIndex + 1) + ' / ' + allImages.length;
    }

    // ========== 도면 파일 함수 ==========
    function changeDrawing(index) {
      currentDrawingIndex = index;
      if(allDrawings.length > 0) {
        document.getElementById('mainDrawing').src = allDrawings[index];
        document.querySelectorAll('#drawingBox ~ .image-gallery .thumbnail').forEach((el, i) => {
          el.classList.toggle('active', i === index);
        });
      }
    }

    function openDrawingModal(index) {
      if(allDrawings.length === 0) return;
      currentDrawingIndex = index;
      document.getElementById('drawingModal').classList.add('show');
      document.getElementById('modalDrawing').src = allDrawings[index];
      updateDrawingModalNav();
    }

    function closeDrawingModal() {
      document.getElementById('drawingModal').classList.remove('show');
    }

    function prevDrawing() {
      currentDrawingIndex = (currentDrawingIndex - 1 + allDrawings.length) % allDrawings.length;
      document.getElementById('modalDrawing').src = allDrawings[currentDrawingIndex];
      updateDrawingModalNav();
    }

    function nextDrawing() {
      currentDrawingIndex = (currentDrawingIndex + 1) % allDrawings.length;
      document.getElementById('modalDrawing').src = allDrawings[currentDrawingIndex];
      updateDrawingModalNav();
    }

    function updateDrawingModalNav() {
      const nav = document.getElementById('drawingModalNav');
      if(nav) nav.textContent = (currentDrawingIndex + 1) + ' / ' + allDrawings.length;
    }

    // 모달 배경 클릭 시 닫기
    document.getElementById('imageModal').addEventListener('click', function(e) {
      if(e.target === this) closeImageModal();
    });
    document.getElementById('drawingModal').addEventListener('click', function(e) {
      if(e.target === this) closeDrawingModal();
    });

    // 키보드 네비게이션
    document.addEventListener('keydown', function(e) {
      const imageModal = document.getElementById('imageModal');
      const drawingModal = document.getElementById('drawingModal');

      if(imageModal.classList.contains('show')) {
        if(e.key === 'ArrowLeft') prevImage();
        else if(e.key === 'ArrowRight') nextImage();
        else if(e.key === 'Escape') closeImageModal();
      } else if(drawingModal.classList.contains('show')) {
        if(e.key === 'ArrowLeft') prevDrawing();
        else if(e.key === 'ArrowRight') nextDrawing();
        else if(e.key === 'Escape') closeDrawingModal();
      }
    });
  </script>
</body>
</html>
