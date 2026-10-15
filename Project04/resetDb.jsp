<%@ page contentType="text/html; charset=UTF-8" %><%@ page import="java.sql.*" %><%@ include file="db.jsp" %>
<% request.setCharacterEncoding("UTF-8");
String role = request.getParameter("role");
if(role == null || role.isEmpty()) role = "buyer";
String msg="",err="";
if("POST".equalsIgnoreCase(request.getMethod())){Connection c=null;Statement s=null;try{
c=getConnection();
s=c.createStatement();
// 외래키 제약 조건 일시 비활성화
s.executeUpdate("SET FOREIGN_KEY_CHECKS=0");
// 거래 데이터만 삭제 (순서 중요)
s.executeUpdate("DELETE FROM supplier_ratings");
s.executeUpdate("DELETE FROM claims");
s.executeUpdate("DELETE FROM inspections");
s.executeUpdate("DELETE FROM receivings");
s.executeUpdate("DELETE FROM shipments");
s.executeUpdate("DELETE FROM purchase_orders");
s.executeUpdate("DELETE FROM quotes");
s.executeUpdate("DELETE FROM rfq");
// 외래키 제약 조건 다시 활성화
s.executeUpdate("SET FOREIGN_KEY_CHECKS=1");
msg="✅ 모든 거래 데이터가 완전히 삭제되었습니다.<br>대시보드를 새로고침(F5)하면 초기 상태로 보입니다.";
}catch(Exception e){err="❌ 오류: "+e.toString();}finally{close(s,c);}}
String bgGradient = role.equals("supplier") ? "linear-gradient(125deg, #ecf7f4 0%, #d4e8e2 43%, #357b66 100%)" : "linear-gradient(125deg, #edf5fb 0%, #cfe2f3 43%, #2c70b5 100%)";
String dashboardPage = role.equals("supplier") ? "supplierDashboard.jsp" : "buyerDashboard.jsp";
String roleText = role.equals("supplier") ? "공급자" : "수요자";
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><title>DB 초기화</title><style>body{font-family:Malgun Gothic,sans-serif;background:<%=bgGradient%>;margin:0;padding:20px;min-height:100vh}.container{max-width:500px;margin:30px auto;background:white;border-radius:10px;padding:30px;box-shadow:0 2px 10px rgba(0,0,0,0.1)}.title{font-size:24px;font-weight:700;color:#0f172a;margin-bottom:10px}.desc{color:#64748b;font-size:14px;margin-bottom:20px}.msg{background:#d1fae5;color:#065f46;padding:15px;border-radius:6px;margin-bottom:20px;border-left:4px solid #10b981}.err{background:#fee2e2;color:#b91c1c;padding:15px;border-radius:6px;margin-bottom:20px;border-left:4px solid #dc2626}.button-group{display:flex;gap:10px}.btn{padding:10px 20px;border:none;border-radius:6px;font-size:14px;font-weight:700;cursor:pointer}.btn-danger{background:#dc2626;color:white}.btn-danger:hover{background:#b91c1c}.btn-secondary{background:#e2e8f0;color:#1e293b}.btn-secondary:hover{background:#cbd5e1}.info{background:#f0f9ff;border-left:4px solid #0284c7;padding:12px;border-radius:6px;margin-top:20px;font-size:12px;color:#0c4a6e}</style></head><body><div class="container"><div class="title">🔄 DB 초기화</div><div class="desc"><%=roleText%>의 거래 데이터를 삭제하고 초기 상태로 복구합니다.</div><%if(!msg.equals("")){%><div class="msg"><%=msg%></div><%}%><%if(!err.equals("")){%><div class="err"><%=err%></div><%}%><form method="post"><input type="hidden" name="role" value="<%=role%>"><div class="button-group"><button type="submit" class="btn btn-danger" onclick="return confirm('정말 모든 거래 데이터를 삭제하시겠습니까?')">🗑️ 거래 데이터 삭제</button><a href="<%=dashboardPage%>" class="btn btn-secondary" style="text-decoration:none">← 돌아가기</a></div></form><div class="info">✓ 삭제되는 데이터: RFQ, Quote, Order, Shipment, Receiving, Inspection, Claims, Ratings<br>✓ 유지되는 데이터: Buyer, Supplier, Parts, Supplier_Parts</div></div></body></html>
