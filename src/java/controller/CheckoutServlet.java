/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.OrderDAO;
import dao.PaymentDAO;
import dao.VoucherDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.List;
import model.CartItem;
import model.Voucher;

/**
 *
 * @author khanh
 */
@WebServlet(name = "CheckoutServlet", urlPatterns = {"/CheckoutServlet"})
public class CheckoutServlet extends HttpServlet {
    private OrderDAO orderDAO = new OrderDAO();
    private PaymentDAO paymentDAO = new PaymentDAO();

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            /* TODO output your page here. You may use following sample code. */
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet CheckoutServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet CheckoutServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        System.out.println("CheckoutServlet doPost called"); // Debug log

        Integer userId = (Integer) session.getAttribute("userId");
        List<CartItem> cart;
        if (userId != null) {
            dao.CartDAO cartDAO = new dao.CartDAO();
            cart = cartDAO.getCartByUserId(userId);
        } else {
            cart = (List<CartItem>) session.getAttribute("cart");
            if (cart == null) cart = new java.util.ArrayList<>();
        }

        // Lọc lại cart nếu có selectedItems
        String selectedItems = request.getParameter("selectedItems");
        if (selectedItems != null && !selectedItems.trim().isEmpty()) {
            java.util.Set<String> selectedSet = new java.util.HashSet<>();
            for (String s : selectedItems.split(",")) {
                selectedSet.add(s.trim());
            }
            java.util.List<CartItem> filteredCart = new java.util.ArrayList<>();
            for (CartItem item : cart) {
                String key = String.valueOf(item.getProduct().getId());
                if (selectedSet.contains(key)) {
                    filteredCart.add(item);
                }
            }
            cart = filteredCart;
        }

        if (cart == null || cart.isEmpty()) {
            request.setAttribute("error", "Giỏ hàng của bạn đang trống hoặc chưa chọn sản phẩm nào.");
            request.getRequestDispatcher("cart.jsp").forward(request, response);
            return;
        }

        // 2. Lấy thông tin từ form
        String paymentMethod = request.getParameter("paymentMethod");
        String recipientName = request.getParameter("receiverName");
        String recipientPhone = request.getParameter("phone");
        String recipientAddress = request.getParameter("address");
        String note = request.getParameter("note");
        String shippingAddressIdStr = request.getParameter("shippingAddressId");
        Integer shippingAddressId = (shippingAddressIdStr != null && !shippingAddressIdStr.isEmpty()) ? Integer.parseInt(shippingAddressIdStr) : null;
        String totalAmountStr = request.getParameter("totalAmount");
        double totalPrice = 0;
        if (totalAmountStr != null && !totalAmountStr.trim().isEmpty()) {
            totalPrice = Double.parseDouble(totalAmountStr.trim());
        }
        String discountCode = request.getParameter("discountCode"); // nếu có mã giảm giá

        // Debug log
        System.out.println("=== DEBUG CHECKOUT ===");
        System.out.println("User ID: " + userId);
        System.out.println("Cart size: " + cart.size());
        System.out.println("Payment method: " + paymentMethod);
        System.out.println("Recipient name: " + recipientName);
        System.out.println("Total price: " + totalPrice);

        // 3. Xử lý mã giảm giá (tuỳ chọn)
        Integer discountId = null;
        double voucherDiscount = 0;
        if (discountCode != null && !discountCode.trim().isEmpty()) {
            VoucherDAO voucherDAO = new VoucherDAO();
            Voucher voucher = voucherDAO.getVoucherByCode(discountCode.trim());
            if (voucher != null) {
                // Kiểm tra điều kiện đơn tối thiểu
                double cartTotal = 0;
                for (CartItem item : cart) {
                    cartTotal += item.getProduct().getPrice() * item.getQuantity();
                }
                if (cartTotal >= voucher.getMinOrderValue().doubleValue()) {
                    if ("percent".equalsIgnoreCase(voucher.getDiscountType())) {
                        voucherDiscount = cartTotal * voucher.getDiscountValue().doubleValue() / 100.0;
                        if (voucher.getMaxDiscountValue() != null && voucherDiscount > voucher.getMaxDiscountValue().doubleValue()) {
                            voucherDiscount = voucher.getMaxDiscountValue().doubleValue();
                        }
                    } else if ("fixed".equalsIgnoreCase(voucher.getDiscountType())) {
                        voucherDiscount = voucher.getDiscountValue().doubleValue();
                        if (voucher.getMaxDiscountValue() != null && voucherDiscount > voucher.getMaxDiscountValue().doubleValue()) {
                            voucherDiscount = voucher.getMaxDiscountValue().doubleValue();
                        }
                    }
                    if (voucherDiscount > cartTotal) voucherDiscount = cartTotal;
                    discountId = voucher.getId();
                }
            }
        }
        double finalTotal = 0;
        if (voucherDiscount > 0) {
            finalTotal = totalPrice - voucherDiscount;
            if (finalTotal < 0) finalTotal = 0;
        } else {
            finalTotal = totalPrice;
        }

        // 4. Tạo đơn hàng
        int orderId = orderDAO.createOrder(userId, finalTotal, "Pending", discountId, recipientName, recipientPhone, recipientAddress, note, shippingAddressId);
        System.out.println("Order created with ID: " + orderId);

        if (orderId == -1) {
            request.setAttribute("error", "Có lỗi xảy ra khi tạo đơn hàng. Vui lòng thử lại.");
            request.getRequestDispatcher("cart.jsp").forward(request, response);
            return;
        }

        // 4.1. Lưu voucher usage nếu có sử dụng voucher
        if (discountId != null) {
            System.out.println("DEBUG: Saving voucher usage - voucherId: " + discountId + ", userId: " + userId + ", orderId: " + orderId);
            orderDAO.saveVoucherUsage(discountId, userId, orderId);
            System.out.println("DEBUG: Voucher usage saved successfully");
        } else {
            System.out.println("DEBUG: No voucher used for this order");
        }

        // 5. Thêm chi tiết sản phẩm
        dao.OrderDetailDAO orderDetailDAO = new dao.OrderDetailDAO();
        for (CartItem item : cart) {
            model.OrderDetail detail = new model.OrderDetail();
            detail.setOrder_id(orderId);
            detail.setProduct_id(item.getProduct().getId());
            detail.setQuantity(item.getQuantity());
            detail.setPrice(item.getProduct().getPrice());
            // sizeId removed - database doesn't have size table
            orderDetailDAO.addOrderDetail(detail);
        }

        // 6. Thêm thông tin thanh toán
        paymentDAO.createPayment(orderId, paymentMethod, "Pending");

        // 7. Xóa giỏ hàng
        if (userId != null) {
            dao.CartDAO cartDAO = new dao.CartDAO();
            cartDAO.clearCart(userId);
        }
        session.removeAttribute("cart");

        // 8. Chuyển sang trang xác nhận
        request.setAttribute("orderId", orderId);
        request.setAttribute("voucherDiscount", voucherDiscount);
        request.setAttribute("finalTotal", finalTotal);
        request.setAttribute("paymentMethod", paymentMethod);
        if ("BANK".equals(paymentMethod)) {
            request.getRequestDispatcher("bank-payment.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("thankyou.jsp").forward(request, response);
        }
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
