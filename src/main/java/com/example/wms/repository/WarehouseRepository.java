package com.example.wms.repository;

import com.example.wms.entity.Warehouse;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.List;

public interface WarehouseRepository extends JpaRepository<Warehouse, Long>{
    Optional<Warehouse> findByCode(String code);
    List<Warehouse> findAllByIsActiveTrue();
}
