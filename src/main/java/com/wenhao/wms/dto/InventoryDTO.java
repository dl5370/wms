package com.wenhao.wms.dto;

import lombok.Data;

@Data
public class InventoryDTO {
    private Long productId;
    private String productCode;
    private String productName;
    private Boolean lowStock;
    private Integer minQuantity;
    private Integer pageNum;
    private Integer pageSize;
}
