
# creons table pour sauvegarder les resultats

CREATE TABLE rapport_analyses (
    id_analyse INT AUTO_INCREMENT PRIMARY KEY,
    categorie VARCHAR(100) NOT NULL,
    analyse VARCHAR(255) NOT NULL,
    resultat VARCHAR(255) NOT NULL,
    interpretation TEXT,
    date_analyse TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


# Analyse stock disponible

SELECT ROUND(SUM(stock_disponible_sacs),2) AS stock_total
FROM mouvements_stocks;

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Stocks',
    'Stock total disponible',
    CONCAT(ROUND(SUM(stock_disponible_sacs),2), ' sacs'),
    CASE
        WHEN SUM(stock_disponible_sacs) > 100000 THEN 'Le niveau global des stocks est élevé.'
        WHEN SUM(stock_disponible_sacs) > 50000 THEN 'Le niveau des stocks est satisfaisant.'
        ELSE 'Le niveau des stocks est faible et nécessite une surveillance.'
    END
FROM mouvements_stocks;

# Total entré

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Flux',
    'Total des entrées',
    CONCAT(ROUND(SUM(entrees_semaine_sacs),2), ' sacs'),
    'Volume total des approvisionnements sur la période.'
FROM mouvements_stocks;

# Total sortie

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Flux',
    'Total des sorties',
    CONCAT(ROUND(SUM(sorties_semaine_sacs),2), ' sacs'),
    'Volume total des sorties de stock sur la période.'
FROM mouvements_stocks;

# Nombre entrepot

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Entrepôts',
    'Nombre d''entrepôts',
    COUNT(DISTINCT entrepot),
    'Nombre total d''entrepôts suivis.'
FROM mouvements_stocks;

# Nombre de produits

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Produits',
    'Nombre de produits',
    COUNT(DISTINCT code_produit),
    'Nombre total de références produits.'
FROM mouvements_stocks;

# Produit le plus stocké 

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Produits',
    'Produit le plus stocké',
    CONCAT(code_produit, ' : ', ROUND(SUM(stock_disponible_sacs),2), ' sacs'),
    'Ce produit possède le niveau de stock le plus élevé.'
FROM mouvements_stocks
GROUP BY code_produit
ORDER BY SUM(stock_disponible_sacs) DESC
LIMIT 1;

# Produits le plus vendu

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Produits',
    'Produit le plus vendu',
    CONCAT(code_produit, ' : ', ROUND(SUM(sorties_semaine_sacs),2), ' sacs'),
    'Produit ayant enregistré le plus grand volume de sorties.'
FROM mouvements_stocks
GROUP BY code_produit
ORDER BY SUM(sorties_semaine_sacs) DESC
LIMIT 1;

# Produit le plus approvionné

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Produits',
    'Produit le plus approvisionné',
    CONCAT(code_produit, ' : ', ROUND(SUM(entrees_semaine_sacs),2), ' sacs'),
    'Produit ayant reçu le plus grand volume d''approvisionnement.'
FROM mouvements_stocks
GROUP BY code_produit
ORDER BY SUM(entrees_semaine_sacs) DESC
LIMIT 1;

# Entrepot avec le plus grand stock 

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Entrepôts',
    'Entrepôt le mieux approvisionné',
    CONCAT(entrepot, ' : ', ROUND(SUM(stock_disponible_sacs),2), ' sacs'),
    'Entrepôt présentant le stock cumulé le plus important.'
FROM mouvements_stocks
GROUP BY entrepot
ORDER BY SUM(stock_disponible_sacs) DESC
LIMIT 1;

# Semaine de plus forte activité

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Flux',
    'Semaine de plus forte activité',
    CONCAT(
        DATE_FORMAT(semaine_fin,'%Y-%m-%d'),
        ' : ',
        ROUND(SUM(sorties_semaine_sacs),2),
        ' sacs'
    ),
    'Cette semaine correspond au plus fort volume de sorties.'
FROM mouvements_stocks
GROUP BY semaine_fin
ORDER BY SUM(sorties_semaine_sacs) DESC
LIMIT 1;

# Produit avec le plus fort taux de rotation

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Performance',
    'Meilleur taux de rotation',
    CONCAT(
        code_produit,
        ' : ',
        ROUND(SUM(sorties_semaine_sacs)/NULLIF(AVG(stock_disponible_sacs),0),2)
    ),
    'Produit dont les sorties sont les plus importantes par rapport au stock moyen.'
FROM mouvements_stocks
GROUP BY code_produit
ORDER BY SUM(sorties_semaine_sacs)/NULLIF(AVG(stock_disponible_sacs),0) DESC
LIMIT 1;

# Nombre de risques de rupture

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Risque',
    'Produits en risque de rupture',
    COUNT(*),
    'Nombre d''observations où le stock disponible est inférieur aux sorties hebdomadaires.'
FROM mouvements_stocks
WHERE stock_disponible_sacs < sorties_semaine_sacs;

# Analyse ABC (classe A)

SELECT
    code_produit,
    ROUND(SUM(sorties_semaine_sacs),2) AS volume_sorties
FROM mouvements_stocks
GROUP BY code_produit
ORDER BY volume_sorties DESC;

# Tendance mensuelle

INSERT INTO rapport_analyses (categorie, analyse, resultat, interpretation)
SELECT
    'Tendance',
    'Mois de plus forte activité',
    CONCAT(
        YEAR(semaine_fin),
        '-',
        LPAD(MONTH(semaine_fin),2,'0'),
        ' : ',
        ROUND(SUM(sorties_semaine_sacs),2),
        ' sacs'
    ),
    'Mois ayant enregistré le volume de sorties le plus élevé.'
FROM mouvements_stocks
GROUP BY YEAR(semaine_fin), MONTH(semaine_fin)
ORDER BY SUM(sorties_semaine_sacs) DESC
LIMIT 1;

# Prévision des stocks à partir des tendances historiques

CREATE VIEW vue_prevision_stocks AS
SELECT
    code_produit,
    ROUND(AVG(stock_disponible_sacs),2) AS stock_moyen,
    ROUND(AVG(sorties_semaine_sacs),2) AS sortie_moyenne,
    ROUND(
        AVG(stock_disponible_sacs)-AVG(sorties_semaine_sacs),
        2
    ) AS stock_previsionnel
FROM mouvements_stocks
GROUP BY code_produit;

# Analyse saisonniere par Mois

CREATE VIEW vue_tendance_mensuelle AS
SELECT
    YEAR(semaine_fin) AS annee,
    MONTH(semaine_fin) AS mois,
    ROUND(SUM(entrees_semaine_sacs),2) AS entrees,
    ROUND(SUM(sorties_semaine_sacs),2) AS sorties,
    ROUND(SUM(stock_disponible_sacs),2) AS stock
FROM mouvements_stocks
GROUP BY YEAR(semaine_fin), MONTH(semaine_fin)
ORDER BY annee, mois;

# KPI entrepots

CREATE VIEW vue_kpi_entrepots AS
SELECT

    entrepot,

    COUNT(*) AS nombre_mouvements,

    ROUND(SUM(stock_disponible_sacs),2) AS stock_total,

    ROUND(SUM(entrees_semaine_sacs),2) AS total_entrees,

    ROUND(SUM(sorties_semaine_sacs),2) AS total_sorties,

    ROUND(AVG(stock_disponible_sacs),2) AS stock_moyen,

    ROUND(
        SUM(sorties_semaine_sacs)/
        NULLIF(AVG(stock_disponible_sacs),0),
        2
    ) AS taux_rotation

FROM mouvements_stocks
GROUP BY entrepot;


# Vues pour Power BI et Excel
## Tableau de bord général

CREATE VIEW vue_dashboard AS
SELECT

    COUNT(*) AS nombre_enregistrements,

    COUNT(DISTINCT entrepot) AS nombre_entrepots,

    COUNT(DISTINCT code_produit) AS nombre_produits,

    ROUND(SUM(stock_disponible_sacs),2) AS stock_total,

    ROUND(SUM(entrees_semaine_sacs),2) AS total_entrees,

    ROUND(SUM(sorties_semaine_sacs),2) AS total_sorties,

    ROUND(AVG(stock_disponible_sacs),2) AS stock_moyen

FROM mouvements_stocks;

## Tableau de bord produit

CREATE VIEW vue_dashboard_produits AS
SELECT

    code_produit,

    ROUND(SUM(stock_disponible_sacs),2) AS stock,

    ROUND(SUM(entrees_semaine_sacs),2) AS entrees,

    ROUND(SUM(sorties_semaine_sacs),2) AS sorties,

    ROUND(
        SUM(sorties_semaine_sacs)/
        NULLIF(AVG(stock_disponible_sacs),0),
        2
    ) AS rotation

FROM mouvements_stocks

GROUP BY code_produit;

# Tableau de bord entrepot

CREATE VIEW vue_dashboard_entrepots AS
SELECT

    entrepot,

    ROUND(SUM(stock_disponible_sacs),2) AS stock,

    ROUND(SUM(entrees_semaine_sacs),2) AS entrees,

    ROUND(SUM(sorties_semaine_sacs),2) AS sorties

FROM mouvements_stocks

GROUP BY entrepot;