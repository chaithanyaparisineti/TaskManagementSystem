<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.time.LocalDate, java.time.DayOfWeek, model.Task, util.HtmlUtil" %>
<%
    request.setAttribute("pageTitle", "Calendar - TaskFlow Pro");
    request.setAttribute("pageHeading", "Calendar & Deadlines");

    int year = (Integer) request.getAttribute("year");
    int month = (Integer) request.getAttribute("month");
    String monthName = (String) request.getAttribute("monthName");
    int prevYear = (Integer) request.getAttribute("prevYear");
    int prevMonth = (Integer) request.getAttribute("prevMonth");
    int nextYear = (Integer) request.getAttribute("nextYear");
    int nextMonth = (Integer) request.getAttribute("nextMonth");

    List<Task> monthTasks = (List<Task>) request.getAttribute("monthTasks");
    List<Task> upcomingDeadlines = (List<Task>) request.getAttribute("upcomingDeadlines");
    String todayStr = (String) request.getAttribute("today");

    // Group tasks by day of month
    Map<Integer, List<Task>> tasksByDay = new HashMap<>();
    if (monthTasks != null) {
        for (Task t : monthTasks) {
            if (t.getDueDate() != null) {
                Calendar cal = Calendar.getInstance();
                cal.setTime(t.getDueDate());
                int day = cal.get(Calendar.DAY_OF_MONTH);
                tasksByDay.computeIfAbsent(day, k -> new ArrayList<>()).add(t);
            }
        }
    }

    LocalDate firstDay = LocalDate.of(year, month, 1);
    int daysInMonth = firstDay.lengthOfMonth();
    // Sunday = 0, Monday = 1, ..., Saturday = 6
    int startDayOfWeek = firstDay.getDayOfWeek().getValue() % 7; 

    String ctx = request.getContextPath();
%>
<jsp:include page="layout/header.jsp" />

<div class="container-fluid px-0">

    <div class="row g-4">
        <!-- Calendar Grid Column -->
        <div class="col-xl-9 col-lg-8">
            <div class="card card-modern p-3">
                <!-- Navigation Bar -->
                <div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
                    <div class="d-flex align-items-center gap-2">
                        <h4 class="fw-bold mb-0 text-dark"><%= monthName %> <%= year %></h4>
                        <span class="badge bg-primary bg-opacity-10 text-primary fs-6"><%= monthTasks != null ? monthTasks.size() : 0 %> Due</span>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <a href="<%= ctx %>/calendar?year=<%= LocalDate.now().getYear() %>&month=<%= LocalDate.now().getMonthValue() %>" class="btn btn-outline-secondary btn-sm">
                            Today
                        </a>
                        <div class="btn-group btn-group-sm">
                            <a href="<%= ctx %>/calendar?year=<%= prevYear %>&month=<%= prevMonth %>" class="btn btn-outline-primary" title="Previous Month">
                                <i class="bi bi-chevron-left"></i>
                            </a>
                            <a href="<%= ctx %>/calendar?year=<%= nextYear %>&month=<%= nextMonth %>" class="btn btn-outline-primary" title="Next Month">
                                <i class="bi bi-chevron-right"></i>
                            </a>
                        </div>
                    </div>
                </div>

                <!-- Calendar Days Header -->
                <div class="calendar-grid mb-1">
                    <div class="calendar-day-header text-danger">Sun</div>
                    <div class="calendar-day-header">Mon</div>
                    <div class="calendar-day-header">Tue</div>
                    <div class="calendar-day-header">Wed</div>
                    <div class="calendar-day-header">Thu</div>
                    <div class="calendar-day-header">Fri</div>
                    <div class="calendar-day-header text-primary">Sat</div>
                </div>

                <!-- Calendar Cells -->
                <div class="calendar-grid">
                    <% 
                        // Empty cells before start day
                        for (int i = 0; i < startDayOfWeek; i++) { 
                    %>
                        <div class="calendar-cell other-month"></div>
                    <% } %>

                    <% 
                        for (int day = 1; day <= daysInMonth; day++) { 
                            String dateStr = String.format("%04d-%02d-%02d", year, month, day);
                            boolean isToday = dateStr.equals(todayStr);
                            List<Task> dayTasks = tasksByDay.get(day);
                    %>
                        <div class="calendar-cell <%= isToday ? "today" : "" %>">
                            <div class="d-flex justify-content-between align-items-center mb-1">
                                <span class="calendar-date-number <%= isToday ? "text-primary" : "text-dark" %>">
                                    <%= day %>
                                </span>
                                <a href="<%= ctx %>/tasks?action=new&dueDate=<%= dateStr %>" class="text-muted text-decoration-none small opacity-75" title="Add task on <%= dateStr %>">
                                    <i class="bi bi-plus"></i>
                                </a>
                            </div>

                            <% if (dayTasks != null) {
                                for (Task t : dayTasks) { 
                                    String pr = t.getPriority() != null ? t.getPriority().toLowerCase() : "medium";
                                    boolean isCompleted = "COMPLETED".equalsIgnoreCase(t.getStatus());
                                    boolean isOverdue = !isCompleted && dateStr.compareTo(todayStr) < 0;
                            %>
                                <a href="javascript:void(0)" class="calendar-task-badge badge-priority-<%= pr %> <%= isCompleted ? "opacity-50 text-decoration-line-through" : "" %> task-badge-link"
                                   data-id="<%= t.getTaskId() %>"
                                   data-title="<%= HtmlUtil.escape(t.getTaskName()) %>"
                                   data-desc="<%= HtmlUtil.escape(t.getDescription()) %>"
                                   data-status="<%= t.getStatus() %>"
                                   data-priority="<%= t.getPriority() %>"
                                   data-cat="<%= t.getCategory() %>"
                                   data-due="<%= t.getDueDate() %>">
                                    <% if (isOverdue) { %>
                                        <i class="bi bi-exclamation-circle-fill text-danger me-1"></i>
                                    <% } %>
                                    <%= HtmlUtil.escape(t.getTaskName()) %>
                                </a>
                            <%  }
                            } %>
                        </div>
                    <% } %>

                    <% 
                        // Pad trailing empty cells
                        int totalCells = startDayOfWeek + daysInMonth;
                        int trailing = (7 - (totalCells % 7)) % 7;
                        for (int i = 0; i < trailing; i++) { 
                    %>
                        <div class="calendar-cell other-month"></div>
                    <% } %>
                </div>

            </div>
        </div>

        <!-- Upcoming Deadlines Sidebar -->
        <div class="col-xl-3 col-lg-4">
            <div class="card card-modern p-3 h-100">
                <h6 class="fw-bold text-dark mb-3">
                    <i class="bi bi-bell-fill text-danger me-2"></i>Upcoming Deadlines
                </h6>
                <% if (upcomingDeadlines == null || upcomingDeadlines.isEmpty()) { %>
                    <p class="text-muted small">No upcoming deadlines found for the next 7 days.</p>
                <% } else { %>
                    <div class="list-group list-group-flush">
                        <% for (Task t : upcomingDeadlines) { %>
                            <div class="list-group-item px-0 py-2 border-bottom">
                                <div class="d-flex justify-content-between align-items-start mb-1">
                                    <span class="badge badge-priority-<%= t.getPriority().toLowerCase() %>"><%= t.getPriority() %></span>
                                    <small class="text-danger fw-bold"><%= t.getDueDate() %></small>
                                </div>
                                <a href="<%= ctx %>/tasks?action=edit&id=<%= t.getTaskId() %>" class="fw-semibold text-dark text-decoration-none small d-block text-truncate">
                                    <%= HtmlUtil.escape(t.getTaskName()) %>
                                </a>
                                <small class="text-muted"><%= t.getCategory() %></small>
                            </div>
                        <% } %>
                    </div>
                <% } %>

                <div class="mt-4 p-3 bg-light rounded">
                    <h6 class="fw-bold small mb-2 text-dark"><i class="bi bi-info-circle me-1"></i> Quick Tips</h6>
                    <ul class="text-muted small ps-3 mb-0">
                        <li>Click the <strong>+</strong> icon on any date to schedule a new task.</li>
                        <li>Tasks marked with a warning icon are overdue.</li>
                        <li>Click any task pill to view its complete details.</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>

</div>

<!-- Task Details Modal -->
<div class="modal fade" id="calTaskModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title fw-bold" id="calModalTitle">Task Details</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3">
                    <label class="text-muted small">Description</label>
                    <p id="calModalDesc" class="bg-light p-2 rounded mb-0"></p>
                </div>
                <div class="row g-2">
                    <div class="col-6">
                        <small class="text-muted d-block">Status</small>
                        <span id="calModalStatus" class="badge"></span>
                    </div>
                    <div class="col-6">
                        <small class="text-muted d-block">Priority</small>
                        <span id="calModalPriority" class="badge"></span>
                    </div>
                    <div class="col-6">
                        <small class="text-muted d-block">Category</small>
                        <span id="calModalCat" class="badge"></span>
                    </div>
                    <div class="col-6">
                        <small class="text-muted d-block">Due Date</small>
                        <span id="calModalDue" class="fw-bold text-dark"></span>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <a id="calModalEditBtn" href="#" class="btn btn-primary btn-sm">Edit Task</a>
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const modal = new bootstrap.Modal(document.getElementById("calTaskModal"));
    document.querySelectorAll(".task-badge-link").forEach(badge => {
        badge.addEventListener("click", () => {
            document.getElementById("calModalTitle").textContent = badge.dataset.title;
            document.getElementById("calModalDesc").textContent = badge.dataset.desc || "No description provided.";
            
            const st = document.getElementById("calModalStatus");
            st.textContent = badge.dataset.status;
            st.className = "badge badge-status-" + badge.dataset.status.toLowerCase();

            const pr = document.getElementById("calModalPriority");
            pr.textContent = badge.dataset.priority;
            pr.className = "badge badge-priority-" + badge.dataset.priority.toLowerCase();

            const cat = document.getElementById("calModalCat");
            cat.textContent = badge.dataset.cat;
            cat.className = "badge badge-cat-" + badge.dataset.cat.toLowerCase();

            document.getElementById("calModalDue").textContent = badge.dataset.due || "-";
            document.getElementById("calModalEditBtn").href = "<%= ctx %>/tasks?action=edit&id=" + badge.dataset.id;

            modal.show();
        });
    });
});
</script>

<jsp:include page="layout/footer.jsp" />
