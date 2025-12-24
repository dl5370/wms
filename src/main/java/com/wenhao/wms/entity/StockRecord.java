package com.wenhao.wms.entity;

import lombok.Data;
import java.util.Date;

@Data
public class StockRecord {
    private Long id;
    private Long productId;
    private StockType type;
    private Integer quantity;
    private Integer beforeQuantity;
    private Integer afterQuantity;
    private String remark;
    private Date createTime;
}
