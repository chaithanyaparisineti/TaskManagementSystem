package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import model.Task;
import util.DBConnection;

public class DashboardDAO {

    // 1. Get task count by status
    public int getTaskCountByStatus(int userId, String status) {
        String sql = "SELECT COUNT(*) FROM tasks WHERE user_id = ? AND status = ?";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return 0;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setString(2, status);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 2. Get total task count
    public int getTotalTaskCount(int userId) {
        String sql = "SELECT COUNT(*) FROM tasks WHERE user_id = ?";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return 0;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 3. Get overdue tasks count
    public int getOverdueTaskCount(int userId) {
        String sql = "SELECT COUNT(*) FROM tasks WHERE user_id = ? AND due_date < CURDATE() AND status != 'COMPLETED'";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return 0;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 4. Status-wise distribution map (guarantees all 3 keys exist)
    public Map<String, Integer> getStatusDistribution(int userId) {
        Map<String, Integer> map = new LinkedHashMap<>();
        map.put("PENDING", 0);
        map.put("IN_PROGRESS", 0);
        map.put("COMPLETED", 0);

        String sql = "SELECT status, COUNT(*) AS cnt FROM tasks WHERE user_id = ? GROUP BY status";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return map;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        String st = rs.getString("status");
                        if (st != null) {
                            map.put(st.toUpperCase(), rs.getInt("cnt"));
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    // 5. Priority-wise distribution map (guarantees all 4 keys exist)
    public Map<String, Integer> getPriorityDistribution(int userId) {
        Map<String, Integer> map = new LinkedHashMap<>();
        map.put("LOW", 0);
        map.put("MEDIUM", 0);
        map.put("HIGH", 0);
        map.put("URGENT", 0);

        String sql = "SELECT priority, COUNT(*) AS cnt FROM tasks WHERE user_id = ? GROUP BY priority";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return map;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        String pr = rs.getString("priority");
                        if (pr != null) {
                            map.put(pr.toUpperCase(), rs.getInt("cnt"));
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    // 6. Category-wise distribution map (guarantees all 5 categories exist)
    public Map<String, Integer> getCategoryDistribution(int userId) {
        Map<String, Integer> map = new LinkedHashMap<>();
        map.put("WORK", 0);
        map.put("PERSONAL", 0);
        map.put("STUDY", 0);
        map.put("SHOPPING", 0);
        map.put("OTHER", 0);

        String sql = "SELECT category, COUNT(*) AS cnt FROM tasks WHERE user_id = ? GROUP BY category";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return map;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        String cat = rs.getString("category");
                        if (cat != null) {
                            map.put(cat.toUpperCase(), rs.getInt("cnt"));
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    // 7. Weekly task completion trend (last 7 days)
    public Map<String, Integer> getWeeklyCompletionTrend(int userId) {
        Map<String, Integer> trend = new LinkedHashMap<>();
        LocalDate today = LocalDate.now();
        // Initialize last 7 days with 0
        for (int i = 6; i >= 0; i--) {
            trend.put(today.minusDays(i).toString(), 0);
        }

        // Query completions from task_activity where action = 'STATUS_CHANGED' and details LIKE '%COMPLETED%'
        // or direct completed tasks
        String sql = "SELECT DATE(activity_date) AS act_date, COUNT(*) AS cnt "
                   + "FROM task_activity "
                   + "WHERE user_id = ? AND action = 'STATUS_CHANGED' AND details LIKE '%COMPLETED%' "
                   + "AND activity_date >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) "
                   + "GROUP BY DATE(activity_date)";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return trend;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        String d = rs.getString("act_date");
                        if (trend.containsKey(d)) {
                            trend.put(d, rs.getInt("cnt"));
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return trend;
    }

    // 8. Recent Tasks (limit 5)
    public List<Task> getRecentTasks(int userId, int limit) {
        List<Task> list = new ArrayList<>();
        String sql = "SELECT * FROM tasks WHERE user_id = ? ORDER BY created_date DESC LIMIT ?";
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

    // 9. Upcoming Deadlines (limit 5)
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

    // 10. Recently Completed Tasks (limit 5)
    public List<Task> getRecentlyCompletedTasks(int userId, int limit) {
        List<Task> list = new ArrayList<>();
        String sql = "SELECT * FROM tasks WHERE user_id = ? AND status = 'COMPLETED' ORDER BY created_date DESC LIMIT ?";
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
