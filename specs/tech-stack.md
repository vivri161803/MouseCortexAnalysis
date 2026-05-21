# Tech Stack

## Linguaggio
- **R** (>= 4.6.0) — installato via Homebrew su macOS (Apple Silicon)

## Librerie Principali

| Pacchetto     | Versione | Scopo |
|---------------|----------|-------|
| `igraph`      | latest   | Analisi esplorativa del grafo: densità, centralità, transitività, censimenti diadici/triadici, assortatività |
| `network`     | latest   | Oggetti `network` per ergm e latentnet |
| `ergm`        | latest   | Stima modelli ERGM (Exponential Random Graph Models) |
| `latentnet`   | latest   | Latent Space Models (DLSM) via `ergmm()` |
| `sbm`         | latest   | Stochastic Block Models (SBM) via `estimateSimpleSBM()` |
| `intergraph`  | latest   | Conversione tra oggetti `igraph` e `network` |

## Formato Dati
- **Input**: `mouse_cortex.graphml` (GraphML, creato da igraph)
- **Output**: Script R `.R` eseguibile, plot PNG/PDF, tabelle riassuntive .csv

## Vincoli
- Non utilizziamo pacchetti aggiuntivi oltre quelli elencati (e loro dipendenze)
- Lo script deve essere autocontenuto e riproducibile
- I risultati devono essere adatti a un report accademico