package util;

import java.sql.Connection;

public class TestDBConnection {
	public static void main(String[]args) {
		Connection con=DBConnection.getConnection();
		if(con!=null) {
			System.out.println("JDBC Connection Test Passed!");
			try {
				con.close();
				System.out.println("Connection Closed Successfully!");
			}catch(Exception e) {
				e.printStackTrace();
			}
		}else {
			System.out.println("JDBC Connection Test Failed!");
		}
	}

}
