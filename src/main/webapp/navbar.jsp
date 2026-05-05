<%-- 
=======================================================
  Cart.It — REUSABLE NAVBAR FRAGMENT
  HOW TO USE: Add this ONE line at the top of every JSP:
  <%@ include file="navbar.jsp" %>
  
  REQUIRES: session attributes "userName" and "userEmail"
  set by your LoginServlet. That's it. Nothing else needed.
=======================================================
--%>
<%
    // --- Centralised session read. Works on EVERY page. ---
    String _uName  = (String) session.getAttribute("userName");
    String _uEmail = (String) session.getAttribute("userEmail");
    if (_uName  == null) _uName  = "";
    if (_uEmail == null) _uEmail = "";

    // --- Real cart count from session, not localStorage ---
    java.util.List<?> _cart = (java.util.List<?>) session.getAttribute("cart");
    int _cartCount = (_cart != null) ? _cart.size() : 0;
%>

<!-- =====================  NAVBAR  ===================== -->
<style>
    /* Scoped so these styles work on every page that includes this file */
    .ci-nav-glass {
        background: rgba(255, 255, 255, 0.85);
        backdrop-filter: blur(24px);
        -webkit-backdrop-filter: blur(24px);
        border: 1px solid rgba(255, 255, 255, 0.2);
        box-shadow: 0 4px 30px rgba(0, 0, 0, 0.08);
    }
    .ci-dropdown { position: relative; display: inline-block; }
    .ci-dropdown-menu {
        display: block;
        position: absolute;
        right: 0;
        top: calc(100% + 12px);
        min-width: 210px;
        background: rgba(255, 255, 255, 0.95);
        backdrop-filter: blur(20px);
        border: 1px solid rgba(0, 0, 0, 0.08);
        border-radius: 18px;
        box-shadow: 0 12px 40px rgba(0, 0, 0, 0.12);
        padding: 8px;
        opacity: 0;
        visibility: hidden;
        transform: translateY(8px);
        transition: opacity 0.25s ease, transform 0.25s ease, visibility 0.25s;
        z-index: 200;
    }
    .ci-dropdown:hover .ci-dropdown-menu,
    .ci-dropdown:focus-within .ci-dropdown-menu {
        opacity: 1;
        visibility: visible;
        transform: translateY(0);
    }
    .ci-dd-item {
        display: flex;
        align-items: center;
        gap: 10px;
        padding: 10px 14px;
        font-size: 14px;
        font-weight: 500;
        color: #374151;
        border-radius: 12px;
        transition: background 0.2s, color 0.2s;
        cursor: pointer;
        text-decoration: none;
    }
    .ci-dd-item:hover { background: rgba(99,102,241,0.08); color: #6366f1; }
    .ci-dd-item.danger { color: #ef4444; }
    .ci-dd-item.danger:hover { background: rgba(239,68,68,0.08); color: #dc2626; }
    .ci-dd-divider { height: 1px; background: rgba(0,0,0,0.06); margin: 6px 0; }
    #ci-cart-badge {
        position: absolute;
        top: -4px; right: -4px;
        min-width: 18px; height: 18px;
        background: #ec4899;
        color: #fff;
        font-size: 10px;
        font-weight: 700;
        border-radius: 99px;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 0 4px;
        line-height: 1;
        /* hidden by default; JS will show if count > 0 */
        display: none;
    }
    .ci-nav-link {
        font-size: 14px;
        font-weight: 500;
        color: #4b5563;
        transition: color 0.2s;
        text-decoration: none;
    }
    .ci-nav-link:hover { color: #6366f1; }
    /* Highlight the active page link */
    .ci-nav-link.active { color: #6366f1; font-weight: 700; }
</style>

<nav class="fixed top-5 left-1/2 -translate-x-1/2 z-50 w-[92%] max-w-5xl">
    <div class="ci-nav-glass rounded-full px-6 py-3 flex justify-between items-center">

        <!-- Brand -->
        <a href="indexx.jsp" class="flex items-center gap-2 group flex-shrink-0">
            <div class="bg-gradient-to-tr from-indigo-500 to-purple-500 p-2 rounded-lg
                        group-hover:rotate-12 transition-transform duration-300">
                <i data-lucide="shopping-cart" class="text-white w-4 h-4"></i>
            </div>
            <span style="font-family:'Space Grotesk',sans-serif"
                  class="font-bold text-xl tracking-tight text-gray-900">Cart.It</span>
        </a>

        <!-- Centre links (hidden on mobile) -->
        <div class="hidden md:flex items-center gap-7">
            <a href="indexx.jsp"           class="ci-nav-link">Home</a>
            <a href="services_explore.jsp" class="ci-nav-link">Services</a>
            <a href="custom_boxes_explore.jsp"            class="ci-nav-link">Boxes</a>
            <a href="stationery.jsp"       class="ci-nav-link">Stationery</a>
            <a href="daily_needs.jsp"      class="ci-nav-link">Daily Needs</a>
        </div>

        <!-- Right: cart + auth -->
        <div class="flex items-center gap-3 flex-shrink-0">

            <!-- Cart icon with REAL server-side badge -->
            <a href="cart_view.jsp" class="relative p-2 rounded-full hover:bg-black/5 transition-colors
                                           text-gray-600 hover:text-gray-900" aria-label="View cart">
                <i data-lucide="shopping-cart" class="w-5 h-5"></i>
                <%-- Render the badge inline from session so it's correct on first paint --%>
                <span id="ci-cart-badge"
                      style="<%= _cartCount > 0 ? "display:flex;" : "display:none;" %>">
                    <%= _cartCount %>
                </span>
            </a>

            <!-- Auth block -->
            <% if (!_uEmail.equals("")) { %>
                <%-- LOGGED IN: avatar + dropdown --%>
                <div class="ci-dropdown" tabindex="0">
                    <button class="flex items-center gap-2 p-1.5 pr-3 rounded-full
                                   hover:bg-black/5 transition-all border border-transparent
                                   hover:border-black/5 cursor-pointer">
                        <div class="w-8 h-8 rounded-full bg-gradient-to-tr from-indigo-500 to-purple-500
                                    flex items-center justify-center text-white text-xs font-bold shadow">
                            <%= _uName.substring(0, 1).toUpperCase() %>
                        </div>
                        <span class="hidden sm:block text-sm font-semibold text-gray-800 max-w-[90px] truncate">
                            <%= _uName %>
                        </span>
                        <i data-lucide="chevron-down" class="w-3.5 h-3.5 text-gray-400"></i>
                    </button>

                    <div class="ci-dropdown-menu">
                        <!-- Mini profile header -->
                        <div class="px-3 py-3 mb-1 rounded-xl bg-indigo-50/70">
                            <p class="text-[11px] text-gray-400 font-semibold uppercase tracking-wide">Signed in as</p>
                            <p class="text-sm font-bold text-gray-900 truncate"><%= _uEmail %></p>
                        </div>
                        <a href="user_profile.jsp" class="ci-dd-item">
                            <i data-lucide="user-circle" class="w-4 h-4"></i> My Profile
                        </a>
                        <a href="order_history.jsp" class="ci-dd-item">
                            <i data-lucide="package" class="w-4 h-4"></i> My Orders
                        </a>
                        <div class="ci-dd-divider"></div>
                        <a href="LogoutServlet" class="ci-dd-item danger">
                            <i data-lucide="log-out" class="w-4 h-4"></i> Logout
                        </a>
                    </div>
                </div>

            <% } else { %>
                <%-- NOT LOGGED IN: login button --%>
                <a href="login.jsp"
                   class="bg-slate-900 text-white px-5 py-2 rounded-xl font-bold text-sm
                          hover:bg-indigo-600 transition-all shadow-sm">
                    Login
                </a>
            <% } %>
        </div><!-- /right -->

    </div>
</nav>

<!-- ── Active-link highlighter ──────────────────────────────── -->
<!-- Runs after the nav is in the DOM; marks the current page link -->
<script>
(function () {
    var links = document.querySelectorAll('.ci-nav-link');
    var current = window.location.pathname.split('/').pop() || 'indexx.jsp';
    links.forEach(function (a) {
        if (a.getAttribute('href') === current) a.classList.add('active');
    });
})();
</script>
<!-- ── Cart badge live-update (called after AddToCart fetch) ── -->
<script>
/**
 * Call updateNavCartBadge(n) from any page after a successful
 * AddToCartServlet response to bump the badge without a full reload.
 * Pass -1 to trigger a server fetch instead.
 */
function updateNavCartBadge(newCount) {
    var badge = document.getElementById('ci-cart-badge');
    if (!badge) return;
    if (newCount > 0) {
        badge.textContent = newCount;
        badge.style.display = 'flex';
    } else {
        badge.style.display = 'none';
    }
}
</script>
