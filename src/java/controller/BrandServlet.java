package controller;

import dao.BrandDAO;
import dao.CategoryDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Brand;
import model.Category;

import java.io.IOException;
import java.util.List;

/**
 * Servlet quản lý hãng sản phẩm
 */
@WebServlet(name = "BrandServlet", urlPatterns = {"/BrandServlet"})
public class BrandServlet extends HttpServlet {

    private BrandDAO brandDAO;
    private CategoryDAO categoryDAO;

    @Override
    public void init() throws ServletException {
        brandDAO = new BrandDAO();
        categoryDAO = new CategoryDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        // Load dữ liệu chung cho tất cả các view
        loadCommonData(request);
        
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "list":
                showBrandList(request, response);
                break;
            case "edit":
                showEditForm(request, response);
                break;
            default:
                showBrandList(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "brand";
        
        if (action == null) {
            doGet(request, response);
            return;
        }

        switch (action) {
            case "addBrand":
                addBrand(request, response);
                break;
            case "updateBrand":
                updateBrand(request, response);
                break;
            case "deleteBrand":
                deleteBrand(request, response);
                break;
            case "toggleStatus":
                toggleBrandStatus(request, response);
                break;
            default:
                doGet(request, response);
        }
        // Không cần forward ở đây vì các method đã tự forward
    }

    private void loadCommonData(HttpServletRequest request) {
        // Load categoryList cho tất cả các view
        List<Category> categoryList = categoryDAO.getAllCategories();
        request.setAttribute("categoryList", categoryList);
    }

    private void showBrandList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Brand> brandList = brandDAO.getAllBrands();
        request.setAttribute("brandList", brandList);
        request.setAttribute("view", "brand");
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam != null) {
            try {
                int id = Integer.parseInt(idParam);
                Brand brand = brandDAO.getBrandById(id);
                request.setAttribute("editingBrand", brand);
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "ID không hợp lệ");
            }
        }
        showBrandList(request, response);
    }

    private void addBrand(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("name");
        
        if (name == null || name.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Tên hãng không được để trống");
            showBrandList(request, response);
            return;
        }

        name = name.trim();
        
        // Kiểm tra hãng đã tồn tại chưa
        if (brandDAO.isBrandExists(name)) {
            request.setAttribute("errorMessage", "Hãng '" + name + "' đã tồn tại");
            showBrandList(request, response);
            return;
        }

        Brand brand = new Brand();
        brand.setName(name);

        if (brandDAO.addBrand(brand)) {
            request.setAttribute("successMessage", "add");
        } else {
            request.setAttribute("errorMessage", "Không thể thêm hãng sản phẩm");
        }

        showBrandList(request, response);
    }

    private void updateBrand(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        String name = request.getParameter("name");

        if (idParam == null || name == null || name.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Thông tin không hợp lệ");
            showBrandList(request, response);
            return;
        }

        try {
            int id = Integer.parseInt(idParam);
            name = name.trim();

            // Kiểm tra hãng đã tồn tại chưa (trừ hãng hiện tại)
            Brand existingBrand = brandDAO.getBrandByName(name);
            if (existingBrand != null && existingBrand.getId() != id) {
                request.setAttribute("errorMessage", "Hãng '" + name + "' đã tồn tại");
                showBrandList(request, response);
                return;
            }

            Brand brand = new Brand();
            brand.setId(id);
            brand.setName(name);

            if (brandDAO.updateBrand(brand)) {
                request.setAttribute("successMessage", "update");
            } else {
                request.setAttribute("errorMessage", "Không thể cập nhật hãng sản phẩm");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "ID không hợp lệ");
        }

        showBrandList(request, response);
    }

    private void deleteBrand(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");

        if (idParam == null) {
            request.setAttribute("errorMessage", "ID không hợp lệ");
            showBrandList(request, response);
            return;
        }

        try {
            int id = Integer.parseInt(idParam);

            if (brandDAO.toggleBrandStatus(id)) {
                request.setAttribute("successMessage", "toggle");
            } else {
                request.setAttribute("errorMessage", "Không thể thay đổi trạng thái hãng sản phẩm");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "ID không hợp lệ");
        }

        showBrandList(request, response);
    }
    
    private void toggleBrandStatus(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");

        if (idParam == null) {
            request.setAttribute("errorMessage", "ID không hợp lệ");
            showBrandList(request, response);
            return;
        }

        try {
            int id = Integer.parseInt(idParam);

            if (brandDAO.toggleBrandStatus(id)) {
                request.setAttribute("successMessage", "toggle");
            } else {
                request.setAttribute("errorMessage", "Không thể thay đổi trạng thái hãng sản phẩm");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "ID không hợp lệ");
        }

        showBrandList(request, response);
    }
} 