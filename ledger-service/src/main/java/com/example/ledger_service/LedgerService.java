package com.example.ledger;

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

    public LedgerEntry record(UUID paymentId) {
        LedgerEntry entry = new LedgerEntry();
        entry.setPaymentId(paymentId);
        entry.setStatus("RECORDED");
        entry.setRecordedAt(Timestamp.from(Instant.now()));
        return repository.save(entry);
    }
}
