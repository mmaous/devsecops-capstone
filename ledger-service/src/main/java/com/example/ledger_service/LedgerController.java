package com.example.ledger;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/ledger")
public class LedgerController {

    public record LedgerRequest(UUID paymentId) {}

    private final LedgerService service;

    public LedgerController(LedgerService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<LedgerEntry> create(@RequestBody LedgerRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.record(request.paymentId()));
    }
}
