<%--
2026-09-22 - Project04 - Supplier 등록 부품 수정
파일 위치: Project04/supplierPartEdit.jsp
기능: 등록된 부품 정보 수정
역할: Supplier 시스템
--%>
<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String msg="",err="";
String supplierId = (String) session.getAttribute("id");

// DELETE 처리
if("delete".equals(request.getParameter("action"))) {
  String delSupplierPartId = request.getParameter("supplier_part_id");
  Connection c = null;
  PreparedStatement p = null;
  try {
    c = getConnection();
    p = c.prepareStatement("DELETE FROM supplier_parts WHERE supplier_part_id = ? AND supplier_id = ?");
    p.setString(1, delSupplierPartId);
    p.setString(2, supplierId);
    p.executeUpdate();
    response.sendRedirect("supplierPart.jsp");
    return;
  } catch(Exception e) {
    err = "✗ 삭제 실패: " + e.toString();
  } finally {
    close(p, c);
  }
}
String supplierPartId = request.getParameter("supplier_part_id");
String partIdParam = request.getParameter("part_id");
String pageMode = (supplierPartId != null && !supplierPartId.isEmpty()) ? "edit" : "create";

// 조회 데이터
String partId = "", salePrice = "0", currency = "KRW", moq = "0", inventoryQty = "", safetyStock = "", dailyCapacity = "", leadTimeDays = "0", priceValidUntil = "", productionAvailable = "Y", rating = "";
String partNumber = "", oemPartNo = "", partName = "", category = "", subCategory = "", vehicleType = "내연", vehicleMaker = "", vehicleModel = "", modelYear = "", engineModel = "", specification = "", material = "", weightKg = "";
String partImage = "", drawingFile = "";
java.util.List<String> existingImages = new java.util.ArrayList<>();
java.util.List<String> existingDrawings = new java.util.ArrayList<>();

// GET 처리 - 신규 등록 시 parts에서 기본 정보 로드
if("create".equals(pageMode) && partIdParam != null && !partIdParam.isEmpty()) {
  Connection c = null;
  PreparedStatement p = null;
  ResultSet r = null;
  try {
    c = getConnection();
    p = c.prepareStatement("SELECT part_id, part_number, oem_part_no, part_name, category, sub_category, vehicle_type, vehicle_maker, vehicle_model, model_year, engine_model, specification, material, weight_kg FROM parts WHERE part_id = ?");
    p.setString(1, partIdParam);
    r = p.executeQuery();
    if(r.next()) {
      partId = r.getString(1);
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
    }
  } catch(Exception e) {
    System.out.println("신규 등록 부품 정보 로드 오류: " + e.toString());
  } finally {
    close(r, p, c);
  }
}

// POST 처리 - UPDATE
if("POST".equalsIgnoreCase(request.getMethod())){
  System.out.println("=== POST 처리 시작 ===");
  System.out.println("supplierId from session: " + supplierId);
  System.out.println("pageMode: " + pageMode);

  if(supplierId == null || supplierId.isEmpty()) {
    err = "✗ 오류: 세션이 만료되었습니다. 다시 로그인하세요.";
    System.out.println("=== ERROR: supplierId is null or empty! ===");
  } else {
    partId = request.getParameter("part_id");
    System.out.println("partId from form: " + partId);
    System.out.println("supplierPartId: " + supplierPartId);
    System.out.println("pageMode in POST: " + pageMode);
    System.out.println("partName: " + request.getParameter("part_name"));
    System.out.println("salePrice: " + request.getParameter("sale_price"));

  Connection c=null;
  PreparedStatement p=null;
  ResultSet r=null;
  try{
    if(supplierId == null || supplierId.isEmpty()) {
      throw new Exception("supplierId is null or empty - session may have expired");
    }
    c=getConnection();

    // POST 처리 시: 기존 이미지/도면 로드 (edit 모드일 때만)
    if("edit".equals(pageMode)) {
      p=c.prepareStatement("SELECT pt.part_image, pt.drawing_file FROM supplier_parts sp JOIN parts pt ON sp.part_id = pt.part_id WHERE sp.supplier_part_id=?");
      p.setString(1, supplierPartId);
      r = p.executeQuery();
      if(r.next()) {
        String partImageStr = r.getString("part_image") != null ? r.getString("part_image") : "";
        String drawingFileStr = r.getString("drawing_file") != null ? r.getString("drawing_file") : "";

        if(!partImageStr.isEmpty()) {
          String[] imgs = partImageStr.split("\\|");
          for(String img : imgs) {
            if(!img.isEmpty()) existingImages.add(img);
          }
        }
        if(!drawingFileStr.isEmpty()) {
          String[] dwgs = drawingFileStr.split("\\|");
          for(String dwg : dwgs) {
            if(!dwg.isEmpty()) existingDrawings.add(dwg);
          }
        }
      }
      r.close();
      p.close();
    }

    // 파일 처리
    String partImageData = "";
    String drawingFileData = "";

    // 유지할 기존 이미지 추가 (deletedImageIndex_i가 없으면 유지)
    for(int i = 0; i < existingImages.size(); i++) {
      String deletedFlag = request.getParameter("deletedImageIndex_" + i);
      if(deletedFlag == null || deletedFlag.isEmpty()) {
        if(!partImageData.isEmpty()) partImageData += "|";
        partImageData += existingImages.get(i);
      } else {
        System.out.println("=== 이미지 삭제됨: index=" + i);
      }
    }

    // 유지할 기존 도면 추가 (deletedDrawingIndex_i가 없으면 유지)
    for(int i = 0; i < existingDrawings.size(); i++) {
      String deletedFlag = request.getParameter("deletedDrawingIndex_" + i);
      if(deletedFlag == null || deletedFlag.isEmpty()) {
        if(!drawingFileData.isEmpty()) drawingFileData += "|";
        drawingFileData += existingDrawings.get(i);
      } else {
        System.out.println("=== 도면 삭제됨: index=" + i);
      }
    }

    // Base64 인코딩된 새 이미지 수집
    for(int i=0; ; i++) {
      String imgData = request.getParameter("imageBase64_" + i);
      if(imgData==null||imgData.isEmpty()) break;
      if(!partImageData.isEmpty()) partImageData += "|";
      partImageData += imgData;
    }

    // Base64 인코딩된 새 도면 수집
    for(int i=0; ; i++) {
      String dwgData = request.getParameter("drawingBase64_" + i);
      if(dwgData==null||dwgData.isEmpty()) break;
      if(!drawingFileData.isEmpty()) drawingFileData += "|";
      drawingFileData += dwgData;
    }

    // 1. parts 테이블 업데이트
    String updatePartsSql = "UPDATE parts SET part_number=?, oem_part_no=?, part_name=?, category=?, sub_category=?, vehicle_type=?, vehicle_maker=?, vehicle_model=?, model_year=?, engine_model=?, specification=?, material=?, weight_kg=?";

    // EDIT 모드: 이미지/도면이 있든 없든 업데이트 (삭제 지원)
    // CREATE 모드: 새로운 이미지/도면만 업데이트
    if("edit".equals(pageMode)) {
      updatePartsSql += ", part_image=?, drawing_file=?";
    } else {
      if(!partImageData.isEmpty()) updatePartsSql += ", part_image=?";
      if(!drawingFileData.isEmpty()) updatePartsSql += ", drawing_file=?";
    }
    updatePartsSql += " WHERE part_id=?";

    p=c.prepareStatement(updatePartsSql);
    p.setString(1,request.getParameter("part_number"));
    p.setString(2,request.getParameter("oem_part_no"));
    p.setString(3,request.getParameter("part_name"));
    p.setString(4,request.getParameter("category"));
    p.setString(5,request.getParameter("sub_category"));
    String[] vehicleTypes = request.getParameterValues("vehicle_types");
    String vehicleTypeStr = vehicleTypes != null ? String.join(",", vehicleTypes) : request.getParameter("vehicle_type");
    p.setString(6, vehicleTypeStr);
    p.setString(7,request.getParameter("vehicle_maker"));
    p.setString(8,request.getParameter("vehicle_model"));
    p.setString(9,request.getParameter("model_year"));
    p.setString(10,request.getParameter("engine_model"));
    p.setString(11,request.getParameter("specification"));
    p.setString(12,request.getParameter("material"));
    String v13=request.getParameter("weight_kg");
    if(v13==null||v13.isBlank())p.setNull(13,Types.DECIMAL);else p.setBigDecimal(13,new java.math.BigDecimal(v13));

    int paramIndex = 14;
    if("edit".equals(pageMode)) {
      // EDIT 모드: 이미지/도면 항상 업데이트 (빈 값도 포함)
      p.setString(paramIndex++, partImageData);
      p.setString(paramIndex++, drawingFileData);
    } else {
      // CREATE 모드: 새로운 이미지/도면만 업데이트
      if(!partImageData.isEmpty()) {
        p.setString(paramIndex++, partImageData);
      }
      if(!drawingFileData.isEmpty()) {
        p.setString(paramIndex++, drawingFileData);
      }
    }
    p.setString(paramIndex, partId);

    p.executeUpdate();
    p.close();

    // 2. supplier_parts 테이블 처리
    if("create".equals(pageMode)) {
      // 신규 등록: INSERT
      String newSupplierPartId = "SP" + System.currentTimeMillis();
      p=c.prepareStatement("INSERT INTO supplier_parts(supplier_part_id, part_id, supplier_id, sale_price, currency, moq, inventory_qty, safety_stock, daily_capacity, lead_time_days, price_valid_until, production_available, rating) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)");
      p.setString(1, newSupplierPartId);
      p.setString(2, partId);
      p.setString(3, supplierId);

      String v1=request.getParameter("sale_price");
      if(v1==null||v1.isBlank())p.setNull(4,Types.DECIMAL);else p.setBigDecimal(4,new java.math.BigDecimal(v1));
      p.setString(5,request.getParameter("currency"));

      String v3=request.getParameter("moq");
      if(v3==null||v3.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v3));

      String v4=request.getParameter("inventory_qty");
      if(v4==null||v4.isBlank())p.setBigDecimal(7,new java.math.BigDecimal("0"));else p.setBigDecimal(7,new java.math.BigDecimal(v4));

      String v5=request.getParameter("safety_stock");
      if(v5==null||v5.isBlank())p.setNull(8,Types.DECIMAL);else p.setBigDecimal(8,new java.math.BigDecimal(v5));

      String v6=request.getParameter("daily_capacity");
      if(v6==null||v6.isBlank())p.setNull(9,Types.DECIMAL);else p.setBigDecimal(9,new java.math.BigDecimal(v6));

      String v7=request.getParameter("lead_time_days");
      if(v7==null||v7.isBlank())p.setNull(10,Types.DECIMAL);else p.setBigDecimal(10,new java.math.BigDecimal(v7));

      String v8=request.getParameter("price_valid_until");
      if(v8==null||v8.isBlank())p.setNull(11,Types.DATE);else p.setDate(11,Date.valueOf(v8));

      String prodAvail = request.getParameter("production_available");
      p.setString(12, prodAvail != null && !prodAvail.isEmpty() ? prodAvail : "Y");

      String v10=request.getParameter("rating");
      if(v10==null||v10.isBlank())p.setNull(13,Types.DECIMAL);else p.setBigDecimal(13,new java.math.BigDecimal(v10));

      int result = p.executeUpdate();
      System.out.println("=== 신규 부품 등록 결과: " + result + ", supplierPartId=" + newSupplierPartId + ", partId=" + partId + ", supplierId=" + supplierId);
      System.out.println("=== 신규 부품 등록 성공, supplierPart.jsp로 리다이렉트 ===");
    } else {
      // 기존 수정: UPDATE
      p=c.prepareStatement("UPDATE supplier_parts SET sale_price=COALESCE(?, sale_price), currency=COALESCE(?, currency), moq=COALESCE(?, moq), inventory_qty=COALESCE(?, inventory_qty), safety_stock=COALESCE(?, safety_stock), daily_capacity=COALESCE(?, daily_capacity), lead_time_days=COALESCE(?, lead_time_days), price_valid_until=COALESCE(?, price_valid_until), production_available=COALESCE(?, production_available), rating=COALESCE(?, rating) WHERE supplier_part_id=?");

      String v1=request.getParameter("sale_price");
      if(v1==null||v1.isBlank())p.setNull(1,Types.DECIMAL);else p.setBigDecimal(1,new java.math.BigDecimal(v1));

      p.setString(2,request.getParameter("currency"));

      String v3=request.getParameter("moq");
      if(v3==null||v3.isBlank())p.setNull(3,Types.DECIMAL);else p.setBigDecimal(3,new java.math.BigDecimal(v3));

      String v4=request.getParameter("inventory_qty");
      if(v4==null||v4.isBlank())p.setNull(4,Types.DECIMAL);else p.setBigDecimal(4,new java.math.BigDecimal(v4));

      String v5=request.getParameter("safety_stock");
      if(v5==null||v5.isBlank())p.setNull(5,Types.DECIMAL);else p.setBigDecimal(5,new java.math.BigDecimal(v5));

      String v6=request.getParameter("daily_capacity");
      if(v6==null||v6.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v6));

      String v7=request.getParameter("lead_time_days");
      if(v7==null||v7.isBlank())p.setNull(7,Types.DECIMAL);else p.setBigDecimal(7,new java.math.BigDecimal(v7));

      String v8=request.getParameter("price_valid_until");
      if(v8==null||v8.isBlank())p.setNull(8,Types.DATE);else p.setDate(8,Date.valueOf(v8));

      p.setString(9,request.getParameter("production_available"));

      String v10=request.getParameter("rating");
      if(v10==null||v10.isBlank())p.setNull(10,Types.DECIMAL);else p.setBigDecimal(10,new java.math.BigDecimal(v10));

      p.setString(11,supplierPartId);
      p.executeUpdate();
      System.out.println("=== 부품 수정 성공, supplierPart.jsp로 리다이렉트 ===");
    }
    System.out.println("=== UPDATE 성공, supplierPart.jsp로 리다이렉트 ===");
    response.sendRedirect("supplierPart.jsp");
    return;
  }catch(Exception e){
    err="✗ 수정 실패: " + e.toString();
  }finally{
    close(p,c);
  }
  }
}

// GET 처리 - 데이터 조회
if(supplierPartId != null && !supplierPartId.isEmpty()) {
  System.out.println("=== GET 처리 시작: supplier_part_id=" + supplierPartId + ", supplierId=" + supplierId);
  Connection c=null;
  PreparedStatement p=null;
  ResultSet r=null;
  try{
    c=getConnection();
    p=c.prepareStatement("SELECT sp.part_id, sp.sale_price, sp.currency, sp.moq, sp.inventory_qty, sp.safety_stock, sp.daily_capacity, sp.lead_time_days, sp.price_valid_until, sp.production_available, sp.rating, pt.part_number, pt.oem_part_no, pt.part_name, pt.category, pt.sub_category, pt.vehicle_type, pt.vehicle_maker, pt.vehicle_model, pt.model_year, pt.engine_model, pt.specification, pt.material, pt.weight_kg, pt.part_image, pt.drawing_file FROM supplier_parts sp JOIN parts pt ON sp.part_id = pt.part_id WHERE sp.supplier_part_id=?");
    p.setString(1, supplierPartId);
    r = p.executeQuery();
    if(r.next()) {
      System.out.println("=== GET 처리: 데이터 조회 성공, partName=" + r.getString("part_name"));
      partId = r.getString("part_id");
      salePrice = r.getObject("sale_price") != null ? r.getObject("sale_price").toString() : "";
      currency = r.getString("currency") != null ? r.getString("currency") : "KRW";
      moq = r.getObject("moq") != null ? r.getObject("moq").toString() : "";
      inventoryQty = r.getObject("inventory_qty") != null ? r.getObject("inventory_qty").toString() : "";
      safetyStock = r.getObject("safety_stock") != null ? r.getObject("safety_stock").toString() : "";
      dailyCapacity = r.getObject("daily_capacity") != null ? r.getObject("daily_capacity").toString() : "";
      leadTimeDays = r.getObject("lead_time_days") != null ? r.getObject("lead_time_days").toString() : "";
      priceValidUntil = r.getObject("price_valid_until") != null ? r.getObject("price_valid_until").toString() : "";
      productionAvailable = r.getString("production_available") != null ? r.getString("production_available") : "Y";
      rating = r.getObject("rating") != null ? r.getObject("rating").toString() : "";

      partNumber = r.getString("part_number") != null ? r.getString("part_number") : "";
      oemPartNo = r.getString("oem_part_no") != null ? r.getString("oem_part_no") : "";
      partName = r.getString("part_name") != null ? r.getString("part_name") : "";
      category = r.getString("category") != null ? r.getString("category") : "";
      subCategory = r.getString("sub_category") != null ? r.getString("sub_category") : "";
      vehicleType = r.getString("vehicle_type") != null ? r.getString("vehicle_type") : "내연";
      vehicleMaker = r.getString("vehicle_maker") != null ? r.getString("vehicle_maker") : "";
      vehicleModel = r.getString("vehicle_model") != null ? r.getString("vehicle_model") : "";
      modelYear = r.getString("model_year") != null ? r.getString("model_year") : "";
      engineModel = r.getString("engine_model") != null ? r.getString("engine_model") : "";
      specification = r.getString("specification") != null ? r.getString("specification") : "";
      material = r.getString("material") != null ? r.getString("material") : "";
      weightKg = r.getObject("weight_kg") != null ? r.getObject("weight_kg").toString() : "";

      // 이미지 및 도면 데이터 처리
      partImage = r.getString("part_image") != null ? r.getString("part_image") : "";
      drawingFile = r.getString("drawing_file") != null ? r.getString("drawing_file") : "";

      if(!partImage.isEmpty()) {
        String[] imgs = partImage.split("\\|");
        for(String img : imgs) {
          if(!img.isEmpty()) existingImages.add(img);
        }
      }
      if(!drawingFile.isEmpty()) {
        String[] dwgs = drawingFile.split("\\|");
        for(String dwg : dwgs) {
          if(!dwg.isEmpty()) existingDrawings.add(dwg);
        }
      }
    }
  }catch(Exception e){
    err="조회 실패: " + e.toString();
  }finally{
    close(r,p,c);
  }
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>부품 정보 수정</title>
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
    .form-group input, .form-group textarea, .form-group select { padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; transition: border-color 0.2s; }
    .form-group input:focus, .form-group textarea:focus, .form-group select:focus { outline: none; border-color: #357b66; box-shadow: 0 0 0 3px rgba(53, 123, 102, 0.1); }
    .file-input { display: none; }
    .file-label { display: flex; align-items: center; gap: 10px; cursor: pointer; background: #f0fdf4; border: 2px dashed #357b66; border-radius: 6px; padding: 16px; transition: all 0.2s; }
    .file-label:hover { background: #e0fce0; border-color: #2d6952; }
    .file-icon { font-size: 20px; }
    .file-text { font-size: 13px; color: #357b66; font-weight: 500; }
    .preview-box { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 12px; }
    .preview-item { position: relative; display: inline-block; }
    .preview-img { width: 80px; height: 80px; object-fit: cover; border-radius: 6px; border: 1px solid #cbd5e1; cursor: pointer; }
    .preview-remove { position: absolute; top: -8px; right: -8px; width: 24px; height: 24px; background: #dc2626; color: white; border: none; border-radius: 50%; cursor: pointer; font-weight: bold; font-size: 14px; display: flex; align-items: center; justify-content: center; padding: 0; transition: all 0.2s; }
    .preview-remove:hover { background: #991b1b; box-shadow: 0 2px 8px rgba(220, 38, 38, 0.4); }
    .delete-btn { background: #dc2626 !important; width: 28px !important; height: 28px !important; }
    .delete-btn:hover { background: #991b1b !important; }
    .form-group textarea { resize: vertical; min-height: 80px; }
    .info-box { background: #f0fdf4; border-left: 4px solid #357b66; border-radius: 4px; padding: 12px 16px; font-size: 12px; color: #166534; margin-bottom: 20px; }
    .alert-success { background: #dcfce7; border-left: 4px solid #16a34a; border-radius: 4px; padding: 12px 16px; font-size: 13px; color: #166534; margin-bottom: 16px; }
    .alert-error { background: #fee2e2; border-left: 4px solid #dc2626; border-radius: 4px; padding: 12px 16px; font-size: 13px; color: #991b1b; margin-bottom: 16px; }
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
      <h1 class="page-title">📝 부품 정보 수정</h1>
      <p class="page-desc">등록된 부품의 정보를 수정합니다.</p>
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
        부품의 모든 정보를 수정할 수 있습니다.
      </div>

      <form method="post" action="supplierPartEdit.jsp" id="partForm" onsubmit="return convertFilesToBase64()">
        <!-- Hidden Fields -->
        <input type="hidden" name="part_id" value="<%= partId %>">
        <input type="hidden" name="supplier_part_id" value="<%= "create".equals(pageMode) ? "" : (supplierPartId != null ? supplierPartId : "") %>">
        <input type="hidden" name="keptImageIndexes" id="keptImageIndexes" value="">
        <input type="hidden" name="keptDrawingIndexes" id="keptDrawingIndexes" value="">

        <!-- 기본 정보 -->
        <div class="form-section">
          <div class="form-section-title">🏷️ 기본 정보</div>

          <div class="form-row full">
            <div class="form-group">
              <label>차량 구동 방식 <span class="required">*</span></label>
              <div style="border: 1px solid #cbd5e1; border-radius: 6px; padding: 12px; background: #fafafa;">
                <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px;">
                  <%
                    String[] types = vehicleType.split(",");
                    java.util.Set<String> selectedTypes = new java.util.HashSet<>(java.util.Arrays.asList(types));
                  %>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="ev_ne" name="vehicle_types" value="내연" <%= selectedTypes.contains("내연") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>내연기관</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="ev_hev" name="vehicle_types" value="HEV" <%= selectedTypes.contains("HEV") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>HEV</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="ev_phev" name="vehicle_types" value="PHEV" <%= selectedTypes.contains("PHEV") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>PHEV</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="ev_ev" name="vehicle_types" value="전기" <%= selectedTypes.contains("전기") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>전기차</span>
                  </label>
                  <label style="display: flex; align-items: center; gap: 6px; font-weight: 400; margin-bottom: 0; cursor: pointer;">
                    <input type="checkbox" id="ev_fcev" name="vehicle_types" value="수소" <%= selectedTypes.contains("수소") ? "checked" : "" %> style="margin: 0; cursor: pointer;">
                    <span>수소전기차</span>
                  </label>
                </div>
              </div>
              <div style="font-size: 11px; color: #666; margin-top: 6px;">* 부품이 사용되는 모든 차량 유형을 선택하세요</div>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>부품번호</label>
              <input type="text" name="part_number" value="<%= partNumber %>">
            </div>
            <div class="form-group">
              <label>OEM 부품 번호</label>
              <input type="text" name="oem_part_no" value="<%= oemPartNo %>">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>부품명</label>
              <input type="text" name="part_name" value="<%= partName %>" required>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>카테고리</label>
              <input type="text" name="category" value="<%= category %>">
            </div>
            <div class="form-group">
              <label>세부 카테고리</label>
              <input type="text" name="sub_category" value="<%= subCategory %>">
            </div>
          </div>
        </div>

        <!-- 차량 정보 -->
        <div class="form-section">
          <div class="form-section-title">🚗 차량 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label>제조사</label>
              <input type="text" name="vehicle_maker" value="<%= vehicleMaker %>">
            </div>
            <div class="form-group">
              <label>차종</label>
              <input type="text" name="vehicle_model" value="<%= vehicleModel %>">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>연식</label>
              <input type="text" name="model_year" value="<%= modelYear %>">
            </div>
            <div class="form-group">
              <label>엔진/모델</label>
              <input type="text" name="engine_model" value="<%= engineModel %>">
            </div>
          </div>
        </div>

        <!-- 규격 정보 -->
        <div class="form-section">
          <div class="form-section-title">📏 규격 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label>소재</label>
              <input type="text" name="material" value="<%= material %>">
            </div>
            <div class="form-group">
              <label>중량 (kg)</label>
              <input type="number" name="weight_kg" step="0.01" value="<%= weightKg %>">
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>상세 규격</label>
              <textarea name="specification"><%= specification %></textarea>
            </div>
          </div>
        </div>

        <!-- 공급 정보 (수정 가능) -->
        <div class="form-section">
          <div class="form-section-title">💰 공급 정보</div>

          <div class="form-row">
            <div class="form-group">
              <label>판매단가 (KRW) <span class="required">*</span></label>
              <input type="number" name="sale_price" step="0.01" required value="<%= salePrice %>">
            </div>
            <div class="form-group">
              <label>통화</label>
              <select name="currency">
                <option value="KRW" <%= "KRW".equals(currency) ? "selected" : "" %>>KRW (원)</option>
                <option value="USD" <%= "USD".equals(currency) ? "selected" : "" %>>USD (달러)</option>
                <option value="JPY" <%= "JPY".equals(currency) ? "selected" : "" %>>JPY (엔)</option>
                <option value="CNY" <%= "CNY".equals(currency) ? "selected" : "" %>>CNY (위안)</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>MOQ (최소주문량) <span class="required">*</span></label>
              <input type="number" name="moq" step="0.01" required value="<%= moq %>">
            </div>
            <div class="form-group">
              <label>납기 (일) <span class="required">*</span></label>
              <input type="number" name="lead_time_days" step="1" required value="<%= leadTimeDays %>">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>현재 재고수량</label>
              <input type="number" name="inventory_qty" step="0.01" value="<%= inventoryQty %>">
            </div>
            <div class="form-group">
              <label>안전재고</label>
              <input type="number" name="safety_stock" step="0.01" value="<%= safetyStock %>">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>일일 생산능력</label>
              <input type="number" name="daily_capacity" step="0.01" value="<%= dailyCapacity %>">
            </div>
            <div class="form-group">
              <label>가격 유효기간</label>
              <input type="date" name="price_valid_until" value="<%= priceValidUntil %>">
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label>생산 가능 여부</label>
              <select name="production_available">
                <option value="Y" <%= "Y".equals(productionAvailable) ? "selected" : "" %>>가능</option>
                <option value="N" <%= "N".equals(productionAvailable) ? "selected" : "" %>>불가능</option>
              </select>
            </div>
            <div class="form-group">
              <label>평점 (0-5)</label>
              <input type="number" name="rating" step="0.1" min="0" max="5" value="<%= rating %>">
            </div>
          </div>
        </div>

        <!-- 파일 정보 -->
        <div class="form-section">
          <div class="form-section-title">📁 첨부 파일</div>

          <div class="form-row full">
            <div class="form-group">
              <label>부품 이미지</label>
              <% if(!existingImages.isEmpty()) { %>
              <div style="margin-bottom: 12px; font-size: 12px; color: #64748b;"><strong>현재 등록된 이미지:</strong></div>
              <div class="preview-box" id="existingImageBox" style="display: flex;">
                <% for(int i=0; i<existingImages.size(); i++) { %>
                  <div class="preview-item" id="existingImg_<%= i %>">
                    <img src="<%= existingImages.get(i) %>" class="preview-img" onclick="openImageModal('<%= existingImages.get(i) %>', 'image')" style="cursor: pointer;">
                    <button type="button" class="preview-remove delete-btn" onclick="deleteExistingImage(<%= i %>)" title="삭제">🗑️</button>
                    <input type="hidden" name="deletedImageIndex_<%= i %>" id="deletedImageIndex_<%= i %>" value="">
                  </div>
                <% } %>
              </div>
              <div style="margin-bottom: 12px; font-size: 12px; color: #64748b; margin-top: 8px;"><strong>추가할 새 이미지를 선택하면 함께 저장됩니다 (기존 이미지는 유지됨):</strong></div>
              <% } %>
              <label class="file-label" id="imageLabel" for="partImageFile">
                <span class="file-icon">📷</span>
                <span class="file-text" id="imageText">이미지를 선택하세요 (여러 장 가능)</span>
              </label>
              <input type="file" class="file-input" id="partImageFile" accept="image/*" multiple onchange="previewImages(this)">
              <div class="preview-box" id="imagePreviewBox"></div>
              <div class="info-box">최대 5MB / jpg, png, gif 형식 지원</div>
            </div>
          </div>

          <div class="form-row full">
            <div class="form-group">
              <label>도면 파일</label>
              <% if(!existingDrawings.isEmpty()) { %>
              <div style="margin-bottom: 12px; font-size: 12px; color: #64748b;"><strong>현재 등록된 도면:</strong></div>
              <div class="preview-box" id="existingDrawingBox" style="display: flex;">
                <% for(int i=0; i<existingDrawings.size(); i++) { %>
                  <div class="preview-item" id="existingDwg_<%= i %>">
                    <img src="<%= existingDrawings.get(i) %>" class="preview-img" onclick="openImageModal('<%= existingDrawings.get(i) %>', 'drawing')" style="cursor: pointer;">
                    <button type="button" class="preview-remove delete-btn" onclick="deleteExistingDrawing(<%= i %>)" title="삭제">🗑️</button>
                    <input type="hidden" name="deletedDrawingIndex_<%= i %>" id="deletedDrawingIndex_<%= i %>" value="">
                  </div>
                <% } %>
              </div>
              <div style="margin-bottom: 12px; font-size: 12px; color: #64748b; margin-top: 8px;"><strong>추가할 새 도면을 선택하면 함께 저장됩니다 (기존 도면은 유지됨):</strong></div>
              <% } %>
              <label class="file-label" id="drawingLabel" for="drawingFile">
                <span class="file-icon">📄</span>
                <span class="file-text" id="drawingText">도면을 선택하세요 (여러 개 가능)</span>
              </label>
              <input type="file" class="file-input" id="drawingFile" accept="image/*" multiple onchange="previewDrawings(this)">
              <div class="preview-box" id="drawingPreviewBox"></div>
              <div class="info-box">최대 5MB / jpg, png, pdf 형식 지원</div>
            </div>
          </div>
        </div>

        <!-- 버튼 -->
        <div class="action-bar">
          <% if("edit".equals(pageMode)) { %>
            <button type="button" class="btn btn-danger" onclick="if(confirm('정말 삭제하시겠습니까?')) { location.href='?action=delete&supplier_part_id=<%=supplierPartId%>'; }">🗑️ 삭제</button>
          <% } %>
          <button type="button" class="btn btn-secondary" onclick="location.href='supplierPart.jsp'">취소</button>
          <button type="submit" class="btn btn-primary">💾 저장</button>
        </div>
      </form>
    </div>
  </main>

  <script>
    // 파일 제출용 변수들
    var selectedImages = [];
    var selectedDrawings = [];
    var keptExistingImages = new Set();
    var keptExistingDrawings = new Set();

    // 기존 이미지/도면 인덱스는 삭제 플래그로만 관리
    // keptExistingImages와 keptExistingDrawings는 사용하지 않음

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
      var existingBox = document.getElementById('existingImageBox');

      previewBox.innerHTML = '';
      if (selectedImages.length === 0) {
        imageText.textContent = '이미지를 선택하세요 (여러 장 가능)';
        previewBox.style.display = 'none';
        return;
      }

      imageText.textContent = selectedImages.length + '개 이미지 추가됨';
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

      drawingText.textContent = selectedDrawings.length + '개 파일 추가됨';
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

    function convertFilesToBase64() {
      var form = document.getElementById('partForm');
      var promises = [];

      // 유지할 이미지/도면 인덱스 저장
      document.getElementById('keptImageIndexes').value = Array.from(keptExistingImages).join(',');
      document.getElementById('keptDrawingIndexes').value = Array.from(keptExistingDrawings).join(',');

      // 이미지 Base64 변환
      selectedImages.forEach(function(file, index) {
        var promise = new Promise(function(resolve) {
          var reader = new FileReader();
          reader.onload = function(e) {
            var input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'imageBase64_' + index;
            input.value = e.target.result;
            form.appendChild(input);
            resolve();
          };
          reader.readAsDataURL(file);
        });
        promises.push(promise);
      });

      // 도면 파일 Base64 변환
      selectedDrawings.forEach(function(file, index) {
        var promise = new Promise(function(resolve) {
          var reader = new FileReader();
          reader.onload = function(e) {
            var input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'drawingBase64_' + index;
            input.value = e.target.result;
            form.appendChild(input);
            resolve();
          };
          reader.readAsDataURL(file);
        });
        promises.push(promise);
      });

      // 모든 파일 변환 완료 후 제출
      if(promises.length === 0) {
        form.submit();
      } else {
        Promise.all(promises).then(function() {
          form.submit();
        });
      }

      return false;
    }

    // 이미지 확대 모달
    function openImageModal(src, type) {
      var modal = document.createElement('div');
      modal.style.cssText = 'position:fixed;top:0;left:0;width:100%;height:100%;background:rgba(0,0,0,0.8);display:flex;align-items:center;justify-content:center;z-index:9999;animation:fadeIn 0.3s;';

      var img = document.createElement('img');
      img.src = src;
      img.style.cssText = 'max-width:90%;max-height:90%;border-radius:8px;box-shadow:0 10px 40px rgba(0,0,0,0.4);cursor:pointer;';

      modal.appendChild(img);
      modal.onclick = function() { document.body.removeChild(modal); };
      img.onclick = function(e) { e.stopPropagation(); };
      document.body.appendChild(modal);
    }

    function deleteExistingImage(index) {
      var element = document.getElementById('existingImg_' + index);
      var hiddenInput = document.getElementById('deletedImageIndex_' + index);

      if (element && hiddenInput) {
        if (element.style.display === 'none') {
          // 복원
          element.style.display = 'block';
          hiddenInput.value = '';
        } else {
          // 삭제 표시
          element.style.display = 'none';
          hiddenInput.value = '1';
        }
      }
    }

    function deleteExistingDrawing(index) {
      var element = document.getElementById('existingDwg_' + index);
      var hiddenInput = document.getElementById('deletedDrawingIndex_' + index);

      if (element && hiddenInput) {
        if (element.style.display === 'none') {
          // 복원
          element.style.display = 'block';
          hiddenInput.value = '';
        } else {
          // 삭제 표시
          element.style.display = 'none';
          hiddenInput.value = '1';
        }
      }
    }

    // 파일 제출은 일단 비활성화 - form 기본 제출 사용
    // TODO: 나중에 Base64 파일 처리 추가
  </script>
</body>
</html>
