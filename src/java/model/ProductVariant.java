package model;

import java.util.List;
import java.util.ArrayList;
import model.VariantImage;
import java.sql.Timestamp;

public class ProductVariant {
    private int id;
    private int productId;
    private int stock;
    private Double price;
    private String sku; // Stock Keeping Unit
    private boolean isActive;
    private List<VariantImage> images = new ArrayList<>();
    private String mainImage; // Base64 encoded main image
    private Integer colorId;
    private Integer sizeId;
    private String colorName;
    private String sizeName;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public ProductVariant() {}
    
    public ProductVariant(int productId, int stock, Double price) {
        this.productId = productId;
        this.stock = stock;
        this.price = price;
        this.isActive = true;
    }
    
    public ProductVariant(int id, int productId, int stock, Double price, String sku) {
        this.id = id;
        this.productId = productId;
        this.stock = stock;
        this.price = price;
        this.sku = sku;
        this.isActive = true;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    
    public Double getPrice() { return price; }
    public void setPrice(Double price) { this.price = price; }
    
    public String getSku() { return sku; }
    public void setSku(String sku) { this.sku = sku; }
    
    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }
    
    public List<VariantImage> getImages() { return images; }
    public void setImages(List<VariantImage> images) { this.images = images; }
    
    public String getMainImage() { return mainImage; }
    public void setMainImage(String mainImage) { this.mainImage = mainImage; }
    
    public Integer getColorId() { return colorId; }
    public void setColorId(Integer colorId) { this.colorId = colorId; }
    
    public Integer getSizeId() { return sizeId; }
    public void setSizeId(Integer sizeId) { this.sizeId = sizeId; }
    
    public String getColorName() {
        return colorName != null ? colorName : (colorName != null ? colorName : "");
    }
    
    public void setColorName(String colorName) { this.colorName = colorName; }
    
    public String getSizeName() {
        return sizeName != null ? sizeName : (sizeName != null ? sizeName : "");
    }
    
    public void setSizeName(String sizeName) { this.sizeName = sizeName; }
    
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
    
    // Helper methods
    public String getDisplayName() {
        StringBuilder name = new StringBuilder();
        if (colorName != null && !colorName.trim().isEmpty()) {
            name.append(colorName);
        }
        if (sizeName != null && !sizeName.trim().isEmpty()) {
            if (name.length() > 0) name.append(" - ");
            name.append(sizeName);
        }
        return name.length() > 0 ? name.toString() : "Mặc định";
    }
    
    public boolean isInStock() {
        return stock > 0;
    }
    
    public String getStockStatus() {
        if (stock <= 0) return "Hết hàng";
        if (stock <= 10) return "Sắp hết";
        return "Còn hàng";
    }
    
    @Override
    public String toString() {
        return "ProductVariant{" +
                "id=" + id +
                ", productId=" + productId +
                ", stock=" + stock +
                ", price=" + price +
                ", sku='" + sku + '\'' +
                ", isActive=" + isActive +
                '}';
    }
} 