<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.CartItem, java.text.NumberFormat, java.util.Locale, dao.VoucherDAO, model.Voucher" %>
<%
    // Lấy user ID từ session
    Integer userId = (Integer) session.getAttribute("userId");
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (userId != null && (cart == null || cart.isEmpty())) {
        // Nếu đã đăng nhập, lấy từ database nếu session rỗng
        dao.CartDAO cartDAO = new dao.CartDAO();
        cart = cartDAO.getCartByUserId(userId);
    }
    if (cart == null) cart = new ArrayList<>();
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
    double total = 0;
    for (CartItem item : cart) {
        double unitPrice = item.getProduct().getPrice();
        double lineTotal = unitPrice * item.getQuantity();
        total += lineTotal;
    }
    VoucherDAO voucherDAO = new VoucherDAO();
    List<Voucher> availableVouchers = voucherDAO.getAllVouchers();
    String discountCode = request.getParameter("discountCode");
    double voucherDiscount = 0;
    Voucher selectedVoucher = null;
    if (discountCode != null && !discountCode.isEmpty()) {
        selectedVoucher = voucherDAO.getVoucherByCode(discountCode);
        if (selectedVoucher != null && "active".equals(selectedVoucher.getStatus()) && selectedVoucher.getQuantity() > 0) {
            if (total >= selectedVoucher.getMinOrderValue().doubleValue()) {
                if ("percent".equals(selectedVoucher.getDiscountType())) {
                    voucherDiscount = total * selectedVoucher.getDiscountValue().doubleValue() / 100.0;
                    if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                        voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                    }
                } else if ("fixed".equals(selectedVoucher.getDiscountType())) {
                    voucherDiscount = selectedVoucher.getDiscountValue().doubleValue();
                    if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                        voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                    }
                }
                if (voucherDiscount > total) voucherDiscount = total;
            }
        }
    }
    double finalTotal = total * 1.1 - voucherDiscount;
    if (finalTotal < 0) finalTotal = 0;
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thanh toán - DKShop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="container py-4">
    <h2 class="mb-4">Xác nhận đặt hàng</h2>
    <form action="CheckoutServlet" method="post">
        <div class="row mb-4">
            <div class="col-md-7">
                <h5>Thông tin sản phẩm</h5>
                <table class="table table-bordered">
                    <thead>
                        <tr>
                            <th>Sản phẩm</th>
                            <th>Số lượng</th>
                            <th>Đơn giá</th>
                            <th>Thành tiền</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (CartItem item : cart) { %>
                        <tr>
                            <td><%= item.getProduct().getName() %></td>
                            <td><%= item.getQuantity() %></td>
                            <td><%= currencyFormatter.format(item.getProduct().getPrice()) %></td>
                            <td><%= currencyFormatter.format(item.getProduct().getPrice() * item.getQuantity()) %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <div class="mb-3">
                    <label for="discountCode" class="form-label">Chọn voucher:</label>
                    <select id="discountCode" name="discountCode" class="form-select">
                        <option value="">-- Không áp dụng --</option>
                        <% for (Voucher v : availableVouchers) {
                            if ("active".equals(v.getStatus()) && v.getQuantity() > 0 && (v.getStartDate() == null || v.getStartDate().before(new java.util.Date())) && (v.getEndDate() == null || v.getEndDate().after(new java.util.Date()))) { %>
                        <option value="<%= v.getCode() %>" <%= discountCode != null && discountCode.equals(v.getCode()) ? "selected" : "" %>>
                            <%= v.getCode() %> - <%= v.getDescription() %> (<%= "percent".equals(v.getDiscountType()) ? (v.getDiscountValue() + "%") : currencyFormatter.format(v.getDiscountValue()) %>)
                        </option>
                        <% }} %>
                    </select>
                </div>
                <% if (voucherDiscount > 0) { %>
                <div class="alert alert-success py-2">
                    Giảm giá voucher: <strong>-<%= currencyFormatter.format(voucherDiscount) %></strong>
                </div>
                <% } %>
                <div class="mb-3">
                    <label class="form-label">Ghi chú cho đơn hàng:</label>
                    <textarea name="note" class="form-control" rows="2"></textarea>
                </div>
            </div>
            <div class="col-md-5">
                <h5>Thông tin nhận hàng</h5>
                <div class="mb-3">
                    <label class="form-label">Họ tên người nhận:</label>
                    <input type="text" name="receiverName" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Số điện thoại:</label>
                    <input type="text" name="phone" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Địa chỉ nhận hàng:</label>
                    <input type="text" name="address" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Phương thức thanh toán:</label>
                    <div class="form-check">
                        <input class="form-check-input" type="radio" name="paymentMethod" id="cod" value="COD" checked>
                        <label class="form-check-label" for="cod">Thanh toán khi nhận hàng (COD)</label>
                    </div>
                    <div class="form-check">
                        <input class="form-check-input" type="radio" name="paymentMethod" id="bank" value="BANK">
                        <label class="form-check-label" for="bank">Chuyển khoản ngân hàng</label>
                    </div>
                </div>
                <div class="mb-3">
                    <label class="form-label">Tổng cộng (đã gồm VAT):</label>
                    <div class="h5 text-primary"><%= currencyFormatter.format(finalTotal) %></div>
                </div>
                <button type="submit" class="btn btn-success w-100">Xác nhận đặt hàng</button>
            </div>
        </div>
    </form>
</body>
</html> 