package com.ignitehub.servlet;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.ignitehub.util.DBConnection;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        int id = Integer.parseInt(request.getParameter("id"));

        try (Connection con = DBConnection.getConnection()) {
            if ("approve".equals(action)) {
                PreparedStatement ps = con.prepareStatement("UPDATE resources SET status = 'APPROVED' WHERE id = ?");
                ps.setInt(1, id);
                ps.executeUpdate();
            } else if ("delete".equals(action)) {
                PreparedStatement getFile = con.prepareStatement("SELECT file_name FROM resources WHERE id = ?");
                getFile.setInt(1, id);
                ResultSet rs = getFile.executeQuery();
                if (rs.next() && rs.getString("file_name") != null && !rs.getString("file_name").isEmpty()) {
                    File file = new File("C:" + File.separator + "ignitehub_uploads" + File.separator + rs.getString("file_name"));
                    if (file.exists()) file.delete();
                }
                PreparedStatement ps = con.prepareStatement("DELETE FROM resources WHERE id = ?");
                ps.setInt(1, id);
                ps.executeUpdate();
            }
            response.sendRedirect("admin.jsp");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}