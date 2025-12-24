package com.wenhao.wms.dto;

import lombok.Data;
import java.math.BigDecimal;

@Data
public class ProductDTO {
    private Long id;
    private String productCode;
    private String productName;
    private String category;
    private String unit;
    private BigDecimal price;
    private String description;
    private String keyword;  // 关键词搜索（模糊匹配商品编号或商品名称）
    private Integer pageNum;
    private Integer pageSize;
}
