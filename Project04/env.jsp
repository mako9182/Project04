<%@ page import="java.io.*" %>
<%!
String envGet(String key) throws IOException {
    String v = System.getenv(key);
    if (v != null && !v.isEmpty()) return v;
    File f = new File(getServletConfig().getServletContext().getRealPath("/WEB-INF/.env"));
    if (f.isFile()) {
        try (BufferedReader r = new BufferedReader(new InputStreamReader(new FileInputStream(f), "UTF-8"))) {
            String line;
            while ((line = r.readLine()) != null) {
                line = line.trim();
                if (line.isEmpty() || line.startsWith("#")) continue;
                int eq = line.indexOf('=');
                if (eq < 0 || !line.substring(0, eq).trim().equals(key)) continue;
                String val = line.substring(eq + 1).trim();
                if (val.length() >= 2 && ((val.startsWith("\"") && val.endsWith("\"")) || (val.startsWith("'") && val.endsWith("'"))))
                    val = val.substring(1, val.length() - 1);
                return val;
            }
        }
    }
    throw new IllegalStateException(key + " 값이 없습니다. WEB-INF/.env 또는 환경 변수를 확인하세요.");
}
%>
