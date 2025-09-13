package controller;

import dao.ProductDAO;
import dao.CartDAO;
import model.Product;
import model.CartItem;
import model.ProductVariant;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.MultipartConfig;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.io.PrintWriter;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import java.text.NumberFormat;
import java.util.Locale;

@WebServlet(name = "CartServlet", urlPatterns = {"/CartServlet"})
@MultipartConfig
public class CartServlet extends HttpServlet {

    private ProductDAO productDAO = new ProductDAO();
    private CartDAO cartDAO = new CartDAO();

    private Integer safeParseInt(String param) {
        if (param == null || param.isEmpty() || "undefined".equals(param)) return null;
        try {
            return Integer.parseInt(param);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        
        // Lấy user ID từ session
        Integer userId = (Integer) session.getAttribute("userId");
        
        // Nếu chưa đăng nhập, sử dụng session cart như cũ
        if (userId == null) {
            handleSessionCart(request, response, session, action);
            return;
        }

        if ("add".equals(action)) {
            try {
                int productId = Integer.parseInt(request.getParameter("id"));
                int quantity = 1;
                String quantityParam = request.getParameter("quantity");
                if (quantityParam != null && !quantityParam.isEmpty() && !"undefined".equals(quantityParam)) {
                    try {
                        quantity = Integer.parseInt(quantityParam);
                        if (quantity <= 0) quantity = 1;
                    } catch (NumberFormatException e) { quantity = 1; }
                }
                // Thêm vào database
                cartDAO.addToCart(userId, productId, quantity, null, null);
                // Cập nhật session cart để hiển thị ngay lập tức
                updateSessionCart(session, userId);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }

        } else if ("remove".equals(action)) {
            try {
                int productId = Integer.parseInt(request.getParameter("id"));
                cartDAO.removeFromCart(userId, productId, null, null);
                updateSessionCart(session, userId);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }

        } else if ("clear".equals(action)) {
            cartDAO.clearCart(userId);
            session.setAttribute("cart", new ArrayList<>());
        }

        response.sendRedirect("cart.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        boolean isAjax = "XMLHttpRequest".equals(request.getHeader("X-Requested-With"));
        Locale localeVN = new Locale("vi", "VN");
        NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
        
        if (userId == null) {
            handleSessionCart(request, response, session, action);
            return;
        }
        
        if ("update".equals(action)) {
            String idParam = request.getParameter("id");
            if (idParam != null && !idParam.isEmpty()) {
                // Xử lý cập nhật số lượng sản phẩm
                try {
                    int productId = Integer.parseInt(idParam);
                    int quantity = 1;
                    String quantityParam = request.getParameter("quantity");
                    if (quantityParam != null && !quantityParam.isEmpty() && !"undefined".equals(quantityParam)) {
                        try {
                            quantity = Integer.parseInt(quantityParam);
                        } catch (NumberFormatException e) { quantity = 1; }
                    }
                    boolean updateSuccess = cartDAO.updateCartQuantity(userId, productId, quantity, null, null);
                    if (!updateSuccess) {
                        if (isAjax) {
                            response.setContentType("application/json;charset=UTF-8");
                            response.getWriter().write("{\"success\":false, \"message\":\"Không thể cập nhật số lượng. Sản phẩm không tồn tại hoặc lỗi hệ thống.\"}");
                            return;
                        }
                    }
                    updateSessionCart(session, userId);
                    
                    // Trả về JSON response cho AJAX request
                    if (isAjax) {
                        // Tính toán lại tổng tiền sau khi cập nhật
                        List<CartItem> cart = cartDAO.getCartByUserId(userId);
                        double subtotal = 0;
                        JsonArray itemsArr = new JsonArray();
                        java.util.Map<Integer, String> lineTotals = new java.util.HashMap<>();
                        for (CartItem item : cart) {
                            double itemTotal = item.getTotalPrice();
                            subtotal += itemTotal;
                            JsonObject obj = new JsonObject();
                            obj.addProperty("productId", item.getProduct().getId());
                            obj.addProperty("totalPrice", itemTotal);
                            obj.addProperty("totalPriceFormatted", currencyFormatter.format(itemTotal));
                            itemsArr.add(obj);
                            lineTotals.put(item.getProduct().getId(), currencyFormatter.format(itemTotal));
                        }
                        JsonObject resp = new JsonObject();
                        resp.addProperty("success", true);
                        resp.add("items", itemsArr);
                        resp.addProperty("subtotal", subtotal);
                        resp.addProperty("subtotalFormatted", currencyFormatter.format(subtotal));

                        // VAT
                        double vat = subtotal * 0.1;
                        resp.addProperty("vat", vat);
                        resp.addProperty("vatFormatted", currencyFormatter.format(vat));

                        // Voucher
                        double voucherDiscount = 0;
                        String discountCode = request.getParameter("discountCode");
                        if (discountCode == null || discountCode.isEmpty()) {
                            Object discountCodeSession = session.getAttribute("discountCode");
                            if (discountCodeSession != null) discountCode = discountCodeSession.toString();
                        }
                        if (discountCode != null && !discountCode.isEmpty()) {
                            dao.VoucherDAO voucherDAO = new dao.VoucherDAO();
                            model.Voucher selectedVoucher = voucherDAO.getVoucherByCode(discountCode);
                            if (selectedVoucher != null && "active".equals(selectedVoucher.getStatus()) && selectedVoucher.getQuantity() > 0) {
                                if (subtotal >= selectedVoucher.getMinOrderValue().doubleValue()) {
                                    if ("percent".equals(selectedVoucher.getDiscountType())) {
                                        voucherDiscount = subtotal * selectedVoucher.getDiscountValue().doubleValue() / 100.0;
                                        if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                            voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                                        }
                                    } else if ("fixed".equals(selectedVoucher.getDiscountType())) {
                                        voucherDiscount = selectedVoucher.getDiscountValue().doubleValue();
                                        if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                            voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                                        }
                                    }
                                    if (voucherDiscount > subtotal) voucherDiscount = subtotal;
                                }
                            }
                        }
                        resp.addProperty("voucherDiscount", voucherDiscount);
                        resp.addProperty("voucherDiscountFormatted", currencyFormatter.format(voucherDiscount));

                        // Tính phí vận chuyển
                        double shippingFee = 0;
                        if (subtotal >= 500000) {
                            shippingFee = 0;
                        } else if (subtotal >= 200000) {
                            shippingFee = 15000;
                        } else {
                            shippingFee = 30000;
                        }
                        resp.addProperty("shippingFee", shippingFee);
                        resp.addProperty("shippingFeeFormatted", currencyFormatter.format(shippingFee));

                        // Tổng cộng sau giảm
                        double totalAfterDiscount = subtotal + (subtotal * 0.1) - voucherDiscount;
                        resp.addProperty("total", totalAfterDiscount);
                        resp.addProperty("totalFormatted", currencyFormatter.format(totalAfterDiscount));

                        // lineTotals cho từng sản phẩm
                        JsonObject lineTotalsObj = new JsonObject();
                        for (java.util.Map.Entry<Integer, String> entry : lineTotals.entrySet()) {
                            lineTotalsObj.addProperty(entry.getKey().toString(), entry.getValue());
                        }
                        resp.add("lineTotals", lineTotalsObj);

                        response.setContentType("application/json;charset=UTF-8");
                        PrintWriter out = response.getWriter();
                        out.print(resp.toString());
                        out.flush();
                        return;
                    }
                } catch (NumberFormatException e) {
                    e.printStackTrace();
                }
            }
        } else if ("removeMultiple".equals(action)) {
            // Xử lý xóa nhiều sản phẩm cùng lúc
            String idsParam = request.getParameter("ids");
            if (idsParam != null && !idsParam.isEmpty()) {
                try {
                    String[] idStrings = idsParam.split(",");
                    for (String idString : idStrings) {
                        int productId = Integer.parseInt(idString.trim());
                        cartDAO.removeFromCart(userId, productId, null, null);
                    }
                    updateSessionCart(session, userId);
                    
                    if (isAjax) {
                        response.setContentType("application/json;charset=UTF-8");
                        response.getWriter().write("{\"success\":true, \"message\":\"Đã xóa sản phẩm thành công\"}");
                        return;
                    }
                } catch (NumberFormatException e) {
                    if (isAjax) {
                        response.setContentType("application/json;charset=UTF-8");
                        response.getWriter().write("{\"success\":false, \"message\":\"ID sản phẩm không hợp lệ\"}");
                        return;
                    }
                }
            }
        } else {
            // Trả về JSON tổng tiền, VAT, voucher, tổng cộng...
            if (isAjax) {
                List<CartItem> cart = cartDAO.getCartByUserId(userId);
                double subtotal = 0;
                JsonArray itemsArr = new JsonArray();
                java.util.Map<Integer, String> lineTotals = new java.util.HashMap<>();
                for (CartItem item : cart) {
                    double itemTotal = item.getTotalPrice();
                    subtotal += itemTotal;
                    JsonObject obj = new JsonObject();
                    obj.addProperty("productId", item.getProduct().getId());
                    obj.addProperty("totalPrice", itemTotal);
                    obj.addProperty("totalPriceFormatted", currencyFormatter.format(itemTotal));
                    itemsArr.add(obj);
                    lineTotals.put(item.getProduct().getId(), currencyFormatter.format(itemTotal));
                }
                JsonObject resp = new JsonObject();
                resp.addProperty("success", true);
                resp.add("items", itemsArr);
                resp.addProperty("subtotal", subtotal);
                resp.addProperty("subtotalFormatted", currencyFormatter.format(subtotal));

                // VAT
                double vat = subtotal * 0.1;
                resp.addProperty("vat", vat);
                resp.addProperty("vatFormatted", currencyFormatter.format(vat));

                // Voucher
                double voucherDiscount = 0;
                String discountCode = request.getParameter("discountCode");
                if (discountCode == null || discountCode.isEmpty()) {
                    Object discountCodeSession = session.getAttribute("discountCode");
                    if (discountCodeSession != null) discountCode = discountCodeSession.toString();
                }
                if (discountCode != null && !discountCode.isEmpty()) {
                    dao.VoucherDAO voucherDAO = new dao.VoucherDAO();
                    model.Voucher selectedVoucher = voucherDAO.getVoucherByCode(discountCode);
                    if (selectedVoucher != null && "active".equals(selectedVoucher.getStatus()) && selectedVoucher.getQuantity() > 0) {
                        if (subtotal >= selectedVoucher.getMinOrderValue().doubleValue()) {
                            if ("percent".equals(selectedVoucher.getDiscountType())) {
                                voucherDiscount = subtotal * selectedVoucher.getDiscountValue().doubleValue() / 100.0;
                                if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                    voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                                }
                            } else if ("fixed".equals(selectedVoucher.getDiscountType())) {
                                voucherDiscount = selectedVoucher.getDiscountValue().doubleValue();
                                if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                    voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                                }
                            }
                            if (voucherDiscount > subtotal) voucherDiscount = subtotal;
                        }
                    }
                }
                resp.addProperty("voucherDiscount", voucherDiscount);
                resp.addProperty("voucherDiscountFormatted", currencyFormatter.format(voucherDiscount));

                // Tính phí vận chuyển
                double shippingFee = 0;
                if (subtotal >= 500000) {
                    shippingFee = 0;
                } else if (subtotal >= 200000) {
                    shippingFee = 15000;
                } else {
                    shippingFee = 30000;
                }
                resp.addProperty("shippingFee", shippingFee);
                resp.addProperty("shippingFeeFormatted", currencyFormatter.format(shippingFee));

                // Tổng cộng sau giảm
                double totalAfterDiscount = subtotal + (subtotal * 0.1) - voucherDiscount;
                resp.addProperty("total", totalAfterDiscount);
                resp.addProperty("totalFormatted", currencyFormatter.format(totalAfterDiscount));

                // lineTotals cho từng sản phẩm
                JsonObject lineTotalsObj = new JsonObject();
                for (java.util.Map.Entry<Integer, String> entry : lineTotals.entrySet()) {
                    lineTotalsObj.addProperty(entry.getKey().toString(), entry.getValue());
                }
                resp.add("lineTotals", lineTotalsObj);

                response.setContentType("application/json;charset=UTF-8");
                PrintWriter out = response.getWriter();
                out.print(resp.toString());
                out.flush();
                return;
            }
        }
        
        if (isAjax) {
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\":false, \"message\":\"Có lỗi xảy ra hoặc thao tác không hợp lệ\"}");
            return;
        }
        response.sendRedirect("cart.jsp");
    }
    
    // Xử lý giỏ hàng session cho user chưa đăng nhập
    private void handleSessionCart(HttpServletRequest request, HttpServletResponse response, 
                                 HttpSession session, String action) throws ServletException, IOException {
        
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
        }

        if ("add".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                int quantity = 1;
                String quantityParam = request.getParameter("quantity");
                if (quantityParam != null && !quantityParam.isEmpty()) {
                    quantity = Integer.parseInt(quantityParam);
                    if (quantity <= 0) quantity = 1;
                }
                Product product = productDAO.getProductById(id);
                // Nếu sản phẩm đã có trong giỏ → cộng dồn
                boolean found = false;
                for (CartItem item : cart) {
                    if (item.getProduct().getId() == id) {
                        item.setQuantity(item.getQuantity() + quantity);
                        found = true;
                        break;
                    }
                }
                // Nếu chưa có → thêm mới
                if (!found) {
                    cart.add(new CartItem(product, quantity));
                }
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }

        } else if ("remove".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            cart.removeIf(item -> item.getProduct().getId() == id);
        }
        else if ("update".equals(action)) {
            // Áp dụng voucher động cho user chưa đăng nhập
            String discountCode = request.getParameter("discountCode");
            if (discountCode != null) {
                session.setAttribute("discountCode", discountCode);
            }
            // Tính lại tổng tiền, VAT, voucher, tổng cộng
            double subtotal = 0;
            java.util.Map<Integer, String> lineTotals = new java.util.HashMap<>();
            java.text.NumberFormat currencyFormatter = java.text.NumberFormat.getCurrencyInstance(new java.util.Locale("vi", "VN"));
            for (CartItem item : cart) {
                double itemTotal = item.getTotalPrice();
                subtotal += itemTotal;
                lineTotals.put(item.getProduct().getId(), currencyFormatter.format(itemTotal));
            }
            double vat = subtotal * 0.1;
            double voucherDiscount = 0;
            if (discountCode != null && !discountCode.isEmpty()) {
                dao.VoucherDAO voucherDAO = new dao.VoucherDAO();
                model.Voucher selectedVoucher = voucherDAO.getVoucherByCode(discountCode);
                if (selectedVoucher != null && "active".equals(selectedVoucher.getStatus()) && selectedVoucher.getQuantity() > 0) {
                    if (subtotal >= selectedVoucher.getMinOrderValue().doubleValue()) {
                        if ("percent".equals(selectedVoucher.getDiscountType())) {
                            voucherDiscount = subtotal * selectedVoucher.getDiscountValue().doubleValue() / 100.0;
                            if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                            }
                        } else if ("fixed".equals(selectedVoucher.getDiscountType())) {
                            voucherDiscount = selectedVoucher.getDiscountValue().doubleValue();
                            if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                            }
                        }
                        if (voucherDiscount > subtotal) voucherDiscount = subtotal;
                    }
                }
            }
            double totalAfterDiscount = subtotal + vat - voucherDiscount;
            // lineTotals cho từng sản phẩm
            com.google.gson.JsonObject lineTotalsObj = new com.google.gson.JsonObject();
            for (java.util.Map.Entry<Integer, String> entry : lineTotals.entrySet()) {
                lineTotalsObj.addProperty(entry.getKey().toString(), entry.getValue());
            }
            // Trả về JSON
            com.google.gson.JsonObject resp = new com.google.gson.JsonObject();
            resp.addProperty("success", true);
            resp.addProperty("subtotalFormatted", currencyFormatter.format(subtotal));
            resp.addProperty("vatFormatted", currencyFormatter.format(vat));
            resp.addProperty("voucherDiscountFormatted", currencyFormatter.format(voucherDiscount));
            resp.addProperty("totalFormatted", currencyFormatter.format(totalAfterDiscount));
            resp.add("lineTotals", lineTotalsObj);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write(resp.toString());
            return;
        }
        session.setAttribute("cart", cart);
        boolean isAjax = "XMLHttpRequest".equals(request.getHeader("X-Requested-With"));
        if (isAjax) {
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\":true}");
            return;
        }
        response.sendRedirect("cart.jsp");
    }
    
    // Cập nhật session cart từ database
    private void updateSessionCart(HttpSession session, int userId) {
        List<CartItem> cartItems = cartDAO.getCartByUserId(userId);
        session.setAttribute("cart", cartItems);
    }

    @Override
    public String getServletInfo() {
        return "Xử lý giỏ hàng (add, remove, clear, update)";
    }
}
