package model;
import java.sql.Timestamp;
public class VariantInventory {
    private int id;
    private int variantId;
    private Integer oldStock;
    private Integer newStock;
    private String changeReason;
    private int changedBy;
    private Timestamp changedAt;
    public VariantInventory() {}
    public VariantInventory(int id, int variantId, Integer oldStock, Integer newStock, String changeReason, int changedBy, Timestamp changedAt) {
        this.id = id;
        this.variantId = variantId;
        this.oldStock = oldStock;
        this.newStock = newStock;
        this.changeReason = changeReason;
        this.changedBy = changedBy;
        this.changedAt = changedAt;
    }
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getVariantId() { return variantId; }
    public void setVariantId(int variantId) { this.variantId = variantId; }
    public Integer getOldStock() { return oldStock; }
    public void setOldStock(Integer oldStock) { this.oldStock = oldStock; }
    public Integer getNewStock() { return newStock; }
    public void setNewStock(Integer newStock) { this.newStock = newStock; }
    public String getChangeReason() { return changeReason; }
    public void setChangeReason(String changeReason) { this.changeReason = changeReason; }
    public int getChangedBy() { return changedBy; }
    public void setChangedBy(int changedBy) { this.changedBy = changedBy; }
    public Timestamp getChangedAt() { return changedAt; }
    public void setChangedAt(Timestamp changedAt) { this.changedAt = changedAt; }
} 