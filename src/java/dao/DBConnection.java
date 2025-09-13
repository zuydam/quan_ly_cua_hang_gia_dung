/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    private static final String URL = "jdbc:mysql://localhost:3307/dgd";
    private static final String USER = "root";
    private static final String PASSWORD = "14092004";
    
    // Connection pool settings
    private static final int MAX_CONNECTIONS = 10;
    private static final int CONNECTION_TIMEOUT = 30000; // 30 seconds
    private static final int IDLE_TIMEOUT = 600000; // 10 minutes
    
    // Static initializer to register shutdown hook
    static {
        registerShutdownHook();
    }

    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
            
            // Set connection properties to prevent issues
            conn.setAutoCommit(true);
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            
            return conn;
        } catch (ClassNotFoundException | SQLException e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * Safely close a connection
     */
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                if (!conn.isClosed()) {
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    /**
     * Close multiple resources safely
     */
    public static void closeResources(AutoCloseable... resources) {
        for (AutoCloseable resource : resources) {
            if (resource != null) {
                try {
                    resource.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }
    
    /**
     * Register shutdown hook to clean up MySQL connections
     */
    private static void registerShutdownHook() {
        Runtime.getRuntime().addShutdownHook(new Thread(() -> {
            try {
                // Try to shutdown MySQL cleanup thread if available
                shutdownMySQLCleanup();
            } catch (Exception e) {
                System.err.println("Error during database cleanup: " + e.getMessage());
            }
        }));
        System.out.println("Database shutdown hook registered");
    }
    
    /**
     * Shutdown MySQL cleanup thread safely
     */
    private static void shutdownMySQLCleanup() {
        try {
            // Use reflection to avoid direct dependency
            Class<?> cleanupClass = Class.forName("com.mysql.cj.jdbc.AbandonedConnectionCleanupThread");
            java.lang.reflect.Method shutdownMethod = cleanupClass.getMethod("checkedShutdown");
            shutdownMethod.invoke(null);
            System.out.println("MySQL AbandonedConnectionCleanupThread shutdown successfully");
        } catch (ClassNotFoundException e) {
            // MySQL driver not available, ignore
            System.out.println("MySQL driver not found, skipping cleanup");
        } catch (Exception e) {
            System.err.println("Error shutting down MySQL cleanup thread: " + e.getMessage());
        }
    }
}



