-- E-Commerce Order Management & Business Analytics Data Platform
-- Events

CREATE EVENT ev_cleanup_old_inventory_logs
ON SCHEDULE EVERY 1 DAY
DO
    DELETE FROM Inventory_Log
    WHERE Changed_at < NOW() - INTERVAL 90 DAY;