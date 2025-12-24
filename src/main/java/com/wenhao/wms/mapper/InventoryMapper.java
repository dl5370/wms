package com.wenhao.wms.mapper;

import com.wenhao.wms.entity.Inventory;
import com.wenhao.wms.dto.InventoryDTO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import java.util.List;
import java.util.Map;

@Mapper
public interface InventoryMapper {

    int insert(Inventory inventory);

    int update(Inventory inventory);

    int updateQuantity(@Param("productId") Long productId, @Param("quantity") Integer quantity);

    int updateMinQuantity(@Param("productId") Long productId, @Param("minQuantity") Integer minQuantity);

    Inventory selectByProductId(Long productId);

    List<Map<String, Object>> selectList(InventoryDTO dto);

    Long countList(InventoryDTO dto);

    Map<String, Object> selectDetailByProductId(Long productId);
}
