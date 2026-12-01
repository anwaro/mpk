-- Dump odwołuje się do roli "postgres" (GRANT/REVOKE na schemacie public).
-- Tworzymy ją, żeby import przeszedł bez błędów.
CREATE ROLE postgres;
