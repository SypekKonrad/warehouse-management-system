package com.example.wms.repository;

import com.example.wms.entity.VatRate;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface VatRateRepository extends JpaRepository<VatRate, Long>{
    Optional<VatRate> findByCode(String code);
    Optional<VatRate> findByIsDefaultTrue();
}
