package model;

/**
 * Model đại diện cho hãng sản phẩm
 * @author khanh
 */
public class Brand {
    private int id;
    private String name;
    private String status;

    public Brand() {
        this.status = "active";
    }

    public Brand(int id, String name) {
        this.id = id;
        this.name = name;
        this.status = "active";
    }

    public Brand(int id, String name, String status) {
        this.id = id;
        this.name = name;
        this.status = status;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    @Override
    public String toString() {
        return "Brand{" +
                "id=" + id +
                ", name='" + name + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
} 