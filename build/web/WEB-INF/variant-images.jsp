<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Quản lý hình ảnh biến thể</title>
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet" type="text/css"/>
    <style>
        .image-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 1rem;
            padding: 1rem;
        }
        .image-item {
            position: relative;
            border: 1px solid #ddd;
            padding: 0.5rem;
            text-align: center;
        }
        .image-item img {
            max-width: 100%;
            height: auto;
        }
        .image-actions {
            margin-top: 0.5rem;
            display: flex;
            justify-content: center;
            gap: 0.5rem;
        }
        .upload-section {
            margin: 1rem;
            padding: 1rem;
            border: 2px dashed #ddd;
            text-align: center;
        }
        .main-badge {
            position: absolute;
            top: 0.5rem;
            right: 0.5rem;
            background-color: #4CAF50;
            color: white;
            padding: 0.25rem 0.5rem;
            border-radius: 3px;
        }
        .drag-handle {
            cursor: move;
            padding: 0.25rem;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Quản lý hình ảnh biến thể</h1>
        
        <div class="upload-section">
            <h3>Tải lên hình ảnh mới</h3>
            <form id="uploadForm" enctype="multipart/form-data">
                <input type="file" name="image" accept="image/*" required>
                <button type="submit">Tải lên</button>
            </form>
        </div>

        <div class="image-grid" id="imageGrid">
            <c:forEach items="${images}" var="image">
                <div class="image-item" data-id="${image.id}">
                    <c:if test="${image.main}">
                        <span class="main-badge">Ảnh chính</span>
                    </c:if>
                    <img src="${pageContext.request.contextPath}/admin/variant-image/main/${image.variantId}" alt="Variant image">
                    <div class="image-actions">
                        <span class="drag-handle">⋮</span>
                        <button onclick="setMainImage(${image.id}, ${image.variantId})" ${image.main ? 'disabled' : ''}>
                            Đặt làm ảnh chính
                        </button>
                        <button onclick="deleteImage(${image.id})" class="delete-btn">Xóa</button>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <script>
        // File upload handling
        document.getElementById('uploadForm').addEventListener('submit', async (e) => {
            e.preventDefault();
            const formData = new FormData(e.target);
            formData.append('action', 'upload');
            formData.append('variantId', new URLSearchParams(window.location.search).get('variantId'));
            
            try {
                const response = await fetch('${pageContext.request.contextPath}/admin/variant-image', {
                    method: 'POST',
                    body: formData
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Upload failed');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('Upload failed');
            }
        });

        // Set main image
        async function setMainImage(imageId, variantId) {
            try {
                const response = await fetch('${pageContext.request.contextPath}/admin/variant-image', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: `action=setMain&imageId=${imageId}&variantId=${variantId}`
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Failed to set main image');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('Failed to set main image');
            }
        }

        // Delete image
        async function deleteImage(imageId) {
            if (!confirm('Bạn có chắc chắn muốn xóa ảnh này?')) {
                return;
            }
            
            try {
                const response = await fetch(`${pageContext.request.contextPath}/admin/variant-image?imageId=${imageId}`, {
                    method: 'DELETE'
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Failed to delete image');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('Failed to delete image');
            }
        }

        // Drag and drop reordering
        let dragSrcEl = null;
        const items = document.querySelectorAll('.image-item');

        items.forEach(item => {
            item.addEventListener('dragstart', handleDragStart);
            item.addEventListener('dragover', handleDragOver);
            item.addEventListener('drop', handleDrop);
            item.addEventListener('dragend', handleDragEnd);
        });

        function handleDragStart(e) {
            dragSrcEl = this;
            e.dataTransfer.effectAllowed = 'move';
            e.dataTransfer.setData('text/html', this.innerHTML);
        }

        function handleDragOver(e) {
            if (e.preventDefault) {
                e.preventDefault();
            }
            e.dataTransfer.dropEffect = 'move';
            return false;
        }

        async function handleDrop(e) {
            if (e.stopPropagation) {
                e.stopPropagation();
            }
            
            if (dragSrcEl !== this) {
                const allItems = [...document.querySelectorAll('.image-item')];
                const oldIndex = allItems.indexOf(dragSrcEl);
                const newIndex = allItems.indexOf(this);
                
                try {
                    const response = await fetch('${pageContext.request.contextPath}/admin/variant-image', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                        },
                        body: `action=updateOrder&imageId=${dragSrcEl.dataset.id}&displayOrder=${newIndex}`
                    });
                    
                    if (response.ok) {
                        window.location.reload();
                    } else {
                        alert('Failed to update order');
                    }
                } catch (error) {
                    console.error('Error:', error);
                    alert('Failed to update order');
                }
            }
            return false;
        }

        function handleDragEnd(e) {
            items.forEach(item => {
                item.classList.remove('over');
            });
        }
    </script>
</body>
</html> 