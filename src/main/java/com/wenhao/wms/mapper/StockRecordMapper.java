package com.wenhao.wms.mapper;

import com.wenhao.wms.entity.StockRecord;
import com.wenhao.wms.dto.StockRecordDTO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import java.util.List;
import java.util.Map;

@Mapper
public interface StockRecordMapper {

    int insert(StockRecord record);

    Long countByProductId(Long productId);

    List<Map<String, Object>> selectList(StockRecordDTO dto);

    Long countList(StockRecordDTO dto);

    Map<String, Object> selectTotalByProductId(Long productId);
}
