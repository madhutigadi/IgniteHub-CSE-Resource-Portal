package com.ignitehub.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.ignitehub.util.DBConnection;

@WebServlet("/DoubtServlet")
public class DoubtServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        String userName = (String) session.getAttribute("userName");
        String role = (String) session.getAttribute("role");
        String displayAuthor = "ADMIN".equalsIgnoreCase(role) ? userName + " (Admin)" : userName;

        String action = request.getParameter("action");

        try (Connection con = DBConnection.getConnection()) {
            if ("ask".equals(action)) {
                String subject = request.getParameter("subject");
                String question = request.getParameter("question");
                PreparedStatement ps = con.prepareStatement("INSERT INTO doubts (subject, question, asked_by) VALUES (?, ?, ?)");
                ps.setString(1, subject);
                ps.setString(2, question);
                ps.setString(3, displayAuthor);
                ps.executeUpdate();
            } else if ("reply".equals(action)) {
                int doubtId = Integer.parseInt(request.getParameter("doubt_id"));
                String replyText = request.getParameter("reply_text");
                PreparedStatement ps = con.prepareStatement("INSERT INTO doubt_replies (doubt_id, reply_text, replied_by) VALUES (?, ?, ?)");
                ps.setInt(1, doubtId);
                ps.setString(2, replyText);
                ps.setString(3, displayAuthor);
                ps.executeUpdate();
            }
            if ("ADMIN".equalsIgnoreCase(role)) {
                response.sendRedirect("admin.jsp");
            } else {
                response.sendRedirect("dashboard.jsp?tab=doubts");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}