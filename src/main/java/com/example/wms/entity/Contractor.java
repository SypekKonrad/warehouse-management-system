package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Entity
@Table(name = "contractors")
@Getter
@Setter
@NoArgsConstructor
public class Contractor {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "contractor_number", nullable = false, unique = true)
    private Integer contractorNumber;

    @Column(name = "short_name", nullable = false, length = 60)
    private String shortName;

    @Column(nullable = false, length = 200)
    private String name;

    @Column(name = "tax_id", unique = true, length = 20)
    private String taxId;

    @Column(name = "is_customer", nullable = false)
    private Boolean isCustomer = true;

    @Column(name = "is_supplier", nullable = false)
    private Boolean isSupplier = false;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "price_definition_id")
    private PriceDefinition priceDefinition;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_shipping_method_id")
    private ShippingMethod defaultShippingMethod;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_payment_method_id")
    private PaymentMethod defaultPaymentMethod;

    @Column(name = "payment_days", nullable = false)
    private Integer paymentDays = 14;

    @Column(name = "credit_limit", nullable = false, precision = 18, scale = 4)
    private BigDecimal creditLimit = BigDecimal.ZERO;

    @Column(name = "default_discount_percent", nullable = false, precision = 5, scale = 2)
    private BigDecimal defaultDiscountPercent = BigDecimal.ZERO;

    @Column(length = 50)
    private String phone;

    @Column(length = 200)
    private String email;

    @Column(length = 200)
    private String website;

    @Column(columnDefinition = "TEXT")
    private String notes;

    @Column(columnDefinition = "TEXT")
    private String warnings;

    @Column(name = "sales_blocked", nullable = false)
    private Boolean salesBlocked = false;

    @Column(name = "purchases_blocked", nullable = false)
    private Boolean purchasesBlocked = false;

    @Column(name = "e_invoice_enabled", nullable = false)
    private Boolean eInvoiceEnabled = true;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Column(name = "created_at", nullable = false, updatable = false)
    private OffsetDateTime createdAt = OffsetDateTime.now();
}