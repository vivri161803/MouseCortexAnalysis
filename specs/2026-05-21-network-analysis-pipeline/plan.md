# Plan – Pipeline di Analisi Statistica dei Network

## Gruppo 1: Setup e Caricamento Dati
1.1. Scrivere la sezione di installazione automatica pacchetti (`igraph`, `network`, `ergm`, `latentnet`, `sbm`, `intergraph`)
1.2. Caricare il grafo da `mouse_cortex.graphml` con `read_graph(format="graphml")`
1.3. Stampare il sommario del grafo (nodi, archi, diretto/non diretto)
1.4. Estrarre e verificare gli attributi nodali `type1` e `type2`
1.5. Creare la matrice di adiacenza binaria (peso > 0 → 1), impostando la diagonale ad NA per non studiare self-loop
1.6. Creare la directory `output/` per i risultati grafici

## Gruppo 2: Analisi Esplorativa (ANALISI ESPLORATIVA)
2.1. Calcolo densità della rete con `edge_density()`
2.2. Censimento diadico (`dyad_census()`) e reciprocità (`reciprocity()`)
2.3. Censimento triadico (`triad_census()`) e transitività globale (`transitivity()`)
2.4. Assortatività per `type1` (categoriale) e `type2` (categoriale) con `assortativity_nominal()`
2.5. Centralità a livello di nodo:
  - Degree centrality (in, out, total) con `degree()`
  - Closeness centrality con `closeness()`
  - Betweenness centrality con `betweenness()`
2.6. Centralizzazione globale: `centr_degree()`, `centr_clo()`, `centr_betw()`
2.7. Generazione plot: distribuzione dei gradi, top-K nodi per centralità

## Gruppo 3: Model Fitting – ERGM
3.1. Conversione dell'oggetto igraph in oggetto `network` con `intergraph::asNetwork()` o costruzione manuale
3.2. Assegnazione attributi nodali (`type1`, `type2`) all'oggetto `network` via `%v%`
3.3. Stima modello nullo (Erdős–Rényi): `ergm(net ~ edges)`
3.4. Stima modelli a indipendenza diadica:
  - `net ~ edges + nodefactor("type1")`
  - `net ~ edges + nodematch("type1")`
  - `net ~ edges + nodematch("type1") + nodematch("type2") + mutual`
3.5. Stima modelli con effetti strutturali (GW terms):
  - `net ~ edges + mutual + gwidegree(0.5, fixed=TRUE) + gwodegree(0.5, fixed=TRUE)`
  - `net ~ edges + mutual + gwesp(0.5, fixed=TRUE)`
  - Combinazione finale con nodematch + GW terms
3.6. Model selection: estrazione e confronto AIC/BIC con tabella riepilogativa
3.7. Interpretazione del modello ottimo: coefficienti, odds ratio, probabilità

## Gruppo 4: Diagnostiche e GOF del Modello ERGM Ottimo
4.1. Diagnostiche MCMC con `mcmc.diagnostics()` sul modello selezionato
4.2. Ispezione trace plot e distribuzioni posteriori
4.3. Goodness of Fit: `gof()` con statistiche su degree, geodesic distance, shared partners
4.4. Plot GOF salvati in `output/`

## Gruppo 5: Modelli a Variabili Latenti – SBM
5.1. Preparazione matrice di adiacenza binaria simmetrizzata per SBM con diagonale NA
5.2. Stima SBM con `estimateSimpleSBM(Y, "bernoulli")`
5.3. Estrazione risultati: `$blockProp`, `$connectParam$mean`, `$memberships`
5.4. Visualizzazione: `plot(sbm_model, type = "data")`
5.5. Cross-tabulation blocchi SBM vs. attributi `type1` e `type2` con `table()`

## Gruppo 6: Modelli a Variabili Latenti – DLSM
6.1. Preparazione dell'oggetto `network` (non diretto o diretto, a seconda del supporto latentnet)
6.2. Stima DLSM 2D: `ergmm(net ~ euclidean(d=2))`
6.3. Stima DLSM 3D: `ergmm(net ~ euclidean(d=3))`
6.4. Selezione dimensionalità via `bic.ergmm()$overall`
6.5. Plot delle posizioni latenti e diagnostiche MCMC
6.6. Salvataggio risultati in `output/`

## Gruppo 7: Finalizzazione
7.1. Scrittura del sommario dei risultati a console
7.2. Verifica che tutti i plot siano stati salvati
7.3. Test end-to-end: esecuzione completa con `Rscript analysis_pipeline.R`
