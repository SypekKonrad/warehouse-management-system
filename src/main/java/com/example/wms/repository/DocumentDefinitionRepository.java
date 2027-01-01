package com.example.wms.repository;

import com.example.wms.entity.DocumentDefinition;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface DocumentDefinitionRepository extends JpaRepository<DocumentDefinition, Long> {
    Optional<DocumentDefinition> findByCode(String code);
}