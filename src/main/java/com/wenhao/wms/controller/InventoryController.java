package com.wenhao.wms.controller;

import com.wenhao.wms.dto.InventoryDTO;
import com.wenhao.wms.response.ApiResponse;
import com.wenhao.wms.response.PageResult;
import com.wenhao.wms.service.InventoryService;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping(value = "/api/inventory", produces = "application/json;charset=UTF-8")
public class InventoryController {

    private final InventoryService inventoryService;

    public InventoryController(InventoryService inventoryService) {
        this.inventoryService = inventoryService;
    }

    @PostMapping("/list")
    public ApiResponse<PageResult<Map<String, Object>>> getInventoryList(@RequestBody InventoryDTO dto) {
        PageResult<Map<String, Object>> result = inventoryService.getInventoryList(dto);
        return ApiResponse.success("查询成功", result);
    }

    @PostMapping("/detail")
    public ApiResponse<Map<String, Object>> getInventoryDetail(@RequestBody InventoryDTO dto) {
        Map<String, Object> detail = inventoryService.getInventoryDetail(dto.getProductId());
        return ApiResponse.success("查询成功", detail);
    }

    @PostMapping("/setMinQuantity")
    public ApiResponse<Map<String, Object>> setMinQuantity(@RequestBody InventoryDTO dto) {
        Map<String, Object> result = inventoryService.setMinQuantity(dto.getProductId(), dto.getMinQuantity());
        return ApiResponse.success("设置成功", result);
    }
}
