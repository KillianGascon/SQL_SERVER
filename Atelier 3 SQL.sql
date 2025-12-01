-- INDEX 1 : Recherche d’une entreprise par son nom
-- Objectif :
--     - Accélérer les recherches du type :
--           SELECT ... FROM Entreprise WHERE Nom_Entreprise = 'X'
-- Justification :
--     - Champ très utilisé pour rechercher une entreprise.
--     - Forte sélectivité → très efficace en index non-clusterisé.
CREATE INDEX IX_Entreprise_Nom
    ON Entreprise (Nom_Entreprise);
GO


-- INDEX 2 : Filtrer les entreprises par secteur
-- Objectif :
--     - Optimiser les requêtes :
--         SELECT ... FROM Entreprise WHERE ID_Secteur = X
-- Justification :
--     - Champ souvent utilisé comme critère de filtrage.
CREATE INDEX IX_Entreprise_Secteur
    ON Entreprise (ID_Secteur);
GO


-- INDEX 3 : Emissions par produit et période
-- Objectif :
--     - Optimiser les requêtes :
--           WHERE ID_Produit = X AND Date_Emission BETWEEN ...
-- Justification :
--     - Index composite (ID_Produit + Date_Emission) = parfait pour ce type de filtre.
--     - INCLUDE Quantite_CO2 → évite les lookups inutiles.
CREATE INDEX IX_Emission_Produit_Date
    ON Emission_Carbone (ID_Produit, Date_Emission)
    INCLUDE (Quantite_CO2);
GO


-- INDEX 4 : Emissions par lieu
-- Objectif :
--     - Optimiser les agrégations par zone géographique
--     - Souvent utilisé dans des analyses environnementales
CREATE INDEX IX_Emission_Lieu
    ON Emission_Carbone (Lieu_Emission)
    INCLUDE (Quantite_CO2);
GO


-- Procédure : sp_AjouterEntreprise
-- Objectif :
--     - Standardiser l’ajout d’une entreprise
-- Règles :
--     - Le secteur doit exister
--     - Le nom doit être unique
CREATE PROCEDURE sp_AjouterEntreprise
    @Nom VARCHAR(100),
    @Directeur VARCHAR(100),
    @NumTelephone VARCHAR(20),
    @DateCreation DATE,
    @ID_Secteur INT
AS
BEGIN
    -- Vérification : secteur valide ?
    IF NOT EXISTS (SELECT 1 FROM Secteur WHERE ID_Secteur = @ID_Secteur)
    BEGIN
        RAISERROR('Erreur : Le secteur spécifié n''existe pas.', 16, 1);
        RETURN;
    END;

    -- Vérification : nom unique ?
    IF EXISTS (SELECT 1 FROM Entreprise WHERE Nom_Entreprise = @Nom)
    BEGIN
        RAISERROR('Erreur : Ce nom d''entreprise existe déjà.', 16, 1);
        RETURN;
    END;

    -- Insertion de l’entreprise
    INSERT INTO Entreprise (Nom_Entreprise, Directeur, NumTelephone, Date_Creation, ID_Secteur)
    VALUES (@Nom, @Directeur, @NumTelephone, @DateCreation, @ID_Secteur);

    PRINT 'Entreprise ajoutée avec succès.';
END;
GO

EXEC sp_AjouterEntreprise 'test', 'Dupont', '0102030405', '2020-05-01', 3;
EXEC sp_AjouterEntreprise 'testtt', 'Dupliqué', '0102030405', '2020-05-01', 3;
EXEC sp_AjouterEntreprise 'EcoPlus', 'Martin', '0102030405', '2020-05-01', 999;



-- Fonction : fn_EstTelephoneValide
-- Objectif :
--     - Vérifier le format d'un numéro de téléphone
-- Règles :
--     - Longueur : 10 à 14
--     - Peut commencer par +, sinon chiffres uniquement
--     - Aucun caractère spécial ni lettre
CREATE FUNCTION dbo.fn_EstTelephoneValide (@NumTelephone VARCHAR(20))
RETURNS BIT
AS
BEGIN
    -- Retirer les espaces
    SET @NumTelephone = REPLACE(@NumTelephone, ' ', '');

    -- Longueur invalide ?
    IF LEN(@NumTelephone) < 10 OR LEN(@NumTelephone) > 14
        RETURN 0;

    -- Vérification du format :
    -- - commence par + ou par un chiffre
    -- - doit contenir uniquement chiffres et éventuellement +
    IF (@NumTelephone LIKE '+[0-9]%' OR @NumTelephone LIKE '[0-9]%')
       AND @NumTelephone NOT LIKE '%[^0-9+]%'
        RETURN 1;

    RETURN 0;
END;
GO


SELECT dbo.fn_EstTelephoneValide('+33612345678');
SELECT dbo.fn_EstTelephoneValide('0612345678');
SELECT dbo.fn_EstTelephoneValide('12-34-56');
SELECT dbo.fn_EstTelephoneValide('abc123');


-- Procédure : sp_MajTelephoneEntreprise
-- Objectif :
--     - Mettre à jour un numéro de téléphone
-- Règles :
--     - Numéro validé par la fonction fn_EstTelephoneValide
ALTER PROCEDURE sp_MajTelephoneEntreprise
    @ID_Entreprise INT,
    @NumTelephone VARCHAR(20)
AS
BEGIN
    -- Validation via fonction centralisée
    IF dbo.fn_EstTelephoneValide(@NumTelephone) = 0
    BEGIN
        RAISERROR('Numéro de téléphone invalide', 16, 1);
        RETURN;
    END;

    -- Mise à jour simple
    UPDATE Entreprise
    SET NumTelephone = @NumTelephone
    WHERE ID_Entreprise = @ID_Entreprise;
END;
GO

EXEC sp_MajTelephoneEntreprise 1, '0655443322';


-- Procédure : sp_GetEmissionsEntreprise
-- Objectif :
--     - Récupérer les émissions d’une entreprise
-- Filtres :
--     - @DateDebut optionnel
--     - @DateFin optionnel
CREATE PROCEDURE sp_GetEmissionsEntreprise
    @ID_Entreprise INT,
    @DateDebut DATE = NULL,
    @DateFin DATE = NULL
AS
BEGIN
    -- Vérification : entreprise existante ?
    IF NOT EXISTS (SELECT 1 FROM Entreprise WHERE ID_Entreprise = @ID_Entreprise)
    BEGIN
        RAISERROR('Erreur : Entreprise inexistante.', 16, 1);
        RETURN;
    END;

    -- Affichage des émissions
    SELECT 
        e.Nom_Entreprise,
        p.Nom_Produit,
        ec.Date_Emission,
        ec.Quantite_CO2,
        ec.Lieu_Emission
    FROM Emission_Carbone ec
    INNER JOIN Entreprise e ON e.ID_Entreprise = ec.ID_Entreprise
    INNER JOIN Produit p ON p.ID_Produit = ec.ID_Produit
    WHERE ec.ID_Entreprise = @ID_Entreprise
      AND (@DateDebut IS NULL OR ec.Date_Emission >= @DateDebut)
      AND (@DateFin IS NULL OR ec.Date_Emission <= @DateFin)
    ORDER BY ec.Date_Emission;
END;
GO

EXEC sp_GetEmissionsEntreprise 1;
EXEC sp_GetEmissionsEntreprise 1, '2022-01-01', '2022-12-31';


-- Table Journal_Emission
-- Objectif :
--     - Garder un historique des insertions dans Emission_Carbone
CREATE TABLE Journal_Emission (
    ID_Journal INT IDENTITY PRIMARY KEY,
    DateAction DATETIME,
    TypeAction VARCHAR(10),
    ID_Entreprise INT,
    ID_Produit INT,
    Quantite_CO2 DECIMAL(10,2),
    Utilisateur VARCHAR(100)
);
GO


-- Trigger : trg_JournaliserInsertionEmission
-- Objectif :
--     - Journaliser toute insertion d'une émission
CREATE TRIGGER trg_JournaliserInsertionEmission
ON Emission_Carbon
AFTER INSERT
AS
BEGIN
    INSERT INTO Journal_Emission (
        DateAction, TypeAction, 
        ID_Entreprise, ID_Produit, Quantite_CO2,
        Utilisateur
    )
    SELECT 
        GETDATE(),
        'INSERT',
        i.ID_Entreprise,
        i.ID_Produit,
        i.Quantite_CO2,
        SYSTEM_USER
    FROM inserted i;
END;
GO

INSERT INTO Emission_Carbone (...) VALUES (...);
SELECT * FROM Journal_Emission;

-- Trigger : trg_BloquerQuantiteNegative
-- Objectif :
--     - Interdire l'insertion d'une quantité CO2 <= 0
CREATE TRIGGER trg_BloquerQuantiteNegative
ON Emission_Carbone
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE Quantite_CO2 <= 0)
    BEGIN
        RAISERROR('Quantité CO2 invalide : doit être strictement positive.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO

-- Trigger : trg_InterdireSuppressionEntreprise
-- Objectif :
--     - Interdire de supprimer une entreprise si elle possède des émissions
CREATE TRIGGER trg_InterdireSuppressionEntreprise
ON Entreprise
INSTEAD OF DELETE
AS
BEGIN
    -- Si des émissions existent → suppression interdite
    IF EXISTS (
        SELECT 1 
        FROM Emission_Carbone ec
        INNER JOIN deleted d ON d.ID_Entreprise = ec.ID_Entreprise
    )
    BEGIN
        RAISERROR('Suppression impossible : des émissions sont associées à cette entreprise.', 16, 1);
        RETURN;
    END;

    -- Sinon suppression autorisée
    DELETE FROM Entreprise
    WHERE ID_Entreprise IN (SELECT ID_Entreprise FROM deleted);
END;
GO

DELETE FROM Entreprise WHERE ID_Entreprise = 1; -- doit échouer
DELETE FROM Entreprise WHERE ID_Entreprise = 5; -- doit réussir
