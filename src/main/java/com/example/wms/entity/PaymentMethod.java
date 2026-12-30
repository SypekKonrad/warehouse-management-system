package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "payment_methods")
@Getter
@Setter
@NoArgsConstructor
public class PaymentMethod {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 30)
    private String code;

    @Column(nullable = false, unique = true, length = 35)
    private String name;

    @Column(nullable = false, length = 20)
    private String type = "TRANSFER";

    @Column(name = "default_payment_days", nullable = false)
    private Integer defaultPaymentDays = 0;

    @Column(name = "allows_due_date_change", nullable = false)
    private Boolean allowsDueDateChange = false;

    @Column(name = "print_as_settled", nullable = false)
    private Boolean printAsSettled = false;

    @Column(length = 500)
    private String description;

    @Column(columnDefinition = "TEXT")
    private String notes;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
}