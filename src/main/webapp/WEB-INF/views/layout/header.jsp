<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="util.HtmlUtil" %>
<%
    String currentUri = request.getRequestURI();
    String ctx = request.getContextPath();
    String username = (String) session.getAttribute("username");
    if (username == null) {
        username = "User";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= request.getAttribute("pageTitle") != null ? request.getAttribute("pageTitle") : "Task Management System" %></title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="<%= ctx %>/assets/css/style.css" rel="stylesheet">
    <!-- Chart.js for Dashboard -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>

<div class="app-wrapper">
    <!-- Sidebar -->
    <aside class="app-sidebar" id="sidebar">
        <div class="sidebar-brand">
            <i class="bi bi-check2-square"></i>
            <span>TaskFlow Pro</span>
        </div>
        <ul class="sidebar-nav">
            <li class="nav-item">
                <a href="<%= ctx %>/dashboard" class="nav-link <%= currentUri.contains("/dashboard") ? "active" : "" %>">
                    <i class="bi bi-speedometer2"></i>
                    <span>Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="<%= ctx %>/tasks" class="nav-link <%= currentUri.contains("/tasks") ? "active" : "" %>">
                    <i class="bi bi-list-task"></i>
                    <span>My Tasks</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="<%= ctx %>/kanban" class="nav-link <%= currentUri.contains("/kanban") ? "active" : "" %>">
                    <i class="bi bi-kanban"></i>
                    <span>Kanban Board</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="<%= ctx %>/calendar" class="nav-link <%= currentUri.contains("/calendar") ? "active" : "" %>">
                    <i class="bi bi-calendar3"></i>
                    <span>Calendar</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="<%= ctx %>/activity" class="nav-link <%= currentUri.contains("/activity") ? "active" : "" %>">
                    <i class="bi bi-clock-history"></i>
                    <span>Activity History</span>
                </a>
            </li>
        </ul>
        <div class="sidebar-footer">
            <div class="d-flex align-items-center justify-content-between">
                <div class="text-truncate me-2">
                    <small class="text-muted d-block">Logged in as</small>
                    <strong class="text-white"><%= HtmlUtil.escape(username) %></strong>
                </div>
                <a href="<%= ctx %>/logout" class="btn btn-outline-danger btn-sm" title="Logout">
                    <i class="bi bi-box-arrow-right"></i>
                </a>
            </div>
        </div>
    </aside>

    <!-- Main Content Area -->
    <div class="app-main">
        <!-- Top Navbar -->
        <header class="app-navbar">
            <div class="d-flex align-items-center gap-2">
                <button class="btn btn-sm btn-outline-secondary d-md-none" id="sidebarToggle" type="button">
                    <i class="bi bi-list"></i>
                </button>
                <h5 class="mb-0 text-dark fw-bold">
                    <%= request.getAttribute("pageHeading") != null ? request.getAttribute("pageHeading") : "Task Manager" %>
                </h5>
            </div>
            <div class="d-flex align-items-center gap-3">
                <a href="<%= ctx %>/tasks?action=new" class="btn btn-primary btn-sm d-flex align-items-center gap-1 shadow-sm">
                    <i class="bi bi-plus-lg"></i>
                    <span>Add Task</span>
                </a>
                <div class="dropdown">
                    <button class="btn btn-sm btn-light border dropdown-toggle d-flex align-items-center gap-2" type="button" data-bs-toggle="dropdown">
                        <i class="bi bi-person-circle text-primary"></i>
                        <span><%= HtmlUtil.escape(username) %></span>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end shadow-sm">
                        <li><a class="dropdown-item" href="<%= ctx %>/dashboard"><i class="bi bi-speedometer2 me-2"></i>Dashboard</a></li>
                        <li><a class="dropdown-item" href="<%= ctx %>/tasks"><i class="bi bi-list-task me-2"></i>My Tasks</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item text-danger" href="<%= ctx %>/logout"><i class="bi bi-box-arrow-right me-2"></i>Logout</a></li>
                    </ul>
                </div>
            </div>
        </header>

        <!-- Content Body -->
        <main class="app-content">
