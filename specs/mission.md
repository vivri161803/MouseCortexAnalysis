# Mission

## Obiettivo
Implementare una pipeline completa ed accademicamente rigorosa per l'analisi statistica di network biologici, applicata a un dataset di connettività neuronale della corteccia cerebrale del topo (mouse cortex connectome, doi:10.1038/nature09802).

## Target Audience
Revisori accademici e comunità scientifica. L'output dovrà rispettare gli standard di un report accademico, con risultati riproducibili, visualizzazioni di alta qualità e interpretazioni statisticamente corrette.

## Descrizione del Dataset
- **File**: `mouse_cortex.graphml`
- **Fonte**: Nature (2011), Figure 5b – Electron microscopy connectome
- **Regione**: Corteccia cerebrale del topo
- **Struttura**: Grafo diretto pesato
  - **195 nodi** (neuroni e frammenti dendritici)
  - **214 archi** (connessioni sinaptiche)
- **Attributi Nodali**:
  - `type1` (Tipologia anatomica/sperimentale del nodo nel volume EM):
    *   **Characterized pyramidal neuron** (13 nodi): Neuroni piramidali eccitatori principali per cui è stato interamente ricostruito il corpo cellulare e le proiezioni dendritiche.
    *   **Cell body in EM volume** (44 nodi): Corpi cellulari di altri neuroni presenti nel volume campionato, non completamente caratterizzati nei dettagli morfologici.
    *   **Dendritic fragment** (138 nodi): Frammenti di dendriti appartenenti a neuroni con corpo cellulare situato all'esterno del microscopico volume ricostruito.
  - `type2` (Classificazione funzionale/sinaptica del target):
    *   **Postsynaptic excitatory target** (111 nodi): Elementi target identificati come eccitatori (es. appartenenti a cellule piramidali).
    *   **Postsynaptic inhibitory target** (70 nodi): Elementi target appartenenti a interneuroni inibitori (es. cellule GABAergiche).
    *   **NA** (14 nodi): Non classificati o non applicabili (include i 13 *Characterized pyramidal neurons* sorgenti dell'analisi di tracciamento).
- **Attributi degli Archi**:
  - `weight` (double): Peso della connessione sinaptica (numero o estensione delle giunzioni sinaptiche).

## Scope
La pipeline copre due macro-aree:
1. **Analisi Esplorativa**: Statistiche di rete, centralità, omofilia, clustering
2. **Model Fitting**: ERGM (con model selection via AIC/BIC, diagnostiche MCMC e GOF) e modelli a variabili latenti (SBM e DLSM)
