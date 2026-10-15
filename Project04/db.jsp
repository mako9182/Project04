<%@ include file="env.jsp" %>
<%@ page import="java.sql.*" %>
<%!
public Connection getConnection() throws Exception {
    Class.forName("com.mysql.cj.jdbc.Driver");
    return DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/autoparts_b2b?serverTimezone=Asia/Seoul&characterEncoding=UTF-8&useUnicode=true&useSSL=false",
        envGet("DB_USER"), envGet("DB_PASSWORD"));
}
public void close(AutoCloseable... arr){
    for(AutoCloseable x: arr) if(x!=null) try{x.close();}catch(Exception e){}
}
%>