package com.example.ledger;

import com.example.ledger.dto.LedgerResponse;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Service
public class LedgerService {

    private final LedgerEntryRepository repository;

    public LedgerService(LedgerEntryRepository repository) {
        this.repository = repository;
    }

    public LedgerResponse record(UUID paymentId) {
        LedgerEntry entry = new LedgerEntry();
        entry.setPaymentId(paymentId);
        entry.setStatus("RECORDED");
        entry.setRecordedAt(Timestamp.from(Instant.now()));
        entry = repository.save(entry);
        return LedgerResponse.fromEntity(entry);
    }
}
