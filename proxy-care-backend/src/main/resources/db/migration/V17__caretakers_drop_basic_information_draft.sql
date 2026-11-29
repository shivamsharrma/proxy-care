-- C2 basic information is saved straight onto the caretaker; there is no draft any more.
alter table caretakers drop column basic_information_draft;
