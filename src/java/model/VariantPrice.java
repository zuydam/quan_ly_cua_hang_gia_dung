package model;
import java.sql.Timestamp;
import java.math.BigDecimal;
public class VariantPrice {
    private int id;
    private int variantId;
    private BigDecimal oldPrice;
    private BigDecimal newPrice;
    private String changeReason;
    private int changedBy;
    private Timestamp changedAt;
    public VariantPrice() {}
    public VariantPrice(int id, int variantId, BigDecimal oldPrice, BigDecimal newPrice, String changeReason, int changedBy, Timestamp changedAt) {
        this.id = id;
        this.variantId = variantId;
        this.oldPrice = oldPrice;
        this.newPrice = newPrice;
        this.changeReason = changeReason;
        this.changedBy = changedBy;
        this.changedAt = changedAt;
    }
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getVariantId() { return variantId; }
    public void setVariantId(int variantId) { this.variantId = variantId; }
    public BigDecimal getOldPrice() { return oldPrice; }
    public void setOldPrice(BigDecimal oldPrice) { this.oldPrice = oldPrice; }
    public BigDecimal getNewPrice() { return newPrice; }
    public void setNewPrice(BigDecimal newPrice) { this.newPrice = newPrice; }
    public String getChangeReason() { return changeReason; }
    public void setChangeReason(String changeReason) { this.changeReason = changeReason; }
    public int getChangedBy() { return changedBy; }
    public void setChangedBy(int changedBy) { this.changedBy = changedBy; }
    public Timestamp getChangedAt() { return changedAt; }
    public void setChangedAt(Timestamp changedAt) { this.changedAt = changedAt; }
} 