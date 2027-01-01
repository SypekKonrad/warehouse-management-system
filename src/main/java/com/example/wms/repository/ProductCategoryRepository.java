package com.example.wms.repository;

import com.example.wms.entity.ProductCategory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ProductCategoryRepository extends JpaRepository<ProductCategory, Long> {
    Optional<ProductCategory> findByFullCode(String fullCode);
    List<ProductCategory> findAllByParentIsNullAndIsActiveTrue();
}