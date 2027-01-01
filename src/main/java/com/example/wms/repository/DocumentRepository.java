package com.example.wms.repository;

import com.example.wms.entity.Document;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface DocumentRepository extends JpaRepository<Document, Long> {
    Optional<Document> findByDocumentNumber(String documentNumber);
    List<Document> findAllByStatus(String status);
    List<Document> findAllByContractorId(Long contractorId);
}