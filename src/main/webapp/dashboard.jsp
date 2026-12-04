<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, com.ignitehub.util.DBConnection" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    String tab = request.getParameter("tab") != null ? request.getParameter("tab") : "semesters";
    String selectedSem = request.getParameter("sem");
    String selectedSub = request.getParameter("sub");
    String selectedMod = request.getParameter("mod");

    Map<String, String[]> cseSyllabus = new LinkedHashMap<>();
    cseSyllabus.put("Sem 1", new String[]{"Programming in C", "Mathematics-I for CSE", "Applied Physics for CSE", "Principles of Programming", "Basic Electronics"});
    cseSyllabus.put("Sem 2", new String[]{"Data Structures in C", "Mathematics-II for CSE", "Applied Chemistry for CSE", "Computer-Aided Engg. Drawing", "Introduction to Python"});
    cseSyllabus.put("Sem 3", new String[]{"Operating Systems", "Data Structures & Applications", "Digital Design & Computer Org.", "Mathematics-III for CSE", "Object Oriented Java"});
    cseSyllabus.put("Sem 4", new String[]{"Design & Analysis of Algorithms", "Database Management Systems (DBMS)", "Microcontrollers & Embedded Systems", "Discrete Mathematical Structures", "Biology for Engineers"});
    cseSyllabus.put("Sem 5", new String[]{"Computer Networks", "Software Engineering & Project Mgmt", "Theory of Computation", "Artificial Intelligence", "Web Technology & Full Stack"});
    cseSyllabus.put("Sem 6", new String[]{"Machine Learning", "Compiler Design", "Cloud Computing & Security", "Big Data Analytics", "Internet of Things (IoT)"});
    cseSyllabus.put("Sem 7", new String[]{"Deep Learning", "Cyber Security & Cryptography", "Distributed Systems", "Natural Language Processing", "Blockchain Technology"});
    cseSyllabus.put("Sem 8", new String[]{"Major Project Phase-II", "Technical Seminar", "DevOps & Site Reliability", "Quantum Computing"});
%>
<!DOCTYPE html>
<html>
<head>
    <title>IgniteHub - CSE Learning Portal</title>
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
        body { margin: 0; background: #f1f5f9; color: #1e293b; }
        .navbar { background: linear-gradient(135deg, #0f172a, #1e3a8a); color: white; padding: 0 30px; display: flex; justify-content: space-between; align-items: center; height: 64px; position: sticky; top: 0; z-index: 100; box-shadow: 0 4px 12px rgba(0,0,0,0.15); }
        .brand { font-size: 22px; font-weight: 800; letter-spacing: 1px; color: #38bdf8; }
        .nav-links { display: flex; gap: 8px; align-items: center; }
        .nav-links a { color: #e2e8f0; text-decoration: none; padding: 8px 14px; border-radius: 6px; font-size: 14px; font-weight: 600; transition: 0.2s; }
        .nav-links a:hover, .nav-links a.active { background: #2563eb; color: white; }
        .btn-logout { background: #dc2626 !important; color: white !important; }
        .container { max-width: 1150px; margin: 25px auto; padding: 0 20px; }
        .breadcrumb { background: white; padding: 12px 18px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; box-shadow: 0 2px 6px rgba(0,0,0,0.05); }
        .breadcrumb a { color: #2563eb; text-decoration: none; font-weight: 600; }
        .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); gap: 20px; }
        .card { background: white; padding: 22px; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); text-decoration: none; color: inherit; border-top: 4px solid #2563eb; transition: 0.2s; display: block; }
        .card:hover { transform: translateY(-4px); box-shadow: 0 10px 20px rgba(0,0,0,0.12); }
        .card h3 { margin: 8px 0; color: #0f172a; font-size: 18px; }
        .card p { margin: 0; color: #64748b; font-size: 13px; }
        .badge { background: #dbeafe; color: #1d4ed8; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 700; }
        .panel { background: white; padding: 24px; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); margin-bottom: 20px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #e2e8f0; font-size: 14px; }
        th { background: #f8fafc; color: #1e3a8a; }
        .btn-dl { background: #16a34a; color: white; padding: 6px 14px; border-radius: 6px; text-decoration: none; font-weight: 600; font-size: 13px; }
        input, select, textarea, button { width: 100%; padding: 10px; margin: 8px 0; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; }
        button.primary { background: #2563eb; color: white; border: none; font-weight: 700; cursor: pointer; }
        button.primary:hover { background: #1d4ed8; }
        .chat-toggle { position: fixed; bottom: 25px; right: 25px; background: #2563eb; color: white; border: none; border-radius: 50px; padding: 14px 22px; font-weight: bold; cursor: pointer; box-shadow: 0 6px 18px rgba(37,99,235,0.4); width: auto; z-index: 200; }
        .chat-window { display: none; position: fixed; bottom: 85px; right: 25px; width: 340px; background: white; border-radius: 12px; box-shadow: 0 10px 30px rgba(0,0,0,0.2); overflow: hidden; z-index: 200; border: 1px solid #cbd5e1; }
        .chat-header { background: #1e3a8a; color: white; padding: 12px 16px; font-weight: bold; display: flex; justify-content: space-between; }
        .chat-body { height: 260px; padding: 12px; overflow-y: auto; font-size: 13px; background: #f8fafc; }
        .bot-msg { background: #dbeafe; color: #1e3a8a; padding: 8px 12px; border-radius: 10px; margin-bottom: 8px; max-width: 85%; }
        .user-msg { background: #2563eb; color: white; padding: 8px 12px; border-radius: 10px; margin-bottom: 8px; margin-left: auto; max-width: 85%; text-align: right; }
        .chat-input { display: flex; border-top: 1px solid #e2e8f0; }
        .chat-input input { border: none; margin: 0; border-radius: 0; }
        .chat-input button { width: 70px; margin: 0; border-radius: 0; background: #1e3a8a; color: white; border: none; cursor: pointer; }
    </style>
</head>
<body>

<!-- TOP NAVIGATION BAR -->
<div class="navbar">
    <div class="brand">IGNITEHUB <span style="font-size:12px; color:#94a3b8; font-weight:normal;">CSE Portal</span></div>
    <div class="nav-links">
        <a href="dashboard.jsp?tab=semesters" class="<%= "semesters".equals(tab) ? "active" : "" %>">All Semesters</a>
        <a href="dashboard.jsp?tab=pyq" class="<%= "pyq".equals(tab) ? "active" : "" %>">Previous Year Papers</a>
        <a href="dashboard.jsp?tab=sample" class="<%= "sample".equals(tab) ? "active" : "" %>">Sample Papers</a>
        <a href="dashboard.jsp?tab=doubts" class="<%= "doubts".equals(tab) ? "active" : "" %>">Doubt Forum</a>
        <a href="dashboard.jsp?tab=upload" class="<%= "upload".equals(tab) ? "active" : "" %>">Upload Notes</a>
        <a href="LogoutServlet" class="btn-logout">Logout (<%= session.getAttribute("userName") %>)</a>
    </div>
</div>

<div class="container">

    <!-- TAB 1: ALL SEMESTERS -> SUBJECTS -> MODULES 1-5 -> NOTES & YOUTUBE VIDEOS -->
    <% if ("semesters".equals(tab)) { %>
        <div class="breadcrumb">
            <a href="dashboard.jsp?tab=semesters">CSE Semesters (1–8)</a>
            <% if (selectedSem != null) { %> / <a href="dashboard.jsp?tab=semesters&sem=<%= selectedSem %>"><%= selectedSem %></a> <% } %>
            <% if (selectedSub != null) { %> / <a href="dashboard.jsp?tab=semesters&sem=<%= selectedSem %>&sub=<%= java.net.URLEncoder.encode(selectedSub, "UTF-8") %>"><%= selectedSub %></a> <% } %>
            <% if (selectedMod != null) { %> / <strong><%= selectedMod %></strong> <% } %>
        </div>

        <% if (selectedSem == null) { %>
            <h2>Select Your CSE Semester (1st to 8th Semester)</h2>
            <div class="grid">
                <% for (String semKey : cseSyllabus.keySet()) { %>
                <a href="dashboard.jsp?tab=semesters&sem=<%= semKey %>" class="card">
                    <span class="badge">B.E. Computer Science</span>
                    <h3><%= semKey %></h3>
                    <p>Click to explore all CSE subjects, Module 1–5 notes & video lectures</p>
                </a>
                <% } %>
            </div>

        <% } else if (selectedSub == null) { %>
            <h2><%= selectedSem %> — Computer Science Subjects</h2>
            <div class="grid">
                <% for (String sub : cseSyllabus.getOrDefault(selectedSem, new String[]{})) { %>
                <a href="dashboard.jsp?tab=semesters&sem=<%= selectedSem %>&sub=<%= java.net.URLEncoder.encode(sub, "UTF-8") %>" class="card">
                    <span class="badge"><%= selectedSem %> • CSE</span>
                    <h3><%= sub %></h3>
                    <p>Open Modules 1 to 5, Notes & YouTube Video Tutorials</p>
                </a>
                <% } %>
            </div>

        <% } else if (selectedMod == null) { %>
            <h2><%= selectedSub %> (<%= selectedSem %>) — Select Module</h2>
            <div class="grid">
                <% for (int m = 1; m <= 5; m++) { String modLabel = "Module " + m; %>
                <a href="dashboard.jsp?tab=semesters&sem=<%= selectedSem %>&sub=<%= java.net.URLEncoder.encode(selectedSub, "UTF-8") %>&mod=<%= modLabel %>" class="card" style="border-top-color:#0284c7;">
                    <span class="badge">Unit <%= m %></span>
                    <h3><%= modLabel %></h3>
                    <p>View <%= modLabel %> PDF Notes & Watch Video Explanation</p>
                </a>
                <% } %>
            </div>

        <% } else { %>
            <h2><%= selectedSub %> — <%= selectedMod %> (<%= selectedSem %>)</h2>
            <%
                try (Connection con = DBConnection.getConnection()) {
                    String sql = "SELECT * FROM resources WHERE status='APPROVED' AND semester=? AND subject=? AND module_name=?";
                    PreparedStatement ps = con.prepareStatement(sql);
                    ps.setString(1, selectedSem);
                    ps.setString(2, selectedSub);
                    ps.setString(3, selectedMod);
                    ResultSet rs = ps.executeQuery();
                    boolean found = false;
                    while (rs.next()) {
                        found = true;
                        String fName = rs.getString("file_name");
                        String vUrl = rs.getString("video_url");
            %>
            <div class="panel">
                <h3 style="margin-top:0; color:#1e3a8a;"><%= rs.getString("title") %></h3>
               <% if (fName != null && !fName.isEmpty()) { %>
                    <p>
                        <strong>Study Notes:</strong> 
                        <a href="DownloadServlet?file=<%= fName %>&mode=view" target="_blank" class="btn-dl" style="background:#2563eb; margin-right:8px;">👁️ View Full Screen</a>
                        <a href="DownloadServlet?file=<%= fName %>" class="btn-dl">⬇️ Download PDF</a>
                    </p>
                    <iframe src="DownloadServlet?file=<%= fName %>&mode=view" width="100%" height="420" style="border:1px solid #cbd5e1; border-radius:8px; margin-bottom:15px;"></iframe>
                <% } %>
                <% if (vUrl != null && !vUrl.isEmpty()) { %>
                    <p><strong>Concept Video Lecture:</strong></p>
                    <iframe width="100%" height="360" src="<%= vUrl %>" frameborder="0" allowfullscreen style="border-radius:8px;"></iframe>
                <% } %>
            </div>
            <%
                    }
                    if (!found) {
            %>
            <div class="panel">
                <p style="color:#64748b;">No approved notes or video tutorials uploaded for <strong><%= selectedMod %></strong> yet. You can upload one from the <strong>Upload Notes</strong> tab!</p>
            </div>
            <%      }
                } catch (Exception e) { e.printStackTrace(); }
            %>
        <% } %>
        <% } else if ("pyq".equals(tab) || "sample".equals(tab)) {
        String targetType = "pyq".equals(tab) ? "QUESTION_PAPER" : "SAMPLE_PAPER";
        String heading = "pyq".equals(tab) ? "Previous Year Question Papers (All Semesters)" : "Sample & Model Question Papers";
    %>
        <div class="panel">
            <h2 style="margin-top:0;"><%= heading %></h2>
            <table>
                <tr><th>Semester</th><th>Subject</th><th>Title</th><th>Action</th></tr>
                <%
                    try (Connection con = DBConnection.getConnection();
                         PreparedStatement ps = con.prepareStatement("SELECT * FROM resources WHERE status='APPROVED' AND resource_type=? ORDER BY semester")) {
                        ps.setString(1, targetType);
                        ResultSet rs = ps.executeQuery();
                        boolean hasData = false;
                        while (rs.next()) {
                            hasData = true;
                %>
                <tr>
                    <td><span class="badge"><%= rs.getString("semester") %></span></td>
                    <td><strong><%= rs.getString("subject") %></strong></td>
                    <td><%= rs.getString("title") %></td>
                    <td><a href="DownloadServlet?file=<%= rs.getString("file_name") %>" class="btn-dl">Download</a></td>
                </tr>
                <%      }
                        if (!hasData) { %>
                <tr><td colspan="4" style="color:#64748b;">No papers approved yet. Upload from the Upload tab!</td></tr>
                <%      }
                    } catch (Exception e) { e.printStackTrace(); }
                %>
            </table>
        </div>

    <% } else if ("doubts".equals(tab)) { %>
        <div class="panel">
            <h2 style="margin-top:0;">Student & Admin Doubt Clearing Forum</h2>
            <form action="DoubtServlet" method="post">
                <input type="hidden" name="action" value="ask">
                <input type="text" name="subject" placeholder="Subject & Module (e.g., DBMS - Module 2 Normalization)" required>
                <textarea name="question" rows="3" placeholder="Type your concept doubt here so fellow students or Admin can answer..." required></textarea>
                <button type="submit" class="primary" style="width:auto; padding:10px 20px;">Post Doubt</button>
            </form>
        </div>

        <%
            try (Connection con = DBConnection.getConnection();
                 Statement st = con.createStatement();
                 ResultSet rs = st.executeQuery("SELECT * FROM doubts ORDER BY id DESC")) {
                while (rs.next()) {
                    int dId = rs.getInt("id");
        %>
        <div class="panel">
            <span class="badge"><%= rs.getString("subject") %></span>
            <p style="font-size:16px; font-weight:600; margin:10px 0;">Q: <%= rs.getString("question") %></p>
            <p style="font-size:12px; color:#64748b;">Asked by <%= rs.getString("asked_by") %></p>
            <hr style="border:0; border-top:1px solid #e2e8f0;">
            <%
                PreparedStatement psRep = con.prepareStatement("SELECT * FROM doubt_replies WHERE doubt_id=?");
                psRep.setInt(1, dId);
                ResultSet rsRep = psRep.executeQuery();
                while (rsRep.next()) {
            %>
            <div style="background:#f8fafc; padding:10px; border-left:3px solid #16a34a; margin:8px 0; border-radius:4px;">
                <strong><%= rsRep.getString("replied_by") %>:</strong> <%= rsRep.getString("reply_text") %>
            </div>
            <% } %>
            <form action="DoubtServlet" method="post" style="display:flex; gap:10px; margin-top:10px;">
                <input type="hidden" name="action" value="reply">
                <input type="hidden" name="doubt_id" value="<%= dId %>">
                <input type="text" name="reply_text" placeholder="Write an answer to help..." required style="margin:0;">
                <button type="submit" class="primary" style="width:120px; margin:0;">Reply</button>
            </form>
        </div>
        <%      }
            } catch (Exception e) { e.printStackTrace(); }
        %>

    <% } else if ("upload".equals(tab)) { %>
        <div class="panel" style="max-width:600px; margin:0 auto;">
            <h2 style="margin-top:0;">Contribute Study Notes & Video Tutorials</h2>
            <% if (request.getParameter("uploaded") != null) { %>
                <p style="background:#dcfce7; color:#166534; padding:10px; border-radius:6px;">Submitted! Once Admin reviews and approves it, it will appear live.</p>
            <% } %>
            <form action="UploadServlet" method="post" enctype="multipart/form-data">
                <label><strong>Semester</strong></label>
                <select name="semester" required>
                    <option value="Sem 1">Sem 1</option>
                    <option value="Sem 2">Sem 2</option>
                    <option value="Sem 3">Sem 3</option>
                    <option value="Sem 4">Sem 4</option>
                    <option value="Sem 5">Sem 5</option>
                    <option value="Sem 6">Sem 6</option>
                    <option value="Sem 7">Sem 7</option>
                    <option value="Sem 8">Sem 8</option>
                </select>

                <label><strong>Subject</strong></label>
                <select name="subject" required>
                    <% for (Map.Entry<String, String[]> entry : cseSyllabus.entrySet()) { %>
                        <optgroup label="<%= entry.getKey() %>">
                        <% for (String s : entry.getValue()) { %>
                            <option value="<%= s %>"><%= s %></option>
                        <% } %>
                        </optgroup>
                    <% } %>
                </select>

                <label><strong>Module</strong></label>
                <select name="module_name">
                    <option value="Module 1">Module 1</option>
                    <option value="Module 2">Module 2</option>
                    <option value="Module 3">Module 3</option>
                    <option value="Module 4">Module 4</option>
                    <option value="Module 5">Module 5</option>
                    <option value="All Modules">All Modules (For Question Papers)</option>
                </select>

                <label><strong>Resource Type</strong></label>
                <select name="type" required>
                    <option value="NOTES">Module Notes (PDF)</option>
                    <option value="QUESTION_PAPER">Previous Year Question Paper</option>
                    <option value="SAMPLE_PAPER">Sample / Model Question Paper</option>
                </select>

                <label><strong>Title</strong></label>
                <input type="text" name="title" placeholder="e.g., Module 1 - Introduction to C & Flowcharts" required>

                <label><strong>Upload PDF File (Optional if adding only YouTube link)</strong></label>
                <input type="file" name="file">

                <label><strong>YouTube Concept Video Link (Optional)</strong></label>
                <input type="text" name="video_url" placeholder="e.g., https://youtube.com...">

                <button type="submit" class="primary">Submit for Admin Review</button>
            </form>
        </div>
    <% } %>
</div>

<button class="chat-toggle" onclick="toggleChat()">Study Chatbot</button>
<div class="chat-window" id="chatWindow">
    <div class="chat-header">
        <span>IgniteHub AI Study Helper</span>
        <span style="cursor:pointer;" onclick="toggleChat()">X</span>
    </div>
    <div class="chat-body" id="chatBody">
        <div class="bot-msg">Hi <%= session.getAttribute("userName") %>! Ask me about CSE subjects, C programming, DBMS, OS, or how to find notes!</div>
    </div>
    <div class="chat-input">
        <input type="text" id="chatInput" placeholder="Ask a question..." onkeypress="if(event.key==='Enter') sendMsg()">
        <button onclick="sendMsg()">Send</button>
    </div>
</div>

<script>
function toggleChat() {
    var win = document.getElementById("chatWindow");
    win.style.display = (win.style.display === "block") ? "none" : "block";
}
function sendMsg() {
    var input = document.getElementById("chatInput");
    var msg = input.value.trim();
    if (!msg) return;
    var body = document.getElementById("chatBody");
    body.innerHTML += '<div class="user-msg">' + msg + '</div>';
    input.value = "";

    var lower = msg.toLowerCase();
    var reply = "You can post this concept question in our 'Doubt Forum' tab so fellow CSE students and Admins can explain it in detail!";
    if (lower.includes("pointer")) reply = "In C, a pointer stores the memory address of another variable (e.g., int *p = &a;). Check Sem 1 -> Programming in C -> Module 3!";
    else if (lower.includes("dbms") || lower.includes("normalization")) reply = "Normalization (1NF, 2NF, 3NF, BCNF) reduces data redundancy in relational databases. Check Sem 4 -> DBMS -> Module 3!";
    else if (lower.includes("os") || lower.includes("deadlock")) reply = "A deadlock occurs when processes wait indefinitely for resources held by each other (Mutual Exclusion, Hold & Wait, No Preemption, Circular Wait).";
    else if (lower.includes("notes") || lower.includes("download")) reply = "Click 'All Semesters' in the top bar -> choose your Semester -> Subject -> Module 1 to 5 to download PDFs and watch YouTube videos!";

    setTimeout(function() {
        body.innerHTML += '<div class="bot-msg">' + reply + '</div>';
        body.scrollTop = body.scrollHeight;
    }, 400);
}
</script>

</body>
</html>