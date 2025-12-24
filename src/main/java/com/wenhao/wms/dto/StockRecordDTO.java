package com.wenhao.wms.dto;

import lombok.Data;

@Data
public class StockRecordDTO {
    private Long productId;
    private String productCode;
    private String type;
    private String startTime;
    private String endTime;
    private Integer pageNum;
    private Integer pageSize;
}
