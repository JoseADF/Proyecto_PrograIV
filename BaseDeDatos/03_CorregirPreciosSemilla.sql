USE [BDVehiculo];
GO
-- Corrige los precios de prueba a colones (antes parecían dólares)
UPDATE dbo.Publicaciones SET Precio = 14250000 WHERE PublicacionId = 1 AND Precio = 28500;
UPDATE dbo.Publicaciones SET Precio = 7100000  WHERE PublicacionId = 2 AND Precio = 14200;
UPDATE dbo.Publicaciones SET Precio = 15950000 WHERE PublicacionId = 3 AND Precio = 31900;
GO
