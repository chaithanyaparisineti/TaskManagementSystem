package model;

public class User {
//variables
	private int userId;
	private String username;
	private String email;
	private String password;
	
	//Default Constructor
	public User() {
		
	}
	//parameterized constructor
	public User(int userId,String username,String email,String password) {
		this.userId=userId;
		this.username=username;
		this.email=email;
		this.password=password;
	}
	//Getter and Setter for UserId
	public int getUserId() {
		return userId;
	}
	public void setUserId(int userId) {
		this.userId = userId;
	}
	//Getter and Setter for UserName
	public String getUsername() {
		return username;
	}
	public void setUsername(String username) {
		this.username = username;
	}
	//Getter and Setter for Email
	public String getEmail() {
		return email;
	}
	public void setEmail(String email) {
		this.email = email;
	}
	//Getter and Setter for Password
	public String getPassword() {
		return password;
	}
	public void setPassword(String password) {
		this.password = password;
	}
}
