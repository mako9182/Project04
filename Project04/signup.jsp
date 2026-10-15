<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>회원가입 - 자동차 부품 B2B Open Market</title>
  <link rel="stylesheet" href="style.css">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Malgun Gothic", sans-serif; }

    body {
      background: linear-gradient(135deg, #f1f5f9 0%, #e2e8f0 100%);
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 20px;
    }

    .signup-container {
      background: white;
      border-radius: 12px;
      box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
      width: 100%;
      max-width: 600px;
      overflow: hidden;
      border: 1px solid #e2e8f0;
    }

    .signup-header {
      background: linear-gradient(135deg, #2c70b5 0%, #357b66 100%);
      color: white;
      padding: 40px 30px;
      text-align: center;
    }

    .signup-header h1 {
      font-size: 28px;
      font-weight: 800;
      margin-bottom: 8px;
    }

    .signup-header p {
      font-size: 13px;
      opacity: 0.9;
      font-weight: 500;
    }

    .tabs {
      display: grid;
      grid-template-columns: 1fr 1fr;
      border-bottom: 2px solid #e2e8f0;
      padding: 0;
      margin: 0;
      background: #f8fafc;
    }

    .tab-button {
      padding: 16px 20px;
      border: none;
      background: transparent;
      color: #64748b;
      font-size: 13px;
      font-weight: 700;
      cursor: pointer;
      transition: all 0.2s ease;
      border-bottom: 3px solid transparent;
      position: relative;
      bottom: -2px;
    }

    .tab-button.active.buyer {
      color: #2c70b5;
      border-bottom-color: #2c70b5;
    }

    .tab-button.active.supplier {
      color: #357b66;
      border-bottom-color: #357b66;
    }

    .tab-button:hover {
      color: #0f172a;
    }

    .tab-content {
      display: none;
      padding: 32px 30px;
      animation: fadeIn 0.3s ease;
      max-height: 800px;
      overflow-y: auto;
    }

    .tab-content.active {
      display: block;
    }

    @keyframes fadeIn {
      from { opacity: 0; }
      to { opacity: 1; }
    }

    .info-msg {
      background: #eff6ff;
      border: 1px solid #bfdbfe;
      border-radius: 8px;
      color: #1e40af;
      padding: 12px 14px;
      margin-bottom: 20px;
      font-size: 12px;
      font-weight: 500;
    }

    .tab-content.active.supplier-content .info-msg {
      background: #f0fdf4;
      border-color: #bbf7d0;
      color: #166534;
    }

    .form-group {
      margin-bottom: 18px;
    }

    .form-group label {
      display: block;
      font-size: 13px;
      font-weight: 700;
      color: #0f172a;
      margin-bottom: 6px;
    }

    .required {
      color: #dc2626;
    }

    .form-group input {
      width: 100%;
      padding: 11px 13px;
      border: 1px solid #cbd5e1;
      border-radius: 8px;
      font-size: 13px;
      color: #0f172a;
      transition: all 0.2s ease;
      background: #ffffff;
    }

    .form-group input:focus {
      outline: none;
      border-color: #2c70b5;
      box-shadow: 0 0 0 3px rgba(44, 112, 181, 0.1);
    }

    .tab-content.active.supplier-content .form-group input:focus {
      border-color: #357b66;
      box-shadow: 0 0 0 3px rgba(53, 123, 102, 0.1);
    }

    .form-group input::placeholder {
      color: #94a3b8;
    }

    .form-row {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 12px;
    }

    .signup-button {
      width: 100%;
      padding: 12px;
      border: none;
      border-radius: 8px;
      font-size: 14px;
      font-weight: 700;
      color: white;
      cursor: pointer;
      transition: all 0.2s ease;
      margin-top: 8px;
    }

    .tab-content.active:not(.supplier-content) .signup-button {
      background: #2c70b5;
    }

    .tab-content.active:not(.supplier-content) .signup-button:hover {
      background: #1f4a81;
      box-shadow: 0 4px 12px rgba(44, 112, 181, 0.3);
    }

    .tab-content.active.supplier-content .signup-button {
      background: #357b66;
    }

    .tab-content.active.supplier-content .signup-button:hover {
      background: #1f4a3c;
      box-shadow: 0 4px 12px rgba(53, 123, 102, 0.3);
    }

    .login-link {
      text-align: center;
      margin-top: 16px;
      padding-top: 16px;
      border-top: 1px solid #e2e8f0;
      font-size: 12px;
      color: #64748b;
    }

    .login-link a {
      color: #2c70b5;
      font-weight: 600;
      text-decoration: none;
    }

    .tab-content.active.supplier-content .login-link a {
      color: #357b66;
    }

    .login-link a:hover {
      text-decoration: underline;
    }

    @media (max-width: 600px) {
      .form-row {
        grid-template-columns: 1fr;
      }

      .signup-header {
        padding: 30px 20px;
      }

      .signup-header h1 {
        font-size: 24px;
      }

      .tab-content {
        padding: 24px 20px;
      }
    }
  </style>
</head>
<body>
  <div class="signup-container">
    <div class="signup-header">
      <h1>📝 회원가입</h1>
      <p>자동차 부품 공급망 플랫폼에 가입하세요</p>
    </div>

    <div class="tabs">
      <button class="tab-button buyer active" onclick="switchTab(event, 'buyer-tab')">
        🛒 수요자 (Buyer)
      </button>
      <button class="tab-button supplier" onclick="switchTab(event, 'supplier-tab')">
        🏭 공급자 (Supplier)
      </button>
    </div>

    <!-- Buyer 회원가입 -->
    <div id="buyer-tab" class="tab-content active">
      <div class="info-msg">
        ℹ️ 로그인 ID와 비밀번호를 설정하세요.
      </div>

      <form action="signupProcess.jsp" method="post">
        <input type="hidden" name="role" value="buyer">

        <div class="form-row">
          <div class="form-group">
            <label>로그인 ID <span class="required">*</span></label>
            <input type="text" name="id" placeholder="buyer01 (영문+숫자)" required pattern="[a-zA-Z0-9]{4,20}">
            <small style="font-size: 11px; color: #94a3b8; margin-top: 4px;">※ 영문 대소문자, 숫자 4-20자</small>
          </div>
          <div class="form-group">
            <label>회사명 <span class="required">*</span></label>
            <input type="text" name="company_name" placeholder="회사명 입력" required>
          </div>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>사업자번호 <span class="required">*</span></label>
            <input type="text" name="business_no" placeholder="000-00-00000" required>
          </div>
          <div class="form-group">
            <label>부서 (선택)</label>
            <input type="text" name="department" placeholder="구매팀 등">
          </div>
        </div>

        <div class="form-group">
          <label>담당자명 <span class="required">*</span></label>
          <input type="text" name="manager_name" placeholder="담당자명 입력" required>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>전화번호 <span class="required">*</span></label>
            <input type="tel" name="phone" placeholder="02-0000-0000" required>
          </div>
          <div class="form-group">
            <label>이메일 <span class="required">*</span></label>
            <input type="email" name="email" placeholder="buyer@company.com" required>
          </div>
        </div>

        <div class="form-group">
          <label>로그인 비밀번호 <span class="required">*</span></label>
          <input type="password" name="password" placeholder="password" required minlength="6">
        </div>

        <div class="form-group">
          <label>비밀번호 확인 <span class="required">*</span></label>
          <input type="password" name="password_confirm" placeholder="password 재입력" required minlength="6">
        </div>

        <button type="submit" class="signup-button">회원가입</button>
      </form>

      <div class="login-link">
        이미 계정이 있으신가요? <a href="buyerLogin.jsp">로그인</a>
      </div>
    </div>

    <!-- Supplier 회원가입 -->
    <div id="supplier-tab" class="tab-content supplier-content">
      <div class="info-msg">
        ℹ️ 로그인 ID와 비밀번호를 설정하세요.
      </div>

      <form action="signupProcess.jsp" method="post">
        <input type="hidden" name="role" value="supplier">

        <div class="form-row">
          <div class="form-group">
            <label>로그인 ID <span class="required">*</span></label>
            <input type="text" name="id" placeholder="supplier01 (영문+숫자)" required pattern="[a-zA-Z0-9]{4,20}">
            <small style="font-size: 11px; color: #7c2d12; margin-top: 4px;">※ 영문 대소문자, 숫자 4-20자</small>
          </div>
          <div class="form-group">
            <label>회사명 <span class="required">*</span></label>
            <input type="text" name="company_name" placeholder="회사명 입력" required>
          </div>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>사업자번호 <span class="required">*</span></label>
            <input type="text" name="business_no" placeholder="000-00-00000" required>
          </div>
          <div class="form-group">
            <label>대표자명 (선택)</label>
            <input type="text" name="representative" placeholder="대표자명">
          </div>
        </div>

        <div class="form-group">
          <label>주소 <span class="required">*</span></label>
          <input type="text" name="address" placeholder="회사 주소" required>
        </div>

        <div class="form-group">
          <label>담당자명 <span class="required">*</span></label>
          <input type="text" name="manager_name" placeholder="담당자명 입력" required>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>전화번호 <span class="required">*</span></label>
            <input type="tel" name="phone" placeholder="031-0000-0000" required>
          </div>
          <div class="form-group">
            <label>이메일 <span class="required">*</span></label>
            <input type="email" name="email" placeholder="supplier@company.com" required>
          </div>
        </div>

        <div class="form-group">
          <label>회사소개 (선택)</label>
          <input type="text" name="company_intro" placeholder="회사에 대한 간단한 소개">
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>홈페이지 (선택)</label>
            <input type="text" name="homepage" placeholder="http://example.com">
          </div>
          <div class="form-group">
            <label>인증현황 (선택)</label>
            <input type="text" name="certifications" placeholder="IATF16949 등">
          </div>
        </div>

        <div class="form-group">
          <label>로그인 비밀번호 <span class="required">*</span></label>
          <input type="password" name="password" placeholder="password" required minlength="6">
        </div>

        <div class="form-group">
          <label>비밀번호 확인 <span class="required">*</span></label>
          <input type="password" name="password_confirm" placeholder="password 재입력" required minlength="6">
        </div>

        <button type="submit" class="signup-button">회원가입</button>
      </form>

      <div class="login-link">
        이미 계정이 있으신가요? <a href="supplierLogin.jsp">로그인</a>
      </div>
    </div>
  </div>

  <script>
    function switchTab(e, tabId) {
      document.querySelectorAll('.tab-content').forEach(tab => {
        tab.classList.remove('active');
      });
      document.querySelectorAll('.tab-button').forEach(btn => {
        btn.classList.remove('active');
      });
      document.getElementById(tabId).classList.add('active');
      e.target.classList.add('active');
    }
  </script>
</body>
</html>
