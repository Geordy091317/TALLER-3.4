-- TALLER 3.3 TIGGERS NORTHWIND
-- FECHA: 10/12/25
-- AUTORES: FRANCO GEORDY VELASQUEZ HERRERA, Fabrizzio CALED SANCHO CHUMBALQUI, Aldo Rodrigo Chambi Gonzales 

SELECT * FROM Products;
SELECT * FROM [Order Details];
-- Crear un trigger que impida registrar una venta cuando la cantidad solicitada sea mayor al stock del producto.
CREATE TRIGGER trg_ValidarStock
ON [Order Details]
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Products p ON i.ProductID = p.ProductID
        WHERE i.Quantity > p.UnitsInStock
    )
    BEGIN
        RAISERROR('No hay stock suficiente para realizar la venta.',16,1);
        RETURN;
    END

    INSERT INTO [Order Details]
    SELECT * FROM inserted;
END;

INSERT INTO [Order Details]
VALUES (10248, 1, 18, 500, 0);

-- Crear un trigger que descuente automáticamente el stock del producto al registrar una venta.
SELECT ProductID, ProductName, UnitsInStock
FROM Products
WHERE ProductID = 2;
-- Crear un trigger que descuente automáticamente el stock del producto al registrar una venta.
DROP TRIGGER IF EXISTS trg_DescontarStock;
GO
CREATE TRIGGER trg_DescontarStock
ON [Order Details]
AFTER INSERT
AS
BEGIN
    UPDATE p
    SET p.UnitsInStock = p.UnitsInStock - i.Quantity
    FROM Products p
    JOIN inserted i ON p.ProductID = i.ProductID;
END;
GO
INSERT INTO [Order Details]
VALUES (10248, 2, 18, 3, 0);
 
-- Crear un trigger que impida eliminar productos que ya han sido vendidos.
SELECT * FROM Products WHERE ProductID = 1;
SELECT * FROM [Order Details] WHERE ProductID = 1;

-- Crear un trigger que impida eliminar productos que ya han sido vendidos.
DROP TRIGGER IF EXISTS trg_NoBorrarProductosVendidos;
GO
CREATE TRIGGER trg_NoBorrarProductosVendidos
ON Products
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN [Order Details] od ON d.ProductID = od.ProductID
    )
    BEGIN
        RAISERROR('No se puede eliminar un producto ya vendido.',16,1);
        RETURN;
    END

    DELETE FROM Products
    WHERE ProductID IN (SELECT ProductID FROM deleted);
END;
GO

DELETE FROM Products WHERE ProductID = 1;

-- Crear un trigger que impida registrar una fecha de envío anterior a la fecha del pedido.
SELECT OrderID, OrderDate, ShippedDate
FROM Orders
WHERE OrderID = 10248;

-- Crear un trigger que impida registrar una fecha de envío anterior a la fecha del pedido.
DROP TRIGGER IF EXISTS trg_ValidarFechasEnvio;
GO
CREATE TRIGGER trg_ValidarFechasEnvio
ON Orders
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE ShippedDate < OrderDate
    )
    BEGIN
        RAISERROR('La fecha de envío no puede ser menor que la fecha del pedido.',16,1);
        ROLLBACK;
    END
END;
GO

UPDATE Orders
SET ShippedDate = '1996-06-30'
WHERE OrderID = 10248;

-- Crear un trigger que registre automáticamente la fecha de modificación y el usuario cuando se cambie el precio de un producto.
SELECT ProductID, ProductName, UnitPrice
FROM Products
WHERE ProductID = 1;


DROP TABLE IF EXISTS AuditoriaPrecios;
GO
CREATE TABLE AuditoriaPrecios (
    id INT IDENTITY PRIMARY KEY,
    ProductID INT,
    PrecioAnterior DECIMAL(10,2),
    PrecioNuevo DECIMAL(10,2),
    FechaModificacion DATETIME,
    Usuario VARCHAR(50)
);
GO
-- TIGGER
DROP TRIGGER IF EXISTS trg_AuditoriaPrecios;
GO
CREATE TRIGGER trg_AuditoriaPrecios
ON Products
AFTER UPDATE
AS
BEGIN
    INSERT INTO AuditoriaPrecios
    SELECT 
        d.ProductID,
        d.UnitPrice,
        i.UnitPrice,
        GETDATE(),
        SUSER_NAME()
    FROM deleted d
    JOIN inserted i ON d.ProductID = i.ProductID
    WHERE d.UnitPrice <> i.UnitPrice;
END;
GO

UPDATE Products
SET UnitPrice = 70
WHERE ProductID = 1;

SELECT * FROM AuditoriaPrecios;
