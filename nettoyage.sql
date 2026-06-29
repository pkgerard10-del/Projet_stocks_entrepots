# Vérifions les lignes 

SELECT COUNT(*) AS nombre_lignes
FROM mouvements_stocks;

# Rcherchons les valeurs NULL

SELECT
    SUM(semaine_fin IS NULL) AS semaine_fin_null,
    SUM(entrepot IS NULL) AS entrepot_null,
    SUM(code_produit IS NULL) AS code_produit_null,
    SUM(stock_disponible_sacs IS NULL) AS stock_null,
    SUM(sorties_semaine_sacs IS NULL) AS sorties_null,
    SUM(entrees_semaine_sacs IS NULL) AS entrees_null
FROM mouvements_stocks;

# Dectectons les lignes dupliquées

SELECT
    semaine_fin,
    entrepot,
    code_produit,
    COUNT(*) AS nombre
FROM mouvements_stocks
GROUP BY
    semaine_fin,
    entrepot,
    code_produit
HAVING COUNT(*) > 1;

# Vérifions les espaces inutiles

SELECT *
FROM mouvements_stocks
WHERE entrepot <> TRIM(entrepot)
   OR code_produit <> TRIM(code_produit);


# Vérifions les valeurs négatives

SELECT *
FROM mouvements_stocks
WHERE stock_disponible_sacs < 0
   OR sorties_semaine_sacs < 0
   OR entrees_semaine_sacs < 0;

# Vérifions les dates 


SELECT *
FROM mouvements_stocks
WHERE semaine_fin > CURDATE();

# Vérifions les stocks eleves

SELECT *
FROM mouvements_stocks
WHERE stock_disponible_sacs > 100000;

# Vérifions les statistiques descriptives

SELECT
    MIN(stock_disponible_sacs) AS stock_min,
    MAX(stock_disponible_sacs) AS stock_max,
    AVG(stock_disponible_sacs) AS stock_moyen,

    MIN(sorties_semaine_sacs) AS sortie_min,
    MAX(sorties_semaine_sacs) AS sortie_max,
    AVG(sorties_semaine_sacs) AS sortie_moyenne
FROM mouvements_stocks;