package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
//Mysql database details
	 private static final String URL =
		        "jdbc:mysql://localhost:3306/task_management_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
	 private static final String USERNAME="root";
	 //Replace with your actual Mysql password
	 private static final String PASSWORD="root";
	 //Establish database connection
	 public static Connection getConnection() {
		Connection con=null;
		try {
			//Load Mysql JDBC Driver
			Class.forName("com.mysql.cj.jdbc.Driver");
			//Establish Connection
			con=DriverManager.getConnection(URL,USERNAME,PASSWORD);
			System.out.println("Database Connected Successfully");
		}catch(ClassNotFoundException e) {
			System.out.println("Mysql jdbc Driver Not found");
			e.printStackTrace();
		}catch(SQLException e) {
		    System.out.println("Database Connection Failed !");
		    e.printStackTrace();
		}
		return con;
		 
	 }
}
