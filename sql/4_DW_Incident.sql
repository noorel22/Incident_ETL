/* =============================================================================
   chargement_DW : partie "incidents" (Dim_Equipement, Dim_Gravite, Dim_Etat,
   Fait_Incident). Une requete par Tache Executer SQL.
   Noms complets (Incidents_DW.dbo.xxx / Incidents_ODS.dbo.xxx) : la requete marche
   avec n'importe quelle connexion vers localhost.
   Sans USE, sans GO, sans SELECT final.
   WHERE NOT EXISTS : pas de doublon si on relance, rien n'est ecrase.
   Ordre : Dim_Equipement -> Dim_Gravite -> Dim_Etat -> Fait_Incident
   ============================================================================= */

-- ===== Tache 1 : Charger Dim_Equipement =====
INSERT INTO Incidents_DW.dbo.Dim_Equipement (id_equipement_source, nom_equipement, type_equipement)
SELECT e.id_equipement, e.nom_equipement, e.type_equipement
FROM Incidents_ODS.dbo.ods_Equipement AS e
WHERE NOT EXISTS (SELECT 1 FROM Incidents_DW.dbo.Dim_Equipement AS d
                  WHERE d.id_equipement_source = e.id_equipement);

-- ===== Tache 2 : Charger Dim_Gravite =====
INSERT INTO Incidents_DW.dbo.Dim_Gravite (libelle_gravite)
SELECT DISTINCT t.gravite
FROM Incidents_ODS.dbo.ods_Ticket_Incident AS t
WHERE NOT EXISTS (SELECT 1 FROM Incidents_DW.dbo.Dim_Gravite AS g
                  WHERE g.libelle_gravite = t.gravite);

-- ===== Tache 3 : Charger Dim_Etat =====
INSERT INTO Incidents_DW.dbo.Dim_Etat (libelle_etat)
SELECT DISTINCT t.etat
FROM Incidents_ODS.dbo.ods_Ticket_Incident AS t
WHERE NOT EXISTS (SELECT 1 FROM Incidents_DW.dbo.Dim_Etat AS s
                  WHERE s.libelle_etat = t.etat);

-- ===== Tache 4 : Charger Fait_Incident =====
-- id_date = AAAAMMJJ (style 112 : on ignore l'heure). delai_resolution en JOURS,
-- NULL si le ticket n'est pas cloture (DATEDIFF avec NULL donne NULL).
INSERT INTO Incidents_DW.dbo.Fait_Incident
    (ref_ticket, id_date_detection, id_date_cloture, id_site, id_categorie,
     id_equipement, id_gravite, id_etat, delai_resolution, nombre_incident)
SELECT t.ref_ticket,
       CONVERT(INT, CONVERT(CHAR(8), t.date_detection, 112)),
       CONVERT(INT, CONVERT(CHAR(8), t.date_cloture, 112)),
       ds.id_site,
       dc.id_categorie,
       de.id_equipement,
       dg.id_gravite,
       dt.id_etat,
       DATEDIFF(DAY, t.date_detection, t.date_cloture),
       1
FROM Incidents_ODS.dbo.ods_Ticket_Incident AS t
JOIN Incidents_ODS.dbo.ods_Equipement      AS e  ON e.id_equipement = t.id_equipement
JOIN Incidents_DW.dbo.Dim_Equipement AS de ON de.id_equipement_source = e.id_equipement
JOIN Incidents_DW.dbo.Dim_Site       AS ds ON ds.id_site_source       = e.id_site
JOIN Incidents_DW.dbo.Dim_Categorie  AS dc ON dc.id_categorie_source  = t.id_categorie
JOIN Incidents_DW.dbo.Dim_Gravite    AS dg ON dg.libelle_gravite      = t.gravite
JOIN Incidents_DW.dbo.Dim_Etat       AS dt ON dt.libelle_etat         = t.etat
WHERE NOT EXISTS (SELECT 1 FROM Incidents_DW.dbo.Fait_Incident AS f
                  WHERE f.ref_ticket = t.ref_ticket);
