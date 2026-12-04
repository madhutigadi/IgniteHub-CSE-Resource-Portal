<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, com.ignitehub.util.DBConnection" %>
<%
    if (session.getAttribute("userId") == null || !"ADMIN".equalsIgnoreCase((String) session.getAttribute("role"))) {
        response.sendRedirect("index.jsp");
        return;
    }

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
    <title>IgniteHub - Admin Control Panel</title>
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { background: #f1f5f9; margin: 0; padding: 20px; }
        .header { display: flex; justify-content: space-between; align-items: center; background: #0f172a; color: white; padding: 15px 25px; border-radius: 8px; }
        .grid-layout { display: flex; gap: 20px; margin-top: 20px; align-items: flex-start; }
        .upload-card { flex: 1; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); }
        .table-card { flex: 2; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); }
        input, select, button { width: 100%; padding: 9px; margin: 6px 0; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; }
        button.primary { background: #2563eb; color: white; border: none; font-weight: bold; cursor: pointer; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border-bottom: 1px solid #e2e8f0; padding: 10px; text-align: left; font-size: 13px; }
        th { background: #f8fafc; color: #0f172a; }
        .btn-approve { background: #16a34a; color: white; padding: 4px 8px; text-decoration: none; border-radius: 4px; font-weight: bold; }
        .btn-delete { background: #dc2626; color: white; padding: 4px 8px; text-decoration: none; border-radius: 4px; font-weight: bold; }
    </style>
</head>
<body>

<div class="header">
    <div><strong>IGNITEHUB ADMIN PANEL</strong> | Welcome, <%= session.getAttribute("userName") %></div>
    <div><a href="LogoutServlet" style="color: #38bdf8; text-decoration: none; font-weight: bold;">Logout</a></div>
</div>

<div class="grid-layout">
    <!-- Left: Admin Direct Upload (Publishes Instantly) -->
    <div class="upload-card">
        <h3 style="margin-top:0; color:#1e3a8a;">Direct Upload (Auto-Approved)</h3>
        <% if (request.getParameter("uploaded") != null) { %>
            <p style="background:#dcfce7; color:#166534; padding:8px; border-radius:5px; font-size:13px;">Published live immediately!</p>
        <% } %>
        <form action="UploadServlet" method="post" enctype="multipart/form-data">
            <label><strong>Semester</strong></label>
            <select name="semester" required>
                <option value="Sem 1">Sem 1</option><option value="Sem 2">Sem 2</option>
                <option value="Sem 3">Sem 3</option><option value="Sem 4">Sem 4</option>
                <option value="Sem 5">Sem 5</option><option value="Sem 6">Sem 6</option>
                <option value="Sem 7">Sem 7</option><option value="Sem 8">Sem 8</option>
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
                <option value="All Modules">All Modules (Question Papers)</option>
            </select>

            <label><strong>Resource Type</strong></label>
            <select name="type" required>
                <option value="NOTES">Module Notes (PDF)</option>
                <option value="QUESTION_PAPER">Previous Year Question Paper</option>
                <option value="SAMPLE_PAPER">Sample / Model Question Paper</option>
            </select>

            <label><strong>Title</strong></label>
            <input type="text" name="title" placeholder="e.g., Module 1 Complete Notes & Lecture" required>

            <label><strong>PDF File (Optional)</strong></label>
            <input type="file" name="file">

            <label><strong>YouTube Video Link (Optional)</strong></label>
            <input type="text" name="video_url" placeholder="https://youtube.com...">

            <button type="submit" class="primary">Publish Resource Now</button>
        </form>
    </div>

    <!-- Right: Review & Approve Student Uploads -->
    <div class="table-card">
        <h3 style="margin-top:0; color:#0f172a;">Manage All Resources</h3>
        <table>
            <tr><th>Sem</th><th>Subject</th><th>Module</th><th>Title</th><th>Video</th><th>Status</th><th>Actions</th></tr>
            <%
                try (Connection con = DBConnection.getConnection();
                     Statement st = con.createStatement();
                     ResultSet rs = st.executeQuery("SELECT * FROM resources ORDER BY id DESC")) {
                    while (rs.next()) {
                        int id = rs.getInt("id");
                        String status = rs.getString("status");
                        String fName = rs.getString("file_name");
                        String vUrl = rs.getString("video_url");
            %>
            <tr>
                <td><%= rs.getString("semester") %></td>
                <td><%= rs.getString("subject") %></td>
                <td><%= rs.getString("module_name") %></td>
                <td><%= rs.getString("title") %></td>
                <td><%= (vUrl != null && !vUrl.isEmpty()) ? "Yes" : "No" %></td>
                <td><strong><%= status %></strong></td>
                <td>
                    <% if (fName != null && !fName.isEmpty()) { %>
                        <a href="DownloadServlet?file=<%= fName %>&mode=view" target="_blank">View</a> |
                    <% } %>
                    <% if ("PENDING".equalsIgnoreCase(status)) { %>
                        <a href="AdminServlet?action=approve&id=<%= id %>" class="btn-approve">Approve</a> |
                    <% } %>
                    <a href="AdminServlet?action=delete&id=<%= id %>" class="btn-delete" onclick="return confirm('Delete this resource?');">Delete</a>
                </td>
            </tr>
            <%      }
                } catch (Exception e) { e.printStackTrace(); }
            %>
        </table>
    </div>
</div>

</body>
</html>