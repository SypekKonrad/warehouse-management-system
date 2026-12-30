package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "document_definitions")
@Getter
@Setter
@NoArgsConstructor
public class DocumentDefinition {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 10)
    private String code;

    @Column(nullable = false, length = 50)
    private String name;

    @Column(name = "numbering_prefix", nullable = false, length = 10)
    private String numberingPrefix;

    @Column(name = "document_group", nullable = false, length = 20)
    private String documentGroup;

    @Column(name = "stock_effect", nullable = false)
    private Short stockEffect = 0;

    @Column(name = "affects_reservations", nullable = false)
    private Boolean affectsReservations = false;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_target_def_id")
    private DocumentDefinition defaultTargetDef;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_warehouse_def_id")
    private DocumentDefinition defaultWarehouseDef;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_price_definition_id")
    private PriceDefinition defaultPriceDefinition;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "default_payment_method_id")
    private PaymentMethod defaultPaymentMethod;

    @Column(name = "creates_receivable_payable", nullable = false)
    private Boolean createsReceivablePayable = false;

    @Column(name = "check_credit_limit", nullable = false)
    private Boolean checkCreditLimit = false;

    @Column(name = "requires_approval", nullable = false)
    private Boolean requiresApproval = false;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
}