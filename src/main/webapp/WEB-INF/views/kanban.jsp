<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.Task, util.HtmlUtil" %>
<%
    request.setAttribute("pageTitle", "Kanban Board - TaskFlow Pro");
    request.setAttribute("pageHeading", "Kanban Board");

    List<Task> pendingTasks = (List<Task>) request.getAttribute("pendingTasks");
    List<Task> inProgressTasks = (List<Task>) request.getAttribute("inProgressTasks");
    List<Task> completedTasks = (List<Task>) request.getAttribute("completedTasks");

    int pendingCount = pendingTasks != null ? pendingTasks.size() : 0;
    int progressCount = inProgressTasks != null ? inProgressTasks.size() : 0;
    int completedCount = completedTasks != null ? completedTasks.size() : 0;

    String ctx = request.getContextPath();
%>
<jsp:include page="layout/header.jsp" />

<div class="container-fluid px-0">

    <!-- Toast Notification for Asynchronous Updates -->
    <div class="position-fixed bottom-0 end-0 p-3" style="z-index: 1080;">
        <div id="statusToast" class="toast align-items-center text-white bg-success border-0 shadow" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="d-flex">
                <div class="toast-body" id="toastMessage">
                    Status updated successfully!
                </div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
            </div>
        </div>
    </div>

    <!-- Top Info Bar -->
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h5 class="fw-bold mb-1">Visual Workflow</h5>
            <p class="text-muted small mb-0">Drag and drop cards between columns or use the move buttons to update status immediately.</p>
        </div>
        <div>
            <a href="<%= ctx %>/tasks?action=new" class="btn btn-primary btn-sm shadow-sm">
                <i class="bi bi-plus-lg me-1"></i> Add Task
            </a>
        </div>
    </div>

    <!-- Kanban Columns -->
    <div class="kanban-board">
        
        <!-- 1. PENDING COLUMN -->
        <div class="kanban-col" data-status="PENDING">
            <div class="kanban-col-header text-secondary">
                <div class="d-flex align-items-center gap-2">
                    <i class="bi bi-hourglass-split"></i>
                    <span>PENDING</span>
                </div>
                <span class="badge bg-secondary rounded-pill" id="count-PENDING"><%= pendingCount %></span>
            </div>
            <div class="kanban-cards" id="cards-PENDING" data-status="PENDING">
                <% if (pendingTasks != null) {
                    for (Task t : pendingTasks) { %>
                        <%= renderCard(t, ctx) %>
                <%  }
                } %>
            </div>
        </div>

        <!-- 2. IN_PROGRESS COLUMN -->
        <div class="kanban-col" data-status="IN_PROGRESS">
            <div class="kanban-col-header text-info">
                <div class="d-flex align-items-center gap-2">
                    <i class="bi bi-arrow-repeat"></i>
                    <span>IN PROGRESS</span>
                </div>
                <span class="badge bg-info text-dark rounded-pill" id="count-IN_PROGRESS"><%= progressCount %></span>
            </div>
            <div class="kanban-cards" id="cards-IN_PROGRESS" data-status="IN_PROGRESS">
                <% if (inProgressTasks != null) {
                    for (Task t : inProgressTasks) { %>
                        <%= renderCard(t, ctx) %>
                <%  }
                } %>
            </div>
        </div>

        <!-- 3. COMPLETED COLUMN -->
        <div class="kanban-col" data-status="COMPLETED">
            <div class="kanban-col-header text-success">
                <div class="d-flex align-items-center gap-2">
                    <i class="bi bi-check2-circle"></i>
                    <span>COMPLETED</span>
                </div>
                <span class="badge bg-success rounded-pill" id="count-COMPLETED"><%= completedCount %></span>
            </div>
            <div class="kanban-cards" id="cards-COMPLETED" data-status="COMPLETED">
                <% if (completedTasks != null) {
                    for (Task t : completedTasks) { %>
                        <%= renderCard(t, ctx) %>
                <%  }
                } %>
            </div>
        </div>

    </div>

</div>

<%!
    // Helper method to render a card cleanly
    private String renderCard(Task t, String ctx) {
        String pr = t.getPriority() != null ? t.getPriority() : "MEDIUM";
        String cat = t.getCategory() != null ? t.getCategory() : "OTHER";
        String due = t.getDueDate() != null ? t.getDueDate().toString() : "";

        StringBuilder sb = new StringBuilder();
        sb.append("<div class=\"kanban-card\" draggable=\"true\" id=\"task-").append(t.getTaskId()).append("\" data-id=\"").append(t.getTaskId()).append("\">");
        sb.append("  <div class=\"d-flex justify-content-between align-items-start mb-2\">");
        sb.append("    <span class=\"badge badge-cat-").append(cat.toLowerCase()).append("\">").append(cat).append("</span>");
        sb.append("    <span class=\"badge badge-priority-").append(pr.toLowerCase()).append("\">").append(pr).append("</span>");
        sb.append("  </div>");
        sb.append("  <h6 class=\"fw-bold text-dark mb-1\">").append(HtmlUtil.escape(t.getTaskName())).append("</h6>");
        if (t.getDescription() != null && !t.getDescription().isEmpty()) {
            sb.append("  <p class=\"text-muted small mb-2 text-truncate\">").append(HtmlUtil.escape(t.getDescription())).append("</p>");
        }
        sb.append("  <div class=\"d-flex justify-content-between align-items-center pt-2 border-top mt-2\">");
        sb.append("    <small class=\"text-muted\">");
        if (!due.isEmpty()) {
            sb.append("<i class=\"bi bi-calendar-event me-1\"></i>").append(due);
        } else {
            sb.append("<i class=\"bi bi-calendar-minus me-1\"></i>No date");
        }
        sb.append("    </small>");
        sb.append("    <div class=\"dropdown\">");
        sb.append("      <button class=\"btn btn-light btn-sm py-0 px-1 border\" type=\"button\" data-bs-toggle=\"dropdown\">");
        sb.append("        <i class=\"bi bi-three-dots-vertical\"></i>");
        sb.append("      </button>");
        sb.append("      <ul class=\"dropdown-menu dropdown-menu-end shadow-sm\">");
        sb.append("        <li><h6 class=\"dropdown-header\">Move to:</h6></li>");
        sb.append("        <li><button class=\"dropdown-item move-btn\" data-id=\"").append(t.getTaskId()).append("\" data-target=\"PENDING\">Pending</button></li>");
        sb.append("        <li><button class=\"dropdown-item move-btn\" data-id=\"").append(t.getTaskId()).append("\" data-target=\"IN_PROGRESS\">In Progress</button></li>");
        sb.append("        <li><button class=\"dropdown-item move-btn\" data-id=\"").append(t.getTaskId()).append("\" data-target=\"COMPLETED\">Completed</button></li>");
        sb.append("        <li><hr class=\"dropdown-divider\"></li>");
        sb.append("        <li><a class=\"dropdown-item\" href=\"").append(ctx).append("/tasks?action=edit&id=").append(t.getTaskId()).append("\"><i class=\"bi bi-pencil me-1\"></i>Edit</a></li>");
        sb.append("      </ul>");
        sb.append("    </div>");
        sb.append("  </div>");
        sb.append("</div>");
        return sb.toString();
    }
%>

<!-- JavaScript for Drag and Drop and Asynchronous Fetch API -->
<script>
document.addEventListener("DOMContentLoaded", function () {
    const toastEl = document.getElementById("statusToast");
    const toast = new bootstrap.Toast(toastEl);
    const toastMessage = document.getElementById("toastMessage");

    let draggedCard = null;

    function attachCardEvents(card) {
        card.addEventListener("dragstart", function (e) {
            draggedCard = card;
            card.classList.add("dragging");
            e.dataTransfer.setData("text/plain", card.dataset.id);
            e.dataTransfer.effectAllowed = "move";
        });

        card.addEventListener("dragend", function () {
            card.classList.remove("dragging");
            draggedCard = null;
        });
    }

    // Attach drag events to all initial cards
    document.querySelectorAll(".kanban-card").forEach(attachCardEvents);

    // Setup drop zones
    const containers = document.querySelectorAll(".kanban-cards");
    containers.forEach(container => {
        container.addEventListener("dragover", function (e) {
            e.preventDefault();
            e.dataTransfer.dropEffect = "move";
            container.classList.add("drag-over");
        });

        container.addEventListener("dragleave", function () {
            container.classList.remove("drag-over");
        });

        container.addEventListener("drop", function (e) {
            e.preventDefault();
            container.classList.remove("drag-over");
            const taskId = e.dataTransfer.getData("text/plain");
            const targetStatus = container.dataset.status;

            if (draggedCard) {
                const prevContainer = draggedCard.parentElement;
                const prevStatus = prevContainer.dataset.status;

                if (prevStatus !== targetStatus) {
                    container.appendChild(draggedCard);
                    updateCounts();
                    persistStatus(taskId, targetStatus, draggedCard, prevContainer);
                }
            }
        });
    });

    // Move buttons in dropdown menu (Accessibility / Mobile fallback)
    document.addEventListener("click", function (e) {
        if (e.target && e.target.classList.contains("move-btn")) {
            const taskId = e.target.dataset.id;
            const targetStatus = e.target.dataset.target;
            const card = document.getElementById("task-" + taskId);
            const targetContainer = document.getElementById("cards-" + targetStatus);

            if (card && targetContainer && card.parentElement !== targetContainer) {
                const prevContainer = card.parentElement;
                targetContainer.appendChild(card);
                updateCounts();
                persistStatus(taskId, targetStatus, card, prevContainer);
            }
        }
    });

    // Send status update to MySQL via Fetch API
    function persistStatus(taskId, newStatus, card, prevContainer) {
        fetch("<%= ctx %>/kanban", {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded",
                "Accept": "application/json"
            },
            body: "taskId=" + encodeURIComponent(taskId) + "&status=" + encodeURIComponent(newStatus)
        })
        .then(response => {
            if (!response.ok) {
                throw new Error("HTTP error " + response.status);
            }
            return response.json();
        })
        .then(data => {
            if (data.success) {
                toastEl.classList.remove("bg-danger");
                toastEl.classList.add("bg-success");
                toastMessage.textContent = "Task moved to " + newStatus.replace("_", " ");
                toast.show();
            } else {
                rollback(card, prevContainer);
                showError(data.message || "Could not update status.");
            }
        })
        .catch(err => {
            rollback(card, prevContainer);
            showError("Network error: failed to update status.");
        });
    }

    function rollback(card, prevContainer) {
        if (card && prevContainer) {
            prevContainer.appendChild(card);
            updateCounts();
        }
    }

    function showError(msg) {
        toastEl.classList.remove("bg-success");
        toastEl.classList.add("bg-danger");
        toastMessage.textContent = msg;
        toast.show();
    }

    function updateCounts() {
        ["PENDING", "IN_PROGRESS", "COMPLETED"].forEach(st => {
            const container = document.getElementById("cards-" + st);
            const countBadge = document.getElementById("count-" + st);
            if (container && countBadge) {
                countBadge.textContent = container.querySelectorAll(".kanban-card").length;
            }
        });
    }
});
</script>

<jsp:include page="layout/footer.jsp" />
