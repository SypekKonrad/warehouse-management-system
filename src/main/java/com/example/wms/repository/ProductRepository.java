package com.example.wms.repository;

import com.example.wms.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ProductRepository extends JpaRepository<Product, Long> {
    Optional<Product> findBySku(String sku);
    Optional<Product> findByEan(String ean);
    boolean existsBySku(String sku);
}