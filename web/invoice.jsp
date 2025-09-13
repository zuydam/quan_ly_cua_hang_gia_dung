<%@ page import="dao.OrderDAO, model.Order, model.OrderDetail, java.util.*, java.text.*, java.util.Map" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Lấy orderId từ URL
    int orderId = 0;
    try {
        orderId = Integer.parseInt(request.getParameter("orderId"));
    } catch (Exception e) {
        out.println("ID đơn hàng không hợp lệ.");
        return;
    }

    // Lấy thông tin chi tiết đơn hàng từ DAO
    OrderDAO orderDAO = new OrderDAO();
    Order order = orderDAO.getOrderById(orderId);

    if (order == null) {
        out.println("Không tìm thấy đơn hàng.");
        return;
    }

    // Lấy thông tin người đặt đơn hàng
    dao.UserDAO userDAO = new dao.UserDAO();
    model.User user = userDAO.findById(order.getUserId());

    // Định dạng tiền và ngày
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
    SimpleDateFormat dateFormatter = new SimpleDateFormat("dd/MM/yyyy HH:mm");

    // Tính tổng tiền từ chi tiết sản phẩm
    double total = 0;
    for (OrderDetail detail : order.getOrderDetails()) {
        total += detail.getPrice() * detail.getQuantity();
    }
    
    // Lấy thông tin voucher từ voucher_usage
    Map<String, Object> voucherData = orderDAO.getVoucherInfoByOrderId(order.getId());
    
    // Tính voucher discount từ CSDL hoặc chênh lệch
    double voucherDiscount = 0.0;
    String voucherInfo = "";
    
    if (voucherData != null) {
        // Tính toán voucher discount dựa trên dữ liệu thực tế từ CSDL
        String discountType = (String) voucherData.get("discountType");
        Double discountValue = (Double) voucherData.get("discountValue");
        Double maxDiscountValue = (Double) voucherData.get("maxDiscountValue");
        
        if ("percent".equalsIgnoreCase(discountType)) {
            voucherDiscount = total * discountValue / 100.0;
            // Áp dụng giới hạn tối đa nếu có
            if (maxDiscountValue != null && voucherDiscount > maxDiscountValue) {
                voucherDiscount = maxDiscountValue;
            }
        } else if ("fixed".equalsIgnoreCase(discountType)) {
            voucherDiscount = discountValue;
            // Áp dụng giới hạn tối đa nếu có
            if (maxDiscountValue != null && voucherDiscount > maxDiscountValue) {
                voucherDiscount = maxDiscountValue;
            }
        }
        voucherInfo = (String) voucherData.get("code") + " - " + (String) voucherData.get("description");
    } else {
        // Tính voucher từ chênh lệch giữa database và tính lại
        double calculatedTotal = total + (total * 0.1); // Tạm tính + VAT
        double difference = order.getTotalPrice() - calculatedTotal;
        if (difference > 0) {
            voucherDiscount = difference;
            voucherInfo = "Voucher tự động - Chênh lệch từ database";
        } else if (difference < 0) {
            // Nếu database ít hơn tính toán, có thể do voucher đã được áp dụng
            voucherDiscount = Math.abs(difference);
            voucherInfo = "Voucher đã áp dụng - Chênh lệch từ database";
        }
    }
    
    double vat = total * 0.1;
    double totalAfterDiscount = total + vat - voucherDiscount;
    if (totalAfterDiscount < 0) totalAfterDiscount = 0;
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Hóa đơn đơn hàng #<%= order.getId() %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { font-family: 'Segoe UI', sans-serif; }
        .invoice-box { max-width: 800px; margin: auto; padding: 30px; border: 1px solid #eee; box-shadow: 0 0 10px rgba(0, 0, 0, .15); font-size: 16px; line-height: 24px; color: #555; }
        .invoice-header { text-align: center; margin-bottom: 40px; }
        .items-table th, .items-table td { text-align: left; padding: 8px; border-bottom: 1px solid #eee; }
        .items-table th { background: #f8f9fa; }
        .total-section { text-align: right; margin-top: 20px; }
        @media print { .btn { display: none; } .invoice-box { box-shadow: none; border: 0; } }
    </style>
</head>
<body>
<div class="container my-4">
    <div class="invoice-box">
        <div class="row">
            <div class="col-9 text-center mb-2">
                <h1 class="fw-bold" style="letter-spacing:2px;">HÓA ĐƠN BÁN HÀNG</h1>
                <div class="text-muted" style="font-size:1rem;">
                    Mã đơn hàng: #<%= order.getId() %> | Ngày đặt: <%= dateFormatter.format(order.getOrderDate()) %>
                </div>
            </div>
           
        </div>
        <div class="row mb-4">
            <div class="col-6">
                <strong>Nhà cung cấp:</strong>
                <div>DK Store<br>68 Nguyễn Chí Thanh,Phường Láng, Hà Nội</div>
            </div>
            <div class="col-6 text-end">
                <strong>Khách hàng:</strong>
                <% if (user != null) { %>
                    <div><b><%= user.getUsername() %></b></div>
                    <div>Email: <%= user.getEmail() %></div>
                    <div>ĐT: <%= user.getPhone() %></div>
                    <div>Địa chỉ: <%= user.getAddress() %></div>
                <% } else { %>
                    <div>ID: <%= order.getUserId() %></div>
                <% } %>
            </div>
        </div>
        <div class="row mb-2">
            <div class="col-6">
                <strong>Phương thức thanh toán:</strong>
                <%= ("COD".equalsIgnoreCase(order.getPaymentMethod()) ? "Thanh toán khi nhận hàng" : 
                     "BANK".equalsIgnoreCase(order.getPaymentMethod()) ? "Chuyển khoản ngân hàng" : 
                     "Chưa xác định") %>
            </div>
            <div class="col-6 text-end">
                <strong>Trạng thái thanh toán:</strong>
                <%= ("completed".equals(order.getPaymentStatus()) ? "Đã thanh toán" :
                     "pending".equals(order.getPaymentStatus()) ? "Chờ thanh toán" :
                     "failed".equals(order.getPaymentStatus()) ? "Thanh toán thất bại" : "Chưa xác định") %>
            </div>
        </div>
        <!-- Bảng sản phẩm -->
        <table class="table table-bordered mt-3 mb-0">
            <thead class="table-light">
                <tr>
                    <th>Sản phẩm</th>
                    <th class="text-center">Số lượng</th>
                    <th class="text-end">Đơn giá</th>
                    <th class="text-end">Thành tiền</th>
                </tr>
            </thead>
            <tbody>
                <% for (OrderDetail detail : order.getOrderDetails()) { %>
                <tr>
                    <td><%= detail.getProductName() %></td>
                    <td class="text-center"><%= detail.getQuantity() %></td>
                    <td class="text-end"><%= currencyFormatter.format(detail.getPrice()) %></td>
                    <td class="text-end"><%= currencyFormatter.format(detail.getPrice() * detail.getQuantity()) %></td>
                </tr>
                <% } %>
            </tbody>
        </table>
        <table class="table mb-0">
            <tbody>
                <tr>
                    <th class="text-end" colspan="3">Phí vận chuyển</th>
                    <td class="text-end">Miễn phí</td>
                </tr>
                <tr>
                    <th class="text-end" colspan="3">Thuế VAT (10%)</th>
                    <td class="text-end"><%= currencyFormatter.format(vat) %></td>
                </tr>
                <% if (voucherDiscount > 0) { %>
                <tr>
                    <th class="text-end " colspan="3">
                        Giảm giá voucher
                        <% if (voucherData != null) { %>
                            (<%= voucherData.get("code") %>)
                        <% } else { %>
                            
                        <% } %>
                    </th>
                    <td class="text-end ">-<%= currencyFormatter.format(voucherDiscount) %></td>
                </tr>
                <% } %>
                <tr style="background:#fffbe6;">
                    <th class="text-end fw-bold" colspan="3" >TỔNG CỘNG</th>
                    <td class="text-end fw-bold " ><%= currencyFormatter.format(totalAfterDiscount) %></td>
                </tr>
                <tr>
                    <th class="text-end" colspan="3" style="font-size:1.2rem;">Tiền thu người nhận</th>
                    <td class="text-end fw-bold text-danger">
                        <% if ("completed".equals(order.getPaymentStatus())) { %>
                            0 VND
                        <% } else { %>
                            <%= currencyFormatter.format(totalAfterDiscount) %>
                        <% } %>
                    </td>
                </tr>
            </tbody>
        </table>
        <div class="text-center text-muted mt-3" style="font-size:1rem;">Cảm ơn quý khách đã mua hàng!</div>
        <div class="text-center mt-3"><button onclick="window.print()" class="btn btn-primary"><i class="bi bi-printer-fill"></i> In hóa đơn</button></div>
    </div>
</div>
<script> window.onload = function() { window.print(); }; </script>
</body>
</html>