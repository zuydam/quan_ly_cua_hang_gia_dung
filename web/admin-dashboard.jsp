<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>

<%
    // Lấy dữ liệu từ request
    Map<String, Object> dashboardSummary = (Map<String, Object>) request.getAttribute("dashboardSummary");
    List<Map<String, Object>> revenueByMonth = (List<Map<String, Object>>) request.getAttribute("revenueByMonth");
    List<Map<String, Object>> revenueByYear = (List<Map<String, Object>>) request.getAttribute("revenueByYear");
    List<Map<String, Object>> ordersByStatus = (List<Map<String, Object>>) request.getAttribute("ordersByStatus");
    List<Map<String, Object>> topProducts = (List<Map<String, Object>>) request.getAttribute("topProducts");
    List<Map<String, Object>> usersByRole = (List<Map<String, Object>>) request.getAttribute("usersByRole");
    List<Map<String, Object>> revenueByCategory = (List<Map<String, Object>>) request.getAttribute("revenueByCategory");
    List<Map<String, Object>> revenueByBrand = (List<Map<String, Object>>) request.getAttribute("revenueByBrand");
    Map<String, Object> chatStatistics = (Map<String, Object>) request.getAttribute("chatStatistics");
    Boolean hasOrderData = (Boolean) request.getAttribute("hasOrderData");
    
    // Helper function để format tiền tệ
    NumberFormat formatter = NumberFormat.getCurrencyInstance(new Locale("vi", "VN"));
    
    // Default values nếu không có dữ liệu
    if (dashboardSummary == null) {
        dashboardSummary = new HashMap<>();
        dashboardSummary.put("totalOrders", 0);
        dashboardSummary.put("completedOrders", 0);
        dashboardSummary.put("totalRevenue", 0.0);
        dashboardSummary.put("avgOrderValue", 0.0);
        dashboardSummary.put("totalProducts", 0);
        dashboardSummary.put("totalStock", 0);
        dashboardSummary.put("totalUsers", 0);
        dashboardSummary.put("newUsers", 0);
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Bảng điều khiển & Báo cáo - DK Store</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .dashboard-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        .dashboard-card.success {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
        .dashboard-card.warning {
            background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
        }
        .dashboard-card.info {
            background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
            color: #333;
        }
        .stat-number {
            font-size: 2.5rem;
            font-weight: bold;
            margin-bottom: 5px;
        }
        .stat-label {
            font-size: 0.9rem;
            opacity: 0.9;
        }
        .chart-container {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .no-data {
            text-align: center;
            padding: 40px;
            color: #666;
        }
        .no-data i {
            font-size: 3rem;
            margin-bottom: 15px;
            opacity: 0.5;
        }
    </style>
</head>
<body class="bg-light">
    <div class="container-fluid py-4">
        <!-- Header -->
        <div class="row mb-4">
            <div class="col-12">
                <h1 class="h3 mb-0">
                    <i class="bi bi-graph-up text-primary"></i>
                    Bảng điều khiển & Báo cáo
                </h1>
                <p class="text-muted">Tổng quan hoạt động kinh doanh</p>
            </div>
        </div>

        <!-- Filter -->
        <div class="row mb-4">
            <div class="col-12">
                <div class="card">
                    <div class="card-body">
                        <form method="get" action="ReportServlet" class="row g-3">
                            <div class="col-md-4">
                                <label for="startDate" class="form-label">Từ ngày:</label>
                                <input type="date" id="startDate" name="startDate" class="form-control" 
                                       value="<%= request.getParameter("startDate") != null ? request.getParameter("startDate") : "2025-01-01" %>">
                            </div>
                            <div class="col-md-4">
                                <label for="endDate" class="form-label">Đến ngày:</label>
                                <input type="date" id="endDate" name="endDate" class="form-control"
                                       value="<%= request.getParameter("endDate") != null ? request.getParameter("endDate") : "2025-12-31" %>">
                            </div>
                            <div class="col-md-4 d-flex align-items-end">
                                <button type="submit" class="btn btn-primary">
                                    <i class="bi bi-funnel"></i> Lọc
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <!-- Summary Cards -->
        <div class="row mb-4">
            <div class="col-md-3">
                <div class="dashboard-card">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="stat-number"><%= dashboardSummary.get("totalOrders") %></div>
                            <div class="stat-label">Tổng đơn hàng</div>
                        </div>
                        <i class="bi bi-cart-check fs-1"></i>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="dashboard-card success">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="stat-number"><%= formatter.format(dashboardSummary.get("totalRevenue")) %></div>
                            <div class="stat-label">Tổng doanh thu</div>
                        </div>
                        <i class="bi bi-currency-dollar fs-1"></i>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="dashboard-card warning">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="stat-number"><%= dashboardSummary.get("totalProducts") %></div>
                            <div class="stat-label">Tổng sản phẩm</div>
                        </div>
                        <i class="bi bi-box fs-1"></i>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="dashboard-card info">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="stat-number"><%= dashboardSummary.get("totalUsers") %></div>
                            <div class="stat-label">Tổng người dùng</div>
                        </div>
                        <i class="bi bi-people fs-1"></i>
                    </div>
                </div>
            </div>
        </div>

        <!-- Charts Row 1 -->
        <div class="row mb-4">
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-graph-up text-primary"></i>
                        Doanh thu theo tháng
                    </h5>
                    <% if (hasOrderData != null && hasOrderData && revenueByMonth != null && !revenueByMonth.isEmpty()) { %>
                        <canvas id="revenueMonthChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-graph-down"></i>
                            <p>Chưa có dữ liệu doanh thu theo tháng</p>
                            <small>Vui lòng tạo đơn hàng để xem báo cáo</small>
                        </div>
                    <% } %>
                </div>
            </div>
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-graph-up text-success"></i>
                        Doanh thu theo năm
                    </h5>
                    <% if (hasOrderData != null && hasOrderData && revenueByYear != null && !revenueByYear.isEmpty()) { %>
                        <canvas id="revenueYearChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-graph-down"></i>
                            <p>Chưa có dữ liệu doanh thu theo năm</p>
                            <small>Vui lòng tạo đơn hàng để xem báo cáo</small>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- Charts Row 2 -->
        <div class="row mb-4">
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-pie-chart text-warning"></i>
                        Trạng thái đơn hàng
                    </h5>
                    <% if (ordersByStatus != null && !ordersByStatus.isEmpty()) { %>
                        <canvas id="ordersStatusChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-pie-chart"></i>
                            <p>Chưa có dữ liệu trạng thái đơn hàng</p>
                        </div>
                    <% } %>
                </div>
            </div>
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-bar-chart text-info"></i>
                        Top sản phẩm bán chạy
                    </h5>
                    <% if (topProducts != null && !topProducts.isEmpty()) { %>
                        <canvas id="topProductsChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-bar-chart"></i>
                            <p>Chưa có dữ liệu sản phẩm bán chạy</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- Charts Row 3 -->
        <div class="row mb-4">
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-tags text-primary"></i>
                        Doanh thu theo danh mục
                    </h5>
                    <% if (revenueByCategory != null && !revenueByCategory.isEmpty()) { %>
                        <canvas id="revenueCategoryChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-tags"></i>
                            <p>Chưa có dữ liệu doanh thu theo danh mục</p>
                        </div>
                    <% } %>
                </div>
            </div>
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-award text-success"></i>
                        Doanh thu theo thương hiệu
                    </h5>
                    <% if (revenueByBrand != null && !revenueByBrand.isEmpty()) { %>
                        <canvas id="revenueBrandChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-award"></i>
                            <p>Chưa có dữ liệu doanh thu theo thương hiệu</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- Additional Statistics -->
        <div class="row mb-4">
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-people text-info"></i>
                        Phân loại người dùng
                    </h5>
                    <% if (usersByRole != null && !usersByRole.isEmpty()) { %>
                        <canvas id="usersRoleChart" height="300"></canvas>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-people"></i>
                            <p>Chưa có dữ liệu người dùng</p>
                        </div>
                    <% } %>
                </div>
            </div>
            <div class="col-md-6">
                <div class="chart-container">
                    <h5 class="mb-3">
                        <i class="bi bi-chat-dots text-warning"></i>
                        Thống kê hỗ trợ chat
                    </h5>
                    <% if (chatStatistics != null && !chatStatistics.isEmpty()) { %>
                        <div class="row text-center">
                            <div class="col-6">
                                <div class="border-end">
                                    <h4 class="text-primary"><%= chatStatistics.get("totalRooms") %></h4>
                                    <small>Tổng phòng chat</small>
                                </div>
                            </div>
                            <div class="col-6">
                                <h4 class="text-success"><%= chatStatistics.get("activeRooms") %></h4>
                                <small>Đang hoạt động</small>
                            </div>
                        </div>
                        <div class="row text-center mt-3">
                            <div class="col-6">
                                <h4 class="text-warning"><%= chatStatistics.get("waitingRooms") %></h4>
                                <small>Đang chờ</small>
                            </div>
                            <div class="col-6">
                                <h4 class="text-secondary"><%= chatStatistics.get("closedRooms") %></h4>
                                <small>Đã đóng</small>
                            </div>
                        </div>
                    <% } else { %>
                        <div class="no-data">
                            <i class="bi bi-chat-dots"></i>
                            <p>Chưa có dữ liệu chat</p>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Khởi tạo các biểu đồ
        document.addEventListener('DOMContentLoaded', function() {
            <% if (hasOrderData != null && hasOrderData && revenueByMonth != null && !revenueByMonth.isEmpty()) { %>
                // Biểu đồ doanh thu theo tháng
                const revenueByMonth = <%= new Gson().toJson(revenueByMonth) %>;
                const monthLabels = revenueByMonth.map(item => 'Tháng ' + item.month + '/' + item.year);
                const revenueMonthData = revenueByMonth.map(item => item.revenue);
                const orderCountData = revenueByMonth.map(item => item.orderCount);
                
                new Chart(document.getElementById('revenueMonthChart'), {
                    type: 'bar',
                    data: {
                        labels: monthLabels,
                        datasets: [{
                            label: 'Doanh thu (VNĐ)',
                            data: revenueMonthData,
                            backgroundColor: 'rgba(75, 192, 192, 0.6)',
                            borderColor: 'rgba(75, 192, 192, 1)',
                            borderWidth: 1
                        }, {
                            label: 'Số đơn hàng',
                            data: orderCountData,
                            backgroundColor: 'rgba(255, 159, 64, 0.6)',
                            borderColor: 'rgba(255, 159, 64, 1)',
                            borderWidth: 1,
                            yAxisID: 'y1'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        scales: {
                            y: {
                                type: 'linear',
                                display: true,
                                position: 'left',
                                title: {
                                    display: true,
                                    text: 'Doanh thu (VNĐ)'
                                }
                            },
                            y1: {
                                type: 'linear',
                                display: true,
                                position: 'right',
                                title: {
                                    display: true,
                                    text: 'Số đơn hàng'
                                },
                                grid: {
                                    drawOnChartArea: false,
                                },
                            }
                        }
                    }
                });
            <% } %>

            <% if (hasOrderData != null && hasOrderData && revenueByYear != null && !revenueByYear.isEmpty()) { %>
                // Biểu đồ doanh thu theo năm
                const revenueByYear = <%= new Gson().toJson(revenueByYear) %>;
                const yearLabels = revenueByYear.map(item => 'Năm ' + item.year);
                const revenueYearData = revenueByYear.map(item => item.revenue);
                
                new Chart(document.getElementById('revenueYearChart'), {
                    type: 'line',
                    data: {
                        labels: yearLabels,
                        datasets: [{
                            label: 'Doanh thu (VNĐ)',
                            data: revenueYearData,
                            borderColor: 'rgba(153, 102, 255, 1)',
                            backgroundColor: 'rgba(153, 102, 255, 0.2)',
                            fill: true,
                            tension: 0.3
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        scales: {
                            y: {
                                beginAtZero: true
                            }
                        }
                    }
                });
            <% } %>

            <% if (ordersByStatus != null && !ordersByStatus.isEmpty()) { %>
                // Biểu đồ trạng thái đơn hàng
                const ordersByStatus = <%= new Gson().toJson(ordersByStatus) %>;
                const statusLabels = ordersByStatus.map(item => item.status);
                const statusCount = ordersByStatus.map(item => item.count);
                
                new Chart(document.getElementById('ordersStatusChart'), {
                    type: 'doughnut',
                    data: {
                        labels: statusLabels,
                        datasets: [{
                            data: statusCount,
                            backgroundColor: [
                                'rgba(255, 99, 132, 0.8)',
                                'rgba(54, 162, 235, 0.8)',
                                'rgba(255, 206, 86, 0.8)',
                                'rgba(75, 192, 192, 0.8)',
                                'rgba(153, 102, 255, 0.8)'
                            ]
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'bottom'
                            }
                        }
                    }
                });
            <% } %>

            <% if (topProducts != null && !topProducts.isEmpty()) { %>
                // Biểu đồ top sản phẩm
                const topProducts = <%= new Gson().toJson(topProducts) %>;
                const productLabels = topProducts.map(item => item.name);
                const productSold = topProducts.map(item => item.totalSold);
                
                new Chart(document.getElementById('topProductsChart'), {
                    type: 'bar',
                    data: {
                        labels: productLabels,
                        datasets: [{
                            label: 'Số lượng bán',
                            data: productSold,
                            backgroundColor: 'rgba(255, 159, 64, 0.8)',
                            borderColor: 'rgba(255, 159, 64, 1)',
                            borderWidth: 1
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        indexAxis: 'y',
                        scales: {
                            x: {
                                beginAtZero: true
                            }
                        }
                    }
                });
            <% } %>

            <% if (revenueByCategory != null && !revenueByCategory.isEmpty()) { %>
                // Biểu đồ doanh thu theo danh mục
                const revenueByCategory = <%= new Gson().toJson(revenueByCategory) %>;
                const categoryLabels = revenueByCategory.map(item => item.categoryName);
                const categoryRevenue = revenueByCategory.map(item => item.totalRevenue);
                
                new Chart(document.getElementById('revenueCategoryChart'), {
                    type: 'bar',
                    data: {
                        labels: categoryLabels,
                        datasets: [{
                            label: 'Doanh thu (VNĐ)',
                            data: categoryRevenue,
                            backgroundColor: 'rgba(75, 192, 192, 0.8)',
                            borderColor: 'rgba(75, 192, 192, 1)',
                            borderWidth: 1
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        scales: {
                            y: {
                                beginAtZero: true
                            }
                        }
                    }
                });
            <% } %>

            <% if (revenueByBrand != null && !revenueByBrand.isEmpty()) { %>
                // Biểu đồ doanh thu theo thương hiệu
                const revenueByBrand = <%= new Gson().toJson(revenueByBrand) %>;
                const brandLabels = revenueByBrand.map(item => item.brandName);
                const brandRevenue = revenueByBrand.map(item => item.totalRevenue);
                
                new Chart(document.getElementById('revenueBrandChart'), {
                    type: 'bar',
                    data: {
                        labels: brandLabels,
                        datasets: [{
                            label: 'Doanh thu (VNĐ)',
                            data: brandRevenue,
                            backgroundColor: 'rgba(153, 102, 255, 0.8)',
                            borderColor: 'rgba(153, 102, 255, 1)',
                            borderWidth: 1
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        scales: {
                            y: {
                                beginAtZero: true
                            }
                        }
                    }
                });
            <% } %>

            <% if (usersByRole != null && !usersByRole.isEmpty()) { %>
                // Biểu đồ người dùng theo vai trò
                const usersByRole = <%= new Gson().toJson(usersByRole) %>;
                const roleLabels = usersByRole.map(item => item.role);
                const roleCount = usersByRole.map(item => item.count);
                
                new Chart(document.getElementById('usersRoleChart'), {
                    type: 'pie',
                    data: {
                        labels: roleLabels,
                        datasets: [{
                            data: roleCount,
                            backgroundColor: [
                                'rgba(255, 99, 132, 0.8)',
                                'rgba(54, 162, 235, 0.8)',
                                'rgba(255, 206, 86, 0.8)'
                            ]
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'bottom'
                            }
                        }
                    }
                });
            <% } %>
        });
    </script>
</body>
</html>
