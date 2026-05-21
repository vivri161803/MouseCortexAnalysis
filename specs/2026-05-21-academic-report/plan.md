# Piano di Esecuzione: Report Accademico

Questa è la roadmap implementativa per la stesura del `report_accademico.Rmd`, organizzata mappando esattamente le tabelle e i grafici analizzati e documentati in `interpretation/output_interpretation.md`.

## Task 1: Setup Documento
- Creare file `report_accademico.Rmd`
- Inserire header YAML (Titolo, Autore, TOC)
- Creare il chunk `setup` per caricare le librerie (`knitr`, `kableExtra` per formattazione tabelle, `png` per immagini).

## Task 2: Capitolo 1 - Analisi Esplorativa (EDA)
- **Descrizione:** Analisi macroscopica e microstrutturale di base del connettoma `mouse_cortex.graphml`.
- **Dati Mappati:**
  - `output/exploratory_stats.csv`: Commentare la scarsissima densità (0.0056) e l'eterofilia/omofilia nulla (assortatività ~0).
  - `output/degree_distribution.pdf`: Commentare la topologia a broadcasting.
  - `output/centrality_table.csv` / `output/top_betweenness.pdf`: Discutere i 3 hub piramidali (n1, n3, n7) con betweenness > 0 e la vasta maggioranza di sink.

## Task 3: Capitolo 2 - Exponential Random Graph Models (ERGM)
- **Descrizione:** Modellazione statistica della propensione a formare archi.
- **Dati Mappati:**
  - `output/ergm_model_selection.csv`: Inserire la tabella ordinata. Commentare il fallimento di M5 (assenza di triangoli) e la superiorità di M6 (che cattura il degree asimmetrico e i sink). Commentare M1 come miglior modello biologico semplice.
  - `output/ergm_coefficients.csv`: Commentare gli Odds Ratio del modello M6 (dimostrazione formale dell'eterofilia dei tipi cellulari, Odds Ratio < 1 per nodematch).
  - `output/mcmc_diagnostics.pdf`: Visualizzare un esempio di tracciato (hairy caterpillar) per attestare l'assenza di degenerazione.
  - `output/gof_plots.pdf`: Inserire i plot e spiegare l'eccellente fit del degree simulato rispetto alla riga reale, grazie a `gwideg`.

## Task 4: Capitolo 3 - Modelli a Variabili Latenti
- **Descrizione:** Scoperta non supervisionata di pattern strutturali e distanze geometriche.
- **Dati Mappati:**
  - **SBM (Stochastic Block Model):**
    - `output/sbm_data_plot.pdf`: Spiegare l'individuazione di 3 cluster ottimali e il grande "core" funzionale.
    - `output/sbm_vs_type2.csv`: Inserire la tabella o heatmap per mostrare che l'algoritmo ha isolato nativamente la categoria "Unknown" nei blocchi periferici 1 e 2.
  - **DLSM (Distance Latent Space Model):**
    - `output/dlsm_model_selection.csv`: Spiegare il confronto dei BIC (d=3 batte d=2), provando la natura intrinsecamente tridimensionale del network biologico.
    - `output/dlsm_latent_positions.pdf` (opzionale): Visualizzare la mappa dello spazio latente.

## Task 5: Conclusioni
- **Descrizione:** Breve paragrafo riassuntivo finale.

## Task 6: Pulizia Finale
- Knit del documento per validare la compilazione.
- Aggiornamento di `README.md` principale a chiusura della Fase 2.
