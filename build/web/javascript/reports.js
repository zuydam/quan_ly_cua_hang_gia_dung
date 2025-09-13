// Function lọc báo cáo theo ngày
function filterReports() {
    const startDate = document.getElementById('startDate').value;
    const endDate = document.getElementById('endDate').value;
    
    if (startDate && endDate) {
        // Hiển thị loading
        const chartContainers = document.querySelectorAll('.chart-container');
        chartContainers.forEach(container => {
            container.innerHTML = '<div class="text-center text-muted py-5"><i class="bi bi-arrow-clockwise fs-1 spinning"></i><p class="mt-2">Đang tải dữ liệu...</p></div>';
        });
        
        // Lấy dữ liệu mới từ server
        loadChartData(startDate, endDate);
    } else {
        alert('Vui lòng chọn khoảng thời gian!');
    }
}

// Function load dữ liệu từ server
function loadChartData(startDate = '2025-01-01', endDate = '2025-12-31') {
    const url = `ReportServlet?format=json&startDate=${startDate}&endDate=${endDate}`;
    
    console.log('Loading chart data from:', url);
    
    fetch(url)
        .then(response => {
            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }
            return response.json();
        })
        .then(data => {
            console.log('Received data:', data);
            
            // Cập nhật thống kê tổng quan
            updateStatistics(data);
            
            // Khởi tạo lại tất cả biểu đồ với dữ liệu thật
            initializeCharts(
                data.revenueByMonth || [],
                data.revenueByYear || [],
                data.ordersByStatus || [],
                data.topProducts || [],
                data.usersByRole || []
            );
        })
        .catch(error => {
            console.error('Error loading chart data:', error);
            // Hiển thị thông báo lỗi chi tiết hơn
            const chartContainers = document.querySelectorAll('.chart-container');
            chartContainers.forEach(container => {
                container.innerHTML = `
                    <div class="text-center text-muted py-5">
                        <i class="bi bi-exclamation-triangle fs-1 text-warning"></i>
                        <p class="mt-2">Không thể tải dữ liệu từ server</p>
                        <small class="text-muted">Lỗi: ${error.message}</small>
                        <br><small class="text-muted">Vui lòng kiểm tra kết nối và thử lại</small>
                    </div>
                `;
            });
        });
}

// Function cập nhật thống kê tổng quan
function updateStatistics(data) {
    // Cập nhật tổng sản phẩm
    const totalProductsElement = document.getElementById('totalProducts');
    if (totalProductsElement) {
        totalProductsElement.textContent = data.totalProducts || 0;
    }
    
    // Cập nhật tổng tồn kho
    const totalStockElement = document.getElementById('totalStock');
    if (totalStockElement) {
        totalStockElement.textContent = data.totalStock || 0;
    }
    
    // Tính tổng đơn hàng từ ordersByStatus
    const totalOrders = (data.ordersByStatus || []).reduce((sum, item) => sum + (item.count || 0), 0);
    const newOrdersElement = document.getElementById('newOrders');
    if (newOrdersElement) {
        newOrdersElement.textContent = totalOrders;
    }
    
    // Cập nhật tổng số đơn hàng trong thống kê chi tiết
    const totalOrdersElement = document.getElementById('totalOrders');
    if (totalOrdersElement) {
        totalOrdersElement.textContent = totalOrders;
    }
    
    // Tính tổng doanh thu từ revenueByMonth
    const totalRevenue = (data.revenueByMonth || []).reduce((sum, item) => sum + (item.revenue || 0), 0);
    const totalRevenueElement = document.getElementById('totalRevenue');
    if (totalRevenueElement) {
        totalRevenueElement.textContent = totalRevenue.toLocaleString('vi-VN') + ' ₫';
    }
    
    // Tính giá trị đơn hàng trung bình
    const avgOrderValueElement = document.getElementById('avgOrderValue');
    if (avgOrderValueElement && totalOrders > 0) {
        const avgOrderValue = totalRevenue / totalOrders;
        avgOrderValueElement.textContent = avgOrderValue.toLocaleString('vi-VN') + ' ₫';
    } else if (avgOrderValueElement) {
        avgOrderValueElement.textContent = '0 ₫';
    }
    
    // Tính doanh thu tháng hiện tại từ revenueByMonth
    const currentMonth = new Date().getMonth() + 1;
    const currentMonthRevenue = (data.revenueByMonth || []).find(item => item.month === currentMonth);
    const monthlyRevenueElement = document.getElementById('monthlyRevenue');
    if (monthlyRevenueElement) {
        if (currentMonthRevenue) {
            const revenue = currentMonthRevenue.revenue;
            monthlyRevenueElement.textContent = revenue.toLocaleString('vi-VN') + ' ₫';
        } else {
            monthlyRevenueElement.textContent = '0 ₫';
        }
    }
    
    // Cập nhật sản phẩm bán chạy nhất
    const topProductElement = document.getElementById('topProductName');
    if (topProductElement && data.topProducts && data.topProducts.length > 0) {
        const topProduct = data.topProducts[0];
        // Cắt tên sản phẩm nếu quá dài
        const productName = topProduct.name.length > 15 ? 
            topProduct.name.substring(0, 15) + '...' : topProduct.name;
        topProductElement.textContent = productName;
    } else if (topProductElement) {
        topProductElement.textContent = '-';
    }
    
    // Tính tỷ lệ giao hàng thành công
    const deliveryRateElement = document.getElementById('deliveryRate');
    if (deliveryRateElement && data.ordersByStatus && data.ordersByStatus.length > 0) {
        const deliveredOrders = data.ordersByStatus.find(item => 
            item.status && item.status.toLowerCase().includes('giao'))?.count || 0;
        const deliveryRate = totalOrders > 0 ? Math.round((deliveredOrders / totalOrders) * 100) : 0;
        deliveryRateElement.textContent = deliveryRate + '%';
    }
    
    // Tính tăng trưởng so với tháng trước
    const growthRateElement = document.getElementById('growthRate');
    if (growthRateElement && data.revenueByMonth && data.revenueByMonth.length > 1) {
        const currentMonth = new Date().getMonth() + 1;
        const previousMonth = currentMonth === 1 ? 12 : currentMonth - 1;
        
        const currentRevenue = data.revenueByMonth.find(item => item.month === currentMonth)?.revenue || 0;
        const previousRevenue = data.revenueByMonth.find(item => item.month === previousMonth)?.revenue || 0;
        
        if (previousRevenue > 0) {
            const growthRate = Math.round(((currentRevenue - previousRevenue) / previousRevenue) * 100);
            growthRateElement.textContent = growthRate + '%';
            // Thay đổi màu sắc dựa trên tăng trưởng
            if (growthRate > 0) {
                growthRateElement.className = 'text-success mb-1';
            } else if (growthRate < 0) {
                growthRateElement.className = 'text-danger mb-1';
            } else {
                growthRateElement.className = 'text-info mb-1';
            }
        } else {
            growthRateElement.textContent = '0%';
        }
    }
}

// Global variable to store chart instances
let chartInstances = {};

// Function to force destroy ALL charts
function forceDestroyAllCharts() {
    try {
        console.log('Force destroying all charts...');
        
        // Method 1: Destroy our tracked instances
        Object.keys(chartInstances).forEach(chartId => {
            try {
                if (chartInstances[chartId]) {
                    chartInstances[chartId].destroy();
                }
            } catch (e) {
                console.warn('Error destroying tracked chart:', e);
            }
        });
        chartInstances = {};
        
        // Method 2: Try to destroy any chart using Chart.getChart
        const chartIds = ['revenueMonthChart', 'revenueYearChart', 'ordersStatusChart', 'topProductsChart', 'usersRoleChart'];
        chartIds.forEach(chartId => {
            const canvas = document.getElementById(chartId);
            if (canvas && typeof Chart.getChart === 'function') {
                try {
                    const existingChart = Chart.getChart(canvas);
                    if (existingChart) {
                        console.log(`Destroying chart for ${chartId}`);
                        existingChart.destroy();
                    }
                } catch (e) {
                    console.warn(`Error destroying chart for ${chartId}:`, e);
                }
            }
        });
        
        // Method 3: Clear all containers
        chartIds.forEach(chartId => {
            const container = document.querySelector(`[data-chart="${chartId}"]`) || 
                             document.querySelector(`#${chartId}`)?.parentElement ||
                             document.querySelector(`.chart-container[data-chart-id="${chartId}"]`);
            if (container) {
                container.innerHTML = '';
            }
        });
        
        // Method 4: Force clear Chart.js internal instances
        if (typeof Chart.instances !== 'undefined') {
            console.log('Clearing Chart.instances...');
            Object.keys(Chart.instances).forEach(chartId => {
                try {
                    Chart.instances[chartId].destroy();
                } catch (e) {
                    console.warn(`Error destroying Chart.instances[${chartId}]:`, e);
                }
            });
        }
        
        // Method 5: Try Chart.helpers.clear() if available
        if (typeof Chart.helpers !== 'undefined' && Chart.helpers.clear) {
            console.log('Calling Chart.helpers.clear()...');
            try {
                Chart.helpers.clear();
            } catch (e) {
                console.warn('Error calling Chart.helpers.clear():', e);
            }
        }
        
        // Method 6: Force remove all canvas elements with chart IDs
        chartIds.forEach(chartId => {
            const canvas = document.getElementById(chartId);
            if (canvas) {
                try {
                    canvas.remove();
                } catch (e) {
                    console.warn(`Error removing canvas ${chartId}:`, e);
                }
            }
        });
        
        console.log('All charts force destroyed');
        
    } catch (error) {
        console.error('Error in forceDestroyAllCharts:', error);
    }
}

// Function to create chart safely
function createChartSafely(chartId, config) {
    try {
        // Find container
        const container = document.querySelector(`[data-chart="${chartId}"]`) || 
                         document.querySelector(`#${chartId}`)?.parentElement ||
                         document.querySelector(`.chart-container[data-chart-id="${chartId}"]`);
        
        if (!container) {
            console.error(`Container for ${chartId} not found`);
            return null;
        }
        
        // Clear container completely
        container.innerHTML = '';
        
        // Create new canvas
        const canvas = document.createElement('canvas');
        canvas.id = chartId;
        canvas.style.width = '100%';
        canvas.style.height = '100%';
        container.appendChild(canvas);
        
        // Wait a bit to ensure DOM is ready
        setTimeout(() => {
            try {
                // Double check no chart is using this canvas
                if (typeof Chart.getChart === 'function') {
                    const existingChart = Chart.getChart(canvas);
                    if (existingChart) {
                        console.warn(`Chart still exists for ${chartId}, destroying it`);
                        existingChart.destroy();
                    }
                }
                
                // Create chart
                const chart = new Chart(canvas, config);
                chartInstances[chartId] = chart;
                
                console.log(`Chart ${chartId} created successfully`);
            } catch (error) {
                console.error(`Error creating chart ${chartId}:`, error);
                
                // If error is "Canvas is already in use", try to force clear all charts
                if (error.message && error.message.includes('Canvas is already in use')) {
                    console.log('Canvas is already in use error detected, force clearing all charts...');
                    
                    // Force clear all Chart.js instances
                    if (typeof Chart.instances !== 'undefined') {
                        Object.keys(Chart.instances).forEach(id => {
                            try {
                                Chart.instances[id].destroy();
                            } catch (e) {
                                console.warn(`Error destroying Chart.instances[${id}]:`, e);
                            }
                        });
                    }
                    
                    // Try to create chart again
                    try {
                        const chart = new Chart(canvas, config);
                        chartInstances[chartId] = chart;
                        console.log(`Chart ${chartId} created successfully on retry`);
                    } catch (retryError) {
                        console.error(`Chart creation failed on retry for ${chartId}:`, retryError);
                    }
                }
            }
        }, 10);
        
        return true;
        
    } catch (error) {
        console.error(`Error in createChartSafely for ${chartId}:`, error);
        return null;
    }
}

// Function khởi tạo biểu đồ
function initializeCharts(revenueByMonth, revenueByYear, ordersByStatus, topProducts, usersByRole) {
    console.log('Initializing charts with data:', {
        revenueByMonth: revenueByMonth?.length,
        revenueByYear: revenueByYear?.length,
        ordersByStatus: ordersByStatus?.length,
        topProducts: topProducts?.length,
        usersByRole: usersByRole?.length
    });

    // Force destroy ALL existing charts first
    forceDestroyAllCharts();

    // Chart: Doanh thu theo tháng
    if (revenueByMonth && revenueByMonth.length > 0) {
        createChartSafely('revenueMonthChart', {
            type: 'bar',
            data: {
                labels: revenueByMonth.map(item => 'Tháng ' + item.month),
                datasets: [{
                    label: 'Doanh thu (VNĐ)',
                    data: revenueByMonth.map(item => item.revenue),
                    backgroundColor: 'rgba(54, 162, 235, 0.8)',
                    borderColor: 'rgba(54, 162, 235, 1)',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: false
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(value) {
                                return new Intl.NumberFormat('vi-VN').format(value) + 'đ';
                            }
                        }
                    }
                }
            }
        });
    } else {
        const container = document.getElementById('revenueMonthChart')?.parentElement;
        if (container) {
            container.innerHTML = '<div class="text-center text-muted py-5"><i class="bi bi-graph-down fs-1"></i><p class="mt-2">Chưa có dữ liệu doanh thu theo tháng</p></div>';
        }
    }

    // Chart: Doanh thu theo năm
    if (revenueByYear && revenueByYear.length > 0) {
        createChartSafely('revenueYearChart', {
            type: 'line',
            data: {
                labels: revenueByYear.map(item => 'Năm ' + item.year),
                datasets: [{
                    label: 'Doanh thu (VNĐ)',
                    data: revenueByYear.map(item => item.revenue),
                    borderColor: 'rgba(75, 192, 192, 1)',
                    backgroundColor: 'rgba(75, 192, 192, 0.2)',
                    fill: true,
                    tension: 0.3
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: false
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(value) {
                                return new Intl.NumberFormat('vi-VN').format(value) + 'đ';
                            }
                        }
                    }
                }
            }
        });
    } else {
        const container = document.getElementById('revenueYearChart')?.parentElement;
        if (container) {
            container.innerHTML = '<div class="text-center text-muted py-5"><i class="bi bi-graph-up fs-1"></i><p class="mt-2">Chưa có dữ liệu doanh thu theo năm</p></div>';
        }
    }

    // Chart: Trạng thái đơn hàng
    if (ordersByStatus && ordersByStatus.length > 0) {
        createChartSafely('ordersStatusChart', {
            type: 'doughnut',
            data: {
                labels: ordersByStatus.map(item => item.status),
                datasets: [{
                    data: ordersByStatus.map(item => item.count),
                    backgroundColor: [
                        'rgba(255, 99, 132, 0.8)',
                        'rgba(54, 162, 235, 0.8)',
                        'rgba(255, 206, 86, 0.8)',
                        'rgba(75, 192, 192, 0.8)'
                    ],
                    borderWidth: 2,
                    borderColor: '#fff'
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
    } else {
        const container = document.getElementById('ordersStatusChart')?.parentElement;
        if (container) {
            container.innerHTML = '<div class="text-center text-muted py-5"><i class="bi bi-pie-chart fs-1"></i><p class="mt-2">Chưa có dữ liệu trạng thái đơn hàng</p></div>';
        }
    }

    // Chart: Top sản phẩm
    if (topProducts && topProducts.length > 0) {
        createChartSafely('topProductsChart', {
            type: 'bar',
            data: {
                labels: topProducts.map(item => item.name),
                datasets: [{
                    label: 'Số lượng bán',
                    data: topProducts.map(item => item.totalSold),
                    backgroundColor: 'rgba(255, 159, 64, 0.8)',
                    borderColor: 'rgba(255, 159, 64, 1)',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                indexAxis: 'y',
                plugins: {
                    legend: {
                        display: false
                    }
                },
                scales: {
                    x: {
                        beginAtZero: true
                    }
                }
            }
        });
    } else {
        const container = document.getElementById('topProductsChart')?.parentElement;
        if (container) {
            container.innerHTML = '<div class="text-center text-muted py-5"><i class="bi bi-trophy fs-1"></i><p class="mt-2">Chưa có dữ liệu sản phẩm bán chạy</p></div>';
        }
    }

    // Chart: Người dùng theo vai trò
    if (usersByRole && usersByRole.length > 0) {
        createChartSafely('usersRoleChart', {
            type: 'pie',
            data: {
                labels: usersByRole.map(item => item.role),
                datasets: [{
                    data: usersByRole.map(item => item.count),
                    backgroundColor: [
                        'rgba(153, 102, 255, 0.8)',
                        'rgba(255, 99, 132, 0.8)',
                        'rgba(54, 162, 235, 0.8)',
                        'rgba(255, 206, 86, 0.8)'
                    ],
                    borderWidth: 2,
                    borderColor: '#fff'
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
    } else {
        const container = document.getElementById('usersRoleChart')?.parentElement;
        if (container) {
            container.innerHTML = '<div class="text-center text-muted py-5"><i class="bi bi-people fs-1"></i><p class="mt-2">Chưa có dữ liệu người dùng</p></div>';
        }
    }
    
    console.log('All charts initialized. Chart instances:', Object.keys(chartInstances));
}

// Ensure charts are created when page loads
document.addEventListener('DOMContentLoaded', function() {
    console.log('DOM loaded, checking for charts...');
    // If charts don't exist after a delay, try to load data
    setTimeout(() => {
        const chartIds = ['revenueMonthChart', 'revenueYearChart', 'ordersStatusChart', 'topProductsChart', 'usersRoleChart'];
        const missingCharts = chartIds.filter(id => !document.getElementById(id) || !chartInstances[id]);
        
        if (missingCharts.length > 0) {
            console.log('Missing charts detected:', missingCharts);
            if (typeof loadChartData === 'function') {
                loadChartData();
            }
        }
    }, 1000);
}); 