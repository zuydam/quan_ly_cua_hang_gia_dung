package controller;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.RequestDispatcher;
import dao.ProductDAO;
import model.Product;
import dao.CategoryDAO;
import model.Category;
import java.util.ArrayList;
import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import java.lang.reflect.Type;
import dao.ProductImageDAO;
import model.ProductImage;
import model.VariantImage;
import jakarta.servlet.annotation.MultipartConfig;

@WebServlet(name = "ProductServlet", urlPatterns = {"/ProductServlet"})
@MultipartConfig
public class ProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String action = request.getParameter("action");
            if ("delete".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                try {
                    productDAO.deleteProduct(id);
                    request.setAttribute("productSuccessMessage", "Xóa sản phẩm thành công!");
                } catch (Exception e) {
                    request.setAttribute("productErrorMessage", "Xóa sản phẩm thất bại. Lỗi: " + e.getMessage());
                }
                // Sau khi xóa, load lại danh sách sản phẩm và forward về đúng view
                List<Product> products = productDAO.getAllProductsForAdmin();
                CategoryDAO categoryDAO = new CategoryDAO();
                dao.BrandDAO brandDAO = new dao.BrandDAO();
                List<Category> categoryList = categoryDAO.getAllCategories();
                List<model.Brand> brandList = brandDAO.getAllBrands();
                request.setAttribute("products", products);
                request.setAttribute("categoryList", categoryList);
                request.setAttribute("brandList", brandList);
                request.setAttribute("view", "product");
                request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                return;
            } else if ("edit".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                Product product = productDAO.getProductById(id);
                ProductImageDAO imageDAO = new ProductImageDAO();
                List<ProductImage> productImages = imageDAO.getImagesByProductId(id);
                request.setAttribute("product", product);
                request.setAttribute("productImages", productImages);
                request.setAttribute("view", "product");
                request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                return;
            } else if ("viewDeleted".equals(action)) {
                List<Product> deletedList = productDAO.getDeletedProducts();
                request.setAttribute("deletedProductList", deletedList);
                request.getRequestDispatcher("deleted-products.jsp").forward(request, response);
                return;
            } else if ("restore".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                productDAO.restoreProduct(id);
                response.sendRedirect("ProductServlet?action=viewDeleted");
                return;
            } else {
                // ✅ Hiển thị danh sách sản phẩm trong layout admin
                List<Product> products = productDAO.getAllProductsForAdmin();
                CategoryDAO categoryDAO = new CategoryDAO();
                dao.BrandDAO brandDAO = new dao.BrandDAO();
                List<Category> categoryList = categoryDAO.getAllCategories();
                List<model.Brand> brandList = brandDAO.getAllBrands();
                request.setAttribute("products", products);
                request.setAttribute("categoryList", categoryList);
                request.setAttribute("brandList", brandList);
                request.setAttribute("view", "product");  // 👈 phần view bên trong layout
                request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                return;
            }
        } catch (Exception e) {
            request.setAttribute("productErrorMessage", "Lỗi: " + e.getMessage());
            List<Product> products = productDAO.getAllProductsForAdmin();
            CategoryDAO categoryDAO = new CategoryDAO();
            dao.BrandDAO brandDAO = new dao.BrandDAO();
            List<Category> categoryList = categoryDAO.getAllCategories();
            List<model.Brand> brandList = brandDAO.getAllBrands();
            request.setAttribute("products", products);
            request.setAttribute("categoryList", categoryList);
            request.setAttribute("brandList", brandList);
            request.setAttribute("view", "product");
            request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            // Phân quyền: chỉ cho phép admin/staff
            String role = (String) request.getSession().getAttribute("role");
            if (role == null || (!role.equals("admin") && !role.equals("staff"))) {
                response.sendRedirect("login.jsp");
                return;
            }
            String action = request.getParameter("action");
            String currentView = request.getParameter("view");
            if (currentView == null || currentView.isEmpty()) currentView = "product";
            String imageUrl = request.getParameter("imageUrl");
            String newImageUrl = request.getParameter("newImageUrl");
            
            if ("add".equals(action) || "update".equals(action)) {
                String productIdStr = request.getParameter("productId");
                String name = request.getParameter("name");
                String priceStr = request.getParameter("price");
                String stockStr = request.getParameter("stock");
                String description = request.getParameter("description");
                String categoryIdStr = request.getParameter("categoryId");
                String brandIdStr = request.getParameter("brandId");
                String material = request.getParameter("material");
                String origin = request.getParameter("origin");
                String warrantyMonthsStr = request.getParameter("warrantyMonths");
                String power = request.getParameter("power");
                String model = request.getParameter("model");
                Integer categoryId = null;
                Integer brandId = null;
                Integer warrantyMonths = null;
                String categoryName = "";
                String status = request.getParameter("status");
                if (status == null || status.trim().isEmpty()) status = "active";
                
                if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
                    try { 
                        categoryId = Integer.parseInt(categoryIdStr); 
                        // Lấy tên category từ database
                        CategoryDAO categoryDAO = new CategoryDAO();
                        Category category = categoryDAO.getCategoryById(categoryId);
                        if (category != null) {
                            categoryName = category.getName();
                        }
                    } catch (Exception ex) { 
                        categoryId = null; 
                    }
                }
                
                if (brandIdStr != null && !brandIdStr.isEmpty()) {
                    try { 
                        brandId = Integer.parseInt(brandIdStr); 
                    } catch (Exception ex) { 
                        brandId = null; 
                    }
                }
                
                if (warrantyMonthsStr != null && !warrantyMonthsStr.isEmpty()) {
                    try { 
                        warrantyMonths = Integer.parseInt(warrantyMonthsStr); 
                    } catch (Exception ex) { 
                        warrantyMonths = null; 
                    }
                }
                
                if (name == null || name.trim().isEmpty() || priceStr == null || priceStr.trim().isEmpty() || 
                    stockStr == null || stockStr.trim().isEmpty() || categoryId == null) {
                    request.setAttribute("errorMessage", "Vui lòng nhập đầy đủ thông tin bắt buộc!");
                    request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                    return;
                }
                
                double price = 0;
                int stock = 0;
                try { 
                    price = Double.parseDouble(priceStr); 
                    stock = Integer.parseInt(stockStr);
                } catch (Exception ex) {}
                
                if (price <= 0) {
                    request.setAttribute("errorMessage", "Giá sản phẩm phải lớn hơn 0!");
                    request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                    return;
                }
                
                if (stock < 0) {
                    request.setAttribute("errorMessage", "Tồn kho phải >= 0!");
                    request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                    return;
                }
                
                if (stock == 0) {
                    status = "out_of_stock";
                } else if (stock > 0 && "out_of_stock".equals(status)) {
                    status = "active";
                }
                
                if ("add".equals(action)) {
                    // Luôn để id tự động sinh, không lấy từ form
                    Product product = new Product(0, name, price, description, categoryId);
                    product.setStock(stock);
                    product.setStatus(status);
                    product.setBrandId(brandId);
                    product.setMaterial(material);
                    product.setOrigin(origin);
                    product.setWarrantyMonths(warrantyMonths);
                    product.setPower(power);
                    product.setModel(model);
                    try {
                        int insertedProductId = productDAO.addProduct(product);
                        System.out.println("[LOG] Inserted Product ID: " + insertedProductId);
                        if (insertedProductId > 0) {
                            ProductImageDAO imageDAO = new ProductImageDAO();
                            // Lưu ảnh chính
                            if (imageUrl != null && !imageUrl.trim().isEmpty()) {
                                System.out.println("[LOG] Lưu ảnh chính: productId=" + insertedProductId + ", url=" + imageUrl.trim());
                                ProductImage mainImage = new ProductImage();
                                mainImage.setProductId(insertedProductId);
                                mainImage.setImageUrl(imageUrl.trim());
                                mainImage.setAltText(request.getParameter("altText"));
                                mainImage.setMain(true);
                                try {
                                    imageDAO.addImage(mainImage);
                                } catch (Exception ex) {
                                    ex.printStackTrace();
                                    request.setAttribute("productErrorMessage", "Lỗi khi lưu ảnh chính: " + ex.getMessage());
                                }
                            }
                            // Lưu ảnh phụ
                            String[] additionalImageUrls = request.getParameterValues("additionalImageUrls[]");
                            String[] additionalAltTexts = request.getParameterValues("additionalAltTexts[]");
                            if (additionalImageUrls != null) {
                                for (int i = 0; i < additionalImageUrls.length; i++) {
                                    String url = additionalImageUrls[i].trim();
                                    if (!url.isEmpty()) {
                                        System.out.println("[LOG] Lưu ảnh phụ: productId=" + insertedProductId + ", url=" + url);
                                        ProductImage additionalImage = new ProductImage();
                                        additionalImage.setProductId(insertedProductId);
                                        additionalImage.setImageUrl(url);
                                        additionalImage.setAltText(additionalAltTexts != null && i < additionalAltTexts.length ? additionalAltTexts[i] : "");
                                        additionalImage.setMain(false);
                                        try {
                                            imageDAO.addImage(additionalImage);
                                        } catch (Exception ex) {
                                            ex.printStackTrace();
                                            request.setAttribute("productErrorMessage", "Lỗi khi lưu ảnh phụ: " + ex.getMessage());
                                        }
                                    }
                                }
                            }
                        }
                        request.setAttribute("productSuccessMessage", "Thêm sản phẩm thành công!");
                    } catch (Exception ex) {
                        request.setAttribute("productErrorMessage", "Lỗi khi thêm sản phẩm: " + ex.getMessage());
                    }
                    List<Product> products = productDAO.getAllProductsForAdmin();
                    CategoryDAO categoryDAO = new CategoryDAO();
                    dao.BrandDAO brandDAO = new dao.BrandDAO();
                    List<Category> categoryList = categoryDAO.getAllCategories();
                    List<model.Brand> brandList = brandDAO.getAllBrands();
                    request.setAttribute("products", products);
                    request.setAttribute("categoryList", categoryList);
                    request.setAttribute("brandList", brandList);
                    request.setAttribute("view", "product");
                    request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                    return;
                } else { // update
                    int id = Integer.parseInt(request.getParameter("id"));
                    // Kiểm tra trùng tên khi sửa (loại trừ chính nó)
                    if (productDAO.isProductNameExists(name, id)) {
                        request.setAttribute("errorMessage", "Tên sản phẩm đã tồn tại, vui lòng chọn tên khác!");
                        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                        return;
                    }
                    Product product = new Product(id, name, price, description, categoryId);
                    product.setStock(stock);
                    product.setStatus(status);
                    product.setBrandId(brandId);
                    product.setMaterial(material);
                    product.setOrigin(origin);
                    product.setWarrantyMonths(warrantyMonths);
                    product.setPower(power);
                    product.setModel(model);
                    // Sử dụng newImageUrl nếu có, nếu không thì dùng imageUrl
                    String imageUrlToUse = (newImageUrl != null && !newImageUrl.trim().isEmpty()) ? newImageUrl : imageUrl;
                    if (handleProductUpdate(request, response, product, imageUrlToUse)) {
                        // Bổ sung: Thêm ảnh phụ mới khi sửa sản phẩm
                        String[] newAdditionalImageUrls = request.getParameterValues("newAdditionalImageUrls[]");
                        String[] newAdditionalAltTexts = request.getParameterValues("newAdditionalAltTexts[]");
                        if (newAdditionalImageUrls != null && id > 0) {
                            ProductImageDAO imageDAO = new ProductImageDAO();
                            for (int i = 0; i < newAdditionalImageUrls.length; i++) {
                                String url = newAdditionalImageUrls[i].trim();
                                if (!url.isEmpty()) {
                                    System.out.println("[LOG] Lưu ảnh phụ mới: productId=" + id + ", url=" + url);
                                    ProductImage additionalImage = new ProductImage();
                                    additionalImage.setProductId(id);
                                    additionalImage.setImageUrl(url);
                                    additionalImage.setAltText(newAdditionalAltTexts != null && i < newAdditionalAltTexts.length ? newAdditionalAltTexts[i] : "");
                                    additionalImage.setMain(false);
                                    try {
                                        imageDAO.addImage(additionalImage);
                                    } catch (Exception ex) {
                                        ex.printStackTrace();
                                        request.setAttribute("productErrorMessage", "Lỗi khi lưu ảnh phụ mới: " + ex.getMessage());
                                    }
                                }
                            }
                        }
                        List<Product> products = productDAO.getAllProductsForAdmin();
                        CategoryDAO categoryDAO = new CategoryDAO();
                        dao.BrandDAO brandDAO = new dao.BrandDAO();
                        List<Category> categoryList = categoryDAO.getAllCategories();
                        List<model.Brand> brandList = brandDAO.getAllBrands();
                        request.setAttribute("products", products);
                        request.setAttribute("categoryList", categoryList);
                        request.setAttribute("brandList", brandList);
                        request.setAttribute("view", "product");
                        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                        return;
                    } else {
                        // Nếu cập nhật thất bại, quay lại trang edit với thông báo lỗi
                        request.setAttribute("product", product);
                        request.setAttribute("view", "product");
                        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
                        return;
                    }
                }
            } else if ("updateStatus".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                String status = request.getParameter("status");
                if (status == null || status.trim().isEmpty()) status = "active";
                productDAO.updateStatus(id, status);
                response.sendRedirect("ProductServlet?action=" + currentView);
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Lỗi hệ thống: " + e.getMessage());
            String currentView = request.getParameter("view");
            if (currentView == null || currentView.isEmpty()) currentView = "product";
            request.setAttribute("view", currentView);
            request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
        }
    }

    private boolean handleProductUpdate(HttpServletRequest request, HttpServletResponse response, Product product, String imageUrl) throws ServletException, IOException {
        try {
            System.out.println("[LOG] Sửa sản phẩm: id=" + product.getId());
            productDAO.updateProduct(product);
            // Nếu có URL ảnh mới, lưu vào bảng product_image và đặt làm ảnh chính
            if (imageUrl != null && !imageUrl.trim().isEmpty()) {
                ProductImageDAO imageDAO = new ProductImageDAO();
                // Đặt tất cả ảnh cũ is_main = false
                List<ProductImage> oldImages = imageDAO.getImagesByProductId(product.getId());
                for (ProductImage img : oldImages) {
                    if (img.isMain()) {
                        img.setMain(false);
                        imageDAO.updateImage(img);
                    }
                }
                System.out.println("[LOG] Lưu ảnh chính mới khi sửa: productId=" + product.getId() + ", url=" + imageUrl.trim());
                // Thêm ảnh chính mới
                ProductImage mainImage = new ProductImage();
                mainImage.setProductId(product.getId());
                mainImage.setImageUrl(imageUrl.trim());
                mainImage.setAltText(request.getParameter("altText"));
                mainImage.setMain(true);
                boolean imageSaved = false;
                try {
                    imageSaved = imageDAO.addImage(mainImage);
                } catch (Exception ex) {
                    ex.printStackTrace();
                    request.setAttribute("productErrorMessage", "Lỗi khi lưu ảnh sản phẩm: " + ex.getMessage());
                    return false;
                }
                if (!imageSaved) {
                    request.setAttribute("productErrorMessage", "Lưu ảnh sản phẩm thất bại! Vui lòng kiểm tra lại URL ảnh hoặc liên hệ quản trị viên.");
                    return false;
                }
            }
            request.setAttribute("productSuccessMessage", "Cập nhật sản phẩm thành công!");
            return true;
        } catch (Exception ex) {
            request.setAttribute("productErrorMessage", "Lỗi khi cập nhật sản phẩm: " + ex.getMessage());
            return false;
        }
    }
}
