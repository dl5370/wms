package com.wenhao.wms.controller;

import com.wenhao.wms.dto.StockOperationDTO;
import com.wenhao.wms.dto.StockRecordDTO;
import com.wenhao.wms.response.ApiResponse;
import com.wenhao.wms.response.PageResult;
import com.wenhao.wms.service.StockService;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping(value = "/api/stock", produces = "application/json;charset=UTF-8")
public class StockController {

    private final StockService stockService;

    public StockController(StockService stockService) {
        this.stockService = stockService;
    }

    @PostMapping("/in")
    public ApiResponse<Map<String, Object>> stockIn(@RequestBody StockOperationDTO dto) {
        Map<String, Object> result = stockService.stockIn(dto);
        String message = "入库成功";
        return ApiResponse.success(message, result);
    }

    @PostMapping("/out")
    public ApiResponse<Map<String, Object>> stockOut(@RequestBody StockOperationDTO dto) {
        Map<String, Object> result = stockService.stockOut(dto);
        String message = "出库成功";
        if ("低于预警值".equals(result.get("alertStatus"))) {
            message = "出库成功，库存低于预警值";
        }
        return ApiResponse.success(message, result);
    }

    @PostMapping("/records")
    public ApiResponse<PageResult<Map<String, Object>>> getRecords(@RequestBody StockRecordDTO dto) {
        PageResult<Map<String, Object>> result = stockService.getRecords(dto);
        return ApiResponse.success("查询成功", result);
    }

    @PostMapping("/records/filter")
    public ApiResponse<PageResult<Map<String, Object>>> filterRecords(@RequestBody StockRecordDTO dto) {
        PageResult<Map<String, Object>> result = stockService.filterRecords(dto);
        return ApiResponse.success("查询成功", result);
    }
}
