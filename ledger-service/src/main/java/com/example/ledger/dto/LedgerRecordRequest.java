package com.example.ledger.dto;

import jakarta.validation.constraints.NotNull;
import java.util.UUID;

public record LedgerRecordRequest(
    @NotNull(message = "Payment ID is required")
    UUID paymentId
) {}
