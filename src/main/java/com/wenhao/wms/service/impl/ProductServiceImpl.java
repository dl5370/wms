package com.wenhao.wms.service.impl;

import com.wenhao.wms.dto.ProductDTO;
import com.wenhao.wms.entity.Inventory;
import com.wenhao.wms.entity.Product;
import com.wenhao.wms.exception.ResourceConflictException;
import com.wenhao.wms.exception.ResourceNotFoundException;
import com.wenhao.wms.exception.BusinessException;
import com.wenhao.wms.mapper.ProductMapper;
import com.wenhao.wms.mapper.InventoryMapper;
import com.wenhao.wms.mapper.StockRecordMapper;
import com.wenhao.wms.response.PageResult;
import com.wenhao.wms.service.ProductService;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ProductServiceImpl implements ProductService {

    private final ProductMapper productMapper;
    private final InventoryMapper inventoryMapper;
    private final StockRecordMapper stockRecordMapper;

    public ProductServiceImpl(ProductMapper productMapper,
                              InventoryMapper inventoryMapper,
                              StockRecordMapper stockRecordMapper) {
        this.productMapper = productMapper;
        this.inventoryMapper = inventoryMapper;
        this.stockRecordMapper = stockRecordMapper;
    }

    @Override
    @Transactional
    public Product addProduct(ProductDTO dto) {
        if (dto.getProductCode() == null || dto.getProductCode().trim().isEmpty()) {
            throw new IllegalArgumentException("商品编号不能为空");
        }
        if (dto.getProductName() == null || dto.getProductName().trim().isEmpty()) {
            throw new IllegalArgumentException("商品名称不能为空");
        }
        if (dto.getUnit() == null || dto.getUnit().trim().isEmpty()) {
            throw new IllegalArgumentException("计量单位不能为空");
        }

        Product existingProduct = productMapper.selectByProductCode(dto.getProductCode());
        if (existingProduct != null) {
            throw new ResourceConflictException("商品编号已存在: " + dto.getProductCode());
        }

        Product product = new Product();
        BeanUtils.copyProperties(dto, product);
        product.setCreateTime(new java.util.Date());
        product.setUpdateTime(new java.util.Date());

        productMapper.insert(product);
        return product;
    }

    @Override
    public PageResult<Product> getProductList(ProductDTO dto) {
        if (dto.getPageNum() == null) {
            dto.setPageNum(1);
        }
        if (dto.getPageSize() == null) {
            dto.setPageSize(10);
        }

        int offset = (dto.getPageNum() - 1) * dto.getPageSize();
        dto.setPageNum(offset);

        Long total = productMapper.countList(dto);
        List<Product> list = productMapper.selectList(dto);

        return new PageResult<>(total, (offset / dto.getPageSize()) + 1, dto.getPageSize(), list);
    }

    @Override
    @Transactional
    public Product updateProduct(ProductDTO dto) {
        if (dto.getId() == null) {
            throw new IllegalArgumentException("商品ID不能为空");
        }

        Product existingProduct = productMapper.selectById(dto.getId());
        if (existingProduct == null) {
            throw new ResourceNotFoundException("商品不存在，ID: " + dto.getId());
        }

        Product product = new Product();
        product.setId(dto.getId());
        if (dto.getProductName() != null) {
            product.setProductName(dto.getProductName());
        }
        if (dto.getCategory() != null) {
            product.setCategory(dto.getCategory());
        }
        if (dto.getUnit() != null) {
            product.setUnit(dto.getUnit());
        }
        if (dto.getPrice() != null) {
            product.setPrice(dto.getPrice());
        }
        if (dto.getDescription() != null) {
            product.setDescription(dto.getDescription());
        }

        productMapper.update(product);
        return productMapper.selectById(dto.getId());
    }

    @Override
    @Transactional
    public void deleteProduct(Long id) {
        if (id == null) {
            throw new IllegalArgumentException("商品ID不能为空");
        }

        Product product = productMapper.selectById(id);
        if (product == null) {
            throw new ResourceNotFoundException("商品不存在，ID: " + id);
        }

        Inventory inventory = inventoryMapper.selectByProductId(id);
        if (inventory != null && inventory.getQuantity() > 0) {
            throw new BusinessException(400, "该商品有库存，无法删除");
        }

        Long recordCount = stockRecordMapper.countByProductId(id);
        if (recordCount > 0) {
            throw new BusinessException(400, "该商品有进出货记录，无法删除");
        }

        productMapper.deleteById(id);
    }
}
