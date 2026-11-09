package com.example.ledger;

import com.example.ledger.dto.LedgerRecordRequest;
import com.example.ledger.dto.LedgerResponse;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

class LedgerControllerTest {

    @Test
    void shouldRecordLedgerEntrySuccessfully() {
        UUID paymentId = UUID.randomUUID();
        UUID ledgerId = UUID.randomUUID();

        // Lightweight test stub for service dependency
        LedgerService stubService = new LedgerService(null) {
            @Override
            public LedgerResponse record(UUID pid) {
                return new LedgerResponse(
                        ledgerId,
                        pid,
                        "RECORDED",
                        Timestamp.from(Instant.now())
                );
            }
        };

        LedgerController controller = new LedgerController(stubService);
        LedgerRecordRequest request = new LedgerRecordRequest(paymentId);

        ResponseEntity<LedgerResponse> response = controller.create(request);

        assertNotNull(response);
        assertEquals(HttpStatus.CREATED, response.getStatusCode());
        assertNotNull(response.getBody());
        assertEquals(ledgerId, response.getBody().id());
        assertEquals(paymentId, response.getBody().paymentId());
        assertEquals("RECORDED", response.getBody().status());
    }
}
