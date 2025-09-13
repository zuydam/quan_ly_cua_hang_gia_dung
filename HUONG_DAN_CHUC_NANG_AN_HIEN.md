# Hướng Dẫn Chức Năng Ẩn/Hiện Danh Mục và Hãng Sản Phẩm

## 📋 Tổng Quan

Chức năng này cho phép admin ẩn/hiện danh mục và hãng sản phẩm. Khi ẩn một danh mục hoặc hãng, tất cả sản phẩm thuộc danh mục/hãng đó cũng sẽ tự động bị ẩn.

## 🗄️ Thay Đổi Cơ Sở Dữ Liệu

### 1. Thêm cột status vào bảng category và brand

Chạy script SQL: `add-status-columns.sql`

```sql
-- Thêm cột status vào bảng category
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Thêm cột status vào bảng brand  
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL;
```

### 2. Giá trị status
- `'active'`: Hiển thị (mặc định)
- `'hidden'`: Ẩn

## 🔧 Thay Đổi Code

### 1. Model Classes

#### Category.java
```java
private String status;

// Constructor, getter, setter
public String getStatus() { return status; }
public void setStatus(String status) { this.status = status; }
```

#### Brand.java  
```java
private String status;

// Constructor, getter, setter
public String getStatus() { return status; }
public void setStatus(String status) { this.status = status; }
```

### 2. DAO Classes

#### CategoryDAO.java
```java
// Lấy danh mục active cho user
public List<Category> getActiveCategories() {
    List<Category> categories = new ArrayList<>();
    String query = "SELECT * FROM category WHERE status = 'active' ORDER BY id";
    // Implementation...
}

// Toggle trạng thái danh mục và sản phẩm liên quan
public boolean toggleCategoryStatus(int id) {
    // Transaction để update cả category và products
    // Implementation...
}
```

#### BrandDAO.java
```java
// Lấy hãng active cho user
public List<Brand> getActiveBrands() {
    List<Brand> brands = new ArrayList<>();
    String query = "SELECT * FROM brand WHERE status = 'active' ORDER BY id";
    // Implementation...
}

// Toggle trạng thái hãng và sản phẩm liên quan
public boolean toggleBrandStatus(int id) {
    // Transaction để update cả brand và products
    // Implementation...
}
```

#### ProductDAO.java
```java
// Chỉ lấy sản phẩm từ danh mục/hãng active
public List<Product> getAllProducts() {
    String query = "SELECT p.*, b.name AS brand_name FROM product p " +
                   "LEFT JOIN brand b ON p.brand_id = b.id " +
                   "LEFT JOIN category c ON p.category_id = c.id " +
                   "WHERE p.status = 'active' AND (c.status = 'active' OR c.status IS NULL) " +
                   "AND (b.status = 'active' OR b.status IS NULL) " +
                   "ORDER BY p.id DESC";
    // Implementation...
}
```

### 3. Servlet Classes

#### CategoryServlet.java
```java
// Thêm action toggleStatus
case "toggleStatus":
    handleToggleStatus(request, response);
    break;

// Sửa deleteCategory để sử dụng toggle
private void handleDeleteCategory(HttpServletRequest request, HttpServletResponse response) {
    // Thay categoryDAO.deleteCategory(id) bằng categoryDAO.toggleCategoryStatus(id)
}
```

#### BrandServlet.java
```java
// Thêm action toggleStatus  
case "toggleStatus":
    toggleBrandStatus(request, response);
    break;

// Sửa deleteBrand để sử dụng toggle
private void deleteBrand(HttpServletRequest request, HttpServletResponse response) {
    // Thay brandDAO.deleteBrand(id) bằng brandDAO.toggleBrandStatus(id)
}
```

### 4. JSP Files

#### admin-layout.jsp
```html
<!-- Thêm cột Trạng thái -->
<th>Trạng thái</th>

<!-- Hiển thị badge trạng thái -->
<td data-label="Trạng thái">
    <% if ("active".equals(c.getStatus())) { %>
        <span class="badge text-bg-success">Hiển thị</span>
    <% } else { %>
        <span class="badge text-bg-secondary">Ẩn</span>
    <% } %>
</td>

<!-- Thêm nút toggle -->
<form action="CategoryServlet" method="post" class="d-inline">
    <input type="hidden" name="action" value="toggleStatus">
    <input type="hidden" name="id" value="<%= c.getId() %>">
    <button type="submit" class="btn btn-sm btn-outline-warning" title="Ẩn/Hiện">
        <i class="bi bi-eye-slash"></i>
    </button>
</form>
```

#### products.jsp (và các trang user khác)
```jsp
// Thay getAllCategories() bằng getActiveCategories()
List<Category> categoryList = categoryDAO.getActiveCategories();
```

## 🎯 Cách Sử Dụng

### 1. Cài Đặt
1. **Thiết lập cơ bản**: Chạy script `add-status-columns.sql` để thêm cột status
2. **Test logic đơn giản**: Chạy script `test-simple-logic.sql` để kiểm tra logic hoạt động
3. **Nếu gặp lỗi "Data truncated"**: Chạy thêm script `fix-status-column-size.sql`
4. **Deploy lại ứng dụng**

### 2. Sử Dụng Admin Panel
1. Truy cập: `http://localhost:8080/FashionShop-main/CategoryServlet`
2. Chọn tab "Quản lý hãng" hoặc "Quản lý danh mục"
3. Nhấn nút có icon mắt để ẩn/hiện
4. Trạng thái sẽ thay đổi và sản phẩm sẽ tự động ẩn/hiện

### 3. Kiểm Tra Kết Quả
1. Chạy script `check-status-data.sql` để xem trạng thái
2. Truy cập trang user để xác nhận chỉ hiển thị danh mục/hãng active

## 🔍 Kiểm Tra Dữ Liệu

### Script SQL:

#### 1. Thiết lập cơ bản: `add-status-columns.sql`
```sql
-- Script thêm cột status cho bảng category và brand
-- Thêm cột status vào bảng category
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Thêm cột status vào bảng brand  
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL;
```

#### 2. Kiểm tra trạng thái: `check-status-data.sql`
```sql
-- Kiểm tra trạng thái categories
SELECT id, name, status FROM category ORDER BY id;

-- Kiểm tra trạng thái brands  
SELECT id, name, status FROM brand ORDER BY id;

-- Đếm số lượng theo trạng thái
SELECT 'Product' as table_name, status, COUNT(*) as count FROM product GROUP BY status
UNION ALL
SELECT 'Category' as table_name, status, COUNT(*) as count FROM category GROUP BY status
UNION ALL  
SELECT 'Brand' as table_name, status, COUNT(*) as count FROM brand GROUP BY status;
```

## ⚠️ Lưu Ý Quan Trọng

### 1. Logic Đơn Giản
- Khi ẩn danh mục/hãng → chỉ thay đổi status của danh mục/hãng đó
- Khi hiện danh mục/hãng → chỉ thay đổi status của danh mục/hãng đó
- ProductDAO sẽ tự động filter sản phẩm dựa trên status của category/brand
- Không sử dụng transaction phức tạp, chỉ update đơn giản

### 2. Bảo Mật
- User chỉ thấy danh mục/hãng có status = 'active'
- Admin có thể thấy và quản lý tất cả trạng thái

### 3. Lỗi Đã Sửa
- ✅ Lỗi "Cannot forward after response has been committed" trong BrandServlet
- ✅ Sửa deleteBrand/deleteCategory để sử dụng toggle thay vì xóa thật
- ✅ Cập nhật tất cả trang user để sử dụng getActiveCategories()
- ✅ Sửa lỗi "Data truncated for column 'status'" - xử lý NULL và empty values
- ✅ Cải thiện logic getCategoryStatus/getBrandStatus để xử lý NULL values

## 🚀 Kết Quả

Chức năng ẩn/hiện đã hoạt động hoàn chỉnh với:
- ✅ Giao diện admin thân thiện
- ✅ Logic cascade tự động  
- ✅ Bảo mật dữ liệu
- ✅ Xử lý lỗi đầy đủ
- ✅ Tài liệu hướng dẫn chi tiết 