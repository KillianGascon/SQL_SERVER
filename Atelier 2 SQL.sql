/* Création de la base */
CREATE DATABASE EmissionCarbone;
GO

/* Use de la base */
USE EmissionCarbone;
GO


/* Création des tables et clés */
CREATE TABLE dbo.Produit (
  ID_Produit     INT            NOT NULL IDENTITY(1,1),
  Nom_Produit    NVARCHAR(50)   NOT NULL,
  [Description]  NVARCHAR(100)  NULL,
  CONSTRAINT PK_Produit PRIMARY KEY (ID_Produit),
  CONSTRAINT UQ_Produit_Nom UNIQUE (Nom_Produit)
);

CREATE TABLE dbo.Secteur (
  ID_Secteur       INT           NOT NULL IDENTITY(1,1),
  Libelle_Secteur  NVARCHAR(50)  NOT NULL,
  CONSTRAINT PK_Secteur PRIMARY KEY (ID_Secteur),
  CONSTRAINT UQ_Secteur_Libelle UNIQUE (Libelle_Secteur)
);

CREATE TABLE dbo.Entreprise (
  ID_Entreprise   INT           NOT NULL IDENTITY(1,1),
  Nom_Entreprise  NVARCHAR(50)  NOT NULL,
  Directeur       NVARCHAR(50)  NOT NULL,
  NumTelephone    VARCHAR(14)   NULL,
  Date_Creation   DATE          NULL,
  ID_Secteur      INT           NOT NULL,
  CONSTRAINT PK_Entreprise PRIMARY KEY (ID_Entreprise),
  CONSTRAINT UQ_Entreprise_Nom UNIQUE (Nom_Entreprise),
  CONSTRAINT FK_Entreprise_Secteur
    FOREIGN KEY (ID_Secteur) REFERENCES dbo.Secteur(ID_Secteur),
  CONSTRAINT CK_Entreprise_NumTel_Format
    CHECK (
      NumTelephone IS NULL
      OR (LEN(NumTelephone) <= 14 AND NumTelephone NOT LIKE '%[^0-9 +-]%' )
    )
);

CREATE INDEX IX_Entreprise_ID_Secteur ON dbo.Entreprise(ID_Secteur);

CREATE TABLE dbo.Emission_Carbone (
  ID_Entreprise  INT           NOT NULL,
  ID_Produit     INT           NOT NULL,
  Quantite_CO2   DECIMAL(10,2) NOT NULL,
  Date_Emission  DATE          NULL,
  Lieu_Emission  NVARCHAR(50)  NULL,
  CONSTRAINT PK_EmissionCarbone PRIMARY KEY (ID_Entreprise, ID_Produit),
  CONSTRAINT FK_Emission_Entreprise
    FOREIGN KEY (ID_Entreprise) REFERENCES dbo.Entreprise(ID_Entreprise),
  CONSTRAINT FK_Emission_Produit
    FOREIGN KEY (ID_Produit) REFERENCES dbo.Produit(ID_Produit),
  CONSTRAINT CK_Emission_Qte_Positive CHECK (Quantite_CO2 >= 0)
);


CREATE INDEX IX_Emission_Produit ON dbo.Emission_Carbone(ID_Produit);
CREATE INDEX IX_Emission_Date ON dbo.Emission_Carbone(Date_Emission);

EXEC sp_help 'dbo.Produit';
EXEC sp_help 'dbo.Secteur';
EXEC sp_help 'dbo.Entreprise';
EXEC sp_help 'dbo.Emission_Carbone';

GO

-- Peuplement

SET IDENTITY_INSERT dbo.Secteur ON;

-- Insertion des données pour la table Secteur
INSERT INTO Secteur (ID_Secteur, Libelle_Secteur) VALUES
(1, 'Technologie'),
(2, 'Alimentation'),
(3, 'Automobile'),
(4, 'Mode'),
(5, 'Énergie'),
(6, 'Transport'),
(7, 'Construction'),
(8, 'Santé'),
(9, 'Finance'),
(10, 'Éducation'),
(11, 'Tourisme'),
(12, 'Pharmaceutique'),
(13, 'Services'),
(14, 'Agriculture'),
(15, 'Industrie');

SET IDENTITY_INSERT dbo.Secteur OFF;

SET IDENTITY_INSERT dbo.Entreprise ON;

-- Insertion des données pour la table Entreprise
INSERT INTO Entreprise (ID_Entreprise, Nom_Entreprise, Directeur, NumTelephone, Date_Creation, ID_Secteur) VALUES
(1, 'TechCorp', 'John Doe', '12345678901234', '2020-01-01', 1),
(2, 'FoodWorld', 'Jane Smith', '98765432109876', '2018-05-15', 2),
(3, 'AutoMakers', 'Michael Johnson', '55555555555555', '2019-11-20', 3),
(4, 'FashionStyle', 'Emily Brown', '66666666666666', '2020-08-10', 4),
(5, 'GreenPower', 'David Wilson', '77777777777777', '2017-03-25', 5),
(6, 'TransLogistics', 'Laura Johnson', '33333333333333', '2016-09-08', 6),
(7, 'BuildMasters', 'William Brown', '44444444444444', '2018-11-14', 7),
(8, 'HealthCarePlus', 'Olivia Taylor', '88888888888888', '2015-07-20', 8),
(9, 'FinanceExperts', 'Andrew Wilson', '99999999999999', '2019-04-30', 9),
(10, 'EduTech', 'Sophia Lee', '00000000000000', '2017-12-03', 10),
(11, 'TravelAdventures', 'Daniel Clark', '11111111111111', '2017-10-22', 11),
(12, 'PharmaCare', 'Emma White', '22222222222222', '2019-02-17', 12),
(13, 'ServiceMasters', 'Lucas Green', '33333333333333', '2016-06-05', 13),
(14, 'OrganicFarmers', 'Sophie Roberts', '44444444444444', '2018-08-12', 14),
(15, 'TechIndustries', 'Michael Adams', '55555555555555', '2020-04-28', 15),
(16, 'TechSolutions', 'Alex Johnson', '66666666666666', '2019-09-01', 1),
(17, 'DataTech', 'Sophie Lee', '77777777777777', '2017-11-15', 1),
(18, 'SoftwareWorld', 'Chris Brown', '88888888888888', '2020-03-20', 1),
(19, 'DigitalHub', 'Eva Smith', '99999999999999', '2018-07-10', 1),
(20, 'InnovateTech', 'Ryan Wilson', '00000000000000', '2021-05-05', 1),
(21, 'HealthyBites', 'Julia Martinez', '11111111111111', '2019-12-02', 2),
(22, 'OrganicEats', 'Carlos Sanchez', '22222222222222', '2018-04-18', 2),
(23, 'FreshHarvest', 'Isabella Nguyen', '33333333333333', '2020-08-25', 2),
(24, 'NaturalFoods', 'Miguel Rodriguez', '44444444444444', '2017-06-15', 2),
(25, 'GreenGrocers', 'Ana Costa', '55555555555555', '2016-10-10', 2),
(26, 'AutoSpeed', 'Diego Ramirez', '66666666666666', '2018-03-10', 3),
(27, 'CarWorld', 'Luciana Silva', '77777777777777', '2017-05-20', 3),
(28, 'MotorMasters', 'Pedro Santos', '88888888888888', '2019-01-15', 3),
(29, 'DriveTech', 'Marina Fernandez', '99999999999999', '2020-11-05', 3),
(30, 'AutoDesign', 'Gustavo Costa', '00000000000000', '2016-07-30', 3),
(31, 'FashionTrends', 'Sophie Brown', '11111111111111', '2017-04-12', 4),
(32, 'ChicStyle', 'Emma Garcia', '22222222222222', '2019-10-28', 4),
(33, 'EcoFashion', 'Lucas Perez', '33333333333333', '2018-08-05', 4),
(34, 'StyleMasters', 'Isabella Lopez', '44444444444444', '2020-02-15', 4),
(35, 'TrendyClothes', 'Mateo Martinez', '55555555555555', '2016-12-20', 4),
(36, 'GreenEnergy', 'Sophia Wilson', '66666666666666', '2019-06-08', 5),
(37, 'RenewablePower', 'Daniel Brown', '77777777777777', '2018-02-17', 5),
(38, 'SolarTech', 'Elena Rodriguez', '88888888888888', '2020-09-25', 5),
(39, 'WindWorks', 'Gabriel Silva', '99999999999999', '2017-11-30', 5),
(40, 'CleanEnergy', 'Camila Hernandez', '00000000000000', '2016-05-03', 5);

SET IDENTITY_INSERT dbo.Entreprise OFF;


SET IDENTITY_INSERT dbo.Produit ON;

-- Insertion des données pour la table Produit
INSERT INTO dbo.Produit (ID_Produit, Nom_Produit, Description) VALUES
(101, 'Smartphone', 'Téléphone intelligent avec des fonctionnalités avancées'),
(102, 'Pizza', 'Pizza traditionnelle italienne'),
(103, 'Voiture électrique', 'Voiture propulsée par un moteur électrique'),
(104, 'Chemise en coton bio', 'Chemise fabriquée à partir de coton biologique'),
(105, 'Panneau solaire', 'Panneau utilisé pour la conversion de l''énergie solaire en électricité'),
(106, 'Ordinateur portable', 'Ordinateur portable léger et performant'),
(107, 'Salade biologique', 'Salade fraîche composée d''ingrédients biologiques'),
(108, 'Vélo électrique', 'Vélo équipé d''un moteur électrique pour une conduite sans effort'),
(109, 'Costume en laine recyclée', 'Costume élégant fabriqué à partir de laine recyclée'),
(110, 'Livres éducatifs', 'Collection de livres couvrant divers sujets académiques'),
(111, 'Billet d''avion', 'Billet pour un vol international'),
(112, 'Médicament contre la fièvre', 'Traitement pour soulager les symptômes de la fièvre'),
(113, 'Service de nettoyage résidentiel', 'Service professionnel de nettoyage pour les maisons'),
(114, 'Légumes biologiques', 'Légumes frais cultivés sans pesticides ni produits chimiques'),
(115, 'Machine industrielle', 'Équipement utilisé dans le processus de fabrication');

SET IDENTITY_INSERT dbo.Produit OFF;


-- SET IDENTITY_INSERT dbo.Emission_Carbone ON;

-- Insertion des données pour la table Emission_Carbone
INSERT INTO Emission_Carbone (ID_Entreprise, ID_Produit, Quantite_CO2, Date_Emission, Lieu_Emission) VALUES
(1, 101, 10.5, '2023-02-10', 'New York'),
(2, 102, 5.2, '2023-03-15', 'Paris'),
(3, 103, 3.8, '2023-01-20', 'Tokyo'),
(4, 104, 1.2, '2023-04-05', 'Londres'),
(5, 105, 8.7, '2023-02-28', 'Berlin'),
(6, 106, 7.3, '2023-06-18', 'Los Angeles'),
(7, 107, 2.8, '2023-07-22', 'Rome'),
(8, 108, 4.5, '2023-08-30', 'Sydney'),
(9, 109, 1.9, '2023-09-10', 'Madrid'),
(10, 110, 3.6, '2023-10-05', 'Moscou'),
(11, 111, 15.2, '2023-11-15', 'Dubai'),
(12, 112, 0.9, '2023-12-20', 'Singapore'),
(13, 113, 3.6, '2024-01-10', 'Toronto'),
(14, 114, 2.1, '2024-02-05', 'Rio de Janeiro'),
(15, 115, 12.8, '2024-03-12', 'Shanghai');

-- Insertion de 20 lignes supplémentaires dans la table Emission_Carbone
INSERT INTO Emission_Carbone (ID_Entreprise, ID_Produit, Quantite_CO2, Date_Emission, Lieu_Emission) VALUES
(16, 101, 8.9, '2023-11-20', 'San Francisco'),
(17, 101, 7.5, '2023-10-18', 'Seattle'),
(18, 102, 4.3, '2023-09-15', 'Los Angeles'),
(19, 102, 6.1, '2023-08-12', 'Chicago'),
(20, 103, 3.2, '2023-07-10', 'New York'),
(21, 102, 5.8, '2023-06-08', 'Paris'),
(22, 103, 2.5, '2023-05-05', 'London'),
(23, 104, 1.7, '2023-04-03', 'Madrid'),
(24, 104, 2.9, '2023-03-01', 'Berlin'),
(25, 105, 6.4, '2023-02-28', 'Rome'),
(26, 103, 4.2, '2023-01-25', 'Tokyo'),
(27, 104, 2.8, '2022-12-22', 'Sydney'),
(28, 105, 7.6, '2022-11-20', 'Beijing'),
(29, 101, 9.3, '2022-10-18', 'Shanghai');

-- SET IDENTITY_INSERT dbo.Emission_Carbone OFF;

GO


USE EmissionCarbone;
GO

-- Etape 1 :
-- 1. Afficher les informations de la table Secteur.
SELECT * FROM Secteur;

-- 2. Afficher les informations de la table Produit.
SELECT * FROM Produit;

-- 3. Afficher les informations de la table Entreprise.
SELECT * FROM Entreprise;

-- 4. Afficher les informations de la table Emission_Carbone.
SELECT * FROM Emission_Carbone;

-- 5. Afficher l’ID du secteur « Mode ».
SELECT ID_Secteur FROM Secteur WHERE Libelle_Secteur = 'Mode';

-- 6. Afficher le libellé du secteur dont l’ID est 15.
SELECT Libelle_Secteur FROM Secteur WHERE ID_Secteur = 15;

-- 7. Afficher les secteurs dont le libellé commence par la lettre T.
SELECT * FROM Secteur WHERE Libelle_Secteur LIKE 'T%';

-- 8. Afficher les secteurs dont le libellé contient exactement 4 caractères.
SELECT * FROM Secteur WHERE Libelle_Secteur LIKE '____';

-- 9. Afficher tous les produits dont le nom commence par la lettre M.
SELECT * FROM Produit WHERE Nom_Produit LIKE 'M%';

-- 10. Afficher la description du produit « Vélo électrique ».
SELECT Description FROM Produit WHERE Nom_Produit = 'Vélo électrique';

-- 11. Afficher le nom et la description du produit dont l’ID est 111.
SELECT Nom_Produit, Description FROM dbo.Produit WHERE ID_Produit = 111;

-- 12. Afficher le nom du directeur de l’entreprise d’ID 4.
SELECT Directeur FROM dbo.Entreprise WHERE ID_Entreprise = 4;

-- 13. Afficher la date de création, le directeur et le numéro de téléphone de l’entreprise CleanEnergy.
SELECT Date_Creation, Directeur, NumTelephone FROM dbo.Entreprise WHERE Nom_Entreprise = 'CleanEnergy';

-- 14. Afficher les noms des entreprises créées entre 2020 et 2023.
SELECT Nom_Entreprise FROM dbo.Entreprise WHERE Date_Creation >= '2020-01-01' AND Date_Creation <  '2024-01-01';

-- 15. Afficher les émissions carbone concernant le produit d’ID 101.
SELECT * FROM dbo.Emission_Carbone WHERE ID_Produit = 101;

-- 16. Afficher le lieu et la date des émissions dont la quantité de CO2 est supérieure à 3.
SELECT Lieu_Emission, Date_Emission FROM dbo.Emission_Carbone WHERE Quantite_CO2 > 3;

-- 17. Afficher les émissions qui ont eu lieu à New York ou Londres.
SELECT * FROM dbo.Emission_Carbone WHERE Lieu_Emission IN ('New York', 'Londres', 'London');

-- 18. Afficher l’ID du produit et de l’entreprise pour les émissions entre le 01/01/2020 et le 31/12/2022.
SELECT ID_Produit, ID_Entreprise FROM dbo.Emission_Carbone WHERE Date_Emission >= '2020-01-01' AND Date_Emission <  '2022-12-31';

-- 19. Afficher les villes où il y a eu une émission du produit 102.
SELECT DISTINCT Lieu_Emission FROM dbo.Emission_Carbone WHERE ID_Produit = 102;

-- 20. Afficher les dates et lieux des émissions de l’entreprise d’ID 3.
SELECT Date_Emission, Lieu_Emission FROM dbo.Emission_Carbone WHERE ID_Entreprise = 3 ORDER BY Date_Emission;



-- Etape 2 :
-- 1. Donner le nombre total de secteurs enregistrés.
SELECT COUNT(*) AS TotalSecteurs
FROM dbo.Secteur;

-- 2. Afficher les libellés des secteurs dans l’ordre décroissant.
SELECT Libelle_Secteur
FROM dbo.Secteur
ORDER BY Libelle_Secteur DESC;

-- 3. Compter le nombre de produits dont le nom commence par L ou M.
SELECT COUNT(*) AS NbProduits
FROM dbo.Produit
WHERE Nom_Produit LIKE '[LM]%';

-- 4. Compter le nombre d’entreprises dirigées par Jane Smith.
SELECT COUNT(*) AS NbEntreprises
FROM dbo.Entreprise
WHERE Directeur = 'Jane Smith';

-- 5. Donner le nom et le directeur de la première entreprise créée.
SELECT TOP (1) Nom_Entreprise, Directeur
FROM dbo.Entreprise
ORDER BY Date_Creation ASC, ID_Entreprise ASC;

-- 6. Compter le nombre d’entreprises créées entre 2020 et 2024.
SELECT COUNT(*) AS NbEntreprises
FROM dbo.Entreprise
WHERE Date_Creation >= '2020-01-01'
  AND Date_Creation <  '2025-01-01';

-- 7. Compter le nombre d’entreprises dans le secteur d’ID 8.
SELECT COUNT(*) AS NbEntreprisesSecteur8
FROM dbo.Entreprise
WHERE ID_Secteur = 8;

-- 8. Donner le nombre d’entreprises par secteur (afficher uniquement l’ID du secteur).
SELECT ID_Secteur, COUNT(*) AS NbEntreprises
FROM dbo.Entreprise
GROUP BY ID_Secteur
ORDER BY ID_Secteur;

-- 9. Afficher la liste des entreprises de la plus ancienne à la plus récente.
SELECT Nom_Entreprise, Date_Creation
FROM dbo.Entreprise
ORDER BY Date_Creation ASC, ID_Entreprise ASC;

-- 10. Donner le nombre d’entreprises créées par année.
SELECT YEAR(Date_Creation) AS Annee, COUNT(*) AS NbEntreprises
FROM dbo.Entreprise
GROUP BY YEAR(Date_Creation)
ORDER BY Annee;

-- 11. Donner la moyenne de CO2 produite par le produit d’ID 105.
SELECT AVG(Quantite_CO2) AS Moyenne_CO2_Produit105
FROM dbo.Emission_Carbone
WHERE ID_Produit = 105;

-- 12. Donner la somme des émissions de CO2 par entreprise.
SELECT ID_Entreprise, SUM(Quantite_CO2) AS Total_CO2
FROM dbo.Emission_Carbone
GROUP BY ID_Entreprise
ORDER BY ID_Entreprise;

-- 13. Identifier les produits dont les émissions dépassent la moyenne.
SELECT ec.ID_Produit, p.Nom_Produit, AVG(ec.Quantite_CO2) AS Moyenne_Produit
FROM dbo.Emission_Carbone AS ec
JOIN dbo.Produit AS p ON p.ID_Produit = ec.ID_Produit
GROUP BY ec.ID_Produit, p.Nom_Produit
HAVING AVG(ec.Quantite_CO2) > (SELECT AVG(Quantite_CO2) FROM dbo.Emission_Carbone)
ORDER BY Moyenne_Produit DESC;

-- 14. Pour chaque entreprise et chaque produit, donner la somme et la moyenne de CO2.
SELECT ec.ID_Entreprise, e.Nom_Entreprise,
       ec.ID_Produit,   p.Nom_Produit,
       SUM(ec.Quantite_CO2) AS Somme_CO2,
       AVG(ec.Quantite_CO2) AS Moyenne_CO2
FROM dbo.Emission_Carbone AS ec
JOIN dbo.Entreprise AS e ON e.ID_Entreprise = ec.ID_Entreprise
JOIN dbo.Produit   AS p ON p.ID_Produit   = ec.ID_Produit
GROUP BY ec.ID_Entreprise, e.Nom_Entreprise, ec.ID_Produit, p.Nom_Produit
ORDER BY ec.ID_Entreprise, ec.ID_Produit;

-- 15. Donner l’écart maximum entre la quantité de CO2 la plus élevée et la plus faible,
--     en affichant le produit, l’entreprise et la date correspondants.
WITH MaxVal AS (
  SELECT TOP (1) ec.ID_Produit, ec.ID_Entreprise, ec.Date_Emission, ec.Quantite_CO2
  FROM dbo.Emission_Carbone ec
  ORDER BY ec.Quantite_CO2 DESC, ec.Date_Emission ASC
),
MinVal AS (
  SELECT TOP (1) ec.ID_Produit, ec.ID_Entreprise, ec.Date_Emission, ec.Quantite_CO2
  FROM dbo.Emission_Carbone ec
  ORDER BY ec.Quantite_CO2 ASC, ec.Date_Emission ASC
)
SELECT
  (mx.Quantite_CO2 - mn.Quantite_CO2) AS Ecart_Max_CO2,
  mx.ID_Produit      AS Produit_Max,  pmax.Nom_Produit     AS Nom_Produit_Max,
  mx.ID_Entreprise   AS Entreprise_Max, emax.Nom_Entreprise AS Nom_Entreprise_Max,
  mx.Date_Emission   AS Date_Max,
  mn.ID_Produit      AS Produit_Min,  pmin.Nom_Produit     AS Nom_Produit_Min,
  mn.ID_Entreprise   AS Entreprise_Min, emin.Nom_Entreprise AS Nom_Entreprise_Min,
  mn.Date_Emission   AS Date_Min
FROM MaxVal mx
CROSS JOIN MinVal mn
JOIN dbo.Produit   pmax ON pmax.ID_Produit     = mx.ID_Produit
JOIN dbo.Entreprise emax ON emax.ID_Entreprise = mx.ID_Entreprise
JOIN dbo.Produit   pmin ON pmin.ID_Produit     = mn.ID_Produit
JOIN dbo.Entreprise emin ON emin.ID_Entreprise = mn.ID_Entreprise;



-- Étape 3 :
-- 1. Lister les entreprises appartenant au secteur Agriculture.
SELECT e.*
FROM dbo.Entreprise AS e
JOIN dbo.Secteur AS s ON s.ID_Secteur = e.ID_Secteur
WHERE s.Libelle_Secteur = 'Agriculture';

-- 2. Donner les libellés des secteurs dont les entreprises ont été créées avant 2020.
SELECT DISTINCT s.Libelle_Secteur
FROM dbo.Secteur AS s
JOIN dbo.Entreprise AS e ON e.ID_Secteur = s.ID_Secteur
WHERE e.Date_Creation < '2020-01-01';

-- 3. Donner le nom des produits de l’entreprise EduTech.
SELECT DISTINCT p.Nom_Produit
FROM dbo.Produit AS p
JOIN dbo.Emission_Carbone AS ec ON ec.ID_Produit = p.ID_Produit
JOIN dbo.Entreprise AS e ON e.ID_Entreprise = ec.ID_Entreprise
WHERE e.Nom_Entreprise = 'EduTech';

-- 4. Donner le nom des entreprises ayant produit une quantité de CO2 supérieure à 5.
SELECT DISTINCT e.Nom_Entreprise
FROM dbo.Entreprise AS e
JOIN dbo.Emission_Carbone AS ec ON ec.ID_Entreprise = e.ID_Entreprise
WHERE ec.Quantite_CO2 > 5;

-- 5. Donner le nom des entreprises ayant produit des ordinateurs portables.
SELECT DISTINCT e.Nom_Entreprise
FROM dbo.Entreprise AS e
JOIN dbo.Emission_Carbone AS ec ON ec.ID_Entreprise = e.ID_Entreprise
JOIN dbo.Produit AS p ON p.ID_Produit = ec.ID_Produit
WHERE p.Nom_Produit = 'Ordinateur portable';

-- 6. Donner la description des produits dont les émissions sont inférieures à 3.
SELECT DISTINCT p.Description
FROM dbo.Produit AS p
JOIN dbo.Emission_Carbone AS ec ON ec.ID_Produit = p.ID_Produit
WHERE ec.Quantite_CO2 < 3;

-- 7. Donner toutes les informations sur le produit ayant émis la quantité la plus élevée de CO2.
SELECT TOP (1) p.*, ec.Quantite_CO2, ec.Date_Emission, ec.Lieu_Emission
FROM dbo.Produit AS p
JOIN dbo.Emission_Carbone AS ec ON ec.ID_Produit = p.ID_Produit
ORDER BY ec.Quantite_CO2 DESC;

-- 8. Afficher les entreprises ayant produit une quantité de CO2 supérieure à la moyenne, groupées par secteur.
SELECT s.Libelle_Secteur, e.Nom_Entreprise, AVG(ec.Quantite_CO2) AS Moyenne_CO2
FROM dbo.Emission_Carbone AS ec
JOIN dbo.Entreprise AS e ON e.ID_Entreprise = ec.ID_Entreprise
JOIN dbo.Secteur AS s ON s.ID_Secteur = e.ID_Secteur
GROUP BY s.Libelle_Secteur, e.Nom_Entreprise
HAVING AVG(ec.Quantite_CO2) > (SELECT AVG(Quantite_CO2) FROM dbo.Emission_Carbone)
ORDER BY s.Libelle_Secteur;

-- 9. Pour chaque secteur, afficher l’écart maximal des quantités de CO2 produites.
SELECT s.Libelle_Secteur,
       MAX(ec.Quantite_CO2) - MIN(ec.Quantite_CO2) AS Ecart_Max_CO2
FROM dbo.Emission_Carbone AS ec
JOIN dbo.Entreprise AS e ON e.ID_Entreprise = ec.ID_Entreprise
JOIN dbo.Secteur AS s ON s.ID_Secteur = e.ID_Secteur
GROUP BY s.Libelle_Secteur
ORDER BY s.Libelle_Secteur;

-- 10. Afficher les produits ayant émis la plus faible quantité de CO2 ainsi que le lieu correspondant.
SELECT p.Nom_Produit, ec.Lieu_Emission, ec.Quantite_CO2
FROM dbo.Produit AS p
JOIN dbo.Emission_Carbone AS ec ON ec.ID_Produit = p.ID_Produit
WHERE ec.Quantite_CO2 = (SELECT MIN(Quantite_CO2) FROM dbo.Emission_Carbone);



-- Etape 4 :

-- Identifier les 3 secteurs les plus émetteurs en 2023 (somme de CO2) et, pour chacun, 
-- l’entreprise la plus émettrice et le produit le plus émetteur au sein du secteur.

-- Top 3 secteurs émetteurs en 2023 + entreprise et produit les plus émetteurs par secteur
WITH Emissions2023 AS (
  SELECT ec.ID_Entreprise, ec.ID_Produit, ec.Quantite_CO2, ec.Date_Emission
  FROM dbo.Emission_Carbone AS ec
  WHERE ec.Date_Emission >= '2023-01-01'
    AND ec.Date_Emission <  '2024-01-01'
),
CO2_Secteur AS (
  SELECT s.ID_Secteur,
         s.Libelle_Secteur,
         SUM(e23.Quantite_CO2) AS Total_CO2_Secteur
  FROM Emissions2023 e23
  JOIN dbo.Entreprise AS e ON e.ID_Entreprise = e23.ID_Entreprise
  JOIN dbo.Secteur   AS s ON s.ID_Secteur    = e.ID_Secteur
  GROUP BY s.ID_Secteur, s.Libelle_Secteur
)
SELECT TOP (3)
    cs.ID_Secteur,
    cs.Libelle_Secteur,
    cs.Total_CO2_Secteur,

    -- Entreprise la plus émettrice dans le secteur
    topE.Nom_Entreprise       AS Entreprise_Top,
    topE.Total_CO2_Entreprise AS CO2_Entreprise_Top,

    -- Produit le plus émetteur (toutes entreprises) dans le secteur
    topP.Nom_Produit    AS Produit_Top,
    topP.Total_CO2_Prod AS CO2_Produit_Top
FROM CO2_Secteur cs

-- Entreprise top par secteur
CROSS APPLY (
  SELECT TOP (1)
         e.Nom_Entreprise,
         SUM(e23.Quantite_CO2) AS Total_CO2_Entreprise
  FROM Emissions2023 e23
  JOIN dbo.Entreprise e ON e.ID_Entreprise = e23.ID_Entreprise
  WHERE e.ID_Secteur = cs.ID_Secteur
  GROUP BY e.Nom_Entreprise
  ORDER BY SUM(e23.Quantite_CO2) DESC, MIN(e23.Date_Emission) ASC
) AS topE

-- Produit top par secteur (toutes entreprises du secteur)
CROSS APPLY (
  SELECT TOP (1)
         p.Nom_Produit,
         SUM(e23.Quantite_CO2) AS Total_CO2_Prod
  FROM Emissions2023 e23
  JOIN dbo.Entreprise e ON e.ID_Entreprise = e23.ID_Entreprise
  JOIN dbo.Produit   p ON p.ID_Produit     = e23.ID_Produit
  WHERE e.ID_Secteur = cs.ID_Secteur
  GROUP BY p.Nom_Produit
  ORDER BY SUM(e23.Quantite_CO2) DESC, MIN(e23.Date_Emission) ASC
) AS topP

ORDER BY cs.Total_CO2_Secteur DESC;
