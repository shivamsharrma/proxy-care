-- The patient's optional mobile becomes one E.164 string (e.g. +919876543210) instead of a country code and a
-- number in two columns. Its format is checked by SavePatientRequest only, so no check constraint (decision OQ-22).
alter table patients add column mobile text;

update patients
set mobile = mobile_country_code || mobile_number
where mobile_country_code is not null and mobile_number is not null;

alter table patients
    drop column mobile_country_code,
    drop column mobile_number;
