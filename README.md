# Network Analysis of Mouse Cortex

## Obiettivo
Implementare una pipeline completa ed accademicamente rigorosa per l'analisi statistica di network biologici, applicata a un dataset di connettività neuronale della corteccia cerebrale del topo (`mouse_cortex.graphml`).

## Struttura del Progetto
La pipeline copre due macro-aree principali, incapsulate in due fasi di sviluppo (Fase 1: Pipeline Statistica; Fase 2: Report Accademico).

### 1. Analisi Esplorativa e Pipeline
Eseguire il file `analysis_pipeline.R` per lanciare la suite statistica che elabora il network:
- **Analisi Esplorativa:** Statistiche di rete, centralità, densità e assortatività (omofilia).
- **ERGM:** Model fitting con model selection (BIC), diagnostiche MCMC e GOF, finalizzato a modellare la propensione matematica agli archi.
- **Modelli a Variabili Latenti (SBM e DLSM):** Clusterizzazione stocastica e validazione dello spazio latente (2D vs 3D).

### 2. Output
Tutte le esecuzioni della pipeline salvano plot e tabelle (CSV e PDF) nella cartella `output/`. 
Le interpretazioni formali dei risultati della pipeline sono documentate in `interpretation/output_interpretation.md`.

### 3. Report Accademico (Fase 2)
Il report universitario in formato HTML/PDF espone la metodologia in dettaglio.
Per generare o visualizzare il **Report Accademico**:
1. Apri `report_accademico.Rmd` tramite RStudio e usa il pulsante **Knit**, oppure esegui:
   ```bash
   Rscript -e "rmarkdown::render('report_accademico.Rmd')"
   ```
2. Verrà generato il file interattivo `report_accademico.html`.

## Dipendenze
- R (>= 4.6.0)
- Librerie: `igraph`, `network`, `ergm`, `latentnet`, `sbm`, `intergraph`, `knitr`.
