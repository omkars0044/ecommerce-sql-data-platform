-- E-Commerce Order Management & Business Analytics Data Platform
-- Stored Procedures

DELIMITER //

CREATE PROCEDURE sp_place_order(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_warehouse_id INT,
    IN p_quantity INT,
    IN p_shipping_address VARCHAR(255)
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_order_id INT;

    START TRANSACTION;

    SELECT Price INTO v_price FROM Product WHERE Product_ID = p_product_id;

    UPDATE Inventory
    SET Stock_quantity = Stock_quantity - p_quantity
    WHERE Product_ID = p_product_id AND Warehouse_ID = p_warehouse_id;

    INSERT INTO `Order` (Customer_ID, Shipping_address, Total_amount)
    VALUES (p_customer_id, p_shipping_address, v_price * p_quantity);

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO Order_Items (Order_ID, Product_ID, Quantity, Price_at_order_time)
    VALUES (v_order_id, p_product_id, p_quantity, v_price);

    COMMIT;
END //

DELIMITER ;