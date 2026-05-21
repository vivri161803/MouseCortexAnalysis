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

---

### Dettaglio dei Modelli ERGM Fittati
La stima degli Exponential Random Graph Models (ERGM) segue una progressione metodologica per testare ipotesi biologiche e strutturali:

#### 1. Modelli a Indipendenza Diadica
Assumono che la formazione di ciascun arco sia indipendente dagli altri archi del network.
- **Modello Nullo (`net ~ edges`)**: Stima solo la densità globale di base del network (equivalente a un grafo Erdős-Rényi).
- **Modello con Covariate Nodali (`net ~ edges + nodefactor("type1")`)**: Verifica se specifici tipi di nodi (es. i frammenti dendritici rispetto ai neuroni caratterizzati) hanno una propensione significativamente diversa a connettersi.
- **Modello di Omofilia Anatomica (`net ~ edges + nodematch("type1")`)**: Testa l'ipotesi per cui elementi dello stesso tipo anatomico (es. dendrite-dendrite) tendano a connettersi maggiormente tra loro rispetto a elementi diversi.
- **Modello di Omofilia Funzionale e Reciprocità (`net ~ edges + nodematch("type1") + nodematch("type2") + mutual`)**: Aggiunge l'ipotesi di omofilia funzionale (target eccitatori con target eccitatori) e testa l'effetto `mutual` (reciprocità). Ci aspettiamo che la reciprocità sia positiva e molto significativa, rispecchiando i circuiti di feedback biologico.

#### 2. Modelli a Dipendenza Diadica ed Effetti Strutturali (GW Terms)
Assumono che la probabilità di connessione dipenda dal vicinato locale. Per evitare la degenerazione matematica del modello (esplosione a grafi vuoti o pieni) usiamo statistiche geometricamente pesate con parametro di decadimento fisso a $0.5$:
- **Controllo Distribuzione dei Gradi (`gwidegree` & `gwodegree`)**: Modella la tendenza ad evitare nodi con un numero irrealistico di sinapsi (hub eccessivi), riflettendo i limiti biologici e fisici dello spazio sinaptico.
- **Clustering Locale (`gwesp`)**: Rappresenta la transitività. Testa se due neuroni connessi a un terzo neurone comune hanno una maggiore probabilità di connettersi tra loro (creazione di micro-colonne corticali), con rendimenti marginali decrescenti all'aumentare dei vicini in comune.

---

### Modelli a Variabili Latenti: Aspettative e Interpretazione
Questi modelli non si basano su covariate note ma estraggono la struttura latente (nascosta) del network a partire dal pattern di connessione osservato.

#### 1. Stochastic Blockmodels (SBM)
- **Cosa fa**: Raggruppa i nodi del network in $Q$ blocchi (cluster) latenti strutturalmente equivalenti. Due nodi nello stesso blocco avranno una probabilità simile di connettersi con i nodi di tutti gli altri blocchi.
- **Cosa ci aspettiamo di osservare**:
  - L'algoritmo non supervisionato individuerà dei blocchi latenti ottimali.
  - Eseguendo una tabella di contingenza (`table()`) tra i blocchi stimati e le variabili reali (`type1` e `type2`), ci aspettiamo di osservare che alcuni blocchi corrispondano fortemente alle categorie funzionali. Ad esempio, un blocco potrebbe concentrare quasi tutti i target eccitatori (`Postsynaptic excitatory target`) e un altro i target inibitori, confermando che il pattern di connettività rispecchia la fisiologia neuronale reale.

#### 2. Distance Latent Space Models (DLSM)
- **Cosa fa**: Proietta i neuroni in uno spazio geometrico latente (solitamente bidimensionale $d=2$ o tridimensionale $d=3$). La probabilità di connessione tra due nodi è modellata come inversamente proporzionale alla loro distanza euclidea in questo spazio latente.
- **Cosa ci aspettiamo di osservare**:
  - Nodi con profili di connessione affini si troveranno geometricamente vicini nella visualizzazione grafica del modello.
  - La visualizzazione mostrerà i nodi del topo colorati in base a `type1` o `type2`. Ci aspettiamo di osservare cluster visivamente separati (es. i frammenti dendritici inibitori raggruppati da un lato, quelli eccitatori dall'altro).
  - Il confronto del BIC tra $d=2$ e $d=3$ ci permetterà di capire se la complessità relazionale della corteccia visiva del topo è descrivibile in modo parsimonioso in un piano bidimensionale o se richiede dimensioni latenti superiori per essere adeguatamente riassunta.
