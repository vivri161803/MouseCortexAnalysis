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
  - `type1` (3 categorie): Characterized pyramidal neuron (13), Cell body in EM volume (44), Dendritic fragment (138)
  - `type2` (3 categorie): NA (14), Postsynaptic excitatory target (111), Postsynaptic inhibitory target (70)
- **Attributi degli Archi**:
  - `weight` (double): Peso della connessione sinaptica

## Scope
La pipeline copre due macro-aree:
1. **Analisi Esplorativa**: Statistiche di rete, centralità, omofilia, clustering
2. **Model Fitting**: ERGM (con model selection via AIC/BIC, diagnostiche MCMC e GOF) e modelli a variabili latenti (SBM e DLSM)
