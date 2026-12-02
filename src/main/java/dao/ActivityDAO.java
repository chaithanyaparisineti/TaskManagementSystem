package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.TaskActivity;
import util.DBConnection;

public class ActivityDAO {

    // 1. Log activity with new connection
    public boolean logActivity(int taskId, int userId, String action, String details) {
        String sql = "INSERT INTO task_activity (task_id, user_id, action, details) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, taskId);
                ps.setInt(2, userId);
                ps.setString(3, action);
                ps.setString(4, details);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 2. Log activity within an existing transaction Connection
    public boolean logActivity(Connection con, int taskId, int userId, String action, String details) throws SQLException {
        String sql = "INSERT INTO task_activity (task_id, user_id, action, details) VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            ps.setInt(2, userId);
            ps.setString(3, action);
            ps.setString(4, details);
            return ps.executeUpdate() > 0;
        }
    }

    // 3. Get all activities for a user (ordered newest first)
    public List<TaskActivity> getActivitiesByUserId(int userId) {
        return getActivitiesByUserId(userId, 100);
    }

    // 4. Get activities for a user with limit
    public List<TaskActivity> getActivitiesByUserId(int userId, int limit) {
        List<TaskActivity> list = new ArrayList<>();
        // Left join with tasks to get current task_name if available; otherwise display details
        String sql = "SELECT a.activity_id, a.task_id, a.user_id, a.action, a.details, a.activity_date, t.task_name "
                   + "FROM task_activity a "
                   + "LEFT JOIN tasks t ON a.task_id = t.task_id "
                   + "WHERE a.user_id = ? "
                   + "ORDER BY a.activity_date DESC "
                   + "LIMIT ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return list;
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setInt(2, limit > 0 ? limit : 100);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        TaskActivity act = new TaskActivity();
                        act.setActivityId(rs.getInt("activity_id"));
                        act.setTaskId(rs.getInt("task_id"));
                        act.setUserId(rs.getInt("user_id"));
                        act.setAction(rs.getString("action"));
                        act.setDetails(rs.getString("details"));
                        act.setActivityDate(rs.getTimestamp("activity_date"));
                        act.setTaskName(rs.getString("task_name"));
                        list.add(act);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
