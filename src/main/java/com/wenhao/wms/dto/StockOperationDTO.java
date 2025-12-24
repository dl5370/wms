package com.wenhao.wms.dto;

import lombok.Data;

@Data
public class StockOperationDTO {
    private Long productId;
    private Integer quantity;
    private String remark;
}
