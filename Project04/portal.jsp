<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>역할 선택 - 자동차 부품 B2B Open Market</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }

    body {
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 20px;
      background:
        radial-gradient(circle at 12% 18%, rgba(255,255,255,.95) 0 4%, transparent 28%),
        radial-gradient(circle at 72% 8%, rgba(44,112,181,.20) 0 9%, rgba(53,123,102,.20) 35%, transparent 55%),
        linear-gradient(125deg, #edf5fb 0%, #d4e8e2 50%, #f0f5f9 100%);
      position: relative;
      overflow-x: hidden;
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
        linear-gradient(to top, rgba(44,112,181,.10), rgba(53,123,102,.08)),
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

    .portal-container {
      max-width: 1200px;
      width: 100%;
      display: flex;
      flex-direction: column;
      align-items: center;
      gap: 40px;
      position: relative;
      z-index: 1;
    }

    .portal-header {
      text-align: center;
      color: #0f172a;
      margin-bottom: 20px;
    }

    .portal-header h1 {
      font-size: 36px;
      font-weight: 900;
      margin-bottom: 8px;
      background: linear-gradient(135deg, #2c70b5 0%, #357b66 100%);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
    }

    .portal-header p {
      font-size: 16px;
      color: #64748b;
      font-weight: 500;
    }

    .roles-grid {
      display: grid;
      grid-template-columns: repeat(2, 1fr);
      gap: 32px;
      width: 100%;
    }

    .role-card {
      background: white;
      border-radius: 12px;
      padding: 40px 32px;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
      border: 1px solid #e2e8f0;
      transition: all 0.3s ease;
      display: flex;
      flex-direction: column;
      gap: 20px;
    }

    .role-card:hover {
      box-shadow: 0 12px 24px rgba(0, 0, 0, 0.12);
      transform: translateY(-4px);
      border-color: #cbd5e1;
    }

    .role-icon {
      width: 60px;
      height: 60px;
      border-radius: 12px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 28px;
      font-weight: 700;
    }

    .role-card.buyer .role-icon {
      background: #eff6ff;
      color: #2c70b5;
    }

    .role-card.supplier .role-icon {
      background: #f0fdf4;
      color: #357b66;
    }

    .role-card h2 {
      font-size: 22px;
      font-weight: 800;
      color: #0f172a;
    }

    .role-description {
      font-size: 13px;
      color: #64748b;
      line-height: 1.8;
      margin: 8px 0 0;
    }

    .role-features {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
      margin: 8px 0;
    }

    .feature-tag {
      background: #f1f5f9;
      color: #475569;
      padding: 4px 10px;
      border-radius: 4px;
      font-size: 11px;
      font-weight: 600;
      white-space: nowrap;
    }

    .role-card.buyer .feature-tag {
      background: #eff6ff;
      color: #2c70b5;
    }

    .role-card.supplier .feature-tag {
      background: #f0fdf4;
      color: #357b66;
    }

    .role-action {
      margin-top: 12px;
    }

    .btn-login {
      width: 100%;
      padding: 12px 24px;
      border: none;
      border-radius: 8px;
      font-size: 14px;
      font-weight: 700;
      cursor: pointer;
      transition: all 0.2s ease;
      text-decoration: none;
      display: inline-block;
      text-align: center;
      color: white;
    }

    .role-card.buyer .btn-login {
      background: #2c70b5;
    }

    .role-card.buyer .btn-login:hover {
      background: #1f4a81;
      box-shadow: 0 6px 16px rgba(44, 112, 181, 0.3);
    }

    .role-card.supplier .btn-login {
      background: #357b66;
    }

    .role-card.supplier .btn-login:hover {
      background: #1f4a3c;
      box-shadow: 0 6px 16px rgba(53, 123, 102, 0.3);
    }

    .portal-footer {
      display: flex;
      gap: 20px;
      justify-content: center;
      align-items: center;
      padding-top: 20px;
      border-top: 1px solid #e2e8f0;
      width: 100%;
      flex-wrap: wrap;
    }

    .portal-footer a {
      font-size: 12px;
      color: #64748b;
      text-decoration: none;
      transition: color 0.2s ease;
    }

    .portal-footer a:hover {
      color: #2c70b5;
    }

    .portal-footer .divider {
      width: 1px;
      height: 16px;
      background: #cbd5e1;
    }

    @media (max-width: 768px) {
      .roles-grid {
        grid-template-columns: 1fr;
        gap: 24px;
      }

      .portal-header h1 {
        font-size: 28px;
      }

      .role-card {
        padding: 30px 24px;
      }
    }
  </style>
</head>
<body>
  <div class="portal-container">
    <div class="portal-header">
      <h1><span style="-webkit-text-fill-color: initial; background: none;">🚗</span> B2B Auto Parts Open Market</h1>
      <p>자동차 부품 공급망 플랫폼</p>
    </div>

    <div class="roles-grid">
      <!-- Buyer Card -->
      <div class="role-card buyer">
        <div class="role-icon">B</div>
        <div>
          <h2>수요자 Buyer</h2>
          <p class="role-description">1차 자동차 부품 구매사. 부품을 검색하고 공급업체로부터 견적을 받아 최적의 공급자를 선택하세요.</p>
          <div class="role-features">
            <span class="feature-tag">📝 부품검색</span>
            <span class="feature-tag">📋 RFQ</span>
            <span class="feature-tag">💰 견적비교</span>
            <span class="feature-tag">📦 발주</span>
            <span class="feature-tag">📥 입고</span>
            <span class="feature-tag">⭐ 평가</span>
          </div>
        </div>
        <div class="role-action">
          <a href="buyerLogin.jsp" class="btn-login">Buyer 로그인</a>
        </div>
      </div>

      <!-- Supplier Card -->
      <div class="role-card supplier">
        <div class="role-icon">S</div>
        <div>
          <h2>공급자 Supplier</h2>
          <p class="role-description">2차 자동차 부품 협력업체. 부품을 등록하고 구매사의 견적 요청에 응하세요.</p>
          <div class="role-features">
            <span class="feature-tag">📚 부품등록</span>
            <span class="feature-tag">💹 가격관리</span>
            <span class="feature-tag">📬 RFQ접수</span>
            <span class="feature-tag">💬 견적작성</span>
            <span class="feature-tag">✓ 수주</span>
            <span class="feature-tag">🚚 출하</span>
          </div>
        </div>
        <div class="role-action">
          <a href="supplierLogin.jsp" class="btn-login">Supplier 로그인</a>
        </div>
      </div>
    </div>

    <div class="portal-footer">
      <a href="initDb.jsp">🔄 DB 초기화</a>
      <div class="divider"></div>
      <a href="#">📖 사용 가이드</a>
      <div class="divider"></div>
      <a href="#">❓ 고객 지원</a>
    </div>
  </div>
</body>
</html>
