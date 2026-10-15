<%@ page contentType="text/html; charset=UTF-8" %><%@ include file="db.jsp" %>
<% request.setCharacterEncoding("UTF-8");String msg="",err="";if("POST".equalsIgnoreCase(request.getMethod())){Connection c=null;PreparedStatement p=null;try{c=getConnection();p=c.prepareStatement("INSERT INTO supplier_ratings(rating_id,buyer_id,supplier_id,po_id,price_score,quality_score,delivery_score,response_score,overall_score,comment) VALUES(?,?,?,?,?,?,?,?,?,?)");p.setString(1,request.getParameter("rating_id"));p.setString(2,request.getParameter("buyer_id"));p.setString(3,request.getParameter("supplier_id"));p.setString(4,request.getParameter("po_id"));String v5=request.getParameter("price_score");if(v5==null||v5.isBlank())p.setNull(5,Types.DECIMAL);else p.setBigDecimal(5,new java.math.BigDecimal(v5));String v6=request.getParameter("quality_score");if(v6==null||v6.isBlank())p.setNull(6,Types.DECIMAL);else p.setBigDecimal(6,new java.math.BigDecimal(v6));String v7=request.getParameter("delivery_score");if(v7==null||v7.isBlank())p.setNull(7,Types.DECIMAL);else p.setBigDecimal(7,new java.math.BigDecimal(v7));String v8=request.getParameter("response_score");if(v8==null||v8.isBlank())p.setNull(8,Types.DECIMAL);else p.setBigDecimal(8,new java.math.BigDecimal(v8));String v9=request.getParameter("overall_score");if(v9==null||v9.isBlank())p.setNull(9,Types.DECIMAL);else p.setBigDecimal(9,new java.math.BigDecimal(v9));p.setString(10,request.getParameter("comment"));p.executeUpdate();msg="저장되었습니다.";}catch(Exception e){err=e.toString();}finally{close(p,c);}} %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>공급업체 평가</title>
<style>
:root{
  --navy-900:#0b2545;
  --navy-800:#0f2f57;
  --navy-700:#153e6f;
  --blue-500:#2f6fed;
  --blue-400:#5b8def;
  --ink:#1b2b41;
  --sub:#5c7089;
  --line:#e3e9f2;
  --bg:#f4f7fc;
  --green:#1fa971;
  --green-bg:#e8f8f1;
  --orange:#e08a1f;
  --orange-bg:#fdf3e6;
  --red:#e0473f;
  --red-bg:#fdeceb;
}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);font-family:"Pretendard","Malgun Gothic","Segoe UI",Arial,sans-serif;color:var(--ink)}

/* ===== Header ===== */
.topbar{
  background:linear-gradient(120deg,var(--navy-900) 0%,var(--navy-700) 100%);
  color:#fff;padding:22px 32px 20px;
  display:flex;align-items:center;justify-content:space-between;
}
.topbar-left{display:flex;align-items:center;gap:14px}
.logo-box{
  width:44px;height:44px;border-radius:12px;background:rgba(255,255,255,.14);
  display:flex;align-items:center;justify-content:center;font-weight:800;font-size:18px;
  border:1px solid rgba(255,255,255,.25);
}
.topbar h1{margin:0;font-size:20px;font-weight:800;letter-spacing:-.2px}
.topbar .flow{margin-top:3px;font-size:12.5px;color:#b9cdec;font-weight:500}
.topbar-right{display:flex;align-items:center;gap:10px}
.chip{
  display:flex;align-items:center;gap:7px;background:rgba(255,255,255,.10);
  border:1px solid rgba(255,255,255,.22);padding:7px 14px;border-radius:999px;
  font-size:12.5px;font-weight:600;color:#eaf1ff;
}
.chip .dot{width:7px;height:7px;border-radius:50%;background:#4ade80;box-shadow:0 0 0 3px rgba(74,222,128,.25)}

/* ===== Nav ===== */
nav{
  display:flex;flex-wrap:wrap;background:#fff;border-bottom:1px solid var(--line);
  padding:0 24px;position:sticky;top:0;z-index:5;box-shadow:0 1px 0 rgba(15,47,87,.03);
}
nav a{
  padding:13px 14px;text-decoration:none;color:var(--sub);font-size:13px;font-weight:600;
  border-bottom:2.5px solid transparent;transition:.15s ease;white-space:nowrap;
}
nav a:hover{color:var(--navy-800)}
nav a.active{color:var(--blue-500);border-bottom-color:var(--blue-500);background:linear-gradient(#fff,rgba(47,111,237,.05))}

/* ===== Layout ===== */
.container{width:min(1080px,94%);margin:32px auto 60px}
.page-head{margin-bottom:18px;display:flex;align-items:flex-end;justify-content:space-between;gap:20px;flex-wrap:wrap}
.page-head .eyebrow{
  font-size:12px;font-weight:700;color:var(--blue-500);letter-spacing:.4px;
  text-transform:uppercase;margin-bottom:6px;
}
.page-head h2{margin:0;font-size:23px;font-weight:800;color:var(--navy-900)}
.page-head p{margin:6px 0 0;font-size:13px;color:var(--sub)}

.overall-card{
  display:flex;align-items:center;gap:14px;background:#fff;border:1px solid var(--line);
  border-radius:14px;padding:12px 20px;box-shadow:0 8px 22px -16px rgba(15,47,87,.3);
}
.overall-card .num{font-size:30px;font-weight:800;color:var(--green)}
.overall-card .lbl{font-size:12px;color:var(--sub);font-weight:600}

.card{
  background:#fff;border:1px solid var(--line);border-radius:16px;
  padding:30px 32px;box-shadow:0 10px 30px -18px rgba(15,47,87,.25);
}

.banner{
  display:flex;align-items:center;gap:9px;padding:12px 16px;border-radius:10px;
  font-size:13px;font-weight:600;margin-bottom:20px;
}
.banner.msg{background:var(--green-bg);color:var(--green)}
.banner.err{background:var(--red-bg);color:var(--red)}

.section-label{
  font-size:13px;font-weight:800;color:var(--navy-800);margin:26px 0 16px;
  display:flex;align-items:center;gap:8px;
}
.section-label:first-child{margin-top:0}
.section-label:before{content:"";width:4px;height:14px;background:var(--blue-500);border-radius:2px}

.form-grid{display:grid;grid-template-columns:1fr 1fr;gap:20px 24px}
.field{display:flex;flex-direction:column;gap:7px}
.field label{font-size:12.5px;font-weight:700;color:var(--sub)}
.field input{
  width:100%;padding:11px 13px;border:1.5px solid var(--line);border-radius:10px;
  font-size:14px;color:var(--ink);background:#fbfcfe;transition:.15s ease;
}
.field input:focus{
  outline:none;border-color:var(--blue-500);background:#fff;
  box-shadow:0 0 0 4px rgba(47,111,237,.12);
}
.field input[readonly]{background:#eef2f8;color:var(--sub)}

.score-grid{display:grid;grid-template-columns:1fr 1fr;gap:18px 24px}
.score-field{
  border:1.5px solid var(--line);border-radius:12px;padding:14px 16px;background:#fbfcfe;
}
.score-field.highlight{background:var(--green-bg);border-color:#bfe9d6}
.score-top{display:flex;align-items:center;justify-content:space-between;margin-bottom:8px}
.score-top label{font-size:12.5px;font-weight:700;color:var(--sub)}
.score-top input{
  width:64px;text-align:center;padding:5px 6px;border:1.5px solid var(--line);border-radius:8px;
  font-size:14px;font-weight:700;color:var(--navy-900);background:#fff;
}
.score-top input:focus{outline:none;border-color:var(--blue-500);box-shadow:0 0 0 4px rgba(47,111,237,.12)}
.gauge{height:7px;border-radius:4px;background:#e6ecf5;overflow:hidden}
.gauge > i{display:block;height:100%;border-radius:4px;background:linear-gradient(90deg,var(--blue-400),var(--blue-500));transition:width .2s ease}

.actions{margin-top:26px;display:flex;justify-content:flex-end;gap:10px}
button.primary{
  background:linear-gradient(120deg,var(--blue-500),#3f7cf0);
  color:#fff;border:0;border-radius:10px;padding:12px 26px;font-size:14px;font-weight:700;
  cursor:pointer;box-shadow:0 8px 18px -8px rgba(47,111,237,.55);transition:.15s ease;
}
button.primary:hover{transform:translateY(-1px);box-shadow:0 10px 22px -8px rgba(47,111,237,.65)}
</style>
</head>
<body>

<div class="topbar">
  <div class="topbar-left">
    <div class="logo-box">B</div>
    <div>
      <h1>Buyer System — 자동차 부품 수요자</h1>
      <div class="flow">부품검색 → RFQ → 견적비교 → 발주 → 입고 → 품질검수 → 공급업체 평가</div>
    </div>
  </div>
  <div class="topbar-right">
    <div class="chip"><span class="dot"></span>BUY001 · 구매팀</div>
  </div>
</div>

<nav>
<a href="buyerDashboard.jsp">Buyer Dashboard</a><a href="buyer.jsp">회사정보</a>
<a href="partSearch.jsp">부품 통합검색</a><a href="rfq.jsp">RFQ 작성</a>
<a href="buyerRfqList.jsp">RFQ 현황</a><a href="quoteCompare.jsp">견적 비교</a>
<a href="purchaseOrder.jsp">PO 작성</a><a href="buyerPoList.jsp">발주현황</a>
<a href="receiving.jsp">입고</a><a href="inspection.jsp">품질검수</a>
<a href="claim.jsp">클레임</a><a href="rating.jsp" class="active">공급업체 평가</a>
<a href="supplierDashboard.jsp">Supplier 화면 전환</a>
</nav>

<div class="container">
  <div class="page-head">
    <div>
      <div class="eyebrow">Supplier Rating</div>
      <h2>공급업체 평가</h2>
      <p>발주 건에 대한 공급업체의 가격·품질·납기·대응 역량을 평가하고 기록합니다.</p>
    </div>
    <div class="overall-card">
      <div>
        <div class="lbl">종합점수</div>
        <div class="num" id="overallDisplay">4.7</div>
      </div>
    </div>
  </div>

  <div class="card">
    <% if(!msg.equals("")){ %><div class="banner msg">✓ <%=msg%></div><% } %>
    <% if(!err.equals("")){ %><div class="banner err">⚠ <%=err%></div><% } %>

    <form method="post">
      <div class="section-label">평가 대상</div>
      <div class="form-grid">
        <div class="field"><label>Rating ID</label><input type="text" name="rating_id" value="RAT001"></div>
        <div class="field"><label>Buyer ID</label><input type="text" name="buyer_id" value="BUY001"></div>
        <div class="field"><label>Supplier ID</label><input type="text" name="supplier_id" value="SUP001"></div>
        <div class="field"><label>PO Number</label><input type="text" name="po_id" value="PO001"></div>
      </div>

      <div class="section-label">평가 점수 (5점 만점)</div>
      <div class="score-grid">
        <div class="score-field">
          <div class="score-top"><label>가격점수</label><input type="number" step="0.1" min="0" max="5" class="score-input" name="price_score" value="4.5"></div>
          <div class="gauge"><i style="width:90%"></i></div>
        </div>
        <div class="score-field">
          <div class="score-top"><label>품질점수</label><input type="number" step="0.1" min="0" max="5" class="score-input" name="quality_score" value="4.8"></div>
          <div class="gauge"><i style="width:96%"></i></div>
        </div>
        <div class="score-field">
          <div class="score-top"><label>납기점수</label><input type="number" step="0.1" min="0" max="5" class="score-input" name="delivery_score" value="4.7"></div>
          <div class="gauge"><i style="width:94%"></i></div>
        </div>
        <div class="score-field">
          <div class="score-top"><label>대응점수</label><input type="number" step="0.1" min="0" max="5" class="score-input" name="response_score" value="4.6"></div>
          <div class="gauge"><i style="width:92%"></i></div>
        </div>
        <div class="score-field highlight">
          <div class="score-top"><label>종합점수</label><input type="number" step="0.1" min="0" max="5" class="score-input" id="overallInput" name="overall_score" value="4.7"></div>
          <div class="gauge"><i style="width:94%;background:linear-gradient(90deg,#3fc088,var(--green))"></i></div>
        </div>
      </div>

      <div class="section-label">평가 의견</div>
      <div class="field"><input type="text" name="comment" value="" placeholder="평가 의견을 입력하세요"></div>

      <div class="actions"><button type="submit" class="primary">저장</button></div>
    </form>
  </div>
</div>

<script>
document.querySelectorAll('.score-input').forEach(function(inp){
  var gauge = inp.closest('.score-field').querySelector('.gauge > i');
  function sync(){
    var v = parseFloat(inp.value);
    if(isNaN(v)) v = 0;
    v = Math.max(0, Math.min(5, v));
    gauge.style.width = (v/5*100) + '%';
    if(inp.id === 'overallInput'){
      document.getElementById('overallDisplay').textContent = v.toFixed(1);
    }
  }
  inp.addEventListener('input', sync);
  sync();
});
</script>

</body>
</html>
