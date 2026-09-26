-- E-Commerce Order Management & Business Analytics Data Platform
-- Triggers

DELIMITER //

CREATE TRIGGER trg_inventory_update
AFTER UPDATE ON Inventory
FOR EACH ROW
BEGIN
    IF OLD.Stock_quantity <> NEW.Stock_quantity THEN
        INSERT INTO Inventory_Log (Inventory_ID, Old_quantity, New_quantity)
        VALUES (OLD.Inventory_ID, OLD.Stock_quantity, NEW.Stock_quantity);
    END IF;
END //

DELIMITER ;