package model;

import java.sql.Timestamp;

public class TaskActivity {

    private int activityId;
    private int taskId;
    private int userId;
    private String action;
    private String details;
    private Timestamp activityDate;
    private String taskName; // Optional display helper

    public TaskActivity() {
    }

    public TaskActivity(int activityId, int taskId, int userId, String action, String details, Timestamp activityDate) {
        this.activityId = activityId;
        this.taskId = taskId;
        this.userId = userId;
        this.action = action;
        this.details = details;
        this.activityDate = activityDate;
    }

    public int getActivityId() {
        return activityId;
    }

    public void setActivityId(int activityId) {
        this.activityId = activityId;
    }

    public int getTaskId() {
        return taskId;
    }

    public void setTaskId(int taskId) {
        this.taskId = taskId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getDetails() {
        return details;
    }

    public void setDetails(String details) {
        this.details = details;
    }

    public Timestamp getActivityDate() {
        return activityDate;
    }

    public void setActivityDate(Timestamp activityDate) {
        this.activityDate = activityDate;
    }

    public String getTaskName() {
        return taskName;
    }

    public void setTaskName(String taskName) {
        this.taskName = taskName;
    }
}
