package com.example.wms.repository;

import com.example.wms.entity.PaymentMethod;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PaymentMethodRepository {
    Optional<PaymentMethod> findByCode(String code);
    List<PaymentMethod> findAllByIsActiveTrue();
}
