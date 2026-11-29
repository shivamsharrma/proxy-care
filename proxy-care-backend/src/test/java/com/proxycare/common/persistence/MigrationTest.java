package com.proxycare.common.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.proxycare.support.IntegrationTest;
import java.util.List;
import java.util.UUID;
import org.flywaydb.core.Flyway;
import org.flywaydb.core.api.MigrationVersion;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.testcontainers.postgresql.PostgreSQLContainer;

class MigrationTest extends IntegrationTest {

    private static final int POSTGRES_PORT = 5432;
    private static final MigrationVersion LAST_VERSION_BEFORE_THE_PHONE_BACKFILLS = MigrationVersion.fromVersion("14");

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    PostgreSQLContainer postgreSQLContainer;

    @Test
    void appMigrationsAppliedSuccessfully() {
        List<String> appliedVersions = jdbcTemplate.queryForList(
                """
                select version from flyway_schema_history
                where success and version in ('1', '2', '3', '4', '5') order by installed_rank
                """,
                String.class);

        assertThat(appliedVersions).containsExactly("1", "2", "3", "4", "5");
    }

    // Allowed values are validated in request DTOs, not by DB checks.
    @Test
    void profilesHaveNoPreferredLanguageCheck() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '3'", Long.class);
        Long languageCheckCount = jdbcTemplate.queryForObject(
                """
                select count(*) from pg_constraint
                where conrelid = 'public.profiles'::regclass and conname = 'profiles_preferred_language_check'
                """,
                Long.class);

        assertThat(appliedCount).isEqualTo(1);
        assertThat(languageCheckCount).isZero();
    }

    @Test
    void profilesDefaultToTheEnglishEnumName() {
        UUID id = UUID.randomUUID();

        testDb.insertProfile(id, "+919876543210", "USER");

        assertThat(testDb.preferredLanguageOf(id)).isEqualTo("EN");
    }

    @Test
    void profilesStartAtVersionZero() {
        UUID id = UUID.randomUUID();

        testDb.insertProfile(id, "+919876543210", "USER");

        assertThat(jdbcTemplate.queryForObject("select version from profiles where id = ?", Long.class, id))
                .isZero();
    }

    @Test
    void appUsersMigrationApplied() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '6'", Long.class);

        assertThat(appliedCount).isEqualTo(1);
    }

    @Test
    void appUsersHaveTheBaseEntityAndProfileColumns() {
        List<String> appUserColumns = jdbcTemplate.queryForList(
                """
                select column_name || ' ' || udt_name || ' ' || is_nullable from information_schema.columns
                where table_schema = 'public' and table_name = 'app_users'
                """,
                String.class);

        assertThat(appUserColumns).containsExactlyInAnyOrder(
                "id uuid NO",
                "created_at timestamptz NO",
                "updated_at timestamptz NO",
                "version int8 NO",
                "profile_id uuid NO",
                "full_name text NO",
                "sex text NO",
                "age int2 YES",
                "address text NO");
    }

    @Test
    void patientsMigrationApplied() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '7'", Long.class);

        assertThat(appliedCount).isEqualTo(1);
    }

    // 05_add_family_member.feature: the "Lives at my address" toggle was removed; every patient has its own address.
    @Test
    void patientsDropLivesAtUserAddressMigrationApplied() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '8'", Long.class);

        assertThat(appliedCount).isEqualTo(1);
    }

    // Columns are named after their type: the MobilityCategory field is mobilityCategory, its column mobility_category.
    @Test
    void patientsRenameMobilityMigrationApplied() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '9'", Long.class);

        assertThat(appliedCount).isEqualTo(1);
    }

    @Test
    void patientsHaveTheBaseEntityAndPatientColumns() {
        List<String> patientColumns = jdbcTemplate.queryForList(
                """
                select column_name || ' ' || udt_name || ' ' || is_nullable from information_schema.columns
                where table_schema = 'public' and table_name = 'patients'
                """,
                String.class);

        assertThat(patientColumns).containsExactlyInAnyOrder(
                "id uuid NO",
                "created_at timestamptz NO",
                "updated_at timestamptz NO",
                "version int8 NO",
                "user_id uuid NO",
                "relation text NO",
                "full_name text NO",
                "age int2 NO",
                "sex text NO",
                "mobile text YES",
                "address text NO",
                "mobility_category text NO",
                "health_notes text YES",
                "deleted_at timestamptz YES");
    }

    // The family list reads live patients by owner, so the index skips soft-deleted rows.
    @Test
    void patientsUserIndexCoversOnlyLivePatients() {
        List<String> indexDefinitions = jdbcTemplate.queryForList(
                "select indexdef from pg_indexes where schemaname = 'public' and indexname = 'patients_user_idx'",
                String.class);

        assertThat(indexDefinitions).singleElement().satisfies(indexDefinition -> assertThat(indexDefinition)
                .contains("ON public.patients")
                .contains("(user_id)")
                .contains("WHERE (deleted_at IS NULL)"));
    }

    @Test
    void enumsAsTextMigrationApplied() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '10'", Long.class);

        assertThat(appliedCount).isEqualTo(1);
    }

    // User decision 2026-11-26: enums are stored as text by their Java names (@Enumerated(STRING)), never as
    // Postgres enum types.
    @Test
    void publicSchemaHasNoEnumTypes() {
        Long enumTypeCount = jdbcTemplate.queryForObject(
                """
                select count(*) from pg_type t join pg_namespace n on n.oid = t.typnamespace
                where n.nspname = 'public' and t.typtype = 'e'
                """,
                Long.class);

        assertThat(enumTypeCount).isZero();
    }

    @Test
    void caretakersMigrationApplied() {
        Long appliedCount = jdbcTemplate.queryForObject(
                "select count(*) from flyway_schema_history where success and version = '11'", Long.class);

        assertThat(appliedCount).isEqualTo(1);
    }

    @Test
    void caretakerOnboardingMigrationsApplied() {
        List<String> appliedVersions = jdbcTemplate.queryForList(
                """
                select version from flyway_schema_history
                where success and version in ('12', '13', '14', '15', '16', '17', '18') order by installed_rank
                """,
                String.class);

        assertThat(appliedVersions).containsExactly("12", "13", "14", "15", "16", "17", "18");
    }

    // V15 and V16 rewrite stored phone numbers on a shared database, so they run here against rows stored at V14,
    // in a database of their own (the shared one is already past V14).
    @Test
    void thePhoneBackfillsKeepTheStoredNumbersAsE164() {
        String databaseName = "backfill_" + UUID.randomUUID().toString().replace("-", "");
        jdbcTemplate.execute("create database " + databaseName);
        try {
            DriverManagerDataSource dataSource = new DriverManagerDataSource(
                    jdbcUrlOf(databaseName), postgreSQLContainer.getUsername(), postgreSQLContainer.getPassword());
            migrate(dataSource, LAST_VERSION_BEFORE_THE_PHONE_BACKFILLS);
            JdbcTemplate backfillJdbcTemplate = new JdbcTemplate(dataSource);
            UUID profileId = UUID.randomUUID();
            insertProfileAtVersion14(backfillJdbcTemplate, profileId, "+919988776655");
            UUID appUserId = backfillJdbcTemplate.queryForObject(
                    """
                    insert into app_users (profile_id, full_name, sex, age, address, created_at, updated_at)
                    values (?, 'Anita Sharma', 'FEMALE', 30, '12 MG Road, Pune', now(), now()) returning id
                    """,
                    UUID.class,
                    profileId);
            UUID patientWithMobileId = insertPatientAtVersion14(backfillJdbcTemplate, appUserId, "+91", "9876543210");
            UUID patientWithoutMobileId = insertPatientAtVersion14(backfillJdbcTemplate, appUserId, null, null);
            backfillJdbcTemplate.update(
                    """
                    insert into caretakers (profile_id, status, onboarding_status, video_verification_status, kyc_step,
                                            created_at, updated_at)
                    values (?, 'PENDING', 'IN_PROGRESS', 'PENDING', 2, now(), now())
                    """,
                    profileId);

            migrate(dataSource, MigrationVersion.LATEST);

            assertThat(mobileOf(backfillJdbcTemplate, patientWithMobileId)).isEqualTo("+919876543210");
            assertThat(mobileOf(backfillJdbcTemplate, patientWithoutMobileId)).isNull();
            assertThat(backfillJdbcTemplate.queryForObject(
                            "select contact_number from caretakers where profile_id = ?", String.class, profileId))
                    .isEqualTo("+919988776655");
        } finally {
            jdbcTemplate.execute("drop database if exists " + databaseName + " with (force)");
        }
    }

    private String jdbcUrlOf(String databaseName) {
        return "jdbc:postgresql://" + postgreSQLContainer.getHost() + ":"
                + postgreSQLContainer.getMappedPort(POSTGRES_PORT) + "/" + databaseName;
    }

    private static void migrate(DriverManagerDataSource dataSource, MigrationVersion targetVersion) {
        Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration", "classpath:db/testmigration")
                .target(targetVersion)
                .load()
                .migrate();
    }

    private static void insertProfileAtVersion14(JdbcTemplate backfillJdbcTemplate, UUID profileId, String phone) {
        backfillJdbcTemplate.update("insert into auth.users (id) values (?)", profileId);
        backfillJdbcTemplate.update(
                "insert into profiles (id, phone, roles) values (?, ?, '{CARETAKER}'::text[])", profileId, phone);
    }

    private static UUID insertPatientAtVersion14(
            JdbcTemplate backfillJdbcTemplate, UUID appUserId, String mobileCountryCode, String mobileNumber) {
        return backfillJdbcTemplate.queryForObject(
                """
                insert into patients (user_id, relation, full_name, age, sex, mobile_country_code, mobile_number,
                                      address, mobility_category, created_at, updated_at)
                values (?, 'FATHER', 'Ramesh Sharma', 68, 'MALE', ?, ?, '12 MG Road, Pune', 'WHEELCHAIR', now(), now())
                returning id
                """,
                UUID.class,
                appUserId,
                mobileCountryCode,
                mobileNumber);
    }

    private static String mobileOf(JdbcTemplate backfillJdbcTemplate, UUID patientId) {
        return backfillJdbcTemplate.queryForObject(
                "select mobile from patients where id = ?", String.class, patientId);
    }

    // bank_verification_status is null until the payout account is first submitted.
    @Test
    void caretakersHaveTheBaseEntityAndStatusColumns() {
        List<String> caretakerColumns = jdbcTemplate.queryForList(
                """
                select column_name || ' ' || udt_name || ' ' || is_nullable from information_schema.columns
                where table_schema = 'public' and table_name = 'caretakers'
                """,
                String.class);

        assertThat(caretakerColumns).containsExactlyInAnyOrder(
                "id uuid NO",
                "created_at timestamptz NO",
                "updated_at timestamptz NO",
                "version int8 NO",
                "profile_id uuid NO",
                "status text NO",
                "onboarding_status text NO",
                "video_verification_status text NO",
                "bank_verification_status text YES",
                "kyc_step int2 NO",
                "rejected_reason text YES",
                "full_name text YES",
                "sex text YES",
                "age int2 YES",
                "email text YES",
                "contact_number text YES",
                "residential_address text YES",
                "occupation text YES",
                "marital_status text YES",
                "photo_file_id uuid YES",
                "vkyc_slot_at timestamptz YES");
    }

    // The account number is stored only encrypted; earlier attempts stay as history.
    @Test
    void bankVerificationRequestsHaveTheBaseEntityAndAttemptColumns() {
        assertThat(columnsOf("bank_verification_requests")).containsExactlyInAnyOrder(
                "id uuid NO",
                "created_at timestamptz NO",
                "updated_at timestamptz NO",
                "version int8 NO",
                "caretaker_id uuid NO",
                "status text NO",
                "failure_reason text YES",
                "account_holder_name text NO",
                "account_number_encrypted text NO",
                "account_last4 text NO",
                "ifsc text NO",
                "bank_name text NO",
                "bank_branch text NO",
                "razorpayx_contact_id text YES",
                "razorpayx_fund_account_id text YES",
                "razorpayx_validation_id text YES",
                "vendor_requested_at timestamptz YES",
                "vendor_request_started_at timestamptz YES",
                "next_check_at timestamptz NO");
    }

    @Test
    void filesHaveTheBaseEntityAndFileColumns() {
        assertThat(columnsOf("files")).containsExactlyInAnyOrder(
                "id uuid NO",
                "created_at timestamptz NO",
                "updated_at timestamptz NO",
                "version int8 NO",
                "owner_id uuid NO",
                "kind text NO",
                "file_name text NO",
                "mime_type text NO",
                "size_bytes int4 NO",
                "storage_path text NO");
    }

    @Test
    void webhookEventsHaveTheBaseEntityAndEventColumns() {
        assertThat(columnsOf("webhook_events")).containsExactlyInAnyOrder(
                "id uuid NO",
                "created_at timestamptz NO",
                "updated_at timestamptz NO",
                "version int8 NO",
                "provider text NO",
                "event_id text NO");
    }

    private List<String> columnsOf(String table) {
        return jdbcTemplate.queryForList(
                """
                select column_name || ' ' || udt_name || ' ' || is_nullable from information_schema.columns
                where table_schema = 'public' and table_name = ?
                """,
                String.class,
                table);
    }

    // Decision OQ-22: value rules live in the API only.
    @Test
    void caretakersHaveNoCheckConstraints() {
        Long checkConstraintCount = jdbcTemplate.queryForObject(
                "select count(*) from pg_constraint where conrelid = 'public.caretakers'::regclass and contype = 'c'",
                Long.class);

        assertThat(checkConstraintCount).isZero();
    }

    @Test
    void aProfileHasAtMostOneCaretakerRow() {
        UUID profileId = UUID.randomUUID();
        testDb.insertProfile(profileId, "+919988776655", "CARETAKER");
        testDb.insertOnboardingCaretaker(profileId, 2);

        assertThatThrownBy(() -> testDb.insertOnboardingCaretaker(profileId, 2))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void deletingTheProfileDeletesTheCaretaker() {
        UUID profileId = UUID.randomUUID();
        testDb.insertProfile(profileId, "+919988776655", "CARETAKER");
        testDb.insertOnboardingCaretaker(profileId, 2);

        jdbcTemplate.update("delete from profiles where id = ?", profileId);

        assertThat(testDb.count("caretakers")).isZero();
    }

    @Test
    void profileRolesAreATextArray() {
        String rolesType = jdbcTemplate.queryForObject(
                """
                select udt_name from information_schema.columns
                where table_schema = 'public' and table_name = 'profiles' and column_name = 'roles'
                """,
                String.class);

        assertThat(rolesType).isEqualTo("_text");
    }

    @Test
    void postgisExtensionExists() {
        assertThat(jdbcTemplate.queryForObject("select count(*) from pg_extension where extname = 'postgis'", Long.class))
                .isEqualTo(1);
    }
}
