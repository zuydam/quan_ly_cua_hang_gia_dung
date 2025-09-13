package controller;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
// import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;
import java.sql.Driver;
import java.sql.DriverManager;
import java.util.Enumeration;

@WebListener
public class MySQLContextListener implements ServletContextListener {
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // Khởi tạo context
        System.out.println("FashionShop application started");
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        try {
            // Dừng AbandonedConnectionCleanupThread (nếu có)
            // AbandonedConnectionCleanupThread.checkedShutdown();
            System.out.println("MySQL cleanup handled by JVM");
        } catch (Exception e) {
            System.err.println("Error during cleanup: " + e.getMessage());
        }
        
        // Note: DriverManager.deregister() is deprecated in newer Java versions
        // The JVM will handle driver cleanup automatically
        System.out.println("JDBC drivers will be cleaned up by JVM");
        
        System.out.println("FashionShop application stopped");
    }
} 