package com.example.payments.dto;

import com.example.payments.Payment;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.UUID;

public record PaymentResponse(
    UUID transactionId,
    String cardHolderName,
    String maskedCardNumber,
    BigDecimal amount,
    String currency,
    String status,
    Timestamp createdAt
) {
    public static PaymentResponse fromEntity(Payment payment) {
        return new PaymentResponse(
            payment.getId(),
            payment.getCardHolderName(),
            maskPan(payment.getCardNumber()),
            payment.getAmount(),
            payment.getCurrency(),
            payment.getStatus(),
            payment.getCreatedAt()
        );
    }

    /**
     * PCI-DSS Req 3.4 compliance: Mask PAN when displayed or returned over API.
     * Retains last 4 digits only.
     */
    private static String maskPan(String cardNumber) {
        if (cardNumber == null || cardNumber.length() < 4) {
            return "************";
        }
        int len = cardNumber.length();
        return "*".repeat(len - 4) + cardNumber.substring(len - 4);
    }
}
