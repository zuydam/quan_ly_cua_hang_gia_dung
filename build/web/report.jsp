<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.google.gson.Gson" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Báo cáo quản lý bán hàng</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Bootstrap CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .chart-container {
            width: 100%;
            max-width: 600px;
            margin: auto;
        }
        .summary-card {
            text-align: center;
            padding: 20px;
            font-size: 1.2rem;
        }
    </style>
</head>
<body>
<div class="container mt-4">
    <h2 class="text-center">Báo cáo quản lý bán hàng</h2>

    <!-- Bộ lọc theo ngày -->
    <form method="get" action="ReportServlet" class="row g-3 mb-4">
        <div class="col-md-5">
            <label for="startDate" class="form-label">Từ ngày:</label>
            <input type="date" id="startDate" name="startDate" class="form-control">
        </div>
        <div class="col-md-5">
            <label for="endDate" class="form-label">Đến ngày:</label>
            <input type="date" id="endDate" name="endDate" class="form-control">
        </div>
        <div class="col-md-2 align-self-end">
            <button type="submit" class="btn btn-primary w-100">Lọc</button>
        </div>
    </form>

    <!-- Tổng số sản phẩm & Tổng số tồn kho -->
    <div class="row">
        <div class="col-md-4">
            <div class="card summary-card">
                <h5>Tổng số lượng sản phẩm</h5>
                <p class="fw-bold fs-3"><%= request.getAttribute("totalProducts") %></p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card summary-card">
                <h5>Tổng số lượng sản phẩm trong kho</h5>
                <p class="fw-bold fs-3"><%= request.getAttribute("totalStock") %></p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card summary-card">
                <h5>Tổng doanh thu</h5>
                <p class="fw-bold fs-3 text-success">
                    <% 
                    Double totalRevenue = (Double) request.getAttribute("totalRevenue");
                    if (totalRevenue != null && totalRevenue > 0) {
                        out.print(String.format("%,.0f ₫", totalRevenue));
                    } else {
                        out.print("0 ₫");
                    }
                    %>
                </p>
            </div>
        </div>
    </div>

    <!-- Biểu đồ doanh thu theo tháng & năm -->
    <div class="row mt-4">
        <div class="col-md-6">
            <h5 class="text-center">Doanh thu theo tháng</h5>
            <div class="chart-container" data-chart="revenueMonthChart">
                <% if (request.getAttribute("hasOrderData") != null && (Boolean) request.getAttribute("hasOrderData")) { %>
                    <canvas id="revenueMonthChart"></canvas>
                <% } else { %>
                    <div class="text-center text-muted py-5">
                        <i class="bi bi-graph-down fs-1"></i>
                        <p class="mt-2">Chưa có dữ liệu doanh thu theo tháng</p>
                        <small>Vui lòng tạo đơn hàng để xem báo cáo doanh thu</small>
                    </div>
                <% } %>
            </div>
        </div>
        <div class="col-md-6">
            <h5 class="text-center">Doanh thu theo năm</h5>
            <div class="chart-container" data-chart="revenueYearChart">
                <% if (request.getAttribute("hasOrderData") != null && (Boolean) request.getAttribute("hasOrderData")) { %>
                    <canvas id="revenueYearChart"></canvas>
                <% } else { %>
                    <div class="text-center text-muted py-5">
                        <i class="bi bi-graph-down fs-1"></i>
                        <p class="mt-2">Chưa có dữ liệu doanh thu theo năm</p>
                        <small>Vui lòng tạo đơn hàng để xem báo cáo doanh thu</small>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Biểu đồ đơn hàng & top sản phẩm -->
    <div class="row mt-4">
        <div class="col-md-6">
            <h5 class="text-center">Số lượng đơn hàng theo trạng thái</h5>
            <div class="chart-container" data-chart="ordersStatusChart">
                <canvas id="ordersStatusChart"></canvas>
            </div>
        </div>
        <div class="col-md-6">
            <h5 class="text-center">Top sản phẩm bán chạy nhất</h5>
            <div class="chart-container" data-chart="topProductsChart">
                <canvas id="topProductsChart"></canvas>
            </div>
        </div>
    </div>

    <!-- Biểu đồ người dùng theo vai trò -->
    <div class="row mt-4">
        <div class="col-md-6 offset-md-3">
            <h5 class="text-center">Tổng số lượng người dùng theo vai trò</h5>
            <div class="chart-container" data-chart="usersRoleChart">
                <canvas id="usersRoleChart"></canvas>
            </div>
        </div>
    </div>
</div>

<script>
// Hàm khởi tạo các biểu đồ
function initCharts() {
    // Biểu đồ doanh thu theo tháng
    const revenueByMonth = <%= new Gson().toJson(request.getAttribute("revenueByMonth")) %>;
    const hasOrderData = <%= request.getAttribute("hasOrderData") != null ? (Boolean) request.getAttribute("hasOrderData") : false %>;
    
    if (hasOrderData && revenueByMonth && revenueByMonth.length > 0) {
        const monthLabels = revenueByMonth.map(item => 'Tháng ' + item.month);
        const revenueMonthData = revenueByMonth.map(item => item.revenue);
        new Chart(document.getElementById('revenueMonthChart').getContext('2d'), {
            type: 'bar',
            data: {
                labels: monthLabels,
                datasets: [{
                    label: 'Doanh thu',
                    data: revenueMonthData,
                    backgroundColor: 'rgba(75, 192, 192, 0.6)'
                }]
            },
            options: { responsive: true, scales: { y: { beginAtZero: true } } }
        });
    }

    // Biểu đồ doanh thu theo năm
    const revenueByYear = <%= new Gson().toJson(request.getAttribute("revenueByYear")) %>;
    if (hasOrderData && revenueByYear && revenueByYear.length > 0) {
        const yearLabels = revenueByYear.map(item => 'Năm ' + item.year);
        const revenueYearData = revenueByYear.map(item => item.revenue);
        new Chart(document.getElementById('revenueYearChart').getContext('2d'), {
            type: 'line',
            data: {
                labels: yearLabels,
                datasets: [{
                    label: 'Doanh thu',
                    data: revenueYearData,
                    borderColor: 'rgba(153, 102, 255, 1)',
                    backgroundColor: 'rgba(153, 102, 255, 0.2)',
                    fill: true
                }]
            },
            options: { responsive: true, scales: { y: { beginAtZero: true } } }
        });
    }

    // Biểu đồ số đơn hàng theo trạng thái
    const ordersByStatus = <%= new Gson().toJson(request.getAttribute("ordersByStatus")) %>;
    const statusLabels = ordersByStatus.map(item => item.status);
    const ordersCount = ordersByStatus.map(item => item.count);
    new Chart(document.getElementById('ordersStatusChart').getContext('2d'), {
        type: 'pie',
        data: {
            labels: statusLabels,
            datasets: [{
                label: 'Số đơn hàng',
                data: ordersCount,
                backgroundColor: [
                    'rgba(255, 99, 132, 0.6)',
                    'rgba(54, 162, 235, 0.6)',
                    'rgba(255, 206, 86, 0.6)'
                ]
            }]
        },
        options: { responsive: true }
    });

    // Biểu đồ top sản phẩm bán chạy
    const topProducts = <%= new Gson().toJson(request.getAttribute("topProducts")) %>;
    const productLabels = topProducts.map(item => item.name);
    const productSold = topProducts.map(item => item.totalSold);
    new Chart(document.getElementById('topProductsChart').getContext('2d'), {
        type: 'bar',
        data: {
            labels: productLabels,
            datasets: [{
                label: 'Số lượng bán',
                data: productSold,
                backgroundColor: 'rgba(255, 159, 64, 0.6)'
            }]
        },
        options: { indexAxis: 'y', responsive: true, scales: { x: { beginAtZero: true } } }
    });

    // Biểu đồ người dùng theo vai trò
    const usersByRole = <%= new Gson().toJson(request.getAttribute("usersByRole")) %>;
    const roleLabels = usersByRole.map(item => item.role);
    const roleCount = usersByRole.map(item => item.count);
    new Chart(document.getElementById('usersRoleChart').getContext('2d'), {
        type: 'pie',
        data: {
            labels: roleLabels,
            datasets: [{
                label: 'Số lượng người dùng',
                data: roleCount,
                backgroundColor: [
                    'rgba(255, 99, 132, 0.6)',
                    'rgba(54, 162, 235, 0.6)',
                    'rgba(255, 206, 86, 0.6)'
                ]
            }]
        },
        options: { responsive: true }
    });
    
}


// Gọi initCharts khi trang được tải
window.onload = initCharts;
</script>
</body>
</html>
