package com.wenhao.wms.service.impl;

import com.wenhao.wms.dto.InventoryDTO;
import com.wenhao.wms.entity.Product;
import com.wenhao.wms.entity.Inventory;
import com.wenhao.wms.exception.ResourceNotFoundException;
import com.wenhao.wms.mapper.ProductMapper;
import com.wenhao.wms.mapper.InventoryMapper;
import com.wenhao.wms.response.PageResult;
import com.wenhao.wms.service.InventoryService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class InventoryServiceImpl implements InventoryService {

    private final ProductMapper productMapper;
    private final InventoryMapper inventoryMapper;

    public InventoryServiceImpl(ProductMapper productMapper,
                                InventoryMapper inventoryMapper) {
        this.productMapper = productMapper;
        this.inventoryMapper = inventoryMapper;
    }

    @Override
    public PageResult<Map<String, Object>> getInventoryList(InventoryDTO dto) {
        if (dto.getPageNum() == null) {
            dto.setPageNum(1);
        }
        if (dto.getPageSize() == null) {
            dto.setPageSize(10);
        }

        int offset = (dto.getPageNum() - 1) * dto.getPageSize();
        dto.setPageNum(offset);

        Long total = inventoryMapper.countList(dto);
        List<Map<String, Object>> list = inventoryMapper.selectList(dto);

        return new PageResult<>(total, (offset / dto.getPageSize()) + 1, dto.getPageSize(), list);
    }

    @Override
    public Map<String, Object> getInventoryDetail(Long productId) {
        if (productId == null) {
            throw new IllegalArgumentException("商品ID不能为空");
        }

        Product product = productMapper.selectById(productId);
        if (product == null) {
            throw new ResourceNotFoundException("商品不存在，ID: " + productId);
        }

        Map<String, Object> detail = inventoryMapper.selectDetailByProductId(productId);
        if (detail == null) {
            throw new ResourceNotFoundException("库存记录不存在");
        }

        return detail;
    }

    @Override
    @Transactional
    public Map<String, Object> setMinQuantity(Long productId, Integer minQuantity) {
        if (productId == null) {
            throw new IllegalArgumentException("商品ID不能为空");
        }
        if (minQuantity == null || minQuantity < 0) {
            throw new IllegalArgumentException("预警值必须大于等于0");
        }

        Product product = productMapper.selectById(productId);
        if (product == null) {
            throw new ResourceNotFoundException("商品不存在，ID: " + productId);
        }

        Inventory inventory = inventoryMapper.selectByProductId(productId);
        if (inventory == null) {
            inventory = new Inventory();
            inventory.setProductId(productId);
            inventory.setQuantity(0);
            inventory.setMinQuantity(minQuantity);
            inventoryMapper.insert(inventory);
        } else {
            inventoryMapper.updateMinQuantity(productId, minQuantity);
            inventory = inventoryMapper.selectByProductId(productId);
        }

        Map<String, Object> result = new HashMap<>();
        result.put("productId", productId);
        result.put("productCode", product.getProductCode());
        result.put("productName", product.getProductName());
        result.put("quantity", inventory.getQuantity());
        result.put("minQuantity", inventory.getMinQuantity());
        result.put("alertStatus", inventory.getQuantity() < inventory.getMinQuantity() ? "低于预警值" : "正常");
        result.put("updateTime", inventory.getUpdateTime());
        return result;
    }
}
