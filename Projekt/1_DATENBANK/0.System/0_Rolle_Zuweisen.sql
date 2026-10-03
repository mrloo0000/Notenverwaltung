
USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_rolle_zuweisen;

DELIMITER //

CREATE PROCEDURE p_rolle_zuweisen(
    IN v_rollenid
)
BEGIN
    Alter "javaroot" DEFAULT ROLE = Role(v_rollenid)

END //

DELIMITER ;
