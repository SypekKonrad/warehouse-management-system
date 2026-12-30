package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Generated;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(name = "vat_rates")
@Getter
@Setter
@NoArgsConstructor
public class VatRate {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 10)
    private String code;

    @Column(nullable = false, precision = 4, scale = 2)
    private BigDecimal rate;

    @Column(name = "is_default", nullable = false)
    private Boolean isDefault = false ;
}
