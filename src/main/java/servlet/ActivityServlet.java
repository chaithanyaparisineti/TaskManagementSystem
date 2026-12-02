package servlet;

import java.io.IOException;
import java.util.List;

import dao.ActivityDAO;
import model.TaskActivity;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/activity")
public class ActivityServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private ActivityDAO activityDAO;

    @Override
    public void init() {
        activityDAO = new ActivityDAO();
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
            List<TaskActivity> activities = activityDAO.getActivitiesByUserId(userId, 150);
            request.setAttribute("activities", activities);
            request.getRequestDispatcher("/WEB-INF/views/activity-history.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }
}
