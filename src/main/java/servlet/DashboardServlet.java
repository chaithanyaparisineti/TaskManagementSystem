package servlet;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import dao.DashboardDAO;
import model.Task;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private DashboardDAO dashboardDAO;

    @Override
    public void init() {
        dashboardDAO = new DashboardDAO();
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
            // Summary metrics
            int totalTasks = dashboardDAO.getTotalTaskCount(userId);
            int pendingTasks = dashboardDAO.getTaskCountByStatus(userId, "PENDING");
            int inProgressTasks = dashboardDAO.getTaskCountByStatus(userId, "IN_PROGRESS");
            int completedTasks = dashboardDAO.getTaskCountByStatus(userId, "COMPLETED");
            int overdueTasks = dashboardDAO.getOverdueTaskCount(userId);

            int completionPercentage = 0;
            if (totalTasks > 0) {
                completionPercentage = (int) Math.round(((double) completedTasks / totalTasks) * 100);
            }

            // Distribution analytics
            Map<String, Integer> statusDist = dashboardDAO.getStatusDistribution(userId);
            Map<String, Integer> priorityDist = dashboardDAO.getPriorityDistribution(userId);
            Map<String, Integer> categoryDist = dashboardDAO.getCategoryDistribution(userId);
            Map<String, Integer> weeklyTrend = dashboardDAO.getWeeklyCompletionTrend(userId);

            // Lists
            List<Task> recentTasks = dashboardDAO.getRecentTasks(userId, 5);
            List<Task> upcomingDeadlines = dashboardDAO.getUpcomingDeadlines(userId, 5);
            List<Task> recentlyCompleted = dashboardDAO.getRecentlyCompletedTasks(userId, 5);

            // Set attributes for dashboard.jsp
            request.setAttribute("totalTasks", totalTasks);
            request.setAttribute("pendingTasks", pendingTasks);
            request.setAttribute("inProgressTasks", inProgressTasks);
            request.setAttribute("completedTasks", completedTasks);
            request.setAttribute("overdueTasks", overdueTasks);
            request.setAttribute("completionPercentage", completionPercentage);

            request.setAttribute("statusDist", statusDist);
            request.setAttribute("priorityDist", priorityDist);
            request.setAttribute("categoryDist", categoryDist);
            request.setAttribute("weeklyTrend", weeklyTrend);

            request.setAttribute("recentTasks", recentTasks);
            request.setAttribute("upcomingDeadlines", upcomingDeadlines);
            request.setAttribute("recentlyCompleted", recentlyCompleted);

            request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/tasks");
        }
    }
}
