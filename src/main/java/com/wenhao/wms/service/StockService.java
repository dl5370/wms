package com.wenhao.wms.service;

import com.wenhao.wms.dto.StockOperationDTO;
import com.wenhao.wms.dto.StockRecordDTO;
import com.wenhao.wms.response.PageResult;
import java.util.Map;

public interface StockService {

    Map<String, Object> stockIn(StockOperationDTO dto);

    Map<String, Object> stockOut(StockOperationDTO dto);

    PageResult<Map<String, Object>> getRecords(StockRecordDTO dto);

    PageResult<Map<String, Object>> filterRecords(StockRecordDTO dto);
}
