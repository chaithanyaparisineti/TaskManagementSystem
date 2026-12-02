<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.Task, util.HtmlUtil" %>
<%
    request.setAttribute("pageTitle", "My Tasks - TaskFlow Pro");
    request.setAttribute("pageHeading", "Task Management");

    List<Task> tasks = (List<Task>) request.getAttribute("tasks");
    int currentPage = (Integer) request.getAttribute("currentPage");
    int pageSize = (Integer) request.getAttribute("pageSize");
    int totalPages = (Integer) request.getAttribute("totalPages");
    int totalTasks = (Integer) request.getAttribute("totalTasks");

    String search = (String) request.getAttribute("searchParam");
    String statusFilter = (String) request.getAttribute("statusFilter");
    String priorityFilter = (String) request.getAttribute("priorityFilter");
    String categoryFilter = (String) request.getAttribute("categoryFilter");
    String dueDateFilter = (String) request.getAttribute("dueDateFilter");
    boolean overdueFilter = (Boolean) request.getAttribute("overdueFilter");
    String sortBy = (String) request.getAttribute("sortBy");
    String sortOrder = (String) request.getAttribute("sortOrder");

    String ctx = request.getContextPath();
    String success = request.getParameter("success");
    String error = request.getParameter("error");

    // Helper query string builder preserving filters
    StringBuilder baseQuery = new StringBuilder();
    if (search != null && !search.isEmpty()) baseQuery.append("&search=").append(java.net.URLEncoder.encode(search, "UTF-8"));
    if (statusFilter != null && !statusFilter.isEmpty()) baseQuery.append("&status=").append(statusFilter);
    if (priorityFilter != null && !priorityFilter.isEmpty()) baseQuery.append("&priority=").append(priorityFilter);
    if (categoryFilter != null && !categoryFilter.isEmpty()) baseQuery.append("&category=").append(categoryFilter);
    if (dueDateFilter != null && !dueDateFilter.isEmpty()) baseQuery.append("&dueDate=").append(dueDateFilter);
    if (overdueFilter) baseQuery.append("&overdue=true");
    if (sortBy != null && !sortBy.isEmpty()) baseQuery.append("&sortBy=").append(sortBy);
    if (sortOrder != null && !sortOrder.isEmpty()) baseQuery.append("&sortOrder=").append(sortOrder);
    if (pageSize != 10) baseQuery.append("&pageSize=").append(pageSize);
%>
<jsp:include page="layout/header.jsp" />

<div class="container-fluid px-0">

    <!-- Flash Messages -->
    <% if ("created".equals(success)) { %>
        <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i> Task created successfully!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } else if ("updated".equals(success)) { %>
        <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i> Task updated successfully!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } else if ("deleted".equals(success)) { %>
        <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-trash-fill me-2"></i> Task deleted successfully!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } else if (error != null) { %>
        <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
            <i class="bi bi-exclamation-triangle-fill me-2"></i> An error occurred while processing your request.
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } %>

    <!-- Search and Filters Panel -->
    <div class="card card-modern p-3 mb-4">
        <form action="<%= ctx %>/tasks" method="get" class="row g-2 align-items-center">
            
            <!-- Search Keyword -->
            <div class="col-md-3 col-sm-6">
                <div class="input-group input-group-sm">
                    <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
                    <input type="text" name="search" class="form-control" placeholder="Search task name..." value="<%= HtmlUtil.escape(search) %>">
                </div>
            </div>

            <!-- Status Filter -->
            <div class="col-md-2 col-sm-6">
                <select name="status" class="form-select form-select-sm">
                    <option value="">All Statuses</option>
                    <option value="PENDING" <%= "PENDING".equals(statusFilter) ? "selected" : "" %>>Pending</option>
                    <option value="IN_PROGRESS" <%= "IN_PROGRESS".equals(statusFilter) ? "selected" : "" %>>In Progress</option>
                    <option value="COMPLETED" <%= "COMPLETED".equals(statusFilter) ? "selected" : "" %>>Completed</option>
                </select>
            </div>

            <!-- Priority Filter -->
            <div class="col-md-2 col-sm-6">
                <select name="priority" class="form-select form-select-sm">
                    <option value="">All Priorities</option>
                    <option value="LOW" <%= "LOW".equals(priorityFilter) ? "selected" : "" %>>Low</option>
                    <option value="MEDIUM" <%= "MEDIUM".equals(priorityFilter) ? "selected" : "" %>>Medium</option>
                    <option value="HIGH" <%= "HIGH".equals(priorityFilter) ? "selected" : "" %>>High</option>
                    <option value="URGENT" <%= "URGENT".equals(priorityFilter) ? "selected" : "" %>>Urgent</option>
                </select>
            </div>

            <!-- Category Filter -->
            <div class="col-md-2 col-sm-6">
                <select name="category" class="form-select form-select-sm">
                    <option value="">All Categories</option>
                    <option value="WORK" <%= "WORK".equals(categoryFilter) ? "selected" : "" %>>Work</option>
                    <option value="PERSONAL" <%= "PERSONAL".equals(categoryFilter) ? "selected" : "" %>>Personal</option>
                    <option value="STUDY" <%= "STUDY".equals(categoryFilter) ? "selected" : "" %>>Study</option>
                    <option value="SHOPPING" <%= "SHOPPING".equals(categoryFilter) ? "selected" : "" %>>Shopping</option>
                    <option value="OTHER" <%= "OTHER".equals(categoryFilter) ? "selected" : "" %>>Other</option>
                </select>
            </div>

            <!-- Due Date Filter -->
            <div class="col-md-2 col-sm-6">
                <input type="date" name="dueDate" class="form-control form-control-sm" title="Filter by Due Date" value="<%= HtmlUtil.escape(dueDateFilter) %>">
            </div>

            <!-- Actions and Overdue Toggle -->
            <div class="col-md-1 col-sm-6 d-flex gap-1">
                <button type="submit" class="btn btn-primary btn-sm w-100" title="Apply Filters">
                    <i class="bi bi-funnel"></i>
                </button>
                <a href="<%= ctx %>/tasks" class="btn btn-outline-secondary btn-sm" title="Clear All Filters">
                    <i class="bi bi-x-circle"></i>
                </a>
            </div>

            <!-- Second Row: Overdue Toggle, Sorting, and Page Size -->
            <div class="col-12 pt-2 border-top d-flex flex-wrap justify-content-between align-items-center gap-2">
                <div class="form-check form-switch mb-0">
                    <input class="form-check-input" type="checkbox" id="overdueSwitch" name="overdue" value="true" <%= overdueFilter ? "checked" : "" %> onchange="this.form.submit()">
                    <label class="form-check-label small fw-semibold text-danger" for="overdueSwitch">
                        <i class="bi bi-clock-history me-1"></i>Overdue Tasks Only
                    </label>
                </div>

                <div class="d-flex align-items-center gap-3">
                    <!-- Sort By -->
                    <div class="d-flex align-items-center gap-1">
                        <small class="text-muted fw-semibold">Sort:</small>
                        <select name="sortBy" class="form-select form-select-sm" style="width: auto;" onchange="this.form.submit()">
                            <option value="created_date" <%= "created_date".equals(sortBy) ? "selected" : "" %>>Created Date</option>
                            <option value="due_date" <%= "due_date".equals(sortBy) ? "selected" : "" %>>Due Date</option>
                            <option value="task_name" <%= "task_name".equals(sortBy) ? "selected" : "" %>>Task Name</option>
                            <option value="priority" <%= "priority".equals(sortBy) ? "selected" : "" %>>Priority</option>
                            <option value="status" <%= "status".equals(sortBy) ? "selected" : "" %>>Status</option>
                        </select>
                        <select name="sortOrder" class="form-select form-select-sm" style="width: auto;" onchange="this.form.submit()">
                            <option value="desc" <%= "desc".equals(sortOrder) ? "selected" : "" %>>DESC</option>
                            <option value="asc" <%= "asc".equals(sortOrder) ? "selected" : "" %>>ASC</option>
                        </select>
                    </div>

                    <!-- Page Size -->
                    <div class="d-flex align-items-center gap-1">
                        <small class="text-muted fw-semibold">Show:</small>
                        <select name="pageSize" class="form-select form-select-sm" style="width: auto;" onchange="this.form.submit()">
                            <option value="5" <%= pageSize == 5 ? "selected" : "" %>>5</option>
                            <option value="10" <%= pageSize == 10 ? "selected" : "" %>>10</option>
                            <option value="20" <%= pageSize == 20 ? "selected" : "" %>>20</option>
                        </select>
                    </div>
                </div>
            </div>

        </form>
    </div>

    <!-- Task Table Card -->
    <div class="card card-modern overflow-hidden">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr>
                        <th style="width: 50px;">#</th>
                        <th>Task Name</th>
                        <th>Category</th>
                        <th>Priority</th>
                        <th>Status</th>
                        <th>Due Date</th>
                        <th>Created</th>
                        <th style="width: 130px;" class="text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (tasks == null || tasks.isEmpty()) { %>
                    <tr>
                        <td colspan="8" class="text-center py-5 text-muted">
                            <i class="bi bi-inbox fs-1 d-block mb-2 text-secondary"></i>
                            No tasks found matching your criteria.
                            <div class="mt-2">
                                <a href="<%= ctx %>/tasks?action=new" class="btn btn-primary btn-sm">+ Add New Task</a>
                                <a href="<%= ctx %>/tasks" class="btn btn-outline-secondary btn-sm ms-2">Clear Filters</a>
                            </div>
                        </td>
                    </tr>
                <% } else {
                    int rowNum = (currentPage - 1) * pageSize + 1;
                    for (Task t : tasks) {
                        String pr = t.getPriority() != null ? t.getPriority() : "MEDIUM";
                        String cat = t.getCategory() != null ? t.getCategory() : "OTHER";
                        String st = t.getStatus() != null ? t.getStatus() : "PENDING";
                %>
                    <tr>
                        <td class="text-muted small"><%= rowNum++ %></td>
                        <td>
                            <a href="javascript:void(0)" class="fw-semibold text-dark text-decoration-none task-title-btn" 
                               data-id="<%= t.getTaskId() %>"
                               data-title="<%= HtmlUtil.escape(t.getTaskName()) %>"
                               data-desc="<%= HtmlUtil.escape(t.getDescription()) %>"
                               data-status="<%= st %>"
                               data-priority="<%= pr %>"
                               data-cat="<%= cat %>"
                               data-due="<%= t.getDueDate() != null ? t.getDueDate() : "None" %>"
                               data-created="<%= t.getCreatedDate() %>">
                                <%= HtmlUtil.escape(t.getTaskName()) %>
                            </a>
                            <% if (t.getDescription() != null && !t.getDescription().isEmpty()) { %>
                                <small class="text-muted d-block text-truncate" style="max-width: 280px;">
                                    <%= HtmlUtil.escape(t.getDescription()) %>
                                </small>
                            <% } %>
                        </td>
                        <td>
                            <span class="badge badge-cat-<%= cat.toLowerCase() %>">
                                <%= cat %>
                            </span>
                        </td>
                        <td>
                            <span class="badge badge-priority-<%= pr.toLowerCase() %>">
                                <%= pr %>
                            </span>
                        </td>
                        <td>
                            <span class="badge badge-status-<%= st.toLowerCase() %>">
                                <%= st %>
                            </span>
                        </td>
                        <td>
                            <% if (t.getDueDate() != null) { %>
                                <span class="small fw-semibold"><%= t.getDueDate() %></span>
                            <% } else { %>
                                <span class="text-muted small">-</span>
                            <% } %>
                        </td>
                        <td class="text-muted small">
                            <%= t.getCreatedDate() != null ? t.getCreatedDate().toString().substring(0, 10) : "-" %>
                        </td>
                        <td class="text-end">
                            <div class="btn-group btn-group-sm">
                                <a href="<%= ctx %>/tasks?action=edit&id=<%= t.getTaskId() %>" class="btn btn-outline-primary" title="Edit">
                                    <i class="bi bi-pencil"></i>
                                </a>
                                <button type="button" class="btn btn-outline-danger delete-btn" 
                                        data-id="<%= t.getTaskId() %>" 
                                        data-name="<%= HtmlUtil.escape(t.getTaskName()) %>"
                                        title="Delete">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </div>
                        </td>
                    </tr>
                <%  }
                } %>
                </tbody>
            </table>
        </div>

        <!-- Pagination Footer -->
        <div class="card-footer bg-white border-top py-3 d-flex flex-column flex-md-row justify-content-between align-items-center gap-2">
            <div class="text-muted small">
                Showing <strong><%= tasks != null ? tasks.size() : 0 %></strong> of <strong><%= totalTasks %></strong> total tasks (Page <%= currentPage %> of <%= totalPages %>)
            </div>

            <% if (totalPages > 1) { %>
                <nav aria-label="Task pagination">
                    <ul class="pagination pagination-sm mb-0">
                        <!-- Previous Page -->
                        <li class="page-item <%= currentPage <= 1 ? "disabled" : "" %>">
                            <a class="page-link" href="<%= ctx %>/tasks?page=<%= currentPage - 1 %><%= baseQuery.toString() %>">
                                <i class="bi bi-chevron-left"></i> Previous
                            </a>
                        </li>

                        <!-- Page Numbers -->
                        <% 
                            int startPage = Math.max(1, currentPage - 2);
                            int endPage = Math.min(totalPages, currentPage + 2);
                            for (int p = startPage; p <= endPage; p++) { 
                        %>
                            <li class="page-item <%= p == currentPage ? "active" : "" %>">
                                <a class="page-link" href="<%= ctx %>/tasks?page=<%= p %><%= baseQuery.toString() %>">
                                    <%= p %>
                                </a>
                            </li>
                        <% } %>

                        <!-- Next Page -->
                        <li class="page-item <%= currentPage >= totalPages ? "disabled" : "" %>">
                            <a class="page-link" href="<%= ctx %>/tasks?page=<%= currentPage + 1 %><%= baseQuery.toString() %>">
                                Next <i class="bi bi-chevron-right"></i>
                            </a>
                        </li>
                    </ul>
                </nav>
            <% } %>
        </div>
    </div>

</div>

<!-- Task Details Modal -->
<div class="modal fade" id="taskDetailsModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title fw-bold" id="modalTaskTitle">Task Details</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3">
                    <label class="text-muted small">Description</label>
                    <p id="modalTaskDesc" class="lead fs-6 text-dark mb-0 bg-light p-2 rounded"></p>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-6">
                        <small class="text-muted d-block">Status</small>
                        <span id="modalTaskStatus" class="badge"></span>
                    </div>
                    <div class="col-6">
                        <small class="text-muted d-block">Priority</small>
                        <span id="modalTaskPriority" class="badge"></span>
                    </div>
                    <div class="col-6">
                        <small class="text-muted d-block">Category</small>
                        <span id="modalTaskCat" class="badge"></span>
                    </div>
                    <div class="col-6">
                        <small class="text-muted d-block">Due Date</small>
                        <span id="modalTaskDue" class="fw-semibold text-dark"></span>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <a id="modalEditBtn" href="#" class="btn btn-primary btn-sm">Edit Task</a>
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<!-- Delete Confirmation Modal -->
<div class="modal fade" id="deleteConfirmModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title"><i class="bi bi-exclamation-triangle-fill me-2"></i> Confirm Delete</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                Are you sure you want to delete task "<strong id="deleteTaskName"></strong>"? This action cannot be undone.
            </div>
            <div class="modal-footer">
                <form id="deleteForm" action="<%= ctx %>/tasks" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" id="deleteTaskId" value="">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-danger btn-sm">Yes, Delete</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
document.addEventListener("DOMContentLoaded", function () {
    // Task detail modal handler
    const detailButtons = document.querySelectorAll(".task-title-btn");
    const detailModal = new bootstrap.Modal(document.getElementById("taskDetailsModal"));

    detailButtons.forEach(btn => {
        btn.addEventListener("click", () => {
            document.getElementById("modalTaskTitle").textContent = btn.dataset.title;
            document.getElementById("modalTaskDesc").textContent = btn.dataset.desc || "No description provided.";
            
            const stBadge = document.getElementById("modalTaskStatus");
            stBadge.textContent = btn.dataset.status;
            stBadge.className = "badge badge-status-" + btn.dataset.status.toLowerCase();

            const prBadge = document.getElementById("modalTaskPriority");
            prBadge.textContent = btn.dataset.priority;
            prBadge.className = "badge badge-priority-" + btn.dataset.priority.toLowerCase();

            const catBadge = document.getElementById("modalTaskCat");
            catBadge.textContent = btn.dataset.cat;
            catBadge.className = "badge badge-cat-" + btn.dataset.cat.toLowerCase();

            document.getElementById("modalTaskDue").textContent = btn.dataset.due;
            document.getElementById("modalEditBtn").href = "<%= ctx %>/tasks?action=edit&id=" + btn.dataset.id;

            detailModal.show();
        });
    });

    // Delete modal handler
    const deleteButtons = document.querySelectorAll(".delete-btn");
    const deleteModal = new bootstrap.Modal(document.getElementById("deleteConfirmModal"));

    deleteButtons.forEach(btn => {
        btn.addEventListener("click", () => {
            document.getElementById("deleteTaskId").value = btn.dataset.id;
            document.getElementById("deleteTaskName").textContent = btn.dataset.name;
            deleteModal.show();
        });
    });
});
</script>

<jsp:include page="layout/footer.jsp" />
