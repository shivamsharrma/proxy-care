-- BankVerificationJob commits vendor_request_started_at before it first asks RazorpayX to send the Rs 1. A later run
-- that finds it set (and vendor_requested_at still null) may have sent a deposit, so only then does it look the
-- deposit up at RazorpayX before sending; a fresh attempt is sent without that lookup. Null until the first try.
alter table bank_verification_requests add column vendor_request_started_at timestamptz;
