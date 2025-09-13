/**
 * JavaScript cho quản lý biến thể sản phẩm
 */

// Format số tiền Việt Nam
function formatVietnameseNumber(number) {
    const numStr = Math.round(number).toString();
    let formatted = '';
    for (let i = numStr.length - 1; i >= 0; i--) {
        if (i < numStr.length - 1 && (numStr.length - 1 - i) % 3 === 0) {
            formatted = '.' + formatted;
        }
        formatted = numStr[i] + formatted;
    }
    return formatted;
}

// Format tiền tệ Việt Nam
function formatVietnameseCurrency(amount) {
    return formatVietnameseNumber(amount) + ' ₫';
}

// Load danh sách biến thể
function loadVariants(productId) {
    const container = document.getElementById('variantsContainer');
    if (!container) return;
    
    container.innerHTML = `
        <div class="text-center">
            <div class="spinner-border" role="status">
                <span class="visually-hidden">Đang tải...</span>
            </div>
            <p>Đang tải biến thể...</p>
        </div>
    `;
    
    fetch(`ProductVariantServlet?action=list&productId=${productId}`, {
        credentials: 'same-origin'
    })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                displayVariants(data.variants);
            } else {
                container.innerHTML = '<div class="alert alert-danger">Lỗi khi tải biến thể</div>';
            }
        })
        .catch(error => {
            console.error('Error:', error);
            container.innerHTML = '<div class="alert alert-danger">Lỗi kết nối</div>';
        });
}

// Hiển thị danh sách biến thể
function displayVariants(variants) {
    const container = document.getElementById('variantsContainer');
    
    if (variants.length === 0) {
        container.innerHTML = `
            <div class="alert alert-info">
                <h5>Chưa có biến thể nào</h5>
                <p>Hãy thêm biến thể đầu tiên cho sản phẩm này.</p>
            </div>
        `;
        return;
    }
    
    let html = '<div class="row">';
    variants.forEach(variant => {
        const stockStatusClass = variant.stock <= 0 ? 'stock-out' : 
                               variant.stock <= 10 ? 'stock-low' : 'stock-in';
        const stockStatusText = variant.stock <= 0 ? 'Hết hàng' : 
                               variant.stock <= 10 ? 'Sắp hết' : 'Còn hàng';
        
        html += `
            <div class="col-md-6 col-lg-4">
                <div class="variant-card">
                    <div class="variant-header">
                        <h6 class="mb-0">${variant.displayName || 'Mặc định'}</h6>
                        <span class="stock-status ${stockStatusClass}">${stockStatusText}</span>
                    </div>
                    
                    <div class="variant-info">
                        <div class="info-item">
                            <div class="info-label">SKU</div>
                            <div class="info-value">${variant.sku || 'N/A'}</div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Giá</div>
                            <div class="info-value">${formatVietnameseCurrency(variant.price)}</div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Tồn kho</div>
                            <div class="info-value">${variant.stock}</div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Trạng thái</div>
                            <div class="info-value">${variant.isActive ? 'Hoạt động' : 'Ẩn'}</div>
                        </div>
                    </div>
                    
                    <div class="d-flex flex-wrap">
                        <button class="btn btn-sm btn-outline-primary btn-variant" 
                                onclick="editVariant(${variant.id})">
                            <i class="bi bi-pencil"></i> Sửa
                        </button>
                        <button class="btn btn-sm btn-outline-warning btn-variant" 
                                onclick="updateStock(${variant.id}, ${variant.stock})">
                            <i class="bi bi-box-seam"></i> Tồn kho
                        </button>
                        <button class="btn btn-sm btn-outline-danger btn-variant" 
                                onclick="deleteVariant(${variant.id})">
                            <i class="bi bi-trash"></i> Xóa
                        </button>
                    </div>
                </div>
            </div>
        `;
    });
    html += '</div>';
    container.innerHTML = html;
}

// Thêm biến thể mới
function addVariant(formData) {
    return fetch('ProductVariantServlet', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: new URLSearchParams(formData),
        credentials: 'same-origin'
    })
    .then(response => response.json())
    .then(result => {
        if (result.success) {
            showNotification('Thêm biến thể thành công!', 'success');
            return true;
        } else {
            showNotification('Lỗi: ' + result.message, 'error');
            return false;
        }
    })
    .catch(error => {
        console.error('Error:', error);
        showNotification('Lỗi kết nối', 'error');
        return false;
    });
}

// Chỉnh sửa biến thể
function editVariant(variantId) {
    fetch(`ProductVariantServlet?action=get&variantId=${variantId}`, {
        credentials: 'same-origin'
    })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                const variant = data.variant;
                document.getElementById('editVariantId').value = variant.id;
                document.getElementById('editColor').value = variant.color || '';
                document.getElementById('editSize').value = variant.size || '';
                document.getElementById('editPrice').value = formatVietnameseNumber(variant.price) + ' ₫';
                document.getElementById('editStock').value = variant.stock;
                document.getElementById('editSku').value = variant.sku || '';
                document.getElementById('editIsActive').checked = variant.isActive;
                
                new bootstrap.Modal(document.getElementById('editVariantModal')).show();
            } else {
                showNotification('Không tìm thấy biến thể', 'error');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            showNotification('Lỗi kết nối', 'error');
        });
}

// Cập nhật biến thể
function updateVariant(formData) {
    return fetch('ProductVariantServlet', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: new URLSearchParams(formData),
        credentials: 'same-origin'
    })
    .then(response => response.json())
    .then(result => {
        if (result.success) {
            showNotification('Cập nhật biến thể thành công!', 'success');
            return true;
        } else {
            showNotification('Lỗi: ' + result.message, 'error');
            return false;
        }
    })
    .catch(error => {
        console.error('Error:', error);
        showNotification('Lỗi kết nối', 'error');
        return false;
    });
}

// Xóa biến thể
function deleteVariant(variantId) {
    if (confirm('Bạn có chắc muốn xóa biến thể này?')) {
        fetch(`ProductVariantServlet?action=delete&variantId=${variantId}`, {
            credentials: 'same-origin'
        })
            .then(response => response.json())
            .then(result => {
                if (result.success) {
                    showNotification('Xóa biến thể thành công!', 'success');
                    loadVariants(currentProductId);
                } else {
                    showNotification('Lỗi: ' + result.message, 'error');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showNotification('Lỗi kết nối', 'error');
            });
    }
}

// Cập nhật tồn kho
function updateStock(variantId, currentStock) {
    const newStock = prompt('Nhập số lượng tồn kho mới:', currentStock);
    if (newStock !== null && !isNaN(newStock) && newStock >= 0) {
        fetch('ProductVariantServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                action: 'updateStock',
                variantId: variantId,
                stock: newStock
            }),
            credentials: 'same-origin'
        })
        .then(response => response.json())
        .then(result => {
            if (result.success) {
                showNotification('Cập nhật tồn kho thành công!', 'success');
                loadVariants(currentProductId);
            } else {
                showNotification('Lỗi: ' + result.message, 'error');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            showNotification('Lỗi kết nối', 'error');
        });
    }
}

// Hiển thị thông báo
function showNotification(message, type) {
    const alertClass = type === 'success' ? 'alert-success' : 'alert-danger';
    const notification = document.createElement('div');
    notification.className = `alert ${alertClass} alert-dismissible fade show position-fixed`;
    notification.style.cssText = 'top: 20px; right: 20px; z-index: 9999; min-width: 300px;';
    notification.innerHTML = `
        ${message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    `;
    
    document.body.appendChild(notification);
    
    // Tự động ẩn sau 3 giây
    setTimeout(() => {
        if (notification.parentNode) {
            notification.remove();
        }
    }, 3000);
}

// Format input giá tiền
function formatPriceInput(input) {
    let value = input.value.replace(/[^\d]/g, '');
    if (value) {
        value = parseInt(value);
        input.value = formatVietnameseNumber(value) + ' ₫';
    }
}

// Parse giá tiền từ input
function parsePriceInput(input) {
    let value = input.value.replace(/[^\d]/g, '');
    return value ? parseInt(value) : 0;
}

// Khởi tạo event listeners
document.addEventListener('DOMContentLoaded', function() {
    // Event listeners cho input giá tiền
    const priceInputs = document.querySelectorAll('input[name="price"]');
    priceInputs.forEach(input => {
        input.addEventListener('input', function() {
            formatPriceInput(this);
        });
        
        input.addEventListener('blur', function() {
            const value = parsePriceInput(this);
            if (value > 0) {
                this.value = formatVietnameseNumber(value) + ' ₫';
            }
        });
        
        input.addEventListener('focus', function() {
            const value = parsePriceInput(this);
            if (value > 0) {
                this.value = value.toString();
            }
        });
    });
    
    // Form submit handlers
    const addVariantForm = document.getElementById('addVariantForm');
    if (addVariantForm) {
        addVariantForm.addEventListener('submit', function(e) {
            e.preventDefault();
            const formData = new FormData(this);
            const data = Object.fromEntries(formData);
            
            addVariant(data).then(success => {
                if (success) {
                    bootstrap.Modal.getInstance(document.getElementById('addVariantModal')).hide();
                    this.reset();
                    loadVariants(currentProductId);
                }
            });
        });
    }
    
    const editVariantForm = document.getElementById('editVariantForm');
    if (editVariantForm) {
        editVariantForm.addEventListener('submit', function(e) {
            e.preventDefault();
            const formData = new FormData(this);
            const data = Object.fromEntries(formData);
            data.isActive = document.getElementById('editIsActive').checked;
            
            updateVariant(data).then(success => {
                if (success) {
                    bootstrap.Modal.getInstance(document.getElementById('editVariantModal')).hide();
                    loadVariants(currentProductId);
                }
            });
        });
    }
}); 