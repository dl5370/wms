package com.wenhao.wms.mapper;

import com.wenhao.wms.entity.Product;
import com.wenhao.wms.dto.ProductDTO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import java.util.List;

@Mapper
public interface ProductMapper {

    int insert(Product product);

    int update(Product product);

    int deleteById(Long id);

    Product selectById(Long id);

    Product selectByProductCode(String productCode);

    List<Product> selectList(ProductDTO dto);

    Long countList(ProductDTO dto);
}
