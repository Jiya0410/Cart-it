<%-- 
=======================================================
  Cart.It - REUSABLE NAVBAR FRAGMENT
=======================================================
--%>
<%
    String _uName  = (String) session.getAttribute("userName");
    String _uEmail = (String) session.getAttribute("userEmail");
    if (_uName  == null) _uName  = "";
    if (_uEmail == null) _uEmail = "";

    java.util.List<?> _cart = (java.util.List<?>) session.getAttribute("cart");
    int _cartCount = (_cart != null) ? _cart.size() : 0;
%>

<style>
    .ci-nav-glass {
        background: rgba(255,255,255,0.85);
        backdrop-filter: blur(24px);
        -webkit-backdrop-filter: blur(24px);
        border: 1px solid rgba(255,255,255,0.2);
        box-shadow: 0 4px 30px rgba(0,0,0,0.08);
    }
    .ci-dropdown { position: relative; display: inline-block; }
    .ci-dropdown-menu {
        display: block; position: absolute; right: 0;
        top: calc(100% + 12px); min-width: 210px;
        background: rgba(255,255,255,0.95); backdrop-filter: blur(20px);
        border: 1px solid rgba(0,0,0,0.08); border-radius: 18px;
        box-shadow: 0 12px 40px rgba(0,0,0,0.12); padding: 8px;
        opacity: 0; visibility: hidden; transform: translateY(8px);
        transition: opacity 0.25s ease, transform 0.25s ease, visibility 0.25s;
        z-index: 200;
    }
    .ci-dropdown:hover .ci-dropdown-menu,
    .ci-dropdown:focus-within .ci-dropdown-menu {
        opacity: 1; visibility: visible; transform: translateY(0);
    }
    .ci-dd-item {
        display: flex; align-items: center; gap: 10px;
        padding: 10px 14px; font-size: 14px; font-weight: 500;
        color: #374151; border-radius: 12px;
        transition: background 0.2s, color 0.2s;
        cursor: pointer; text-decoration: none;
    }
    .ci-dd-item:hover { background: rgba(99,102,241,0.08); color: #6366f1; }
    .ci-dd-item.danger { color: #ef4444; }
    .ci-dd-item.danger:hover { background: rgba(239,68,68,0.08); color: #dc2626; }
    .ci-dd-divider { height: 1px; background: rgba(0,0,0,0.06); margin: 6px 0; }
    #ci-cart-badge {
        position: absolute; top: -4px; right: -4px;
        min-width: 18px; height: 18px; background: #ec4899;
        color: #fff; font-size: 10px; font-weight: 700;
        border-radius: 99px; display: flex;
        align-items: center; justify-content: center;
        padding: 0 4px; line-height: 1; display: none;
    }
    .ci-nav-link {
        font-size: 14px; font-weight: 500; color: #4b5563;
        transition: color 0.2s; text-decoration: none;
    }
    .ci-nav-link:hover { color: #6366f1; }
    .ci-nav-link.active { color: #6366f1; font-weight: 700; }

    /* Mic button */
    #ci-mic-btn {
        width: 36px; height: 36px; border-radius: 50%;
        border: 1.5px solid #e5e7eb; background: #fff;
        cursor: pointer; display: flex; align-items: center;
        justify-content: center; transition: all 0.2s;
        flex-shrink: 0; outline: none;
    }
    #ci-mic-btn:hover { border-color: #6366f1; background: #f5f3ff; }
    #ci-mic-btn.listening {
        border-color: #ef4444; background: #fef2f2;
        animation: micGlow 1s ease-in-out infinite;
    }
    @keyframes micGlow {
        0%,100% { box-shadow: 0 0 0 0 rgba(239,68,68,0.5); }
        50%      { box-shadow: 0 0 0 7px rgba(239,68,68,0); }
    }

    /* Command panel overlay */
    #ci-panel-overlay {
        display: none; position: fixed; inset: 0;
        background: rgba(15,23,42,0.5);
        backdrop-filter: blur(6px);
        z-index: 99998;
        align-items: flex-start;
        justify-content: center;
        padding-top: 100px;
    }
    #ci-panel-overlay.open { display: flex; }
    #ci-panel {
        background: #fff; border-radius: 20px;
        width: 420px; max-width: 94vw;
        box-shadow: 0 24px 60px rgba(0,0,0,0.2);
        overflow: hidden;
        font-family: 'Outfit', sans-serif;
    }
    #ci-panel-header {
        display: flex; align-items: center; justify-content: space-between;
        padding: 16px 20px;
        border-bottom: 1px solid #f1f5f9;
    }
    #ci-panel-header span {
        font-size: 15px; font-weight: 800; color: #0f172a;
        display: flex; align-items: center; gap: 8px;
    }
    #ci-panel-close {
        width: 28px; height: 28px; border-radius: 50%;
        border: none; background: #f1f5f9;
        cursor: pointer; font-size: 16px; color: #64748b;
        display: flex; align-items: center; justify-content: center;
        transition: background 0.2s;
    }
    #ci-panel-close:hover { background: #e2e8f0; }

    /* Mic area */
    #ci-mic-area {
        display: flex; flex-direction: column; align-items: center;
        padding: 24px 20px 16px;
        border-bottom: 1px solid #f1f5f9;
    }
    #ci-big-mic {
        width: 72px; height: 72px; border-radius: 50%;
        border: 2px solid #e5e7eb; background: #f8fafc;
        display: flex; align-items: center; justify-content: center;
        cursor: pointer; transition: all 0.2s; margin-bottom: 10px;
        outline: none;
    }
    #ci-big-mic:hover { border-color: #6366f1; background: #f5f3ff; }
    #ci-big-mic.active {
        border-color: #ef4444; background: #fef2f2;
        animation: micGlow 1s ease-in-out infinite;
    }
    #ci-mic-label {
        font-size: 13px; font-weight: 600; color: #64748b;
        text-align: center; min-height: 20px;
    }
    #ci-mic-label.heard { color: #16a34a; }
    #ci-mic-label.error-msg { color: #dc2626; }

    /* Commands grid */
    #ci-commands {
        padding: 16px 20px 20px;
    }
    #ci-commands p {
        font-size: 11px; font-weight: 800; color: #94a3b8;
        text-transform: uppercase; letter-spacing: 0.08em;
        margin-bottom: 10px;
    }
    .ci-cmd-grid {
        display: grid; grid-template-columns: 1fr 1fr;
        gap: 8px;
    }
    .ci-cmd-btn {
        padding: 10px 12px;
        background: #f8fafc; border: 1.5px solid #e5e7eb;
        border-radius: 12px; font-size: 13px; font-weight: 600;
        color: #374151; cursor: pointer; text-align: left;
        transition: all 0.15s; font-family: 'Outfit', sans-serif;
        display: flex; align-items: center; gap: 8px;
    }
    .ci-cmd-btn:hover {
        background: #f0f9ff; border-color: #6366f1; color: #6366f1;
    }
    .ci-cmd-btn svg { flex-shrink: 0; }

    /* Toast */
    #ci-toast {
        display: none; position: fixed;
        bottom: 24px; left: 50%; transform: translateX(-50%);
        background: #0f172a; color: #fff;
        padding: 10px 20px; border-radius: 999px;
        font-size: 13px; font-weight: 600;
        font-family: 'Outfit', sans-serif;
        z-index: 99999; white-space: nowrap;
        box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        transition: opacity 0.3s;
    }
    #ci-toast.success { background: #16a34a; }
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

        <!-- Centre links -->
        <a href="indexx.jsp"               class="ci-nav-link">Home</a>
        <a href="services_explore.jsp"     class="ci-nav-link">Services</a>
        <a href="custom_boxes_explore.jsp" class="ci-nav-link">Boxes</a>
        <a href="stationery.jsp"           class="ci-nav-link">Stationery</a>
        <a href="daily_needs.jsp"          class="ci-nav-link">Daily Needs</a>

        <!-- Right: mic + cart + auth -->
        <div class="flex items-center gap-3 flex-shrink-0">

            <!-- MIC BUTTON -->
            <button id="ci-mic-btn" onclick="openPanel()" title="Voice Commands">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"
                     viewBox="0 0 24 24" fill="none" stroke="#6b7280"
                     stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 2a3 3 0 0 1 3 3v7a3 3 0 0 1-6 0V5a3 3 0 0 1 3-3z"/>
                    <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
                    <line x1="12" y1="19" x2="12" y2="23"/>
                    <line x1="8"  y1="23" x2="16" y2="23"/>
                </svg>
            </button>

            <!-- Cart -->
            <a href="cart.jsp" class="relative p-2 rounded-full hover:bg-black/5 transition-colors
                                      text-gray-600 hover:text-gray-900" aria-label="View cart">
                <i data-lucide="shopping-cart" class="w-5 h-5"></i>
                <span id="ci-cart-badge"
                      style="<%= _cartCount > 0 ? "display:flex;" : "display:none;" %>">
                    <%= _cartCount %>
                </span>
            </a>

            <!-- Auth -->
            <% if (!_uEmail.equals("")) { %>
                <div class="ci-dropdown" tabindex="0">
                    <button class="flex items-center gap-2 p-1.5 pr-3 rounded-full
                                   hover:bg-black/5 transition-all border border-transparent
                                   hover:border-black/5 cursor-pointer">
                        <div class="w-8 h-8 rounded-full bg-gradient-to-tr from-indigo-500 to-purple-500
                                    flex items-center justify-center text-white text-xs font-bold shadow">
                            <%= _uName.substring(0,1).toUpperCase() %>
                        </div>
                        <span class="hidden sm:block text-sm font-semibold text-gray-800 max-w-[90px] truncate">
                            <%= _uName %>
                        </span>
                        <i data-lucide="chevron-down" class="w-3.5 h-3.5 text-gray-400"></i>
                    </button>
                    <div class="ci-dropdown-menu">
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
                <a href="login.jsp"
                   class="bg-slate-900 text-white px-5 py-2 rounded-xl font-bold text-sm
                          hover:bg-indigo-600 transition-all shadow-sm">
                    Login
                </a>
            <% } %>

        </div><!-- /right -->
    </div>
</nav>

<!-- Command Panel -->
<div id="ci-panel-overlay">
    <div id="ci-panel">
        <div id="ci-panel-header">
            <span>
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"
                     viewBox="0 0 24 24" fill="none" stroke="#6366f1"
                     stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 2a3 3 0 0 1 3 3v7a3 3 0 0 1-6 0V5a3 3 0 0 1 3-3z"/>
                    <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
                    <line x1="12" y1="19" x2="12" y2="23"/>
                    <line x1="8"  y1="23" x2="16" y2="23"/>
                </svg>
                Voice Commands
            </span>
            <button id="ci-panel-close" onclick="closePanel()">x</button>
        </div>

        <!-- Big mic -->
        <div id="ci-mic-area">
            <button id="ci-big-mic" onclick="toggleMic()">
                <svg id="ci-big-mic-svg" xmlns="http://www.w3.org/2000/svg"
                     width="28" height="28" viewBox="0 0 24 24"
                     fill="none" stroke="#6b7280" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 2a3 3 0 0 1 3 3v7a3 3 0 0 1-6 0V5a3 3 0 0 1 3-3z"/>
                    <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
                    <line x1="12" y1="19" x2="12" y2="23"/>
                    <line x1="8"  y1="23" x2="16" y2="23"/>
                </svg>
            </button>
            <div id="ci-mic-label">Click mic to start listening</div>
        </div>

        <!-- Quick command buttons -->
        <div id="ci-commands">
            <p>Or tap a command</p>
            <div class="ci-cmd-grid">
                <button class="ci-cmd-btn" onclick="runCmd('go home')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>
                    Home
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('open cart')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
                    My Cart
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('my orders')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/></svg>
                    My Orders
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('my profile')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                    Profile
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('services')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="3"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14M4.93 4.93a10 10 0 0 0 0 14.14"/></svg>
                    Services
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('book tiffin')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3zm0 0v7"/></svg>
                    Book Tiffin
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('scroll down')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="5" x2="12" y2="19"/><polyline points="19 12 12 19 5 12"/></svg>
                    Scroll Down
                </button>
                <button class="ci-cmd-btn" onclick="runCmd('scroll up')">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="19" x2="12" y2="5"/><polyline points="5 12 12 5 19 12"/></svg>
                    Scroll Up
                </button>
            </div>
        </div>
    </div>
</div>

<div id="ci-toast"></div>

<!-- Active link -->
<script>
(function(){
    var links = document.querySelectorAll('.ci-nav-link');
    var cur = window.location.pathname.split('/').pop() || 'indexx.jsp';
    links.forEach(function(a){ if(a.getAttribute('href')===cur) a.classList.add('active'); });
})();
</script>

<!-- Cart badge -->
<script>
function updateNavCartBadge(n){
    var b=document.getElementById('ci-cart-badge');
    if(!b)return;
    if(n>0){b.textContent=n;b.style.display='flex';}else{b.style.display='none';}
}
</script>

<!-- Voice engine -->
<script>
(function(){
    var overlay  = document.getElementById('ci-panel-overlay');
    var bigMic   = document.getElementById('ci-big-mic');
    var bigSvg   = document.getElementById('ci-big-mic-svg');
    var label    = document.getElementById('ci-mic-label');
    var toast    = document.getElementById('ci-toast');
    var micBtn   = document.getElementById('ci-mic-btn');
    var toastTmr, recog, isListening = false;

    var SR = window.SpeechRecognition || window.webkitSpeechRecognition;

    window.openPanel  = function(){ overlay.classList.add('open'); };
    window.closePanel = function(){
        overlay.classList.remove('open');
        stopMic();
    };
    overlay.addEventListener('click', function(e){ if(e.target===overlay) closePanel(); });

    function showToast(msg, type, dur){
        clearTimeout(toastTmr);
        toast.textContent = msg;
        toast.className   = type || '';
        toast.style.display = 'block';
        toast.style.opacity = '1';
        toastTmr = setTimeout(function(){
            toast.style.opacity='0';
            setTimeout(function(){ toast.style.display='none'; },300);
        }, dur||2000);
    }

    function setListening(on){
        isListening = on;
        if(on){
            bigMic.classList.add('active');
            bigSvg.setAttribute('stroke','#ef4444');
            micBtn.classList.add('listening');
            label.textContent = 'Listening... speak now';
            label.className   = '';
        } else {
            bigMic.classList.remove('active');
            bigSvg.setAttribute('stroke','#6b7280');
            micBtn.classList.remove('listening');
        }
    }

    function stopMic(){
        if(recog) try{ recog.stop(); }catch(e){}
        setListening(false);
    }

    window.toggleMic = function(){
        if(!SR){
            label.textContent = 'Not supported. Use the buttons below.';
            label.className   = 'error-msg';
            return;
        }
        if(isListening){ stopMic(); label.textContent='Click mic to start listening'; return; }

        recog = new SR();
        recog.lang           = 'en-US';
        recog.continuous     = false;
        recog.interimResults = false;

        recog.onstart  = function(){ setListening(true); };
        recog.onend    = function(){ setListening(false); };

        recog.onresult = function(e){
            var cmd = e.results[0][0].transcript;
            label.textContent = 'Heard: "' + cmd + '"';
            label.className   = 'heard';
            setTimeout(function(){ closePanel(); runCmd(cmd); }, 500);
        };

        recog.onerror = function(e){
            setListening(false);
            if(e.error==='network'){
                label.innerHTML  = 'Mic needs HTTPS. Enable it in Chrome:<br><b>chrome://flags/#unsafely-treat-insecure-origin-as-secure</b><br>Or use the buttons below.';
            } else if(e.error==='no-speech'){
                label.textContent = 'No speech heard. Try again.';
            } else {
                label.textContent = 'Error: '+e.error+'. Use buttons below.';
            }
            label.className = 'error-msg';
        };

        try{ recog.start(); }
        catch(err){ label.textContent='Could not start. Use buttons below.'; label.className='error-msg'; }
    };

    // Command runner — used by both mic and buttons
    window.runCmd = function(cmd){
        cmd = cmd.toLowerCase().trim();
        function has(words){ return words.some(function(w){ return cmd.indexOf(w)!==-1; }); }
        function go(url, name){
            showToast('Going to '+name, 'success', 1200);
            setTimeout(function(){ window.location.href=url; }, 700);
        }

        if      (has(['home']))                    go('indexx.jsp',              'Home');
        else if (has(['cart']))                    go('cart.jsp',                'Cart');
        else if (has(['order']))                   go('order_history.jsp',       'My Orders');
        else if (has(['profile']))                 go('user_profile.jsp',        'Profile');
        else if (has(['service']))                 go('services_explore.jsp',    'Services');
        else if (has(['stationery']))              go('stationery.jsp',          'Stationery');
        else if (has(['daily']))                   go('daily_needs.jsp',         'Daily Needs');
        else if (has(['box','boxes']))             go('custom_boxes_explore.jsp','Boxes');
        else if (has(['tiffin','food']))           go('book_tiffin.jsp',         'Book Tiffin');
        else if (has(['pg','hostel']))             go('hostel_pg_search.jsp',    'PG Search');
        else if (has(['login','sign in']))         go('login.jsp',               'Login');
        else if (has(['logout','sign out'])){      showToast('Logging out...','success',800); setTimeout(function(){ window.location.href='LogoutServlet'; },600); }
        else if (has(['scroll down','go down'])){  window.scrollBy({top:400,behavior:'smooth'}); showToast('Scrolled down','success'); closePanel(); }
        else if (has(['scroll up','go up'])){      window.scrollBy({top:-400,behavior:'smooth'}); showToast('Scrolled up','success'); closePanel(); }
        else if (has(['top'])){                    window.scrollTo({top:0,behavior:'smooth'}); showToast('Top of page','success'); closePanel(); }
        else if (has(['bottom'])){                 window.scrollTo({top:document.body.scrollHeight,behavior:'smooth'}); showToast('Bottom of page','success'); closePanel(); }
        else { showToast('Command not found: "'+cmd+'"', '', 2500); }
    };
})();
</script>
