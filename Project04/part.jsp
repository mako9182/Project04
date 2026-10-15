<%--
2026-09-22 - Project04 - Supplier 부품 등록 화면 (파일 업로드 기능)
파일 위치: Project04/part.jsp
기능: 신규 부품 등록 (이미지/도면 파일 Base64 업로드)
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String msg="",err="";
String supplierId = (String) session.getAttribute("id");
if("POST".equalsIgnoreCase(request.getMethod())){
  Connection c=null;
  PreparedStatement p=null;
  try{
    c=getConnection();
    String partId = "PART" + System.currentTimeMillis();
    String supplierPartId = "SUP-PART-" + System.currentTimeMillis();

    // 1. parts 테이블에 부품 정보 저장
    p=c.prepareStatement("INSERT INTO parts(part_id,part_number,oem_part_no,part_name,category,sub_category,vehicle_type,vehicle_maker,vehicle_model,model_year,engine_model,specification,material,weight_kg,part_image,drawing_file) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
    p.setString(1, partId);
    p.setString(2,request.getParameter("part_number"));
    p.setString(3,request.getParameter("oem_part_no"));
    p.setString(4,request.getParameter("part_name"));
    p.setString(5,request.getParameter("category"));
    p.setString(6,request.getParameter("sub_category"));
    String[] vehicleTypes = request.getParameterValues("vehicle_types");
    String vehicleTypeStr = vehicleTypes != null ? String.join(",", vehicleTypes) : "";
    p.setString(7, vehicleTypeStr);
    p.setString(8,request.getParameter("vehicle_maker"));
    p.setString(9,request.getParameter("vehicle_model"));
    p.setString(10,request.getParameter("model_year"));
    p.setString(11,request.getParameter("engine_model"));
    p.setString(12,request.getParameter("specification"));
    p.setString(13,request.getParameter("material"));
    String v14=request.getParameter("weight_kg");
    if(v14==null||v14.isBlank())p.setNull(14,Types.DECIMAL);else p.setBigDecimal(14,new java.math.BigDecimal(v14));
    p.setString(15,request.getParameter("part_image"));
    p.setString(16,request.getParameter("drawing_file"));
    p.executeUpdate();
    p.close();

    // 2. supplier_parts 테이블에 공급 정보 저장
    p=c.prepareStatement("INSERT INTO supplier_parts(supplier_part_id,supplier_id,part_id,sale_price,currency,moq,inventory_qty,safety_stock,daily_capacity,lead_time_days,price_valid_until,production_available,rating) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)");
    p.setString(1, supplierPartId);
    p.setString(2, supplierId);
    p.setString(3, partId);
    String v4=request.getParameter("sale_price");
    if(v4==null||v4.isBlank())p.setNull(4,Types.DECIMAL);else p.setBigDecimal(4,new java.math.BigDecimal(v4));
    p.setString(5,request.getParameter("currency"));
    String v6=request.getParameter("moq");
    if(v6==null||v6.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v6));
    String v7=request.getParameter("inventory_qty");
    if(v7==null||v7.isBlank())p.setNull(7,Types.DECIMAL);else p.setBigDecimal(7,new java.math.BigDecimal(v7));
    String v8=request.getParameter("safety_stock");
    if(v8==null||v8.isBlank())p.setNull(8,Types.DECIMAL);else p.setBigDecimal(8,new java.math.BigDecimal(v8));
    String v9=request.getParameter("daily_capacity");
    if(v9==null||v9.isBlank())p.setNull(9,Types.DECIMAL);else p.setBigDecimal(9,new java.math.BigDecimal(v9));
    String v10=request.getParameter("lead_time_days");
    if(v10==null||v10.isBlank())p.setNull(10,Types.DECIMAL);else p.setBigDecimal(10,new java.math.BigDecimal(v10));
    String v11=request.getParameter("price_valid_until");
    if(v11==null||v11.isBlank())p.setNull(11,Types.DATE);else p.setDate(11,Date.valueOf(v11));
    p.setString(12,request.getParameter("production_available"));
    String v13a=request.getParameter("rating");
    if(v13a==null||v13a.isBlank())p.setNull(13,Types.DECIMAL);else p.setBigDecimal(13,new java.math.BigDecimal(v13a));
    p.executeUpdate();

    msg="✓ 부품이 성공적으로 등록되었습니다.";
  }catch(Exception e){
    err="✗ 등록 실패: " + e.toString();
  }finally{
    close(p,c);
  }
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>부품 등록</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }
    body { background-color: #f1f5f9; color: #1e293b; min-height: 100vh; display: flex; flex-direction: column; }
    main { flex: 1; max-width: 900px; width: 100%; margin: 0 auto; padding: 24px; }
    .page-header { border-bottom: 1px solid #cbd5e1; padding-bottom: 16px; margin-bottom: 20px; }
    .page-title { font-size: 24px; font-weight: 800; color: #0f172a; }
    .page-desc { font-size: 13px; color: #64748b; margin-top: 4px; }
    .form-panel { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 28px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
    .form-section { margin-bottom: 28px; }
    .form-section-title { font-size: 14px; font-weight: 700; color: #213247; border-left: 3px solid #357b66; padding-left: 12px; margin-bottom: 16px; }
    .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px; }
    .form-row.full { grid-template-columns: 1fr; }
    .form-group { display: flex; flex-direction: column; }
    .form-group label { font-size: 13px; font-weight: 600; color: #0f172a; margin-bottom: 6px; }
    .form-group label .required { color: #dc2626; }
    .form-group input, .form-group textarea { padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; transition: border-color 0.2s; }
    .form-group input:focus, .form-group textarea:focus { outline: none; border-color: #357b66; box-shadow: 0 0 0 3px rgba(53, 123, 102, 0.1); }
    .form-group textarea { resize: vertical; min-height: 80px; }
    .info-box { background: #f0fdf4; border-left: 4px solid #357b66; border-radius: 4px; padding: 12px 16px; font-size: 12px; color: #166534; margin-bottom: 20px; }
    .alert-success { background: #dcfce7; border-left: 4px solid #16a34a; border-radius: 4px; padding: 12px 16px; font-size: 13px; color: #166534; margin-bottom: 16px; }
    .alert-error { background: #fee2e2; border-left: 4px solid #dc2626; border-radius: 4px; padding: 12px 16px; font-size: 13px; color: #991b1b; margin-bottom: 16px; }
    .file-input { display: none; }
    .file-label { display: flex; align-items: center; gap: 10px; cursor: pointer; background: #f0fdf4; border: 2px dashed #357b66; border-radius: 6px; padding: 16px; transition: all 0.2s; }
    .file-label:hover { background: #e0fce0; border-color: #2d6952; }
    .file-label.invalid { border-color: #dc2626; background: #fee2e2; }
    .file-icon { font-size: 20px; }
    .file-text { font-size: 13px; color: #357b66; font-weight: 500; }
    .preview-box { display: none; display: flex; flex-wrap: wrap; gap: 12px; margin-top: 12px; }
    .preview-item { position: relative; display: inline-block; }
    .preview-img { width: 80px; height: 80px; object-fit: cover; border-radius: 6px; border: 1px solid #cbd5e1; cursor: pointer; }
    .preview-remove { position: absolute; top: -8px; right: -8px; width: 20px; height: 20px; background: #dc2626; color: white; border: none; border-radius: 50%; cursor: pointer; font-weight: bold; font-size: 12px; }
    .action-bar { display: flex; gap: 8px; justify-content: flex-end; margin-top: 28px; padding-top: 20px; border-top: 1px solid #e2e8f0; }
    .btn { padding: 10px 20px; border: none; border-radius: 6px; font-size: 13px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block; transition: all 0.2s; }
    .btn-primary { background: #357b66; color: white; }
    .btn-primary:hover { background: #2d6952; box-shadow: 0 2px 8px rgba(53, 123, 102, 0.3); }
    .btn-secondary { background: #6b7280; color: white; }
    .btn-secondary:hover { background: #4b5563; }
  </style>
</head>
<body>
  <%@ include file="supplierHeader.jsp" %>

  <main>
    <div class="page-header">
      <h1 class="page-title">📦 신규 부품 등록</h1>
      <p class="page-desc">새로운 부품 정보를 등록합니다. 이미지와 도면 파일을 업로드해주세요.</p>
    </div>

    <div class="form-panel">
      <% if (!msg.equals("")) { %>
      <div class="alert-success"><strong>✓</strong> <%= msg %></div>
      <% } %>

      <% if (!err.equals("")) { %>
      <div class="alert-error"><strong>✗</strong> <%= err %></div>
      <% } %>

      <div class="info-box">
        <strong>📋 안내</strong><br>
        부품 ID는 자동으로 생성됩니다. 부품번호, 부품명, 카테고리는 필수 항목입니다. 이미지와 도면은 각각 여러 파일 업로드 가능합니다.
      </div>

      <form method="post" id="partForm">
        <!-- 기본 정보 -->
        <div class="form-section">
          <div class="form-section-title">🏷️ 기본 정보</div>

          <div class="form-row full">
            <div class="form-group">
              <label>차량 구동 방식 <span class="required">*</span></label>
              <div style="border: 1px solid #cbd5e1; border-radius: 6px; padding: 12px; background: #fafafa;">
                <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px;">
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="cv_ne" name="vehicle_types" value="내연" style="margin: 0; cursor: pointer;">
                    <span>내연기관</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="cv_hev" name="vehicle_types" value="HEV" style="margin: 0; cursor: pointer;">
                    <span>HEV</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="cv_phev" name="vehicle_types" value="PHEV" style="margin: 0; cursor: pointer;">
                    <span>PHEV</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="cv_ev" name="vehicle_types" value="전기" style="margin: 0; cursor: pointer;">
                    <span>전기차</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="cv_fcev" name="vehicle_types" value="수소" style="margin: 0; cursor: pointer;">
                    <span>수소전기차</span>
                  </label>
                </div>
              </div>
              <div style="font-size: 11px; color: #666; margin-top: 6px;">* 부품이 사용되는 모든 차량 유형을 선택하세요</div>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>부품번호 <span class="required">*</span></label>
              <input type="text" name="part_number" required placeholder="예: BRK-001">
            </div>
            <div class="form-group">
              <label>OEM 부품 번호</label>
              <input type="text" name="oem_part_no" placeholder="예: 58510-1C000">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>부품명 <span class="required">*</span></label>
              <input type="text" name="part_name" required placeholder="예: 브레이크 패드">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>카테고리 <span class="required">*</span></label>
              <input type="text" name="category" required placeholder="예: 제동장치">
            </div>
            <div class="form-group">
              <label>세부 카테고리</label>
              <input type="text" name="sub_category" placeholder="예: 패드류">
            </div>
          </div>
        </div>

        <!-- 차량 정보 -->
        <div class="form-section">
          <div class="form-section-title">🚗 차량 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label>제조사</label>
              <input type="text" name="vehicle_maker" placeholder="예: 현대">
            </div>
            <div class="form-group">
              <label>차종</label>
              <input type="text" name="vehicle_model" placeholder="예: 아반떼">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>연식</label>
              <input type="text" name="model_year" placeholder="예: 2020-2023">
            </div>
            <div class="form-group">
              <label>엔진/모델</label>
              <input type="text" name="engine_model" placeholder="예: 1.6L">
            </div>
          </div>
        </div>

        <!-- 규격 정보 -->
        <div class="form-section">
          <div class="form-section-title">📏 규격 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label>소재</label>
              <input type="text" name="material" placeholder="예: 고급 철제">
            </div>
            <div class="form-group">
              <label>중량 (kg)</label>
              <input type="number" name="weight_kg" step="0.01" placeholder="예: 2.5">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>상세 규격</label>
              <textarea name="specification" placeholder="부품의 상세한 규격, 사양을 입력하세요."></textarea>
            </div>
          </div>
        </div>

        <!-- 공급 정보 -->
        <div class="form-section">
          <div class="form-section-title">💰 공급 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label>판매단가 (KRW) <span class="required">*</span></label>
              <input type="number" name="sale_price" step="0.01" required placeholder="예: 32000">
            </div>
            <div class="form-group">
              <label>통화</label>
              <select name="currency">
                <option value="KRW" selected>KRW (원)</option>
                <option value="USD">USD (달러)</option>
                <option value="JPY">JPY (엔)</option>
                <option value="CNY">CNY (위안)</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>MOQ (최소주문량) <span class="required">*</span></label>
              <input type="number" name="moq" step="0.01" required placeholder="예: 100">
            </div>
            <div class="form-group">
              <label>납기 (일) <span class="required">*</span></label>
              <input type="number" name="lead_time_days" step="1" required placeholder="예: 7">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>현재 재고수량</label>
              <input type="number" name="inventory_qty" step="0.01" placeholder="예: 1000">
            </div>
            <div class="form-group">
              <label>안전재고</label>
              <input type="number" name="safety_stock" step="0.01" placeholder="최소 유지 재고">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>일일 생산능력</label>
              <input type="number" name="daily_capacity" step="0.01" placeholder="하루 최대 생산 수량">
            </div>
            <div class="form-group">
              <label>가격 유효기간</label>
              <input type="date" name="price_valid_until" placeholder="이 가격이 유효한 기간">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>생산 가능 여부</label>
              <select name="production_available">
                <option value="Y">가능</option>
                <option value="N">불가능</option>
              </select>
            </div>
            <div class="form-group">
              <label>평점 (0-5)</label>
              <input type="number" name="rating" step="0.1" min="0" max="5" placeholder="예: 4.5">
            </div>
          </div>
        </div>

        <!-- 파일 정보 -->
        <div class="form-section">
          <div class="form-section-title">📁 첨부 파일</div>

          <div class="form-row full">
            <div class="form-group">
              <label>부품 이미지 <span class="required">*</span></label>
              <label class="file-label" id="imageLabel" for="partImageFile">
                <span class="file-icon">📷</span>
                <span class="file-text" id="imageText">이미지를 선택하세요 (여러 장 가능)</span>
              </label>
              <input type="file" class="file-input" id="partImageFile" accept="image/*" multiple onchange="previewImages(this)">
              <div class="preview-box" id="imagePreviewBox"></div>
              <div class="info-box">최대 5MB / jpg, png, gif 형식 지원</div>
              <input type="hidden" name="part_image" id="hiddenImageData">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>도면 파일 <span class="required">*</span></label>
              <label class="file-label" id="drawingLabel" for="drawingFile">
                <span class="file-icon">📄</span>
                <span class="file-text" id="drawingText">도면을 선택하세요 (여러 개 가능)</span>
              </label>
              <input type="file" class="file-input" id="drawingFile" accept="image/*" multiple onchange="previewDrawings(this)">
              <div class="preview-box" id="drawingPreviewBox"></div>
              <div class="info-box">최대 5MB / jpg, png, pdf 형식 지원</div>
              <input type="hidden" name="drawing_file" id="hiddenDrawingData">
            </div>
          </div>
        </div>

        <!-- 버튼 -->
        <div class="action-bar">
          <button type="button" class="btn btn-secondary" onclick="location.href='supplierDashboard.jsp'">취소</button>
          <button type="submit" class="btn btn-primary">💾 부품 등록</button>
        </div>
      </form>
    </div>
  </main>

  <script>
    var selectedImages = [];
    var selectedDrawings = [];

    function previewImages(input) {
      if (input.files && input.files.length > 0) {
        Array.from(input.files).forEach(function(file) {
          if (file.size > 5 * 1024 * 1024) {
            alert(file.name + ' 파일이 5MB를 초과합니다.');
            return;
          }
          selectedImages.push(file);
        });
        renderImagePreviews();
        input.value = '';
      }
    }

    function previewDrawings(input) {
      if (input.files && input.files.length > 0) {
        Array.from(input.files).forEach(function(file) {
          if (file.size > 5 * 1024 * 1024) {
            alert(file.name + ' 파일이 5MB를 초과합니다.');
            return;
          }
          selectedDrawings.push(file);
        });
        renderDrawingPreviews();
        input.value = '';
      }
    }

    function renderImagePreviews() {
      var previewBox = document.getElementById('imagePreviewBox');
      var imageText = document.getElementById('imageText');
      var imageLabel = document.getElementById('imageLabel');

      previewBox.innerHTML = '';
      if (selectedImages.length === 0) {
        imageText.textContent = '이미지를 선택하세요 (여러 장 가능)';
        previewBox.style.display = 'none';
        return;
      }

      imageText.textContent = selectedImages.length + '개 이미지 선택됨';
      imageLabel.classList.remove('invalid');
      previewBox.style.display = 'flex';

      selectedImages.forEach(function(file, index) {
        var reader = new FileReader();
        reader.onload = function(e) {
          var wrapper = document.createElement('div');
          wrapper.className = 'preview-item';
          var img = document.createElement('img');
          img.src = e.target.result;
          img.className = 'preview-img';
          img.onclick = function() { window.open(e.target.result); };

          var btn = document.createElement('button');
          btn.type = 'button';
          btn.textContent = '✕';
          btn.className = 'preview-remove';
          btn.onclick = function() { removeImage(index); };

          wrapper.appendChild(img);
          wrapper.appendChild(btn);
          previewBox.appendChild(wrapper);
        };
        reader.readAsDataURL(file);
      });
    }

    function renderDrawingPreviews() {
      var previewBox = document.getElementById('drawingPreviewBox');
      var drawingText = document.getElementById('drawingText');
      var drawingLabel = document.getElementById('drawingLabel');

      previewBox.innerHTML = '';
      if (selectedDrawings.length === 0) {
        drawingText.textContent = '도면을 선택하세요 (여러 개 가능)';
        previewBox.style.display = 'none';
        return;
      }

      drawingText.textContent = selectedDrawings.length + '개 파일 선택됨';
      drawingLabel.classList.remove('invalid');
      previewBox.style.display = 'flex';

      selectedDrawings.forEach(function(file, index) {
        var reader = new FileReader();
        reader.onload = function(e) {
          var wrapper = document.createElement('div');
          wrapper.className = 'preview-item';
          var img = document.createElement('img');
          img.src = e.target.result;
          img.className = 'preview-img';
          img.onclick = function() { window.open(e.target.result); };

          var btn = document.createElement('button');
          btn.type = 'button';
          btn.textContent = '✕';
          btn.className = 'preview-remove';
          btn.onclick = function() { removeDrawing(index); };

          wrapper.appendChild(img);
          wrapper.appendChild(btn);
          previewBox.appendChild(wrapper);
        };
        reader.readAsDataURL(file);
      });
    }

    function removeImage(index) { selectedImages.splice(index, 1); renderImagePreviews(); }
    function removeDrawing(index) { selectedDrawings.splice(index, 1); renderDrawingPreviews(); }

    document.getElementById('partForm').addEventListener('submit', function(e) {
      if (selectedImages.length === 0 || selectedDrawings.length === 0) {
        alert('이미지와 도면 파일을 모두 선택해주세요.');
        e.preventDefault();
        return;
      }

      var imageContainer = document.createElement('div');
      var drawingContainer = document.createElement('div');
      var done = 0;

      // 이미지 Base64 변환
      selectedImages.forEach(function(file, i) {
        var reader = new FileReader();
        reader.onload = function(e) {
          var input = document.createElement('input');
          input.type = 'hidden';
          input.name = 'imageBase64_' + i;
          input.value = e.target.result;
          imageContainer.appendChild(input);
          done++;
          if (done === selectedImages.length + selectedDrawings.length) {
            document.getElementById('partForm').appendChild(imageContainer);
            document.getElementById('partForm').appendChild(drawingContainer);
            document.getElementById('partForm').submit();
          }
        };
        reader.readAsDataURL(file);
      });

      // 도면 Base64 변환
      selectedDrawings.forEach(function(file, i) {
        var reader = new FileReader();
        reader.onload = function(e) {
          var input = document.createElement('input');
          input.type = 'hidden';
          input.name = 'drawingBase64_' + i;
          input.value = e.target.result;
          drawingContainer.appendChild(input);
          done++;
          if (done === selectedImages.length + selectedDrawings.length) {
            document.getElementById('partForm').appendChild(imageContainer);
            document.getElementById('partForm').appendChild(drawingContainer);
            document.getElementById('partForm').submit();
          }
        };
        reader.readAsDataURL(file);
      });

      e.preventDefault();
    });
  </script>
</body>
</html>
