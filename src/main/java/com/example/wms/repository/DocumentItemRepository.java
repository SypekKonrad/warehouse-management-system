package com.example.wms.repository;

import com.example.wms.entity.DocumentItem;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DocumentItemRepository extends JpaRepository<DocumentItem, Long> {
    List<DocumentItem> findAllByDocumentIdOrderByLineNumberAsc(Long documentId);
}