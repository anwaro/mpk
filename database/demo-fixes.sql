-- Poprawki potrzebne, by dump działał z kodem PHP.

-- admin_model.php robi strtoupper() na loginie, a w dumpie login jest małymi literami.
-- Dane logowania do panelu: admin / root
UPDATE admin SET login = UPPER(login);
