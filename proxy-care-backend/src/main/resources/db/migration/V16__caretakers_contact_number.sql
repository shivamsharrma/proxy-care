-- The caretaker has no emergency contact. contact_number is the signed-in user's phone in E.164 form
-- (e.g. +919876543210), taken from the verified token when the caretakers row is created; the app never sends it.
alter table caretakers add column contact_number text;

-- Rows created before this column existed take the phone their profile was created with (also E.164).
update caretakers c
set contact_number = p.phone
from profiles p
where p.id = c.profile_id and c.contact_number is null;

alter table caretakers
    drop column emergency_contact_country_code,
    drop column emergency_contact_number;
