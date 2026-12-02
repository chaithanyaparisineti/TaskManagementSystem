package servlet;

import java.io.BufferedReader;
import java.io.IOException;
import java.util.List;

import dao.TaskDAO;
import model.Task;
import util.JsonUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/kanban")
public class KanbanServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private TaskDAO taskDAO;

    @Override
    public void init() {
        taskDAO = new TaskDAO();
    }

    private Integer getLoggedInUserId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        Object userId = session.getAttribute("userId");
        if (userId instanceof Integer) {
            return (Integer) userId;
        }
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Integer userId = getLoggedInUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login-user.jsp");
            return;
        }

        try {
            List<Task> pendingTasks = taskDAO.getTasksByStatus(userId, "PENDING");
            List<Task> inProgressTasks = taskDAO.getTasksByStatus(userId, "IN_PROGRESS");
            List<Task> completedTasks = taskDAO.getTasksByStatus(userId, "COMPLETED");

            request.setAttribute("pendingTasks", pendingTasks);
            request.setAttribute("inProgressTasks", inProgressTasks);
            request.setAttribute("completedTasks", completedTasks);

            request.getRequestDispatcher("/WEB-INF/views/kanban.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/tasks");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        Integer userId = getLoggedInUserId(request);
        if (userId == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write(JsonUtil.responseJson(false, "Unauthorized. Please log in."));
            return;
        }

        String taskIdStr = request.getParameter("taskId");
        String status = request.getParameter("status");

        // Support reading JSON payload if parameters were sent in body
        if (taskIdStr == null || status == null) {
            StringBuilder sb = new StringBuilder();
            try (BufferedReader reader = request.getReader()) {
                String line;
                while ((line = reader.readLine()) != null) {
                    sb.append(line);
                }
            }
            String body = sb.toString();
            if (body.contains("taskId") && body.contains("status")) {
                // Simple parsing without external library
                try {
                    String[] parts = body.replaceAll("[{}\"\\s]", "").split(",");
                    for (String part : parts) {
                        String[] kv = part.split(":");
                        if (kv.length == 2) {
                            if ("taskId".equalsIgnoreCase(kv[0])) taskIdStr = kv[1];
                            if ("status".equalsIgnoreCase(kv[0])) status = kv[1];
                        }
                    }
                } catch (Exception ignored) {}
            }
        }

        if (taskIdStr == null || status == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(JsonUtil.responseJson(false, "taskId and status are required."));
            return;
        }

        status = status.trim().toUpperCase();
        if (!"PENDING".equals(status) && !"IN_PROGRESS".equals(status) && !"COMPLETED".equals(status)) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(JsonUtil.responseJson(false, "Invalid status. Must be PENDING, IN_PROGRESS, or COMPLETED."));
            return;
        }

        try {
            int taskId = Integer.parseInt(taskIdStr.trim());
            boolean updated = taskDAO.updateTaskStatus(taskId, userId, status);

            if (updated) {
                response.setStatus(HttpServletResponse.SC_OK);
                response.getWriter().write(JsonUtil.responseJson(true, "Task status updated to " + status));
            } else {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.getWriter().write(JsonUtil.responseJson(false, "Could not update task. You may not own this task."));
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write(JsonUtil.responseJson(false, "Invalid taskId format."));
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(JsonUtil.responseJson(false, "Server error occurred."));
        }
    }
}
