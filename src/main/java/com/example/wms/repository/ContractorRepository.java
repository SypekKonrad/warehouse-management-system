package com.example.wms.repository;

import com.example.wms.entity.Contractor;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ContractorRepository extends JpaRepository<Contractor, Long> {
    Optional<Contractor> findByContractorNumber(Integer contractorNumber);
    Optional<Contractor> findByTaxId(String taxId);
}