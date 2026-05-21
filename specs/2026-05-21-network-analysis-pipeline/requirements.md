# Requirements – Pipeline di Analisi Statistica dei Network

## Scope

Implementare uno script R autocontenuto (`analysis_pipeline.R`) che esegua l'intera pipeline metodologica specificata in `prompt.md` sul dataset `mouse_cortex.graphml`, producendo output adatti a un report accademico.

## Contesto

Il dataset rappresenta il connettoma della corteccia cerebrale del topo, derivato da microscopia elettronica (Nature, 2011, doi:10.1038/nature09802). È un **grafo diretto pesato** con 195 nodi e 214 archi.

### Attributi Disponibili

| Attributo | Tipo | Valori | Uso nella Pipeline |
|-----------|------|--------|-------------------|
| `type1` | Categoriale (nodo) | Characterized pyramidal neuron (13), Cell body in EM volume (44), Dendritic fragment (138) | `nodefactor()`, `nodematch()` in ERGM; validazione SBM |
| `type2` | Categoriale (nodo) | NA (14), Postsynaptic excitatory target (111), Postsynaptic inhibitory target (70) | `nodefactor()`, `nodematch()` in ERGM; validazione SBM |
| `weight` | Continuo (arco) | double | Binarizzazione per ERGM/SBM; analisi pesata in esplorativa |

## Decisioni di Design

### D1: Binarizzazione del grafo per ERGM e SBM
I pacchetti `ergm` e `sbm` (con modello "bernoulli") lavorano su grafi binari. Lo script binarizzerà la matrice di adiacenza (peso > 0 → 1) per queste sezioni, mantenendo i pesi nell'analisi esplorativa ove rilevante.

### D2: Gestione degli NA in `type2`
I 14 nodi con `type2 = "NA"` (corrispondenti ai 13 Characterized pyramidal neuron + 1 Dendritic fragment) verranno trattati come categoria separata "Unknown" nei modelli ERGM che usano `type2`, per evitare la perdita di nodi.

### D3: Grafo diretto vs. non diretto
Il grafo è nativo diretto. Per l'analisi esplorativa si manterrà la direzionalità. Per ERGM si userà il grafo diretto. Per SBM e DLSM, che spesso operano su grafi non diretti, si simmetrizzerà la matrice.

### D4: Struttura dello script
Un unico file R (`analysis_pipeline.R`) suddiviso in sezioni commentate con header `#===`, facilitando la navigazione e la riproducibilità. Output grafici salvati in una directory `output/`.

## Requisiti Funzionali

### RF1 – Caricamento e Preparazione
- Installazione automatica dei pacchetti mancanti
- Caricamento del grafo da GraphML
- Estrazione e assegnazione attributi
- Creazione della matrice di adiacenza binaria

### RF2 – Analisi Esplorativa (Gruppo A)
- Densità del network (`edge_density()`)
- Censimento diadico e reciprocità (`dyad_census()`, `reciprocity()`)
- Censimento triadico e transitività (`triad_census()`, `transitivity()`)
- Omofilia e assortatività (`assortativity()`) per `type1` e `type2`
- Centralità a livello di nodo: degree, closeness, betweenness
- Centralizzazione globale: `centr_degree()`, `centr_clo()`, `centr_betw()`

### RF3 – Modelli ERGM (Gruppo B.1)
- Conversione a oggetto `network` con attributi
- Modello nullo: `ergm(net ~ edges)`
- Modelli a indipendenza diadica: `nodefactor()`, `nodematch()`, `mutual`
- Modelli con effetti strutturali: `gwidegree()`, `gwodegree()`, `gwesp()`, `gwdsp()`
- Model selection via AIC/BIC
- Interpretazione coefficienti e conversione log-odds
- Diagnostiche MCMC (`mcmc.diagnostics()`)
- Goodness of Fit (`gof()` oppure `simulate()` manuale)

### RF4 – Modelli a Variabili Latenti (Gruppo B.2)
- SBM: `estimateSimpleSBM()` su matrice binaria, estrazione blocchi, probabilità, membership
- Validazione SBM: cross-tabulation con `type1`/`type2`
- DLSM: `ergmm(net ~ euclidean(d=2))` e `ergmm(net ~ euclidean(d=3))`
- Selezione dimensionalità via `bic.ergmm()`
- Visualizzazione posizioni latenti

### RF5 – Output
- Tutti i plot salvati come PDF/PNG in `output/`
- Tabelle riassuntive stampate a console
- Script eseguibile end-to-end con `Rscript analysis_pipeline.R`

## Requisiti Non-Funzionali

- **Riproducibilità**: `set.seed()` fissato per tutte le procedure stocastiche
- **Qualità accademica**: Commenti esplicativi in italiano, output interpretabili
- **Robustezza**: Gestione errori per convergenza MCMC con `try()`
- **Performance**: Timeout ragionevoli per MCMC (max 60 iterazioni per la catena se la rete è piccola)
