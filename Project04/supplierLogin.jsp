<%@ page contentType="text/html; charset=UTF-8" %>
<%
  String errorMsg = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Supplier 로그인 - 자동차 부품 B2B Open Market</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto,
                   "Noto Sans KR", "Malgun Gothic", Arial, sans-serif;
    }

    html, body { min-height: 100%; }

    body {
      min-height: 100vh;
      color: #0f2742;
      overflow-x: hidden;
      background:
        radial-gradient(circle at 12% 18%, rgba(255,255,255,.95) 0 4%, transparent 28%),
        radial-gradient(circle at 72% 8%, rgba(53,123,102,.38) 0 9%, transparent 35%),
        linear-gradient(125deg, #ecf7f4 0%, #d4e8e2 43%, #357b66 100%);
      position: relative;
    }

    body::before {
      content: "";
      position: fixed;
      left: 0;
      right: 0;
      bottom: 0;
      height: 34vh;
      z-index: 0;
      background:
        linear-gradient(to top, rgba(53,123,102,.28), rgba(53,123,102,.02)),
        repeating-linear-gradient(90deg,
          rgba(255,255,255,.12) 0,
          rgba(255,255,255,.12) 1px,
          transparent 1px,
          transparent 96px);
      clip-path: polygon(0 33%, 13% 27%, 24% 36%, 38% 22%, 52% 38%, 66% 19%, 79% 30%, 89% 16%, 100% 26%, 100% 100%, 0 100%);
      pointer-events: none;
    }

    body::after {
      content: "";
      position: fixed;
      width: 520px;
      height: 520px;
      right: -160px;
      top: -150px;
      border-radius: 50%;
      background: rgba(255,255,255,.16);
      border: 1px solid rgba(255,255,255,.32);
      box-shadow: 0 0 0 80px rgba(255,255,255,.06);
      pointer-events: none;
      z-index: 0;
    }

    .page-shell {
      position: relative;
      z-index: 1;
      min-height: 100vh;
      padding: 34px 5vw 44px;
      display: flex;
      flex-direction: column;
    }

    .topbar {
      width: min(1240px, 100%);
      margin: 0 auto 34px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 20px;
    }

    .brand { line-height: 1.2; }
    .brand strong {
      display: block;
      font-size: 29px;
      letter-spacing: -1px;
      color: #0d3155;
    }
    .brand span {
      display: block;
      margin-top: 5px;
      font-size: 14px;
      letter-spacing: 2.2px;
      color: #55718d;
      font-weight: 700;
    }

    .top-link {
      color: #345877;
      text-decoration: none;
      font-size: 16px;
      font-weight: 700;
      padding: 10px 14px;
      border: 1px solid rgba(50,86,118,.22);
      border-radius: 999px;
      background: rgba(255,255,255,.36);
      backdrop-filter: blur(8px);
    }
    .top-link:hover { background: rgba(255,255,255,.64); }

    .main-layout {
      width: min(1240px, 100%);
      margin: auto;
      display: grid;
      grid-template-columns: 1.08fr .92fr;
      gap: 72px;
      align-items: center;
    }

    .hero {
      padding: 34px 6px;
      max-width: 590px;
    }

    .hero-badge {
      display: inline-flex;
      align-items: center;
      gap: 8px;
      padding: 8px 13px;
      border-radius: 999px;
      background: rgba(255,255,255,.58);
      border: 1px solid rgba(255,255,255,.72);
      box-shadow: 0 10px 25px rgba(34,73,108,.08);
      font-size: 15px;
      font-weight: 800;
      color: #315a7c;
      margin-bottom: 22px;
    }

    .hero h1 {
      font-size: clamp(40px, 4.8vw, 64px);
      line-height: 1.18;
      letter-spacing: -2.4px;
      color: #0b3459;
      margin-bottom: 22px;
    }

    .hero h1 em {
      font-style: normal;
      color: #357b66;
    }

    .hero-desc {
      color: #496984;
      font-size: 19px;
      line-height: 1.85;
      margin-bottom: 32px;
    }

    .feature-row {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 14px;
    }

    .feature {
      min-height: 118px;
      padding: 18px 15px;
      border-radius: 18px;
      background: rgba(255,255,255,.40);
      border: 1px solid rgba(255,255,255,.60);
      box-shadow: 0 16px 35px rgba(38,77,112,.08);
      backdrop-filter: blur(10px);
    }

    .feature-icon {
      width: 38px;
      height: 38px;
      display: grid;
      place-items: center;
      border-radius: 12px;
      margin-bottom: 12px;
      background: rgba(53,123,102,.12);
      color: #1f6d53;
      font-size: 23px;
    }

    .feature strong {
      display: block;
      font-size: 16px;
      margin-bottom: 4px;
      color: #173c5d;
    }
    .feature span {
      font-size: 14px;
      line-height: 1.5;
      color: #668097;
    }

    .login-card {
      width: 100%;
      max-width: 480px;
      justify-self: end;
      background: rgba(255,255,255,.88);
      border: 1px solid rgba(255,255,255,.78);
      border-radius: 26px;
      box-shadow: 0 28px 70px rgba(29,61,92,.22);
      overflow: hidden;
      backdrop-filter: blur(18px);
    }

    .login-header {
      padding: 34px 38px 22px;
      text-align: center;
      background: linear-gradient(180deg, rgba(247,251,255,.92), rgba(255,255,255,.30));
    }

    .login-header .small-title {
      color: #7690a7;
      font-size: 15px;
      font-weight: 800;
      letter-spacing: 1.4px;
      margin-bottom: 9px;
    }

    .login-header h2 {
      font-size: 37px;
      letter-spacing: -1.3px;
      color: #112f4d;
      margin-bottom: 8px;
    }
    .login-header h2 span { color: #357b66; }
    .login-header p { color: #74879a; font-size: 16px; }

    .login-content { padding: 18px 38px 36px; }

    .error-msg {
      background: #fff0f0;
      border: 1px solid #ffd0d0;
      border-radius: 11px;
      color: #a52727;
      padding: 11px 13px;
      margin-bottom: 17px;
      font-size: 15px;
      font-weight: 700;
    }

    .form-group { margin-bottom: 15px; }
    .form-group label {
      display: block;
      color: #244765;
      font-size: 15px;
      font-weight: 800;
      margin: 0 0 7px 2px;
    }

    .input-wrap { position: relative; }
    .input-icon {
      position: absolute;
      left: 15px;
      top: 50%;
      transform: translateY(-50%);
      color: #7290aa;
      font-size: 19px;
      pointer-events: none;
    }

    .form-group input {
      width: 100%;
      height: 50px;
      padding: 0 15px 0 44px;
      border: 1px solid #ccd9e5;
      border-radius: 12px;
      background: rgba(255,255,255,.82);
      color: #183853;
      font-size: 16px;
      outline: none;
      transition: .2s ease;
    }

    .form-group input:focus {
      border-color: #52a08d;
      box-shadow: 0 0 0 4px rgba(53,123,102,.10);
      background: #fff;
    }
    .form-group input::placeholder { color: #9cadbb; }

    .btn-login {
      width: 100%;
      height: 52px;
      margin-top: 7px;
      border: 0;
      border-radius: 12px;
      background: linear-gradient(135deg, #3d9b7e 0%, #238054 100%);
      color: #fff;
      font-size: 18px;
      font-weight: 800;
      letter-spacing: .2px;
      cursor: pointer;
      box-shadow: 0 12px 24px rgba(35,128,84,.24);
      transition: transform .18s ease, box-shadow .18s ease, filter .18s ease;
    }
    .btn-login:hover {
      transform: translateY(-1px);
      box-shadow: 0 15px 28px rgba(35,128,84,.30);
      filter: brightness(.98);
    }

    .divider {
      display: flex;
      align-items: center;
      gap: 12px;
      color: #9aabba;
      font-size: 14px;
      margin: 22px 0 16px;
    }
    .divider::before, .divider::after {
      content: "";
      height: 1px;
      flex: 1;
      background: #dde6ee;
    }

    .form-actions {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 10px;
    }

    .form-actions a {
      min-height: 44px;
      display: flex;
      align-items: center;
      justify-content: center;
      border: 1px solid #ccd8e3;
      background: rgba(255,255,255,.72);
      color: #45637d;
      border-radius: 11px;
      font-size: 15px;
      font-weight: 800;
      text-decoration: none;
      transition: .2s ease;
    }
    .form-actions a:hover {
      background: #f4f8fb;
      border-color: #9fb6ca;
      color: #174e7d;
    }

    .help-text {
      text-align: center;
      margin-top: 18px;
      padding: 11px 12px;
      border-radius: 10px;
      background: #f4f8fb;
      color: #75899a;
      font-size: 14px;
    }
    .help-text b { color: #3c6486; }

    .footer-note {
      width: min(1240px, 100%);
      margin: 28px auto 0;
      color: rgba(35,70,99,.62);
      font-size: 13px;
      letter-spacing: 2px;
      font-weight: 800;
    }

    @media (max-width: 920px) {
      .main-layout {
        grid-template-columns: 1fr;
        gap: 24px;
      }
      .hero {
        max-width: none;
        text-align: center;
        padding: 15px 0 5px;
      }
      .hero-desc { max-width: 620px; margin-left: auto; margin-right: auto; }
      .feature-row { max-width: 680px; margin: 0 auto; }
      .login-card { justify-self: center; max-width: 540px; }
      .footer-note { text-align: center; }
    }

    @media (max-width: 600px) {
      .page-shell { padding: 22px 16px 30px; }
      .topbar { margin-bottom: 14px; }
      .brand strong { font-size: 23px; }
      .brand span { font-size: 12px; letter-spacing: 1.6px; }
      .hero h1 { font-size: 39px; }
      .hero-desc { font-size: 17px; }
      .feature-row { grid-template-columns: 1fr; }
      .feature { min-height: 0; }
      .login-header { padding: 28px 22px 18px; }
      .login-content { padding: 15px 22px 28px; }
      .login-header h2 { font-size: 32px; }
      .form-actions { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>
  <div class="page-shell">
    <header class="topbar">
      <div class="brand">
        <strong>자동차 부품 B2B</strong>
        <span>AUTO PARTS B2B OPEN MARKET</span>
      </div>
      <a class="top-link" href="portal.jsp">처음으로</a>
    </header>

    <main class="main-layout">
      <section class="hero">
        <div class="hero-badge">B2B OPEN MARKET · SUPPLIER</div>
        <h1>안정적인 판로,<br><em>지속 가능한 성장</em>을 만드는 파트너</h1>
        <p class="hero-desc">
          구매기업과 공급기업을 더 빠르고 안정적으로 연결합니다.<br>
          신뢰할 수 있는 거래와 효율적인 공급망 관리를 한 곳에서 시작하세요.
        </p>

        <div class="feature-row">
          <div class="feature">
            <div class="feature-icon">✓</div>
            <strong>안정적인 거래처</strong>
            <span>신뢰할 수 있는 대형 구매기업과의 B2B 거래</span>
          </div>
          <div class="feature">
            <div class="feature-icon">📈</div>
            <strong>판로 확대</strong>
            <span>다양한 구매기업에 제품을 제안하고 판매</span>
          </div>
          <div class="feature">
            <div class="feature-icon">🤝</div>
            <strong>지속 가능한 성장</strong>
            <span>장기적 파트너십과 함께 비즈니스 성장</span>
          </div>
        </div>
      </section>

      <section class="login-card">
        <div class="login-header">
          <div class="small-title">SUPPLIER ACCOUNT</div>
          <h2><span>공급자</span> 로그인</h2>
          <p>자동차 부품 B2B Open Market에 오신 것을 환영합니다.</p>
        </div>

        <div class="login-content">
          <% if (errorMsg != null && errorMsg.equals("supplier")) { %>
            <div class="error-msg">아이디 또는 비밀번호가 올바르지 않습니다.</div>
          <% } %>

          <form method="post" action="loginProcess.jsp">
            <input type="hidden" name="role" value="supplier">

            <div class="form-group">
              <label for="supplier_id">협력사 ID</label>
              <div class="input-wrap">
                <span class="input-icon">🏭</span>
                <input id="supplier_id" type="text" name="id" placeholder="협력사 ID를 입력하세요" required autofocus>
              </div>
            </div>

            <div class="form-group">
              <label for="password">비밀번호</label>
              <div class="input-wrap">
                <span class="input-icon">▣</span>
                <input id="password" type="password" name="password" placeholder="비밀번호를 입력하세요" required>
              </div>
            </div>

            <button type="submit" class="btn-login">로그인</button>
          </form>

          <div class="divider">또는</div>

          <div class="form-actions">
            <a href="signup.jsp">회원가입</a>
            <a href="portal.jsp">뒤로가기</a>
          </div>
        </div>
      </section>
    </main>

    <div class="footer-note">BETTER SUPPLY · BETTER PARTNERSHIP · BETTER BUSINESS</div>
  </div>
</body>
</html>
