<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Must have pending OTP in session
    String pendingEmail = (String) session.getAttribute("pendingEmail");
    if (pendingEmail == null) {
        response.sendRedirect("signup.jsp");
        return;
    }
    String otpError = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Verify Email - Cart.It</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700&display=swap" rel="stylesheet">
  <script src="https://unpkg.com/lucide@latest"></script>
  <style>
    body { font-family: 'Outfit', sans-serif; background-color: #f9fafb; }
    .otp-input {
      width: 52px; height: 60px;
      text-align: center; font-size: 24px; font-weight: 700;
      border: 2px solid #e5e7eb; border-radius: 14px;
      outline: none; transition: border-color 0.2s;
      font-family: 'Outfit', sans-serif;
    }
    .otp-input:focus { border-color: #6366f1; box-shadow: 0 0 0 3px rgba(99,102,241,0.15); }
    .otp-input.filled { border-color: #6366f1; background: #f5f3ff; }
  </style>
</head>
<body class="min-h-screen flex flex-col justify-center py-12 sm:px-6 lg:px-8">

  <div class="sm:mx-auto sm:w-full sm:max-w-md flex flex-col items-center">
    <a href="indexx.jsp" class="flex items-center gap-2 mb-6">
      <div class="bg-indigo-600 p-2 rounded-lg">
        <i data-lucide="shopping-cart" class="text-white w-6 h-6"></i>
      </div>
      <span class="font-bold text-3xl tracking-tight text-gray-900">Cart.It</span>
    </a>
  </div>

  <div class="mt-4 sm:mx-auto sm:w-full sm:max-w-md">
    <div class="bg-white py-8 px-4 shadow-xl shadow-gray-200/50 sm:rounded-2xl sm:px-10 border border-gray-100 text-center">

      <!-- Icon -->
      <div class="w-16 h-16 bg-indigo-100 rounded-full flex items-center justify-center mx-auto mb-4">
        <i data-lucide="mail-check" class="w-8 h-8 text-indigo-600"></i>
      </div>

      <h2 class="text-2xl font-extrabold text-gray-900 mb-2">Check your email</h2>
      <p class="text-gray-500 text-sm mb-6">
        We sent a 6-digit OTP to<br>
        <strong class="text-gray-800"><%= pendingEmail %></strong>
      </p>

      <% if ("wrong".equals(otpError)) { %>
      <div class="mb-4 p-3 bg-red-50 border border-red-200 rounded-xl text-red-600 text-sm font-semibold">
        Wrong OTP. Please try again.
      </div>
      <% } %>
      <% if ("expired".equals(otpError)) { %>
      <div class="mb-4 p-3 bg-orange-50 border border-orange-200 rounded-xl text-orange-600 text-sm font-semibold">
        OTP expired. Please <a href="signup.jsp" class="underline">sign up again</a>.
      </div>
      <% } %>

      <form action="VerifyOtpServlet" method="post" onsubmit="return collectOtp()">
        <input type="hidden" name="otp" id="otpHidden">

        <!-- 6 OTP boxes -->
        <div class="flex gap-2 justify-center mb-6">
          <input class="otp-input" type="text" maxlength="1" id="o1" oninput="moveNext(this,'o2')" onkeydown="movePrev(event,this,'')">
          <input class="otp-input" type="text" maxlength="1" id="o2" oninput="moveNext(this,'o3')" onkeydown="movePrev(event,this,'o1')">
          <input class="otp-input" type="text" maxlength="1" id="o3" oninput="moveNext(this,'o4')" onkeydown="movePrev(event,this,'o2')">
          <input class="otp-input" type="text" maxlength="1" id="o4" oninput="moveNext(this,'o5')" onkeydown="movePrev(event,this,'o3')">
          <input class="otp-input" type="text" maxlength="1" id="o5" oninput="moveNext(this,'o6')" onkeydown="movePrev(event,this,'o4')">
          <input class="otp-input" type="text" maxlength="1" id="o6" oninput="moveNext(this,'')"   onkeydown="movePrev(event,this,'o5')">
        </div>

        <button type="submit"
          class="w-full py-3 bg-indigo-600 text-white font-bold rounded-xl hover:bg-indigo-700 transition mb-4">
          Verify & Create Account
        </button>
      </form>

      <!-- Resend OTP -->
      <p class="text-sm text-gray-500">
        Didn't get the email?
        <a href="ResendOtpServlet" class="text-indigo-600 font-semibold hover:underline">Resend OTP</a>
      </p>
      <p class="text-xs text-gray-400 mt-2">OTP is valid for 10 minutes.</p>

      <div class="mt-4 pt-4 border-t border-gray-100">
        <a href="signup.jsp" class="text-sm text-gray-400 hover:text-gray-600">
          Wrong email? Go back
        </a>
      </div>
    </div>
  </div>

  <script>
    lucide.createIcons();

    function moveNext(current, nextId) {
      current.value = current.value.replace(/[^0-9]/g,'');
      if (current.value.length === 1) {
        current.classList.add('filled');
        if (nextId) document.getElementById(nextId).focus();
      } else {
        current.classList.remove('filled');
      }
    }

    function movePrev(e, current, prevId) {
      if (e.key === 'Backspace' && current.value === '' && prevId) {
        var prev = document.getElementById(prevId);
        prev.value = '';
        prev.classList.remove('filled');
        prev.focus();
      }
    }

    function collectOtp() {
      var otp = '';
      ['o1','o2','o3','o4','o5','o6'].forEach(function(id){
        otp += document.getElementById(id).value;
      });
      if (otp.length !== 6) {
        alert('Please enter all 6 digits of the OTP.');
        return false;
      }
      document.getElementById('otpHidden').value = otp;
      return true;
    }

    // Auto-focus first box
    document.getElementById('o1').focus();
  </script>
</body>
</html>
