package com.wenhao.wms.service;

import com.wenhao.wms.dto.InventoryDTO;
import com.wenhao.wms.response.PageResult;
import java.util.Map;

public interface InventoryService {

    PageResult<Map<String, Object>> getInventoryList(InventoryDTO dto);

    Map<String, Object> getInventoryDetail(Long productId);

    Map<String, Object> setMinQuantity(Long productId, Integer minQuantity);
}
