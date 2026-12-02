<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.TaskActivity, util.HtmlUtil" %>
<%
    request.setAttribute("pageTitle", "Activity History - TaskFlow Pro");
    request.setAttribute("pageHeading", "Activity Timeline");

    List<TaskActivity> activities = (List<TaskActivity>) request.getAttribute("activities");
    String ctx = request.getContextPath();
%>
<jsp:include page="layout/header.jsp" />

<div class="container-fluid px-0">

    <div class="row justify-content-center">
        <div class="col-lg-10 col-xl-9">
            
            <div class="card card-modern p-4">
                <div class="d-flex justify-content-between align-items-center mb-4 pb-2 border-bottom">
                    <div>
                        <h5 class="fw-bold mb-1 text-dark">Audit & Activity Log</h5>
                        <p class="text-muted small mb-0">Complete historical trail of actions performed on your tasks.</p>
                    </div>
                    <span class="badge bg-primary bg-opacity-10 text-primary">
                        <%= activities != null ? activities.size() : 0 %> Records
                    </span>
                </div>

                <% if (activities == null || activities.isEmpty()) { %>
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-clock-history fs-1 d-block mb-2 text-secondary"></i>
                        No activity records found yet. Activities are logged automatically when tasks are created, updated, or deleted.
                    </div>
                <% } else { %>
                    <ul class="timeline">
                        <% for (TaskActivity act : activities) { 
                            String action = act.getAction();
                            String iconClass = "bi-activity";
                            String markerColor = "bg-primary";
                            String actionBadgeClass = "bg-primary";

                            if ("TASK_CREATED".equalsIgnoreCase(action)) {
                                iconClass = "bi-plus-lg";
                                markerColor = "bg-success";
                                actionBadgeClass = "bg-success";
                            } else if ("TASK_UPDATED".equalsIgnoreCase(action)) {
                                iconClass = "bi-pencil";
                                markerColor = "bg-info";
                                actionBadgeClass = "bg-info text-dark";
                            } else if ("STATUS_CHANGED".equalsIgnoreCase(action)) {
                                iconClass = "bi-arrow-left-right";
                                markerColor = "bg-warning";
                                actionBadgeClass = "bg-warning text-dark";
                            } else if ("PRIORITY_CHANGED".equalsIgnoreCase(action)) {
                                iconClass = "bi-flag";
                                markerColor = "bg-danger";
                                actionBadgeClass = "bg-danger";
                            } else if ("CATEGORY_CHANGED".equalsIgnoreCase(action)) {
                                iconClass = "bi-tag";
                                markerColor = "bg-purple";
                                actionBadgeClass = "bg-secondary";
                            } else if ("TASK_DELETED".equalsIgnoreCase(action)) {
                                iconClass = "bi-trash";
                                markerColor = "bg-danger";
                                actionBadgeClass = "bg-danger";
                            }
                        %>
                            <li class="timeline-item">
                                <div class="timeline-marker <%= markerColor %>">
                                    <i class="bi <%= iconClass %>"></i>
                                </div>
                                <div class="timeline-content">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="badge <%= actionBadgeClass %>">
                                            <%= HtmlUtil.escape(action.replace("_", " ")) %>
                                        </span>
                                        <small class="text-muted">
                                            <i class="bi bi-clock me-1"></i><%= act.getActivityDate() %>
                                        </small>
                                    </div>
                                    <p class="mb-0 text-dark fw-normal mt-1">
                                        <%= HtmlUtil.escape(act.getDetails()) %>
                                    </p>
                                    <% if (act.getTaskName() != null && !act.getTaskName().isEmpty()) { %>
                                        <small class="text-muted d-block mt-1">
                                            Task: <strong><%= HtmlUtil.escape(act.getTaskName()) %></strong> (ID: <%= act.getTaskId() %>)
                                        </small>
                                    <% } %>
                                </div>
                            </li>
                        <% } %>
                    </ul>
                <% } %>

            </div>

        </div>
    </div>

</div>

<jsp:include page="layout/footer.jsp" />
