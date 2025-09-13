/**
 * Shared image management functionality for products and variants
 */

const ImageManagement = {
    // Constants
    PREVIEW_IMAGE_HEIGHT: '80px',
    MAX_FILE_SIZE: 5 * 1024 * 1024, // 5MB
    ALLOWED_TYPES: ['image/jpeg', 'image/png', 'image/gif'],
    
    // Shared utility functions
    validateImage(file) {
        if (!this.ALLOWED_TYPES.includes(file.type)) {
            throw new Error('Định dạng ảnh không hợp lệ. Chỉ chấp nhận JPG, PNG, GIF.');
        }
        if (file.size > this.MAX_FILE_SIZE) {
            throw new Error('Kích thước ảnh quá lớn. Tối đa 5MB.');
        }
        return true;
    },

    createImagePreview(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = (e) => {
                const img = document.createElement('img');
                img.src = e.target.result;
                img.className = 'img-thumbnail m-1';
                img.style.height = this.PREVIEW_IMAGE_HEIGHT;
                img.style.objectFit = 'cover';
                resolve(img);
            };
            reader.onerror = reject;
            reader.readAsDataURL(file);
        });
    },

    // Image preview handler for both products and variants
    async handleImagePreview(input, previewContainerId) {
        const container = document.getElementById(previewContainerId);
        container.innerHTML = '';

        if (input.files && input.files.length > 0) {
            try {
                for (const file of input.files) {
                    this.validateImage(file);
                    const img = await this.createImagePreview(file);
                    container.appendChild(img);
                }
            } catch (error) {
                alert(error.message);
                input.value = ''; // Clear the input
                container.innerHTML = '';
            }
        }
    },

    // Product image management
    async loadProductImages(productId) {
        const container = document.getElementById('productImagesList');
        if (!container) return;

        container.innerHTML = this.getLoadingHTML();

        try {
            const response = await fetch(`ProductImageServlet?action=getImages&productId=${productId}`);
            const data = await response.json();
            
            if (data.success) {
                this.displayProductImages(data.images);
            } else {
                container.innerHTML = this.getNoImagesHTML();
            }
        } catch (error) {
            console.error('Error loading product images:', error);
            container.innerHTML = this.getErrorHTML();
        }
    },

    displayProductImages(images) {
        const container = document.getElementById('productImagesList');
        if (!container) return;

        let html = '';
        images.forEach(img => {
            html += `
                <div class="col-md-3">
                    <div class="card">
                        <img src="data:${img.imageType || 'image/jpeg'};base64,${img.imageData}" 
                             class="card-img-top" 
                             alt="${img.altText || 'Product image'}"
                             style="height: 120px; object-fit: cover;" />
                        <div class="card-body p-2">
                            <input type="text" 
                                   class="form-control form-control-sm mb-1" 
                                   value="${img.altText || ''}" 
                                   onchange="ImageManagement.updateAltText(${img.id}, this.value)"
                                   placeholder="Mô tả ảnh">
                            <div class="btn-group w-100">
                                <button class="btn btn-sm btn-outline-primary" 
                                        onclick="ImageManagement.setMainImage(${img.productId}, ${img.id})"
                                        ${img.isMain ? 'disabled' : ''}>
                                    ${img.isMain ? '<i class="bi bi-star-fill"></i>' : '<i class="bi bi-star"></i>'} 
                                    ${img.isMain ? 'Ảnh chính' : 'Đặt làm chính'}
                                </button>
                                <button class="btn btn-sm btn-outline-danger" 
                                        onclick="ImageManagement.deleteImage(${img.id})">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;
        });
        container.innerHTML = html || this.getNoImagesHTML();
    },

    // Variant image management
    async loadVariantImages(variantId) {
        const container = document.getElementById('variantImagesList');
        if (!container) return;

        container.innerHTML = this.getLoadingHTML();

        try {
            const response = await fetch(`VariantImageServlet?action=getImages&variantId=${variantId}`);
            const data = await response.json();
            
            if (data.success) {
                this.displayVariantImages(data.images);
            } else {
                container.innerHTML = this.getNoImagesHTML();
            }
        } catch (error) {
            console.error('Error loading variant images:', error);
            container.innerHTML = this.getErrorHTML();
        }
    },

    displayVariantImages(images) {
        const container = document.getElementById('variantImagesList');
        if (!container) return;

        let html = '';
        images.forEach(img => {
            html += `
                <div class="col-md-3">
                    <div class="card">
                        <img src="data:${img.imageType || 'image/jpeg'};base64,${img.imageData}" 
                             class="card-img-top" 
                             alt="${img.altText || 'Variant image'}"
                             style="height: 120px; object-fit: cover;" />
                        <div class="card-body p-2">
                            <input type="text" 
                                   class="form-control form-control-sm mb-1" 
                                   value="${img.altText || ''}" 
                                   onchange="ImageManagement.updateVariantAltText(${img.id}, this.value)"
                                   placeholder="Mô tả ảnh">
                            <div class="btn-group w-100">
                                <button class="btn btn-sm btn-outline-primary" 
                                        onclick="ImageManagement.setMainVariantImage(${img.variantId}, ${img.id})"
                                        ${img.isMain ? 'disabled' : ''}>
                                    ${img.isMain ? '<i class="bi bi-star-fill"></i>' : '<i class="bi bi-star"></i>'} 
                                    ${img.isMain ? 'Ảnh chính' : 'Đặt làm chính'}
                                </button>
                                <button class="btn btn-sm btn-outline-danger" 
                                        onclick="ImageManagement.deleteVariantImage(${img.id})">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;
        });
        container.innerHTML = html || this.getNoImagesHTML();
    },

    // Image upload handlers
    async uploadProductImages(formData) {
        return this.uploadImages('ProductImageServlet', formData);
    },

    async uploadVariantImages(formData) {
        return this.uploadImages('VariantImageServlet', formData);
    },

    async uploadImages(servlet, formData) {
        try {
            const response = await fetch(servlet, {
                method: 'POST',
                body: formData,
                credentials: 'same-origin'
            });
            const data = await response.json();
            
            if (data.success) {
                alert('Tải lên ảnh thành công!');
                return true;
            } else {
                alert('Lỗi: ' + data.message);
                return false;
            }
        } catch (error) {
            console.error('Error uploading images:', error);
            alert('Lỗi khi tải lên ảnh');
            return false;
        }
    },

    // Image actions
    async setMainImage(productId, imageId) {
        await this.updateImageStatus('ProductImageServlet', 'setMainImage', { productId, imageId });
    },

    async setMainVariantImage(variantId, imageId) {
        await this.updateImageStatus('VariantImageServlet', 'setMainImage', { variantId, imageId });
    },

    async deleteImage(imageId) {
        if (confirm('Bạn có chắc chắn muốn xóa ảnh này?')) {
            await this.updateImageStatus('ProductImageServlet', 'deleteImage', { imageId });
        }
    },

    async deleteVariantImage(imageId) {
        if (confirm('Bạn có chắc chắn muốn xóa ảnh này?')) {
            await this.updateImageStatus('VariantImageServlet', 'deleteImage', { imageId });
        }
    },

    async updateAltText(imageId, altText) {
        await this.updateImageStatus('ProductImageServlet', 'updateImage', { id: imageId, altText });
    },

    async updateVariantAltText(imageId, altText) {
        await this.updateImageStatus('VariantImageServlet', 'updateImage', { id: imageId, altText });
    },

    // Helper for image status updates
    async updateImageStatus(servlet, action, params) {
        try {
            const response = await fetch(servlet, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: Object.entries(params)
                    .map(([key, value]) => `${key}=${encodeURIComponent(value)}`)
                    .join('&')
            });
            const data = await response.json();
            
            if (data.success) {
                if (servlet === 'ProductImageServlet') {
                    this.loadProductImages(params.productId || document.getElementById('editProductId').value);
                } else {
                    this.loadVariantImages(params.variantId || document.getElementById('editVariantId').value);
                }
            } else {
                alert('Lỗi: ' + data.message);
            }
        } catch (error) {
            console.error('Error updating image status:', error);
            alert('Lỗi khi cập nhật ảnh');
        }
    },

    // HTML templates
    getLoadingHTML() {
        return `
            <div class="text-center">
                <div class="spinner-border" role="status">
                    <span class="visually-hidden">Đang tải...</span>
                </div>
                <p>Đang tải ảnh...</p>
            </div>
        `;
    },

    getNoImagesHTML() {
        return `
            <div class="alert alert-info">
                <i class="bi bi-info-circle me-2"></i>
                Chưa có ảnh nào
            </div>
        `;
    },

    getErrorHTML() {
        return `
            <div class="alert alert-danger">
                <i class="bi bi-exclamation-triangle me-2"></i>
                Lỗi khi tải ảnh
            </div>
        `;
    }
};

// Export for use in other files
window.ImageManagement = ImageManagement;