package com.wenhao.wms.service.impl;

import com.wenhao.wms.dto.StockOperationDTO;
import com.wenhao.wms.dto.StockRecordDTO;
import com.wenhao.wms.entity.Product;
import com.wenhao.wms.entity.Inventory;
import com.wenhao.wms.entity.StockRecord;
import com.wenhao.wms.entity.StockType;
import com.wenhao.wms.exception.BusinessException;
import com.wenhao.wms.exception.ResourceNotFoundException;
import com.wenhao.wms.mapper.ProductMapper;
import com.wenhao.wms.mapper.InventoryMapper;
import com.wenhao.wms.mapper.StockRecordMapper;
import com.wenhao.wms.response.PageResult;
import com.wenhao.wms.service.StockService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class StockServiceImpl implements StockService {

    private final ProductMapper productMapper;
    private final InventoryMapper inventoryMapper;
    private final StockRecordMapper stockRecordMapper;

    public StockServiceImpl(ProductMapper productMapper,
                            InventoryMapper inventoryMapper,
                            StockRecordMapper stockRecordMapper) {
        this.productMapper = productMapper;
        this.inventoryMapper = inventoryMapper;
        this.stockRecordMapper = stockRecordMapper;
    }

    @Override
    @Transactional
    public Map<String, Object> stockIn(StockOperationDTO dto) {
        if (dto.getProductId() == null) {
            throw new IllegalArgumentException("商品ID不能为空");
        }
        if (dto.getQuantity() == null || dto.getQuantity() <= 0) {
            throw new IllegalArgumentException("入库数量必须大于0");
        }

        Product product = productMapper.selectById(dto.getProductId());
        if (product == null) {
            throw new ResourceNotFoundException("商品不存在，ID: " + dto.getProductId());
        }

        Inventory inventory = inventoryMapper.selectByProductId(dto.getProductId());
        Integer beforeQuantity;
        Integer afterQuantity;

        if (inventory == null) {
            beforeQuantity = 0;
            afterQuantity = dto.getQuantity();

            inventory = new Inventory();
            inventory.setProductId(dto.getProductId());
            inventory.setQuantity(afterQuantity);
            inventory.setMinQuantity(0);
            inventoryMapper.insert(inventory);
        } else {
            beforeQuantity = inventory.getQuantity();
            afterQuantity = beforeQuantity + dto.getQuantity();
            inventoryMapper.updateQuantity(dto.getProductId(), afterQuantity);
        }

        StockRecord record = new StockRecord();
        record.setProductId(dto.getProductId());
        record.setType(StockType.IN);
        record.setQuantity(dto.getQuantity());
        record.setBeforeQuantity(beforeQuantity);
        record.setAfterQuantity(afterQuantity);
        record.setRemark(dto.getRemark());
        record.setCreateTime(new java.util.Date());
        stockRecordMapper.insert(record);

        Map<String, Object> result = new HashMap<>();
        result.put("recordId", record.getId());
        result.put("productId", dto.getProductId());
        result.put("productCode", product.getProductCode());
        result.put("productName", product.getProductName());
        result.put("type", "IN");
        result.put("quantity", dto.getQuantity());
        result.put("beforeQuantity", beforeQuantity);
        result.put("afterQuantity", afterQuantity);
        result.put("remark", dto.getRemark());
        result.put("createTime", record.getCreateTime());

        return result;
    }

    @Override
    @Transactional
    public Map<String, Object> stockOut(StockOperationDTO dto) {
        if (dto.getProductId() == null) {
            throw new IllegalArgumentException("商品ID不能为空");
        }
        if (dto.getQuantity() == null || dto.getQuantity() <= 0) {
            throw new IllegalArgumentException("出库数量必须大于0");
        }

        Product product = productMapper.selectById(dto.getProductId());
        if (product == null) {
            throw new ResourceNotFoundException("商品不存在，ID: " + dto.getProductId());
        }

        Inventory inventory = inventoryMapper.selectByProductId(dto.getProductId());
        if (inventory == null) {
            throw new BusinessException(422, "库存记录不存在");
        }

        if (inventory.getQuantity() < dto.getQuantity()) {
            throw new BusinessException(400,
                String.format("库存不足，当前库存: %d，需要出库: %d",
                    inventory.getQuantity(), dto.getQuantity()));
        }

        Integer beforeQuantity = inventory.getQuantity();
        Integer afterQuantity = beforeQuantity - dto.getQuantity();

        inventoryMapper.updateQuantity(dto.getProductId(), afterQuantity);

        StockRecord record = new StockRecord();
        record.setProductId(dto.getProductId());
        record.setType(StockType.OUT);
        record.setQuantity(dto.getQuantity());
        record.setBeforeQuantity(beforeQuantity);
        record.setAfterQuantity(afterQuantity);
        record.setRemark(dto.getRemark());
        record.setCreateTime(new java.util.Date());
        stockRecordMapper.insert(record);

        Map<String, Object> result = new HashMap<>();
        result.put("recordId", record.getId());
        result.put("productId", dto.getProductId());
        result.put("productCode", product.getProductCode());
        result.put("productName", product.getProductName());
        result.put("type", "OUT");
        result.put("quantity", dto.getQuantity());
        result.put("beforeQuantity", beforeQuantity);
        result.put("afterQuantity", afterQuantity);
        result.put("remark", dto.getRemark());
        result.put("createTime", record.getCreateTime());

        if (afterQuantity < inventory.getMinQuantity()) {
            result.put("alertStatus", "低于预警值");
            result.put("minQuantity", inventory.getMinQuantity());
        } else {
            result.put("alertStatus", "正常");
        }

        return result;
    }

    @Override
    public PageResult<Map<String, Object>> getRecords(StockRecordDTO dto) {
        if (dto.getPageNum() == null) {
            dto.setPageNum(1);
        }
        if (dto.getPageSize() == null) {
            dto.setPageSize(10);
        }

        int offset = (dto.getPageNum() - 1) * dto.getPageSize();
        dto.setPageNum(offset);

        Long total = stockRecordMapper.countList(dto);
        List<Map<String, Object>> list = stockRecordMapper.selectList(dto);

        return new PageResult<>(total, (offset / dto.getPageSize()) + 1, dto.getPageSize(), list);
    }

    @Override
    public PageResult<Map<String, Object>> filterRecords(StockRecordDTO dto) {
        return getRecords(dto);
    }
}
