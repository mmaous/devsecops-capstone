package com.example.payments;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;

@Service
public class PaymentService {

    private static final String LEDGER_URL = "http://ledger-service:8080/api/ledger";

    private final PaymentRepository repository;
    private final RestTemplate restTemplate;

    @PersistenceContext
    private EntityManager entityManager;

    public PaymentService(PaymentRepository repository, RestTemplate restTemplate) {
        this.repository = repository;
        this.restTemplate = restTemplate;
    }

    public Payment createPayment(String cardNumber, BigDecimal amount, String currency) {
        Payment payment = new Payment();
        payment.setCardNumber(cardNumber);
        payment.setAmount(amount);
        payment.setCurrency(currency);
        payment.setStatus("PENDING");
        payment.setCreatedAt(Timestamp.from(Instant.now()));
        payment = repository.save(payment);

        restTemplate.postForObject(LEDGER_URL, Map.of("paymentId", payment.getId()), String.class);

        payment.setStatus("PROCESSED");
        return repository.save(payment);
    }

    // DELIBERATELY VULNERABLE: SQL injection via string concatenation (for SAST testing only)
    @SuppressWarnings("unchecked")
    public List<Payment> search(String cardNumber) {
        String sql = "SELECT * FROM payments WHERE card_number = '" + cardNumber + "'";
        return entityManager.createNativeQuery(sql, Payment.class).getResultList();
    }
}
