package com.proxycare.features.caretaker.repository;

import com.proxycare.features.caretaker.entity.BankVerificationRequestEntity;
import java.time.ZonedDateTime;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface BankVerificationRequestRepository extends JpaRepository<BankVerificationRequestEntity, UUID> {

    Optional<BankVerificationRequestEntity> findFirstByCaretakerIdOrderByCreatedAtDesc(UUID caretakerId);

    Optional<BankVerificationRequestEntity> findByRazorpayxValidationId(String razorpayxValidationId);

    /**
     * Locks the most overdue attempt in {@code status} for the rest of the transaction and returns its id. SKIP
     * LOCKED leaves rows another job instance holds, so two instances never claim the same attempt. Only the id is
     * read, so a row that can't be loaded (e.g. undecryptable) can still be claimed and pushed back.
     */
    @Query(value = """
            select id from bank_verification_requests
            where status = :status and next_check_at <= :now
            order by next_check_at
            limit 1
            for update skip locked
            """, nativeQuery = true)
    Optional<UUID> lockNextDueId(@Param("status") String status, @Param("now") ZonedDateTime now);

    @Modifying
    @Query("update BankVerificationRequestEntity b set b.nextCheckAt = :nextCheckAt where b.id = :id")
    void updateNextCheckAt(@Param("id") UUID id, @Param("nextCheckAt") ZonedDateTime nextCheckAt);
}
