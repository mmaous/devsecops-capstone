package com.example.ledger;

import com.example.ledger.dto.LedgerRecordRequest;
import com.example.ledger.dto.LedgerResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ledger")
@Tag(name = "Ledger API", description = "Endpoints for immutable financial ledger book-keeping")
public class LedgerController {

    private final LedgerService service;

    public LedgerController(LedgerService service) {
        this.service = service;
    }

    @PostMapping
    @Operation(summary = "Record ledger entry", description = "Appends immutable entry associated with a processed payment ID")
    @ApiResponse(responseCode = "201", description = "Ledger record successfully created")
    @ApiResponse(responseCode = "400", description = "Invalid ledger request payload")
    public ResponseEntity<LedgerResponse> create(@Valid @RequestBody LedgerRecordRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.record(request.paymentId()));
    }
}
