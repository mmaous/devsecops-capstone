package com.example.payments;

import com.example.payments.dto.PaymentRequest;
import com.example.payments.dto.PaymentResponse;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;

@Service
public class PaymentService {

    private final PaymentRepository repository;
    private final RestTemplate restTemplate;
    private final String ledgerUrl;

    @PersistenceContext
    private EntityManager entityManager;

    public PaymentService(
            PaymentRepository repository,
            RestTemplate restTemplate,
            @Value("${services.ledger.url:http://ledger-service:8080/api/ledger}") String ledgerUrl) {
        this.repository = repository;
        this.restTemplate = restTemplate;
        this.ledgerUrl = ledgerUrl;
    }

    public PaymentResponse createPayment(PaymentRequest request) {
        Payment payment = new Payment();
        payment.setCardNumber(request.cardNumber());
        payment.setCardHolderName(request.cardHolderName());
        payment.setAmount(request.amount());
        payment.setCurrency(request.currency());
        payment.setStatus("PENDING");
        payment.setCreatedAt(Timestamp.from(Instant.now()));
        payment = repository.save(payment);

        // Forward payment event to ledger service
        restTemplate.postForObject(ledgerUrl, Map.of("paymentId", payment.getId()), String.class);

        payment.setStatus("PROCESSED");
        payment = repository.save(payment);

        return PaymentResponse.fromEntity(payment);
    }

    // DELIBERATELY VULNERABLE: SQL injection via string concatenation (for SAST/DAST testing)
    @SuppressWarnings("unchecked")
    public List<Payment> search(String cardNumber) {
        String sql = "SELECT * FROM payments WHERE card_number = '" + cardNumber + "'";
        return entityManager.createNativeQuery(sql, Payment.class).getResultList();
    }
}
