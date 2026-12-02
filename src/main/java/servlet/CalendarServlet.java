package servlet;

import java.io.IOException;
import java.time.LocalDate;
import java.time.Month;
import java.time.format.TextStyle;
import java.util.List;
import java.util.Locale;

import dao.TaskDAO;
import model.Task;
import util.JsonUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/calendar")
public class CalendarServlet extends HttpServlet {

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

        LocalDate now = LocalDate.now();
        int year = now.getYear();
        int month = now.getMonthValue();

        String yearParam = request.getParameter("year");
        String monthParam = request.getParameter("month");

        if (yearParam != null && !yearParam.trim().isEmpty()) {
            try {
                year = Integer.parseInt(yearParam.trim());
            } catch (NumberFormatException ignored) {}
        }

        if (monthParam != null && !monthParam.trim().isEmpty()) {
            try {
                month = Integer.parseInt(monthParam.trim());
            } catch (NumberFormatException ignored) {}
        }

        // Handle rollover
        if (month < 1) {
            month = 12;
            year--;
        } else if (month > 12) {
            month = 1;
            year++;
        }

        int prevMonth = month - 1;
        int prevYear = year;
        if (prevMonth < 1) {
            prevMonth = 12;
            prevYear--;
        }

        int nextMonth = month + 1;
        int nextYear = year;
        if (nextMonth > 12) {
            nextMonth = 1;
            nextYear++;
        }

        List<Task> monthTasks = taskDAO.getTasksByMonth(userId, year, month);
        List<Task> upcomingDeadlines = taskDAO.getUpcomingDeadlines(userId, 7);

        String format = request.getParameter("format");
        if ("json".equalsIgnoreCase(format)) {
            response.setContentType("application/json;charset=UTF-8");
            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < monthTasks.size(); i++) {
                Task t = monthTasks.get(i);
                if (i > 0) json.append(",");
                json.append("{")
                    .append("\"id\":").append(t.getTaskId()).append(",")
                    .append("\"title\":\"").append(JsonUtil.escape(t.getTaskName())).append("\",")
                    .append("\"description\":\"").append(JsonUtil.escape(t.getDescription())).append("\",")
                    .append("\"status\":\"").append(JsonUtil.escape(t.getStatus())).append("\",")
                    .append("\"priority\":\"").append(JsonUtil.escape(t.getPriority())).append("\",")
                    .append("\"category\":\"").append(JsonUtil.escape(t.getCategory())).append("\",")
                    .append("\"dueDate\":\"").append(t.getDueDate() != null ? t.getDueDate().toString() : "").append("\"")
                    .append("}");
            }
            json.append("]");
            response.getWriter().write(json.toString());
            return;
        }

        String monthName = Month.of(month).getDisplayName(TextStyle.FULL, Locale.ENGLISH);

        request.setAttribute("year", year);
        request.setAttribute("month", month);
        request.setAttribute("monthName", monthName);
        request.setAttribute("prevYear", prevYear);
        request.setAttribute("prevMonth", prevMonth);
        request.setAttribute("nextYear", nextYear);
        request.setAttribute("nextMonth", nextMonth);
        request.setAttribute("monthTasks", monthTasks);
        request.setAttribute("upcomingDeadlines", upcomingDeadlines);
        request.setAttribute("today", now.toString());

        request.getRequestDispatcher("/WEB-INF/views/calendar.jsp").forward(request, response);
    }
}
