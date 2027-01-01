package com.example.wms.repository;

import com.example.wms.entity.InventoryStock;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface InventoryStockRepository extends JpaRepository<InventoryStock, Long> {
    Optional<InventoryStock> findByWarehouseIdAndProductId(Long warehouseId, Long productId);
    List<InventoryStock> findAllByWarehouseId(Long warehouseId);
    List<InventoryStock> findAllByProductId(Long productId);
}