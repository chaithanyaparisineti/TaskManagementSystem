<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("userId") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TaskFlow Pro - Advanced Task Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<%= ctx %>/assets/css/style.css" rel="stylesheet">
    <style>
        .hero-section {
            background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
            color: white;
            padding: 5rem 0;
        }
        .feature-card {
            background: white;
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
            transition: transform 0.2s;
            height: 100%;
        }
        .feature-card:hover {
            transform: translateY(-5px);
        }
        .feature-icon {
            width: 50px;
            height: 50px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-bottom: 1.25rem;
        }
    </style>
</head>
<body class="bg-light">

    <!-- Top Bar -->
    <nav class="navbar navbar-expand-lg navbar-dark" style="background-color: #0f172a;">
        <div class="container">
            <a class="navbar-brand fw-bold d-flex align-items-center gap-2" href="<%= ctx %>/">
                <i class="bi bi-check2-square text-primary fs-4"></i>
                <span>TaskFlow Pro</span>
            </a>
            <div class="d-flex gap-2">
                <a href="<%= ctx %>/login-user.jsp" class="btn btn-outline-light btn-sm px-3">Login</a>
                <a href="<%= ctx %>/register-user.jsp" class="btn btn-primary btn-sm px-3">Get Started</a>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero-section text-center">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-lg-8">
                    <span class="badge bg-primary bg-opacity-25 text-primary border border-primary border-opacity-50 px-3 py-2 rounded-pill mb-3">
                        Enterprise Java Full-Stack System
                    </span>
                    <h1 class="display-5 fw-bold mb-3">Organize, Prioritize & Track Tasks With Ease</h1>
                    <p class="lead text-white-50 mb-4">
                        A full-stack Task Management System engineered with Jakarta Servlets, JDBC, MySQL, and a responsive Bootstrap 5 interface.
                    </p>
                    <div class="d-flex justify-content-center gap-3 flex-wrap">
                        <a href="<%= ctx %>/register-user.jsp" class="btn btn-primary btn-lg px-4 shadow">Start Free</a>
                        <a href="<%= ctx %>/login-user.jsp" class="btn btn-outline-light btn-lg px-4">Sign In</a>
                        <a href="<%= ctx %>/project-presentation.html" class="btn btn-outline-light btn-lg px-4">
                            <i class="bi bi-easel me-1"></i> View Project Deck
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Highlights Section -->
    <section class="py-5">
        <div class="container">
            <div class="text-center mb-5">
                <h6 class="text-primary text-uppercase fw-bold">System Features</h6>
                <h2 class="fw-bold text-dark">Engineered for High Productivity</h2>
            </div>

            <div class="row g-4">
                <!-- Feature 1 -->
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon bg-primary bg-opacity-10 text-primary">
                            <i class="bi bi-speedometer2"></i>
                        </div>
                        <h5 class="fw-bold mb-2">Dashboard & Analytics</h5>
                        <p class="text-muted small mb-0">Real-time status, priority, and category breakdown charts using Chart.js with weekly trend tracking.</p>
                    </div>
                </div>

                <!-- Feature 2 -->
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon bg-info bg-opacity-10 text-info">
                            <i class="bi bi-kanban"></i>
                        </div>
                        <h5 class="fw-bold mb-2">Interactive Kanban Board</h5>
                        <p class="text-muted small mb-0">Fluid HTML5 drag-and-drop workflow across Pending, In Progress, and Completed columns backed by Fetch API.</p>
                    </div>
                </div>

                <!-- Feature 3 -->
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon bg-warning bg-opacity-10 text-warning">
                            <i class="bi bi-calendar3"></i>
                        </div>
                        <h5 class="fw-bold mb-2">Calendar & Deadlines</h5>
                        <p class="text-muted small mb-0">Monthly calendar grid highlighting today's date, overdue deadlines, and single-click task scheduling.</p>
                    </div>
                </div>

                <!-- Feature 4 -->
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon bg-success bg-opacity-10 text-success">
                            <i class="bi bi-search"></i>
                        </div>
                        <h5 class="fw-bold mb-2">Search, Sort & Filters</h5>
                        <p class="text-muted small mb-0">Combine multiple filters with SQL injection prevention, safe allowlisted sorting, and pagination.</p>
                    </div>
                </div>

                <!-- Feature 5 -->
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon bg-danger bg-opacity-10 text-danger">
                            <i class="bi bi-clock-history"></i>
                        </div>
                        <h5 class="fw-bold mb-2">Activity Audit Trail</h5>
                        <p class="text-muted small mb-0">Comprehensive timeline tracking every creation, edit, status transition, and deletion for accountability.</p>
                    </div>
                </div>

                <!-- Feature 6 -->
                <div class="col-md-4">
                    <div class="feature-card">
                        <div class="feature-icon bg-secondary bg-opacity-10 text-secondary">
                            <i class="bi bi-shield-lock"></i>
                        </div>
                        <h5 class="fw-bold mb-2">Secure Authentication</h5>
                        <p class="text-muted small mb-0">PBKDF2 salted password hashing, user session management, and strict ownership access control.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="py-4 bg-white border-top text-center text-muted small">
        <div class="container">
            TaskFlow Pro &bull; Advanced Task Management System &bull; Java EE / Jakarta &amp; MySQL
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
