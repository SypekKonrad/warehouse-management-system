package com.example.wms.repository;

import com.example.wms.entity.ShippingMethod;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.List;


public interface ShippingMethodRepository extends JpaRepository<ShippingMethod, Long> {
    Optional<ShippingMethod> findByCode(String code);
    List<ShippingMethod> findAllByIsActiveTrue();
}
