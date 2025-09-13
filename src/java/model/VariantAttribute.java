package model;
import java.sql.Timestamp;

public class VariantAttribute {
    private int id;
    private int variantId;
    private String attributeName;
    private String attributeValue;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public VariantAttribute() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getVariantId() { return variantId; }
    public void setVariantId(int variantId) { this.variantId = variantId; }

    public String getAttributeName() { return attributeName; }
    public void setAttributeName(String attributeName) { this.attributeName = attributeName; }

    public String getAttributeValue() { return attributeValue; }
    public void setAttributeValue(String attributeValue) { this.attributeValue = attributeValue; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
} 