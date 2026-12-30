package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "contractor_addresses")
@Getter
@Setter
@NoArgsConstructor
public class ContractorAddress {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "contractor_id", nullable = false)
    private Contractor contractor;

    @Column(name = "address_type", nullable = false, length = 20)
    private String addressType = "SHIPPING";

    @Column(name = "branch_name", length = 240)
    private String branchName;

    @Column(name = "tax_id", length = 25)
    private String taxId;

    @Column(length = 40)
    private String regon;

    @Column(name = "is_vat_payer", nullable = false)
    private Boolean isVatPayer = true;

    @Column(nullable = false, length = 60)
    private String street;

    @Column(name = "building_number", nullable = false, length = 10)
    private String buildingNumber;

    @Column(name = "apartment_number", length = 10)
    private String apartmentNumber;

    @Column(name = "postal_code", nullable = false, length = 20)
    private String postalCode;

    @Column(nullable = false, length = 255)
    private String city;

    @Column(name = "country_code", nullable = false, length = 3)
    private String countryCode = "PL";

    @Column(length = 50)
    private String phone;

    @Column(name = "e_invoice_email", length = 200)
    private String eInvoiceEmail;

    @Column(name = "is_default", nullable = false)
    private Boolean isDefault = false;
}