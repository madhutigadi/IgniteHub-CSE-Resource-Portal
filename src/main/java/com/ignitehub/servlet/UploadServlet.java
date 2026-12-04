package com.ignitehub.servlet;

import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import com.ignitehub.util.DBConnection;

@WebServlet("/UploadServlet")
@MultipartConfig
public class UploadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        int userId = (int) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        String title = request.getParameter("title");
        String subject = request.getParameter("subject");
        String semester = request.getParameter("semester");
        String moduleName = request.getParameter("module_name");
        String type = request.getParameter("type");
        String videoUrl = request.getParameter("video_url");

        if (videoUrl != null && !videoUrl.trim().isEmpty()) {
            videoUrl = videoUrl.trim();
            if (videoUrl.contains("watch?v=")) {
                videoUrl = videoUrl.replace("watch?v=", "embed/");
                int ampIndex = videoUrl.indexOf("&");
                if (ampIndex != -1) videoUrl = videoUrl.substring(0, ampIndex);
            } else if (videoUrl.contains("youtu.be/")) {
                videoUrl = videoUrl.replace("youtu.be/", "://youtube.com");
            }
        } else {
            videoUrl = "";
        }

        Part filePart = request.getPart("file");
        String fileName = "";
        if (filePart != null && filePart.getSize() > 0) {
            fileName = System.currentTimeMillis() + "_" + Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            String uploadPath = "C:" + File.separator + "ignitehub_uploads";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdir();
            filePart.write(uploadPath + File.separator + fileName);
        }

        String initialStatus = "ADMIN".equalsIgnoreCase(role) ? "APPROVED" : "PENDING";

        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO resources (title, subject, semester, module_name, resource_type, file_name, video_url, status, uploaded_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, subject);
            ps.setString(3, semester);
            ps.setString(4, moduleName);
            ps.setString(5, type);
            ps.setString(6, fileName);
            ps.setString(7, videoUrl);
            ps.setString(8, initialStatus);
            ps.setInt(9, userId);
            ps.executeUpdate();

            if ("ADMIN".equalsIgnoreCase(role)) {
                response.sendRedirect("admin.jsp?uploaded=1");
            } else {
                response.sendRedirect("dashboard.jsp?tab=upload&uploaded=1");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}