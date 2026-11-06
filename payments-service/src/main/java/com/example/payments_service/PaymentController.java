package com.example.payments;

import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/payments")
public class PaymentController {

    public record PaymentRequest(String cardNumber, BigDecimal amount, String currency) {}

    private final PaymentService service;

    public PaymentController(PaymentService service) {
        this.service = service;
    }

    @PostMapping
    public Payment create(@RequestBody PaymentRequest request) {
        return service.createPayment(request.cardNumber(), request.amount(), request.currency());
    }

    @GetMapping("/search")
    public List<Payment> search(@RequestParam String cardNumber) {
        return service.search(cardNumber);
    }
}
