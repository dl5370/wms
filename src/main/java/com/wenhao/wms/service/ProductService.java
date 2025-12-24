package com.wenhao.wms.service;

import com.wenhao.wms.dto.ProductDTO;
import com.wenhao.wms.entity.Product;
import com.wenhao.wms.response.PageResult;

public interface ProductService {

    Product addProduct(ProductDTO dto);

    PageResult<Product> getProductList(ProductDTO dto);

    Product updateProduct(ProductDTO dto);

    void deleteProduct(Long id);
}
