<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, model.Task, util.HtmlUtil" %>
<%
    request.setAttribute("pageTitle", "Dashboard - TaskFlow Pro");
    request.setAttribute("pageHeading", "Dashboard & Analytics");

    int totalTasks = (Integer) request.getAttribute("totalTasks");
    int pendingTasks = (Integer) request.getAttribute("pendingTasks");
    int inProgressTasks = (Integer) request.getAttribute("inProgressTasks");
    int completedTasks = (Integer) request.getAttribute("completedTasks");
    int overdueTasks = (Integer) request.getAttribute("overdueTasks");
    int completionPercentage = (Integer) request.getAttribute("completionPercentage");

    Map<String, Integer> statusDist = (Map<String, Integer>) request.getAttribute("statusDist");
    Map<String, Integer> priorityDist = (Map<String, Integer>) request.getAttribute("priorityDist");
    Map<String, Integer> categoryDist = (Map<String, Integer>) request.getAttribute("categoryDist");
    Map<String, Integer> weeklyTrend = (Map<String, Integer>) request.getAttribute("weeklyTrend");

    List<Task> recentTasks = (List<Task>) request.getAttribute("recentTasks");
    List<Task> upcomingDeadlines = (List<Task>) request.getAttribute("upcomingDeadlines");
    List<Task> recentlyCompleted = (List<Task>) request.getAttribute("recentlyCompleted");

    String ctx = request.getContextPath();
%>
<jsp:include page="layout/header.jsp" />

<div class="container-fluid px-0">

    <!-- Welcome & Completion Banner -->
    <div class="row g-3 mb-4">
        <div class="col-12">
            <div class="card card-modern p-4 border-0 shadow-sm" style="background: linear-gradient(135deg, #1e3a8a 0%, #3b82f6 100%); color: white;">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                    <div>
                        <h4 class="fw-bold mb-1">Welcome back, <%= HtmlUtil.escape((String) session.getAttribute("username")) %>! 👋</h4>
                        <p class="mb-0 text-white-50">Here is an overview of your productivity and upcoming tasks.</p>
                    </div>
                    <div class="text-md-end">
                        <div class="d-flex align-items-center gap-2">
                            <span class="fs-5 fw-bold"><%= completionPercentage %>%</span>
                            <span class="text-white-50">Tasks Completed</span>
                        </div>
                        <div class="progress mt-2" style="height: 8px; width: 220px; background: rgba(255,255,255,0.2);">
                            <div class="progress-bar bg-success" role="progressbar" style="width: <%= completionPercentage %>%;" aria-valuenow="<%= completionPercentage %>" aria-valuemin="0" aria-valuemax="100"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Summary Cards -->
    <div class="row g-3 mb-4">
        <!-- Total Tasks -->
        <div class="col-sm-6 col-xl-2 col-lg-4">
            <div class="stat-card">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <small class="text-muted text-uppercase fw-semibold">Total</small>
                        <h3 class="fw-bold mb-0 text-dark"><%= totalTasks %></h3>
                    </div>
                    <div class="stat-icon bg-primary bg-opacity-10 text-primary">
                        <i class="bi bi-stack"></i>
                    </div>
                </div>
            </div>
        </div>
        <!-- Pending Tasks -->
        <div class="col-sm-6 col-xl-2 col-lg-4">
            <div class="stat-card stat-pending">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <small class="text-muted text-uppercase fw-semibold">Pending</small>
                        <h3 class="fw-bold mb-0 text-secondary"><%= pendingTasks %></h3>
                    </div>
                    <div class="stat-icon bg-secondary bg-opacity-10 text-secondary">
                        <i class="bi bi-hourglass-split"></i>
                    </div>
                </div>
            </div>
        </div>
        <!-- In Progress Tasks -->
        <div class="col-sm-6 col-xl-2 col-lg-4">
            <div class="stat-card stat-progress">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <small class="text-muted text-uppercase fw-semibold">In Progress</small>
                        <h3 class="fw-bold mb-0 text-info"><%= inProgressTasks %></h3>
                    </div>
                    <div class="stat-icon bg-info bg-opacity-10 text-info">
                        <i class="bi bi-arrow-repeat"></i>
                    </div>
                </div>
            </div>
        </div>
        <!-- Completed Tasks -->
        <div class="col-sm-6 col-xl-2 col-lg-4">
            <div class="stat-card stat-completed">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <small class="text-muted text-uppercase fw-semibold">Completed</small>
                        <h3 class="fw-bold mb-0 text-success"><%= completedTasks %></h3>
                    </div>
                    <div class="stat-icon bg-success bg-opacity-10 text-success">
                        <i class="bi bi-check2-circle"></i>
                    </div>
                </div>
            </div>
        </div>
        <!-- Overdue Tasks -->
        <div class="col-sm-6 col-xl-2 col-lg-4">
            <div class="stat-card stat-overdue">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <small class="text-muted text-uppercase fw-semibold">Overdue</small>
                        <h3 class="fw-bold mb-0 text-danger"><%= overdueTasks %></h3>
                    </div>
                    <div class="stat-icon bg-danger bg-opacity-10 text-danger">
                        <i class="bi bi-exclamation-triangle"></i>
                    </div>
                </div>
            </div>
        </div>
        <!-- Quick Action Link -->
        <div class="col-sm-6 col-xl-2 col-lg-4">
            <div class="stat-card bg-light d-flex flex-column justify-content-center align-items-center text-center p-3 h-100" style="border-left-color: #6366f1;">
                <a href="<%= ctx %>/tasks?action=new" class="btn btn-outline-primary btn-sm w-100 mb-1 fw-semibold">
                    <i class="bi bi-plus-circle me-1"></i> New Task
                </a>
                <a href="<%= ctx %>/kanban" class="text-decoration-none text-muted small">
                    <i class="bi bi-kanban me-1"></i> Open Kanban
                </a>
            </div>
        </div>
    </div>

    <!-- Analytics Charts -->
    <div class="row g-3 mb-4">
        <!-- Weekly Completion Trend (Line/Bar Chart) -->
        <div class="col-lg-6 col-xl-6">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-graph-up text-primary me-2"></i>Weekly Completion Trend (Past 7 Days)
                    </h6>
                </div>
                <div style="position: relative; height: 260px;">
                    <canvas id="weeklyTrendChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Status Distribution (Doughnut Chart) -->
        <div class="col-lg-6 col-xl-6">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-pie-chart text-info me-2"></i>Status-wise Distribution
                    </h6>
                </div>
                <div style="position: relative; height: 260px;">
                    <canvas id="statusDistChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Priority Distribution (Bar Chart) -->
        <div class="col-lg-6 col-xl-6">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-bar-chart-steps text-warning me-2"></i>Priority Distribution
                    </h6>
                </div>
                <div style="position: relative; height: 260px;">
                    <canvas id="priorityDistChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Category Distribution (Polar Area Chart) -->
        <div class="col-lg-6 col-xl-6">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-tags text-purple me-2"></i>Category-wise Distribution
                    </h6>
                </div>
                <div style="position: relative; height: 260px;">
                    <canvas id="categoryDistChart"></canvas>
                </div>
            </div>
        </div>
    </div>

    <!-- Additional Task Lists: Recent, Upcoming Deadlines, Recently Completed -->
    <div class="row g-3">
        <!-- Upcoming Deadlines -->
        <div class="col-lg-4">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-alarm text-danger me-2"></i>Upcoming Deadlines
                    </h6>
                    <a href="<%= ctx %>/calendar" class="small text-decoration-none">View Calendar &rarr;</a>
                </div>
                <% if (upcomingDeadlines == null || upcomingDeadlines.isEmpty()) { %>
                    <p class="text-muted small text-center my-4">No upcoming deadlines.</p>
                <% } else { %>
                    <div class="list-group list-group-flush">
                        <% for (Task t : upcomingDeadlines) { %>
                            <div class="list-group-item px-0 py-2 border-bottom d-flex justify-content-between align-items-center">
                                <div class="text-truncate me-2">
                                    <div class="fw-semibold text-dark text-truncate"><%= HtmlUtil.escape(t.getTaskName()) %></div>
                                    <small class="text-muted">Due: <%= t.getDueDate() %></small>
                                </div>
                                <span class="badge badge-priority-<%= t.getPriority().toLowerCase() %>">
                                    <%= t.getPriority() %>
                                </span>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Recent Tasks -->
        <div class="col-lg-4">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-clock-history text-primary me-2"></i>Recent Tasks
                    </h6>
                    <a href="<%= ctx %>/tasks" class="small text-decoration-none">View All &rarr;</a>
                </div>
                <% if (recentTasks == null || recentTasks.isEmpty()) { %>
                    <p class="text-muted small text-center my-4">No tasks created yet.</p>
                <% } else { %>
                    <div class="list-group list-group-flush">
                        <% for (Task t : recentTasks) { %>
                            <div class="list-group-item px-0 py-2 border-bottom d-flex justify-content-between align-items-center">
                                <div class="text-truncate me-2">
                                    <a href="<%= ctx %>/tasks?action=edit&id=<%= t.getTaskId() %>" class="fw-semibold text-dark text-decoration-none text-truncate d-block">
                                        <%= HtmlUtil.escape(t.getTaskName()) %>
                                    </a>
                                    <small class="badge badge-cat-<%= t.getCategory().toLowerCase() %>"><%= t.getCategory() %></small>
                                </div>
                                <span class="badge badge-status-<%= t.getStatus().toLowerCase() %>">
                                    <%= t.getStatus() %>
                                </span>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Recently Completed Tasks -->
        <div class="col-lg-4">
            <div class="card card-modern h-100 p-3">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold text-dark mb-0">
                        <i class="bi bi-check-all text-success me-2"></i>Recently Completed
                    </h6>
                    <span class="badge bg-success bg-opacity-10 text-success"><%= completedTasks %> done</span>
                </div>
                <% if (recentlyCompleted == null || recentlyCompleted.isEmpty()) { %>
                    <p class="text-muted small text-center my-4">No completed tasks yet. Finish a task to see it here!</p>
                <% } else { %>
                    <div class="list-group list-group-flush">
                        <% for (Task t : recentlyCompleted) { %>
                            <div class="list-group-item px-0 py-2 border-bottom d-flex justify-content-between align-items-center">
                                <div class="text-truncate me-2">
                                    <span class="text-decoration-line-through text-muted fw-semibold text-truncate d-block">
                                        <%= HtmlUtil.escape(t.getTaskName()) %>
                                    </span>
                                    <small class="text-muted">Category: <%= t.getCategory() %></small>
                                </div>
                                <i class="bi bi-check-circle-fill text-success fs-5"></i>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

</div>

<!-- Chart.js initialization script -->
<script>
document.addEventListener("DOMContentLoaded", function () {
    // 1. Weekly Trend Chart
    const weeklyLabels = [<% 
        int wIdx = 0;
        for (String dateKey : weeklyTrend.keySet()) {
            if (wIdx++ > 0) out.print(",");
            out.print("'" + dateKey.substring(5) + "'");
        } 
    %>];
    const weeklyData = [<% 
        int wdIdx = 0;
        for (Integer count : weeklyTrend.values()) {
            if (wdIdx++ > 0) out.print(",");
            out.print(count);
        } 
    %>];

    new Chart(document.getElementById('weeklyTrendChart'), {
        type: 'line',
        data: {
            labels: weeklyLabels,
            datasets: [{
                label: 'Tasks Completed',
                data: weeklyData,
                borderColor: '#3b82f6',
                backgroundColor: 'rgba(59, 130, 246, 0.1)',
                fill: true,
                tension: 0.3,
                pointBackgroundColor: '#3b82f6',
                pointRadius: 4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
                y: {
                    beginAtZero: true,
                    ticks: { stepSize: 1 }
                }
            }
        }
    });

    // 2. Status Distribution Chart
    new Chart(document.getElementById('statusDistChart'), {
        type: 'doughnut',
        data: {
            labels: ['Pending', 'In Progress', 'Completed'],
            datasets: [{
                data: [<%= statusDist.get("PENDING") %>, <%= statusDist.get("IN_PROGRESS") %>, <%= statusDist.get("COMPLETED") %>],
                backgroundColor: ['#64748b', '#0284c7', '#10b981'],
                hoverOffset: 4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { position: 'bottom' }
            }
        }
    });

    // 3. Priority Distribution Chart
    new Chart(document.getElementById('priorityDistChart'), {
        type: 'bar',
        data: {
            labels: ['Low', 'Medium', 'High', 'Urgent'],
            datasets: [{
                label: 'Tasks',
                data: [<%= priorityDist.get("LOW") %>, <%= priorityDist.get("MEDIUM") %>, <%= priorityDist.get("HIGH") %>, <%= priorityDist.get("URGENT") %>],
                backgroundColor: ['#10b981', '#f59e0b', '#f97316', '#ef4444'],
                borderRadius: 6
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                y: { beginAtZero: true, ticks: { stepSize: 1 } }
            }
        }
    });

    // 4. Category Distribution Chart
    new Chart(document.getElementById('categoryDistChart'), {
        type: 'polarArea',
        data: {
            labels: ['Work', 'Personal', 'Study', 'Shopping', 'Other'],
            datasets: [{
                data: [<%= categoryDist.get("WORK") %>, <%= categoryDist.get("PERSONAL") %>, <%= categoryDist.get("STUDY") %>, <%= categoryDist.get("SHOPPING") %>, <%= categoryDist.get("OTHER") %>],
                backgroundColor: ['rgba(99, 102, 241, 0.7)', 'rgba(6, 182, 212, 0.7)', 'rgba(139, 92, 246, 0.7)', 'rgba(236, 72, 153, 0.7)', 'rgba(100, 116, 139, 0.7)']
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { position: 'bottom' }
            }
        }
    });
});
</script>

<jsp:include page="layout/footer.jsp" />
