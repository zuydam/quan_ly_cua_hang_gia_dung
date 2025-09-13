/**
 * JavaScript cho quản lý biến thể sản phẩm trong modal
 */

// Quản lý biến thể sản phẩm
let currentProductId = null;
let currentProductName = null;

// Hiển thị modal quản lý biến thể
function showVariantModal(productId, productName) {
    currentProductId = productId;
    currentProductName = productName;
    document.getElementById('variantProductName').textContent = productName;
    document.getElementById('variantProductId').value = productId;
    loadVariants(productId);
}

// Tải danh sách biến thể
function loadVariants(productId) {
    const container = document.getElementById('variantsListContainer');
    if (!container) return;

    container.innerHTML = ImageManagement.getLoadingHTML();

    fetch(`ProductVariantServlet?action=getVariants&productId=${productId}`)
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                displayVariants(data.variants);
            } else {
                container.innerHTML = ImageManagement.getNoImagesHTML();
            }
        })
        .catch(error => {
            console.error('Error loading variants:', error);
            container.innerHTML = ImageManagement.getErrorHTML();
        });
}

// Hiển thị danh sách biến thể
function displayVariants(variants) {
    const container = document.getElementById('variantsListContainer');
    if (!container) return;

    let html = '';
    variants.forEach(variant => {
        html += `
            <div class="card mb-3">
                <div class="card-body">
                    <div class="row">
                        <div class="col-md-3">
                            <strong>Màu sắc:</strong> ${variant.color}
                        </div>
                        <div class="col-md-3">
                            <strong>Kích thước:</strong> ${variant.size}
                        </div>
                        <div class="col-md-3">
                            <strong>Tồn kho:</strong> ${variant.stock}
                        </div>
                        <div class="col-md-3">
                            <strong>SKU:</strong> ${variant.sku}
                        </div>
                    </div>
                    
                    <!-- Quản lý ảnh biến thể -->
                    <div class="mt-3">
                        <h6>Ảnh biến thể</h6>
                        <div id="variantImagesList_${variant.id}" class="row g-2"></div>
                        <div class="mt-2">
                            <input type="file" 
                                   id="variantImagesInput_${variant.id}" 
                                   class="form-control" 
                                   accept="image/*" 
                                   multiple>
                            <button type="button" 
                                    class="btn btn-primary btn-sm mt-2"
                                    onclick="uploadVariantImages(${variant.id})">
                                <i class="bi bi-cloud-upload"></i> Thêm ảnh
                            </button>
                        </div>
                    </div>
                    
                    <div class="mt-3">
                        <button class="btn btn-sm btn-outline-warning"
                                onclick="editVariant(${variant.id})">
                            <i class="bi bi-pencil"></i> Sửa
                        </button>
                        <button class="btn btn-sm btn-outline-danger"
                                onclick="deleteVariant(${variant.id})">
                            <i class="bi bi-trash"></i> Xóa
                        </button>
                    </div>
                </div>
            </div>
        `;
        
        // Load ảnh cho biến thể sau khi tạo container
        setTimeout(() => ImageManagement.loadVariantImages(variant.id), 100);
    });

    container.innerHTML = html || `
        <div class="alert alert-info">
            <i class="bi bi-info-circle me-2"></i>
            Chưa có biến thể nào cho sản phẩm này
        </div>
    `;
}

// Hiển thị form thêm biến thể
function showAddVariantForm() {
    const form = document.getElementById('addVariantForm');
    if (form) {
        form.style.display = 'block';
        form.scrollIntoView({ behavior: 'smooth' });
    }
}

// Ẩn form thêm biến thể
function hideAddVariantForm() {
    document.getElementById('addVariantForm').style.display = 'none';
    document.getElementById('editVariantForm').style.display = 'none';
    document.getElementById('variantsListContainer').style.display = 'block';
}

// Hiển thị form sửa biến thể
function editVariant(variantId) {
    // Implement variant editing logic
    console.log('Editing variant:', variantId);
}

// Ẩn form sửa biến thể
function hideEditVariantForm() {
    document.getElementById('addVariantForm').style.display = 'none';
    document.getElementById('editVariantForm').style.display = 'none';
    document.getElementById('variantsListContainer').style.display = 'block';
}

// Xóa biến thể
function deleteVariant(variantId) {
    if (confirm('Bạn có chắc chắn muốn xóa biến thể này?')) {
        fetch('ProductVariantServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: `action=delete&variantId=${variantId}`
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                loadVariants(document.getElementById('variantProductId').value);
            } else {
                alert('Có lỗi xảy ra khi xóa biến thể');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Có lỗi xảy ra khi xóa biến thể');
        });
    }
}

// Xử lý form thêm biến thể
document.addEventListener('DOMContentLoaded', function() {
    const variantForm = document.getElementById('variantForm');
    if (variantForm) {
        variantForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(this);
            formData.append('action', 'add');
            formData.append('productId', document.getElementById('variantProductId').value);
            
            fetch('ProductVariantServlet', {
                method: 'POST',
                body: formData,
                credentials: 'same-origin'
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Thêm biến thể thành công!');
                    this.reset();
                    hideAddVariantForm();
                    loadVariants(currentProductId);
                } else {
                    alert('Có lỗi xảy ra khi thêm biến thể: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi thêm biến thể');
            });
        });
    }

    // Xử lý form sửa biến thể
    const editVariantFormData = document.getElementById('editVariantFormData');
    if (editVariantFormData) {
        editVariantFormData.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(this);
            formData.append('action', 'update');
            
            fetch('ProductVariantServlet', {
                method: 'POST',
                body: formData,
                credentials: 'same-origin'
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Cập nhật biến thể thành công!');
                    hideEditVariantForm();
                    loadVariants(currentProductId);
                } else {
                    alert('Lỗi: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error updating variant:', error);
                alert('Lỗi khi cập nhật biến thể');
            });
        });
    }

    // Xử lý modal variant
    const variantModal = document.getElementById('variantModal');
    if (variantModal) {
        variantModal.addEventListener('show.bs.modal', function(event) {
            const button = event.relatedTarget;
            const productId = button.getAttribute('data-product-id');
            const productName = button.getAttribute('data-product-name');
            
            showVariantModal(productId, productName);
        });

        variantModal.addEventListener('hidden.bs.modal', function() {
            // Reset form khi đóng modal
            document.getElementById('addVariantForm').style.display = 'none';
            document.getElementById('editVariantForm').style.display = 'none';
            document.getElementById('variantsListContainer').style.display = 'block';
            
            const variantForm = document.getElementById('variantForm');
            if (variantForm) variantForm.reset();
            
            const editVariantFormData = document.getElementById('editVariantFormData');
            if (editVariantFormData) editVariantFormData.reset();
        });
    }
});

// Hàm định dạng tiền tệ
function formatCurrency(amount) {
    return new Intl.NumberFormat('vi-VN', {
        style: 'currency',
        currency: 'VND'
    }).format(amount);
}

// Hàm xóa dòng biến thể trong bảng (cho add/edit sản phẩm)
window.removeVariant = function(button) {
    // Tìm đến phần tử cha gần nhất có class 'variant-item' và xóa nó
    var item = button.closest('.variant-item');
    if (item) item.remove();
};

// Hàm thêm biến thể động cho form thêm sản phẩm (global)
window.addVariant = function() {
    const container = document.getElementById('variantsContainer');
    if (!container) return;
    // Tạo HTML cho một dòng biến thể mới
    const index = container.querySelectorAll('.variant-item').length;
    const html = `
        <div class="variant-item border rounded p-3 mb-2">
            <div class="row">
                <div class="col-md-4">
                    <label class="form-label">Màu sắc</label>
                    <input type="text" name="color[]" class="form-control" placeholder="Nhập màu sắc">
                </div>
                <div class="col-md-4">
                    <label class="form-label">Kích thước</label>
                    <input type="text" name="size[]" class="form-control" placeholder="Nhập size">
                </div>
                <div class="col-md-3">
                    <label class="form-label">Tồn kho</label>
                    <input type="number" name="variantStock[]" class="form-control" min="0" value="0">
                </div>
                <div class="col-md-1 d-flex align-items-end">
                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeVariant(this)">
                        <i class="bi bi-trash"></i>
                    </button>
                </div>
            </div>
            <div class="row mt-2">
                <div class="col-12">
                    <label class="form-label">Ảnh biến thể</label>
                    <input type="file" name="variantImages${index}[]" class="form-control" accept="image/*" multiple>
                </div>
            </div>
        </div>
    `;
    container.insertAdjacentHTML('beforeend', html);
}; 