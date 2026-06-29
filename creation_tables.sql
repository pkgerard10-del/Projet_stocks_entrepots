
CREATE TABLE mouvements_stocks (
    id_mouvement INT AUTO_INCREMENT PRIMARY KEY,

    semaine_fin DATE NOT NULL,

    entrepot VARCHAR(100) NOT NULL,

    code_produit VARCHAR(50) NOT NULL,

    stock_disponible_sacs DECIMAL(10,2) NOT NULL,

    sorties_semaine_sacs DECIMAL(10,2) NOT NULL,

    entrees_semaine_sacs DECIMAL(10,2) NOT NULL,

    date_import TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);