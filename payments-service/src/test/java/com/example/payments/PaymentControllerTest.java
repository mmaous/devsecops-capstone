package com.example.payments;

import com.example.payments.dto.PaymentRequest;
import com.example.payments.dto.PaymentResponse;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

class PaymentControllerTest {

    @Test
    void shouldCreatePaymentSuccessfully() {
        UUID expectedId = UUID.randomUUID();

        // Lightweight test stub for service dependency
        PaymentService stubService = new PaymentService(null, null, "http://mock-ledger") {
            @Override
            public PaymentResponse createPayment(PaymentRequest req) {
                return new PaymentResponse(
                        expectedId,
                        "John Doe",
                        "************3456",
                        req.amount(),
                        req.currency(),
                        "PROCESSED",
                        Timestamp.from(Instant.now())
                );
            }
        };

        PaymentController controller = new PaymentController(stubService);

        PaymentRequest request = new PaymentRequest(
                "Jane Doe",
                "1234567890123456",
                "12/28",
                "123",
                new BigDecimal("100.50"),
                "USD"
        );

        ResponseEntity<PaymentResponse> response = controller.create(request);

        assertNotNull(response);
        assertEquals(HttpStatus.CREATED, response.getStatusCode());
        assertNotNull(response.getBody());
        assertEquals(expectedId, response.getBody().transactionId());
        assertEquals("************3456", response.getBody().maskedCardNumber());
        assertEquals("PROCESSED", response.getBody().status());
    }

    @Test
    void shouldMaskPanCorrectlyInPaymentResponse() {
        Payment payment = new Payment();
        payment.setId(UUID.randomUUID());
        payment.setCardNumber("1234567890123456");
        payment.setCardHolderName("John Doe");
        payment.setAmount(new BigDecimal("75.00"));
        payment.setCurrency("EUR");
        payment.setStatus("PROCESSED");
        payment.setCreatedAt(Timestamp.from(Instant.now()));

        PaymentResponse response = PaymentResponse.fromEntity(payment);

        assertEquals("************3456", response.maskedCardNumber());
        assertFalse(response.maskedCardNumber().contains("123456789012"));
    }
}
