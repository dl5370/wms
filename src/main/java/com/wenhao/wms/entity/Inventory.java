package com.wenhao.wms.entity;

import lombok.Data;
import java.util.Date;

@Data
public class Inventory {
    private Long id;
    private Long productId;
    private Integer quantity;
    private Integer minQuantity;
    private Date updateTime;
}
