package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(
        name = "document_items",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_doc_line_number",
                columnNames = {"document_id", "line_number"}
        )
)
@Getter
@Setter
@NoArgsConstructor
public class DocumentItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "document_id", nullable = false)
    private Document document;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "warehouse_id")
    private Warehouse warehouse;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "vat_rate_id", nullable = false)
    private VatRate vatRate;

    @Column(name = "line_number", nullable = false)
    private Integer lineNumber;

    @Column(nullable = false, precision = 18, scale = 4)
    private BigDecimal quantity;

    @Column(name = "requested_quantity", precision = 18, scale = 4)
    private BigDecimal requestedQuantity;

    @Column(name = "delivered_quantity", nullable = false, precision = 18, scale = 4)
    private BigDecimal deliveredQuantity = BigDecimal.ZERO;

    @Column(name = "catalog_price_net", nullable = false, precision = 18, scale = 4)
    private BigDecimal catalogPriceNet = BigDecimal.ZERO;

    @Column(name = "discount_percentage", nullable = false, precision = 5, scale = 2)
    private BigDecimal discountPercentage = BigDecimal.ZERO;

    @Column(name = "unit_net_price", nullable = false, precision = 18, scale = 4)
    private BigDecimal unitNetPrice = BigDecimal.ZERO;

    @Column(name = "unit_gross_price", nullable = false, precision = 18, scale = 4)
    private BigDecimal unitGrossPrice = BigDecimal.ZERO;

    @Column(name = "net_value", nullable = false, precision = 18, scale = 4)
    private BigDecimal netValue = BigDecimal.ZERO;

    @Column(name = "vat_value", nullable = false, precision = 18, scale = 4)
    private BigDecimal vatValue = BigDecimal.ZERO;

    @Column(name = "gross_value", nullable = false, precision = 18, scale = 4)
    private BigDecimal grossValue = BigDecimal.ZERO;

    @Column(name = "purchase_unit_price_net", nullable = false, precision = 18, scale = 4)
    private BigDecimal purchaseUnitPriceNet = BigDecimal.ZERO;

    @Column(name = "profit_value", nullable = false, precision = 18, scale = 4)
    private BigDecimal profitValue = BigDecimal.ZERO;

    @Column(columnDefinition = "TEXT")
    private String notes;
}