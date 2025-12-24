package com.wenhao.wms.exception;

public class ResourceConflictException extends BusinessException {
    public ResourceConflictException(String message) {
        super(409, message);
    }
}
