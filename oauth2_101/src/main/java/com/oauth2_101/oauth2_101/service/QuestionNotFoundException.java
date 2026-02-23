package com.oauth2_101.oauth2_101.service;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

public class QuestionNotFoundException extends ResponseStatusException {

    public QuestionNotFoundException(Long id) {
        super(HttpStatus.NOT_FOUND, "Question not found: id=" + id);
    }
}
