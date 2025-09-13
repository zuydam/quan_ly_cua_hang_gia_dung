package model;

import java.sql.Timestamp;

public class VariantImage {
    private int id;
    private int variantId;
    private byte[] image;
    private boolean isActive;
    private boolean isMain;
    private int displayOrder;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public VariantImage() {
    }

    public VariantImage(int id, int variantId, byte[] image, boolean isActive, boolean isMain, int displayOrder) {
        this.id = id;
        this.variantId = variantId;
        this.image = image;
        this.isActive = isActive;
        this.isMain = isMain;
        this.displayOrder = displayOrder;
    }

    // Getters and setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getVariantId() {
        return variantId;
    }

    public void setVariantId(int variantId) {
        this.variantId = variantId;
    }

    public byte[] getImage() {
        return image;
    }

    public void setImage(byte[] image) {
        this.image = image;
    }

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        isActive = active;
    }

    public boolean isMain() {
        return isMain;
    }

    public void setMain(boolean main) {
        isMain = main;
    }

    public int getDisplayOrder() {
        return displayOrder;
    }

    public void setDisplayOrder(int displayOrder) {
        this.displayOrder = displayOrder;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }

    public void setImageData(byte[] image) { this.setImage(image); }
} 