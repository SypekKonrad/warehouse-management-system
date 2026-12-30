package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Entity
@Table(
        name = "inventory_stocks",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_warehouse_product",
                columnNames = {"warehouse_id", "product_id"}
        )
)
@Getter
@Setter
@NoArgsConstructor
public class InventoryStock {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "warehouse_id", nullable = false)
    private Warehouse warehouse;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(nullable = false, precision = 18, scale = 4)
    private BigDecimal quantity = BigDecimal.ZERO;

    @Column(name = "reserved_quantity", nullable = false, precision = 18, scale = 4)
    private BigDecimal reservedQuantity = BigDecimal.ZERO;

    @Column(name = "blocked_quantity", nullable = false, precision = 18, scale = 4)
    private BigDecimal blockedQuantity = BigDecimal.ZERO;

    @Column(name = "ordered_quantity", nullable = false, precision = 18, scale = 4)
    private BigDecimal orderedQuantity = BigDecimal.ZERO;

    @Column(name = "min_stock_level", nullable = false, precision = 18, scale = 4)
    private BigDecimal minStockLevel = BigDecimal.ZERO;

    @Column(name = "max_stock_level", nullable = false, precision = 18, scale = 4)
    private BigDecimal maxStockLevel = BigDecimal.ZERO;

    @Column(name = "last_purchase_price", nullable = false, precision = 18, scale = 4)
    private BigDecimal lastPurchasePrice = BigDecimal.ZERO;

    @Column(name = "last_purchase_date")
    private OffsetDateTime lastPurchaseDate;

    @Column(name = "last_zero_stock_at")
    private OffsetDateTime lastZeroStockAt;

    @Column(name = "receipts_blocked", nullable = false)
    private Boolean receiptsBlocked = false;

    @Column(name = "issues_blocked", nullable = false)
    private Boolean issuesBlocked = false;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Version
    @Column(nullable = false)
    private Long version = 0L;

    @Column(name = "updated_at", nullable = false)
    private OffsetDateTime updatedAt = OffsetDateTime.now();

    @PreUpdate
    public void onUpdate() {
        this.updatedAt = OffsetDateTime.now();
    }
}