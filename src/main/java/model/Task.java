
package model;

import java.sql.Date;
import java.sql.Timestamp;

public class Task {
    // Variables
    private int taskId;
    private String taskName;
    private String description;
    private String status;
    private Timestamp createdDate;
    private Date dueDate;
    private int userId;
    private String priority;
    private String category;


    // Default Constructor
    public Task() {

    }

    // Parameterized Constructor
    public Task(int taskId, String taskName, String description, String status, Timestamp createdDate, Date dueDate,
			int userId, String priority, String category) {
		super();
		this.taskId = taskId;
		this.taskName = taskName;
		this.description = description;
		this.status = status;
		this.createdDate = createdDate;
		this.dueDate = dueDate;
		this.userId = userId;
		this.priority = priority;
		this.category = category;
	}

	// Getter and Setter for taskId
    public int getTaskId() {
        return taskId;
    }

    public void setTaskId(int taskId) {
        this.taskId = taskId;
    }

    // Getter and Setter for taskName
    public String getTaskName() {
        return taskName;
    }

    public void setTaskName(String taskName) {
        this.taskName = taskName;
    }

    // Getter and Setter for description
    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    // Getter and Setter for status
    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    // Getter and Setter for createdDate
    public Timestamp getCreatedDate() {
        return createdDate;
    }

    public void setCreatedDate(Timestamp createdDate) {
        this.createdDate = createdDate;
    }

    // Getter and Setter for dueDate
    public Date getDueDate() {
        return dueDate;
    }

    public void setDueDate(Date dueDate) {
        this.dueDate = dueDate;
    }

    // Getter and Setter for userId
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }
 // Getter and Setter for priority
    public String getPriority() {
    return priority;
    }

    public void setPriority(String priority) {
    this.priority = priority;
    }
 // Getter and Setter for category
    public String getCategory() {
    return category;
    }

    public void setCategory(String category) {
    this.category = category;
    }


}
