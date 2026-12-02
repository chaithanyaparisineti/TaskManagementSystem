package dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import model.Task;
import util.DBConnection;

public class TaskDAO {

    private final ActivityDAO activityDAO = new ActivityDAO();

    // Allowed columns for SQL sorting to prevent SQL injection
    private static final List<String> ALLOWED_SORT_COLUMNS = Arrays.asList(
        "created_date", "due_date", "task_name", "priority", "status"
    );

    // 1. Create Task with transaction and activity logging
    public boolean createTask(Task task) {
        String sql = "INSERT INTO tasks (task_name, description, status, due_date, user_id, priority, category) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, task.getTaskName());
                ps.setString(2, task.getDescription());
                ps.setString(3, task.getStatus());
                ps.setDate(4, task.getDueDate());
                ps.setInt(5, task.getUserId());
                ps.setString(6, task.getPriority());
                ps.setString(7, task.getCategory());

                int affected = ps.executeUpdate();
                if (affected > 0) {
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) {
                            int generatedId = rs.getInt(1);
                            task.setTaskId(generatedId);
                            // Log activity in same transaction
                            String details = "Created task '" + task.getTaskName() + "' [Priority: " 
                                           + task.getPriority() + ", Category: " + task.getCategory() + "]";
                            activityDAO.logActivity(con, generatedId, task.getUserId(), "TASK_CREATED", details);
                        }
                    }
                    con.commit();
                    return true;
                } else {
                    con.rollback();
                    return false;
                }
            } catch (SQLException ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. Get All Tasks By User ID
    public List<Task> getAllTasksByUserId(int userId) {
        List<Task> tasks = new ArrayList<>();
        String sql = "SELECT * FROM tasks WHERE user_id = ? ORDER BY created_date DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return tasks;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        tasks.add(mapTask(rs));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }

    // 3. Get Task By ID and User ID (Ownership check)
    public Task getTaskById(int taskId, int userId) {
        String sql = "SELECT * FROM tasks WHERE task_id = ? AND user_id = ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return null;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, taskId);
                ps.setInt(2, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return mapTask(rs);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 4. Update Task with activity tracking
    public boolean updateTask(Task task) {
        // First retrieve old task to detect specific changes
        Task oldTask = getTaskById(task.getTaskId(), task.getUserId());
        if (oldTask == null) return false;

        String sql = "UPDATE tasks SET "
                   + "task_name = ?, description = ?, status = ?, due_date = ?, priority = ?, category = ? "
                   + "WHERE task_id = ? AND user_id = ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, task.getTaskName());
                ps.setString(2, task.getDescription());
                ps.setString(3, task.getStatus());
                ps.setDate(4, task.getDueDate());
                ps.setString(5, task.getPriority());
                ps.setString(6, task.getCategory());
                ps.setInt(7, task.getTaskId());
                ps.setInt(8, task.getUserId());

                int affected = ps.executeUpdate();
                if (affected > 0) {
                    // Record specific activities if key fields changed
                    if (oldTask.getStatus() != null && !oldTask.getStatus().equalsIgnoreCase(task.getStatus())) {
                        activityDAO.logActivity(con, task.getTaskId(), task.getUserId(), "STATUS_CHANGED",
                            "Status changed from " + oldTask.getStatus() + " to " + task.getStatus());
                    }
                    if (oldTask.getPriority() != null && !oldTask.getPriority().equalsIgnoreCase(task.getPriority())) {
                        activityDAO.logActivity(con, task.getTaskId(), task.getUserId(), "PRIORITY_CHANGED",
                            "Priority changed from " + oldTask.getPriority() + " to " + task.getPriority());
                    }
                    if (oldTask.getCategory() != null && !oldTask.getCategory().equalsIgnoreCase(task.getCategory())) {
                        activityDAO.logActivity(con, task.getTaskId(), task.getUserId(), "CATEGORY_CHANGED",
                            "Category changed from " + oldTask.getCategory() + " to " + task.getCategory());
                    }
                    // General update activity
                    activityDAO.logActivity(con, task.getTaskId(), task.getUserId(), "TASK_UPDATED",
                        "Updated task '" + task.getTaskName() + "'");

                    con.commit();
                    return true;
                } else {
                    con.rollback();
                    return false;
                }
            } catch (SQLException ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 5. Update Task Status (For Kanban and quick toggle)
    public boolean updateTaskStatus(int taskId, int userId, String newStatus) {
        Task oldTask = getTaskById(taskId, userId);
        if (oldTask == null) return false;

        String sql = "UPDATE tasks SET status = ? WHERE task_id = ? AND user_id = ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, newStatus);
                ps.setInt(2, taskId);
                ps.setInt(3, userId);

                int affected = ps.executeUpdate();
                if (affected > 0) {
                    String details = "Status changed from " + oldTask.getStatus() + " to " + newStatus;
                    activityDAO.logActivity(con, taskId, userId, "STATUS_CHANGED", details);
                    con.commit();
                    return true;
                } else {
                    con.rollback();
                    return false;
                }
            } catch (SQLException ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 6. Delete Task (Preserving activity history)
    public boolean deleteTask(int taskId, int userId) {
        Task task = getTaskById(taskId, userId);
        if (task == null) return false;

        String taskName = task.getTaskName();
        String sql = "DELETE FROM tasks WHERE task_id = ? AND user_id = ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, taskId);
                ps.setInt(2, userId);

                int affected = ps.executeUpdate();
                if (affected > 0) {
                    // Log deletion activity - preserved even after task is deleted
                    String details = "Deleted task '" + taskName + "' (Task ID: " + taskId + ")";
                    activityDAO.logActivity(con, taskId, userId, "TASK_DELETED", details);
                    con.commit();
                    return true;
                } else {
                    con.rollback();
                    return false;
                }
            } catch (SQLException ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 7. Get Tasks for Kanban (grouped by status)
    public List<Task> getTasksByStatus(int userId, String status) {
        List<Task> list = new ArrayList<>();
        String sql = "SELECT * FROM tasks WHERE user_id = ? AND status = ? ORDER BY created_date DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return list;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setString(2, status);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(mapTask(rs));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 8. Filtered, Sorted, and Paginated Task Query
    public List<Task> getTasksFiltered(
            int userId,
            String search,
            String status,
            String priority,
            String category,
            String dueDate,
            boolean overdueOnly,
            String sortBy,
            String sortOrder,
            int offset,
            int limit) {

        List<Task> tasks = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM tasks WHERE user_id = ? ");
        List<Object> params = new ArrayList<>();
        params.add(userId);

        appendFilters(sql, params, search, status, priority, category, dueDate, overdueOnly);

        // Safe sort column allowlist
        String safeSort = "created_date";
        if (sortBy != null && ALLOWED_SORT_COLUMNS.contains(sortBy.trim().toLowerCase())) {
            safeSort = sortBy.trim().toLowerCase();
        }

        String safeOrder = "DESC";
        if (sortOrder != null && "asc".equalsIgnoreCase(sortOrder.trim())) {
            safeOrder = "ASC";
        }

        sql.append(" ORDER BY ").append(safeSort).append(" ").append(safeOrder);
        sql.append(" LIMIT ? OFFSET ?");
        params.add(limit > 0 ? limit : 10);
        params.add(Math.max(offset, 0));

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return tasks;
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                bindParams(ps, params);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        tasks.add(mapTask(rs));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return tasks;
    }

    // 9. Count Filtered Tasks (For Pagination)
    public int getTaskCountFiltered(
            int userId,
            String search,
            String status,
            String priority,
            String category,
            String dueDate,
            boolean overdueOnly) {

        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM tasks WHERE user_id = ? ");
        List<Object> params = new ArrayList<>();
        params.add(userId);

        appendFilters(sql, params, search, status, priority, category, dueDate, overdueOnly);

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return 0;
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                bindParams(ps, params);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 10. Get Tasks By Month (For Calendar)
    public List<Task> getTasksByMonth(int userId, int year, int month) {
        List<Task> list = new ArrayList<>();
        String sql = "SELECT * FROM tasks "
                   + "WHERE user_id = ? AND YEAR(due_date) = ? AND MONTH(due_date) = ? "
                   + "ORDER BY due_date ASC, priority DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return list;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setInt(2, year);
                ps.setInt(3, month);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(mapTask(rs));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 11. Get Upcoming Deadlines (For Calendar & Dashboard)
    public List<Task> getUpcomingDeadlines(int userId, int limit) {
        List<Task> list = new ArrayList<>();
        String sql = "SELECT * FROM tasks WHERE user_id = ? AND due_date >= CURDATE() AND status != 'COMPLETED' "
                   + "ORDER BY due_date ASC LIMIT ?";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return list;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setInt(2, limit > 0 ? limit : 5);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(mapTask(rs));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 11. Helper to append dynamic filter conditions safely
    private void appendFilters(StringBuilder sql, List<Object> params,
                               String search, String status, String priority,
                               String category, String dueDate, boolean overdueOnly) {

        if (search != null && !search.trim().isEmpty()) {
            sql.append(" AND (LOWER(task_name) LIKE ? OR LOWER(description) LIKE ?) ");
            String term = "%" + search.trim().toLowerCase() + "%";
            params.add(term);
            params.add(term);
        }

        if (status != null && !status.trim().isEmpty() && !"ALL".equalsIgnoreCase(status.trim())) {
            sql.append(" AND status = ? ");
            params.add(status.trim());
        }

        if (priority != null && !priority.trim().isEmpty() && !"ALL".equalsIgnoreCase(priority.trim())) {
            sql.append(" AND priority = ? ");
            params.add(priority.trim());
        }

        if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category.trim())) {
            sql.append(" AND category = ? ");
            params.add(category.trim());
        }

        if (dueDate != null && !dueDate.trim().isEmpty()) {
            sql.append(" AND due_date = ? ");
            params.add(Date.valueOf(dueDate.trim()));
        }

        if (overdueOnly) {
            sql.append(" AND due_date < CURDATE() AND status != 'COMPLETED' ");
        }
    }

    // 12. Helper to bind parameters dynamically
    private void bindParams(PreparedStatement ps, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            Object p = params.get(i);
            if (p instanceof Integer) {
                ps.setInt(i + 1, (Integer) p);
            } else if (p instanceof String) {
                ps.setString(i + 1, (String) p);
            } else if (p instanceof Date) {
                ps.setDate(i + 1, (Date) p);
            } else {
                ps.setObject(i + 1, p);
            }
        }
    }

    // 13. Map ResultSet to Task Model
    private Task mapTask(ResultSet rs) throws SQLException {
        Task task = new Task();
        task.setTaskId(rs.getInt("task_id"));
        task.setTaskName(rs.getString("task_name"));
        task.setDescription(rs.getString("description"));
        task.setStatus(rs.getString("status"));
        task.setCreatedDate(rs.getTimestamp("created_date"));
        task.setDueDate(rs.getDate("due_date"));
        task.setUserId(rs.getInt("user_id"));
        task.setPriority(rs.getString("priority"));
        task.setCategory(rs.getString("category"));
        return task;
    }
}
