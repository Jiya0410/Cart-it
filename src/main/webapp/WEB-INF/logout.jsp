<%
    // 1. Clear the session
    session.removeAttribute("userName");
    session.removeAttribute("userEmail");
    session.invalidate(); 
    
    // 2. Redirect back to home
    response.sendRedirect("indexx.jsp");
%>