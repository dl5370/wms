package com.wenhao.wms.entity;

import lombok.Data;
import java.math.BigDecimal;
import java.util.Date;

@Data
public class Product {
    private Long id;
    private String productCode;
    private String productName;
    private String category;
    private String unit;
    private BigDecimal price;
    private String description;
    private Date createTime;
    private Date updateTime;
}
