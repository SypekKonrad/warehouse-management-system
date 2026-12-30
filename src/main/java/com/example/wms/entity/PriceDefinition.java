package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(name = "price_definitions")
@Getter
@Setter
@NoArgsConstructor
public class PriceDefinition {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 50)
    private String name;

    @Column(nullable = false, length = 3)
    private String currency = "PLN";

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "warehouse_id")
    private Warehouse warehouse;

    @Column(name = "is_net_based", nullable = false)
    private Boolean isNetBased = true;

    @Column(name = "calculation_type", nullable = false, length = 20)
    private String calculationType = "MARKUP";

    @Column(name = "default_percentage", nullable = false, precision = 7, scale = 4)
    private BigDecimal defaultPercentage = BigDecimal.ZERO;

    @Column(name = "rounding_scale", nullable = false)
    private Short roundingScale = 2;

    @Column(name = "auto_recalculate_on_pz", nullable = false)
    private Boolean autoRecalculateOnPz = false;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
}