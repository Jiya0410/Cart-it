<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cart.It – Create Account</title>

  <script src="https://cdn.tailwindcss.com"></script>
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700&display=swap" rel="stylesheet">
  <script src="https://unpkg.com/lucide@latest"></script>

  <style>
    body {
      font-family: 'Outfit', sans-serif;
      background-color: #f9fafb;
    }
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

    <h2 class="text-center text-3xl font-extrabold text-gray-900">
      Create your account
    </h2>

    <p class="mt-2 text-center text-sm text-gray-600">
      Already have an account?
      <a href="login.jsp" class="font-medium text-indigo-600 hover:text-indigo-500">
        Sign in
      </a>
    </p>

  </div>


  <div class="mt-8 sm:mx-auto sm:w-full sm:max-w-md">

    <div
      class="bg-white py-8 px-4 shadow-xl shadow-gray-200/50 sm:rounded-2xl sm:px-10 border border-gray-100">

      <!-- SIGNUP FORM -->

<form action="<%=request.getContextPath()%>/RegisterServlet" method="post" class="space-y-6">
        <div>
          <label class="block text-sm font-medium text-gray-700">Full Name</label>

          <div class="mt-1 relative">
            <i data-lucide="user"
              class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400 w-5 h-5"></i>

            <input name="name" type="text" required
              class="appearance-none block w-full pl-10 px-3 py-3 border border-gray-300 rounded-xl shadow-sm placeholder-gray-400 focus:outline-none focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm">
          </div>
        </div>


        <div>
          <label class="block text-sm font-medium text-gray-700">Email address</label>

          <div class="mt-1 relative">
            <i data-lucide="mail"
              class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400 w-5 h-5"></i>

            <input name="email" type="email" required
              class="appearance-none block w-full pl-10 px-3 py-3 border border-gray-300 rounded-xl shadow-sm placeholder-gray-400 focus:outline-none focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm">
          </div>
        </div>


        <div>
          <label class="block text-sm font-medium text-gray-700">Password</label>

          <div class="mt-1 relative">
            <i data-lucide="lock"
              class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400 w-5 h-5"></i>

            <input name="password" type="password" required
              class="appearance-none block w-full pl-10 px-3 py-3 border border-gray-300 rounded-xl shadow-sm placeholder-gray-400 focus:outline-none focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm">
          </div>
        </div>


        <div>
          <button type="submit"
            class="w-full flex justify-center py-3 px-4 border border-transparent rounded-xl shadow-sm text-sm font-bold text-white bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 transition-colors">
            Create Account
          </button>
        </div>

      </form>

    </div>

  </div>


  <script>
    lucide.createIcons();
  </script>

</body>
</html>

