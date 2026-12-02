package servlet;

import java.io.IOException;
import java.sql.Date;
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

@WebServlet("/tasks")
public class TaskServlet extends HttpServlet {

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

    private String normalizeStatus(String status) {
        if (status == null || status.trim().isEmpty()) {
            return "PENDING";
        }
        status = status.trim().toUpperCase();
        if ("IN PROGRESS".equals(status) || "IN_PROGRESS".equals(status)) {
            return "IN_PROGRESS";
        }
        if ("COMPLETED".equals(status)) {
            return "COMPLETED";
        }
        return "PENDING";
    }

    private String normalizePriority(String priority) {
        if (priority == null || priority.trim().isEmpty()) {
            return "MEDIUM";
        }
        priority = priority.trim().toUpperCase();
        if ("LOW".equals(priority) || "MEDIUM".equals(priority) || "HIGH".equals(priority) || "URGENT".equals(priority)) {
            return priority;
        }
        return "MEDIUM";
    }

    private String normalizeCategory(String category) {
        if (category == null || category.trim().isEmpty()) {
            return "OTHER";
        }
        category = category.trim().toUpperCase();
        if ("WORK".equals(category) || "PERSONAL".equals(category) || "STUDY".equals(category) || "SHOPPING".equals(category)) {
            return category;
        }
        return "OTHER";
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Integer userId = getLoggedInUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login-user.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("new".equals(action)) {
                String prefillDate = request.getParameter("dueDate");
                if (prefillDate != null && !prefillDate.trim().isEmpty()) {
                    request.setAttribute("prefillDueDate", prefillDate.trim());
                }
                request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
                return;
            }

            if ("edit".equals(action)) {
                String idParam = request.getParameter("id");
                if (idParam == null || idParam.trim().isEmpty()) {
                    response.sendRedirect(request.getContextPath() + "/tasks");
                    return;
                }
                int taskId = Integer.parseInt(idParam);
                Task task = taskDAO.getTaskById(taskId, userId);
                if (task == null) {
                    response.sendRedirect(request.getContextPath() + "/tasks");
                    return;
                }
                request.setAttribute("task", task);
                request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
                return;
            }

            // Default: List tasks with Search, Filtering, Sorting, and Pagination
            String search = request.getParameter("search");
            String status = request.getParameter("status");
            String priority = request.getParameter("priority");
            String category = request.getParameter("category");
            String dueDate = request.getParameter("dueDate");
            String overdueParam = request.getParameter("overdue");
            boolean overdueOnly = "true".equalsIgnoreCase(overdueParam) || "1".equals(overdueParam);

            String sortBy = request.getParameter("sortBy");
            if (sortBy == null || sortBy.trim().isEmpty()) {
                sortBy = "created_date";
            } else {
                sortBy = sortBy.trim().toLowerCase();
            }

            String sortOrder = request.getParameter("sortOrder");
            if (sortOrder == null || sortOrder.trim().isEmpty()) {
                sortOrder = "desc";
            } else {
                sortOrder = sortOrder.trim().toLowerCase();
            }

            // Pagination parameters
            int page = 1;
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.trim().isEmpty()) {
                try {
                    page = Math.max(1, Integer.parseInt(pageParam.trim()));
                } catch (NumberFormatException ignored) {}
            }

            int pageSize = 10;
            String pageSizeParam = request.getParameter("pageSize");
            if (pageSizeParam != null && !pageSizeParam.trim().isEmpty()) {
                try {
                    int ps = Integer.parseInt(pageSizeParam.trim());
                    if (ps == 5 || ps == 10 || ps == 20) {
                        pageSize = ps;
                    }
                } catch (NumberFormatException ignored) {}
            }

            int totalTasks = taskDAO.getTaskCountFiltered(
                userId, search, status, priority, category, dueDate, overdueOnly
            );

            int totalPages = (int) Math.ceil((double) totalTasks / pageSize);
            if (totalPages < 1) totalPages = 1;
            if (page > totalPages) page = totalPages;

            int offset = (page - 1) * pageSize;

            List<Task> tasks = taskDAO.getTasksFiltered(
                userId, search, status, priority, category, dueDate, overdueOnly,
                sortBy, sortOrder, offset, pageSize
            );

            // Pass attributes to JSP
            request.setAttribute("tasks", tasks);
            request.setAttribute("currentPage", page);
            request.setAttribute("pageSize", pageSize);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("totalTasks", totalTasks);

            // Keep active search/filter parameters preserved for pagination links
            request.setAttribute("searchParam", search != null ? search : "");
            request.setAttribute("statusFilter", status != null ? status : "");
            request.setAttribute("priorityFilter", priority != null ? priority : "");
            request.setAttribute("categoryFilter", category != null ? category : "");
            request.setAttribute("dueDateFilter", dueDate != null ? dueDate : "");
            request.setAttribute("overdueFilter", overdueOnly);
            request.setAttribute("sortBy", sortBy);
            request.setAttribute("sortOrder", sortOrder);

            request.getRequestDispatcher("/WEB-INF/views/tasks.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/tasks");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Integer userId = getLoggedInUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login-user.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            // 1. DELETE TASK
            if ("delete".equals(action)) {
                int taskId = Integer.parseInt(request.getParameter("id"));
                boolean deleted = taskDAO.deleteTask(taskId, userId);
                if (deleted) {
                    response.sendRedirect(request.getContextPath() + "/tasks?success=deleted");
                } else {
                    response.sendRedirect(request.getContextPath() + "/tasks?error=delete_failed");
                }
                return;
            }

            // 2. QUICK STATUS UPDATE (e.g. from table or modal)
            if ("updateStatus".equals(action)) {
                int taskId = Integer.parseInt(request.getParameter("id"));
                String newStatus = normalizeStatus(request.getParameter("status"));
                boolean updated = taskDAO.updateTaskStatus(taskId, userId, newStatus);

                String accept = request.getHeader("Accept");
                if (accept != null && accept.contains("application/json")) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write(JsonUtil.responseJson(updated, updated ? "Status updated" : "Failed to update"));
                    return;
                }
                response.sendRedirect(request.getContextPath() + "/tasks?success=status_updated");
                return;
            }

            // 3. CREATE OR UPDATE TASK
            if ("create".equals(action) || "update".equals(action)) {
                String taskName = request.getParameter("taskName");
                String description = request.getParameter("description");
                String status = normalizeStatus(request.getParameter("status"));
                String priority = normalizePriority(request.getParameter("priority"));
                String category = normalizeCategory(request.getParameter("category"));
                String dueDateValue = request.getParameter("dueDate");

                // Validation
                if (taskName == null || taskName.trim().isEmpty()) {
                    request.setAttribute("errorMessage", "Task Name is required.");
                    request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
                    return;
                }

                Date dueDate = null;
                if (dueDateValue != null && !dueDateValue.trim().isEmpty()) {
                    try {
                        dueDate = Date.valueOf(dueDateValue.trim());
                    } catch (IllegalArgumentException e) {
                        request.setAttribute("errorMessage", "Invalid Due Date format (expected YYYY-MM-DD).");
                        request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
                        return;
                    }
                }

                Task task = new Task();
                task.setTaskName(taskName.trim());
                task.setDescription(description != null ? description.trim() : "");
                task.setStatus(status);
                task.setPriority(priority);
                task.setCategory(category);
                task.setDueDate(dueDate);
                task.setUserId(userId);

                boolean success;
                if ("create".equals(action)) {
                    success = taskDAO.createTask(task);
                    if (success) {
                        response.sendRedirect(request.getContextPath() + "/tasks?success=created");
                        return;
                    }
                } else {
                    int taskId = Integer.parseInt(request.getParameter("id"));
                    task.setTaskId(taskId);
                    success = taskDAO.updateTask(task);
                    if (success) {
                        response.sendRedirect(request.getContextPath() + "/tasks?success=updated");
                        return;
                    }
                }

                request.setAttribute("task", task);
                request.setAttribute("errorMessage", "Could not save task. Please try again.");
                request.getRequestDispatcher("/WEB-INF/views/task-form.jsp").forward(request, response);
                return;
            }

            response.sendRedirect(request.getContextPath() + "/tasks");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/tasks?error=exception");
        }
    }
}
