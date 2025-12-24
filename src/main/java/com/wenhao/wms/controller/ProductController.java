package com.wenhao.wms.controller;

import com.wenhao.wms.dto.ProductDTO;
import com.wenhao.wms.entity.Product;
import com.wenhao.wms.response.ApiResponse;
import com.wenhao.wms.response.PageResult;
import com.wenhao.wms.service.ProductService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping(value = "/api/product", produces = "application/json;charset=UTF-8")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @PostMapping("/add")
    public ApiResponse<Product> addProduct(@RequestBody ProductDTO dto) {
        Product product = productService.addProduct(dto);
        return ApiResponse.success("添加成功", product);
    }

    @PostMapping("/list")
    public ApiResponse<PageResult<Product>> getProductList(@RequestBody ProductDTO dto) {
        PageResult<Product> result = productService.getProductList(dto);
        return ApiResponse.success("查询成功", result);
    }

    @PostMapping("/update")
    public ApiResponse<Product> updateProduct(@RequestBody ProductDTO dto) {
        Product product = productService.updateProduct(dto);
        return ApiResponse.success("修改成功", product);
    }

    @PostMapping("/delete")
    public ApiResponse<Void> deleteProduct(@RequestBody ProductDTO dto) {
        productService.deleteProduct(dto.getId());
        return ApiResponse.success("删除成功", null);
    }
}
