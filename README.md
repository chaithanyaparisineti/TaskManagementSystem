# TaskFlow Pro

A full-stack Java web application for organizing tasks, tracking progress, and reviewing recent activity.

## Overview

TaskFlow Pro lets users register, sign in, create and manage tasks, and review work from a dashboard. Tasks can be organized on a Kanban board or viewed on a calendar, while the activity history records task-related changes.

## Features

- User registration and login
- Task creation, editing, status updates, and deletion
- Dashboard, Kanban board, and calendar views
- Activity history for task changes
- Interactive project slide deck

## Technology

Java, Jakarta Servlets, JSP, JDBC, MySQL, Apache Tomcat 10.1, and Bootstrap.

## Application structure

- **JSP pages** render the user interface.
- **Servlets** handle application requests and workflows.
- **DAO classes** access and update data through JDBC.
- **MySQL** stores user, task, and activity data.

## Project presentation

Open the [interactive slide deck](src/main/webapp/project-presentation.html) to review the project overview and design.

## Run locally

1. Create a MySQL database named `task_management_db`.
2. Set the local MySQL username and password in `src/main/java/util/DBConnection.java`.
3. Import the project into Eclipse as a Dynamic Web Project and run it on Apache Tomcat 10.1.
4. Open the application, register a user, and sign in.

The compiled `build/` output and optional narrated presentation media are excluded from the repository.
