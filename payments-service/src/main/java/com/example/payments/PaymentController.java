package com.example.payments;

import com.example.payments.dto.PaymentRequest;
import com.example.payments.dto.PaymentResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/payments")
@Tag(name = "Payments API", description = "Endpoints for processing cardholder payments")
public class PaymentController {

    private final PaymentService service;

    public PaymentController(PaymentService service) {
        this.service = service;
    }

    @PostMapping
    @Operation(summary = "Submit payment transaction", description = "Validates card details, records payment, and posts ledger record")
    @ApiResponse(responseCode = "201", description = "Payment successfully processed")
    @ApiResponse(responseCode = "400", description = "Invalid request payload")
    public ResponseEntity<PaymentResponse> create(@Valid @RequestBody PaymentRequest request) {
        PaymentResponse response = service.createPayment(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/search")
    @Operation(summary = "Search payments by card number (Security test endpoint)")
    public ResponseEntity<List<Payment>> search(@RequestParam String cardNumber) {
        return ResponseEntity.ok(service.search(cardNumber));
    }
}
