package controller;

import dao.VoucherDAO;
import model.Voucher;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;

public class VoucherServlet extends HttpServlet {
    private VoucherDAO voucherDAO = new VoucherDAO();
    private SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("check".equals(action)) {
            // AJAX kiểm tra mã voucher
            String code = request.getParameter("code");
            double cartTotal = 0;
            try {
                cartTotal = Double.parseDouble(request.getParameter("cartTotal"));
            } catch (Exception e) { cartTotal = 0; }
            response.setContentType("application/json;charset=UTF-8");
            java.io.PrintWriter out = response.getWriter();
            dao.VoucherDAO voucherDAO = new dao.VoucherDAO();
            model.Voucher voucher = voucherDAO.getVoucherByCode(code);
            if (voucher == null) {
                out.print("{\"success\":false,\"message\":\"Mã không hợp lệ hoặc đã hết lượt!\"}");
                return;
            }
            if (cartTotal < voucher.getMinOrderValue().doubleValue()) {
                out.print("{\"success\":false,\"message\":\"Đơn hàng chưa đủ điều kiện áp dụng mã!\"}");
                return;
            }
            double discount = 0;
            if ("percent".equalsIgnoreCase(voucher.getDiscountType())) {
                discount = cartTotal * voucher.getDiscountValue().doubleValue() / 100.0;
                if (voucher.getMaxDiscountValue() != null && discount > voucher.getMaxDiscountValue().doubleValue()) {
                    discount = voucher.getMaxDiscountValue().doubleValue();
                }
            } else if ("fixed".equalsIgnoreCase(voucher.getDiscountType())) {
                discount = voucher.getDiscountValue().doubleValue();
                if (voucher.getMaxDiscountValue() != null && discount > voucher.getMaxDiscountValue().doubleValue()) {
                    discount = voucher.getMaxDiscountValue().doubleValue();
                }
            }
            if (discount > cartTotal) discount = cartTotal;
            out.print("{\"success\":true,\"discount\":" + discount + "}");
            return;
        }
        if (action == null || action.equals("list")) {
            List<Voucher> vouchers = voucherDAO.getAllVouchers();
            request.setAttribute("vouchers", vouchers);
            request.getRequestDispatcher("employee.jsp?view=voucher").forward(request, response);
        } else if (action.equals("delete")) {
            int id = Integer.parseInt(request.getParameter("id"));
            voucherDAO.deleteVoucher(id);
            response.sendRedirect("VoucherServlet?action=list#voucher");
        } else if (action.equals("edit")) {
            int id = Integer.parseInt(request.getParameter("id"));
            Voucher voucher = voucherDAO.getVoucherById(id);
            request.setAttribute("voucher", voucher);
            request.setAttribute("editMode", true);
            List<Voucher> vouchers = voucherDAO.getAllVouchers();
            request.setAttribute("vouchers", vouchers);
            request.getRequestDispatcher("employee.jsp?view=voucher").forward(request, response);
        } else {
            response.sendRedirect("VoucherServlet?action=list#voucher");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null) action = "add";
        try {
            if (action.equals("add")) {
                Voucher v = parseVoucherFromRequest(request);
                voucherDAO.addVoucher(v);
            } else if (action.equals("update")) {
                Voucher v = parseVoucherFromRequest(request);
                v.setId(Integer.parseInt(request.getParameter("id")));
                voucherDAO.updateVoucher(v);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect("VoucherServlet?action=list#voucher");
    }

    private Voucher parseVoucherFromRequest(HttpServletRequest request) throws Exception {
        Voucher v = new Voucher();
        v.setCode(request.getParameter("code"));
        v.setDescription(request.getParameter("description"));
        v.setDiscountType(request.getParameter("discountType"));
        v.setDiscountValue(new BigDecimal(request.getParameter("discountValue")));
        v.setMinOrderValue(new BigDecimal(request.getParameter("minOrderValue")));
        String maxDiscountValue = request.getParameter("maxDiscountValue");
        v.setMaxDiscountValue(maxDiscountValue != null && !maxDiscountValue.isEmpty() ? new BigDecimal(maxDiscountValue) : null);
        v.setQuantity(Integer.parseInt(request.getParameter("quantity")));
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        v.setStartDate(startDate != null && !startDate.isEmpty() ? sdf.parse(startDate) : null);
        v.setEndDate(endDate != null && !endDate.isEmpty() ? sdf.parse(endDate) : null);
        v.setStatus(request.getParameter("status"));
        return v;
    }
} 