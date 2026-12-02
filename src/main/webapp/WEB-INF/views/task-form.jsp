<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Task, util.HtmlUtil" %>
<%
    Task task = (Task) request.getAttribute("task");
    boolean isEdit = (task != null);

    String pageTitle = isEdit ? "Edit Task - TaskFlow Pro" : "Create Task - TaskFlow Pro";
    String pageHeading = isEdit ? "Edit Task" : "Create New Task";
    request.setAttribute("pageTitle", pageTitle);
    request.setAttribute("pageHeading", pageHeading);

    String taskName = "";
    String description = "";
    String status = "PENDING";
    String priority = "MEDIUM";
    String category = "OTHER";
    String dueDate = "";

    String prefillDate = (String) request.getAttribute("prefillDueDate");
    if (prefillDate != null && !prefillDate.isEmpty()) {
        dueDate = prefillDate;
    }

    if (isEdit) {
        taskName = task.getTaskName() != null ? task.getTaskName() : "";
        description = task.getDescription() != null ? task.getDescription() : "";
        status = task.getStatus() != null ? task.getStatus() : "PENDING";
        priority = task.getPriority() != null ? task.getPriority() : "MEDIUM";
        category = task.getCategory() != null ? task.getCategory() : "OTHER";
        if (task.getDueDate() != null) {
            dueDate = task.getDueDate().toString();
        }
    }

    String ctx = request.getContextPath();
%>
<jsp:include page="layout/header.jsp" />

<div class="container-fluid px-0">
    <div class="row justify-content-center">
        <div class="col-lg-8 col-xl-7">
            <div class="card card-modern shadow-sm">
                <div class="card-header bg-white border-bottom py-3">
                    <div class="d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold mb-0 text-dark">
                            <i class="bi <%= isEdit ? "bi-pencil-square text-warning" : "bi-plus-circle text-primary" %> me-2"></i>
                            <%= isEdit ? "Edit Task #" + task.getTaskId() : "Create a New Task" %>
                        </h5>
                        <a href="<%= ctx %>/tasks" class="btn btn-outline-secondary btn-sm">
                            <i class="bi bi-arrow-left me-1"></i> Back to Tasks
                        </a>
                    </div>
                </div>

                <div class="card-body p-4">
                    <% if (request.getAttribute("errorMessage") != null) { %>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="bi bi-exclamation-triangle-fill me-2"></i>
                            <%= request.getAttribute("errorMessage") %>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                    <% } %>

                    <form action="<%= ctx %>/tasks" method="post" id="taskForm">
                        <input type="hidden" name="action" value="<%= isEdit ? "update" : "create" %>">
                        <% if (isEdit) { %>
                            <input type="hidden" name="id" value="<%= task.getTaskId() %>">
                        <% } %>

                        <!-- Task Name -->
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Task Name <span class="text-danger">*</span></label>
                            <input type="text" name="taskName" class="form-control" placeholder="e.g. Complete quarterly financial review" value="<%= HtmlUtil.escape(taskName) %>" maxlength="150" required>
                        </div>

                        <!-- Description -->
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Description</label>
                            <textarea name="description" class="form-control" rows="4" placeholder="Add detailed notes, requirements, or steps..."><%= HtmlUtil.escape(description) %></textarea>
                        </div>

                        <div class="row g-3 mb-3">
                            <!-- Status -->
                            <div class="col-md-4">
                                <label class="form-label fw-semibold">Status <span class="text-danger">*</span></label>
                                <select name="status" class="form-select" required>
                                    <option value="PENDING" <%= "PENDING".equalsIgnoreCase(status) ? "selected" : "" %>>Pending</option>
                                    <option value="IN_PROGRESS" <%= "IN_PROGRESS".equalsIgnoreCase(status) ? "selected" : "" %>>In Progress</option>
                                    <option value="COMPLETED" <%= "COMPLETED".equalsIgnoreCase(status) ? "selected" : "" %>>Completed</option>
                                </select>
                            </div>

                            <!-- Priority -->
                            <div class="col-md-4">
                                <label class="form-label fw-semibold">Priority <span class="text-danger">*</span></label>
                                <select name="priority" class="form-select" required>
                                    <option value="LOW" <%= "LOW".equalsIgnoreCase(priority) ? "selected" : "" %>>Low</option>
                                    <option value="MEDIUM" <%= "MEDIUM".equalsIgnoreCase(priority) ? "selected" : "" %>>Medium</option>
                                    <option value="HIGH" <%= "HIGH".equalsIgnoreCase(priority) ? "selected" : "" %>>High</option>
                                    <option value="URGENT" <%= "URGENT".equalsIgnoreCase(priority) ? "selected" : "" %>>Urgent</option>
                                </select>
                            </div>

                            <!-- Category -->
                            <div class="col-md-4">
                                <label class="form-label fw-semibold">Category <span class="text-danger">*</span></label>
                                <select name="category" class="form-select" required>
                                    <option value="WORK" <%= "WORK".equalsIgnoreCase(category) ? "selected" : "" %>>Work</option>
                                    <option value="PERSONAL" <%= "PERSONAL".equalsIgnoreCase(category) ? "selected" : "" %>>Personal</option>
                                    <option value="STUDY" <%= "STUDY".equalsIgnoreCase(category) ? "selected" : "" %>>Study</option>
                                    <option value="SHOPPING" <%= "SHOPPING".equalsIgnoreCase(category) ? "selected" : "" %>>Shopping</option>
                                    <option value="OTHER" <%= "OTHER".equalsIgnoreCase(category) ? "selected" : "" %>>Other</option>
                                </select>
                            </div>
                        </div>

                        <!-- Due Date -->
                        <div class="mb-4">
                            <label class="form-label fw-semibold">Due Date</label>
                            <input type="date" name="dueDate" class="form-control" value="<%= dueDate %>">
                            <small class="text-muted">Optional. Setting a due date enables deadline tracking and calendar view.</small>
                        </div>

                        <!-- Submit Buttons -->
                        <div class="d-flex justify-content-end gap-2 pt-3 border-top">
                            <a href="<%= ctx %>/tasks" class="btn btn-outline-secondary px-4">Cancel</a>
                            <button type="submit" class="btn btn-primary px-4 fw-semibold shadow-sm">
                                <i class="bi bi-check-lg me-1"></i> <%= isEdit ? "Update Task" : "Save Task" %>
                            </button>
                        </div>

                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp" />
