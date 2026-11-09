package com.example.ledger.dto;

import com.example.ledger.LedgerEntry;
import java.sql.Timestamp;
import java.util.UUID;

public record LedgerResponse(
    UUID id,
    UUID paymentId,
    String status,
    Timestamp recordedAt
) {
    public static LedgerResponse fromEntity(LedgerEntry entry) {
        return new LedgerResponse(
            entry.getId(),
            entry.getPaymentId(),
            entry.getStatus(),
            entry.getRecordedAt()
        );
    }
}
