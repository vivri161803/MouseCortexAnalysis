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

### Modelli ERGM fittati (spiegazione)

Questi modelli rappresentano una progressione logica che va da ipotesi semplici (indipendenza tra coppie di nodi) a ipotesi complesse che catturano la microstruttura locale e la complessità biologica del cervello.

Ecco la spiegazione dettagliata di ciascun modello che andremo a stimare (fittare):

---

### A. Modelli a Indipendenza Diadica
In questi modelli, assumiamo che la presenza di una connessione (sinapsi) tra il neurone A e il neurone B non sia influenzata da ciò che fanno gli altri neuroni. Servono a testare l'effetto delle **covariate nodali** (`type1` e `type2`).

1.  `net ~ edges + nodefactor("type1")`
    *   `edges`: Corrisponde all'intercetta di una regressione logistica. Rappresenta la densità di base del network (la probabilità complessiva che due neuroni a caso siano connessi).
    *   `nodefactor("type1")`: Verifica se alcune categorie biologiche di nodi (es. i frammenti dendritici rispetto ai neuroni piramidali) hanno una propensione generale più alta a far parte di connessioni (sia come emittenti che come riceventi), a prescindere da chi sia l'altro nodo.
2.  `net ~ edges + nodematch("type1")`
    *   `nodematch("type1")`: Verifica l'ipotesi di **omofilia**. Risponde alla domanda: *I neuroni preferiscono connettersi a loro simili?* Ad esempio, i frammenti dendritici sinaptano preferenzialmente con altri frammenti dendritici rispetto ai corpi cellulari? Un coefficiente positivo indica omofilia (attrazione per i simili), negativo indica eterofilia (attrazione per i diversi).
3.  `net ~ edges + nodematch("type1") + nodematch("type2") + mutual`
    *   Aggiunge l'omofilia su `type2` (es. i target eccitatori si connettono di preferenza ad altri eccitatori?).
    *   `mutual` (Reciprocità): Misura la tendenza a formare connessioni bidirezionali ($A \to B$ e contemporaneamente $B \to A$). Nei circuiti neurali, i circuiti di feedback (reciprocità) sono cruciali per la stabilità del segnale. Un coefficiente positivo e significativo indicherà che le sinapsi reciproche sono molto più frequenti di quanto ci aspetteremmo per puro caso.

---

### B. Modelli con Effetti Strutturali e Geometri Weighted (GW) Terms 
Qui entriamo nei modelli a **dipendenza diadica**: la presenza di una sinapsi tra A e B *dipende* dalle altre connessioni presenti (ad esempio, se A e B sono già connessi a un terzo neurone C, la probabilità che si connettano tra loro aumenta).
Se usassimo statistiche classiche come il numero di "triangoli", l'algoritmo di stima fallirebbe quasi sempre per **degenerazione** (le simulazioni produrrebbero grafi o completamente vuoti o completamente pieni). Per questo usiamo i termini **Geometrically Weighted (GW)**:

4.  `net ~ edges + mutual + gwidegree(0.5, fixed=TRUE) + gwodegree(0.5, fixed=TRUE)`
    *   `gwidegree` (Geometrically Weighted In-Degree) e `gwodegree` (Geometrically Weighted Out-Degree): Regolano la distribuzione dei gradi della rete (rispettivamente per le connessioni in entrata e in uscita).
    *   *Significato:* Modellano la presenza di "hub" (super-neuroni con moltissime connessioni). La componente geometrica con decadimento $\alpha=0.5$ significa che avere 2 o 3 connessioni in entrata fa una grande differenza, ma passare da 20 a 21 connessioni ha un impatto marginale quasi nullo. Questo impedisce al modello di degenerare creando nodi con un numero irrealistico di sinapsi.
5.  `net ~ edges + mutual + gwesp(0.5, fixed=TRUE)`
    *   `gwesp` (Geometrically Weighted Edgewise Shared Partners): È lo strumento principale per misurare la **transitività** (il clustering, ovvero la regola "gli amici dei miei amici sono miei amici").
    *   *Significato:* Conta quante terze parti (neuroni C) supportano la connessione tra A e B. Il decadimento a $0.5$ cattura un principio biologico realistico: avere 1 o 2 vicini in comune aumenta molto la probabilità di un legame tra A e B (creazione di micro-colonne corticali), ma avere 10 vicini in comune non dà un beneficio proporzionalmente maggiore, prevenendo la formazione di ammassi di sinapsi matematicamente degeneri.

Fittando questa serie di modelli potremo confrontare (tramite AIC/BIC) se il connettoma corticale del topo è spiegato meglio da semplici proprietà biologiche dei nodi (omofilia del tipo cellulare) o da dinamiche di auto-organizzazione strutturale (reciprocità e clustering locale/GWESP).

### Modelli a variabili latenti (SBM e DLSM)

Questi modelli non si basano sulle covariate note del network (`type1` e `type2`), ma hanno l'obiettivo di estrarre la struttura relazionale latente (non osservata) direttamente dal pattern di connettività dei dati. 

#### 1. Stochastic Blockmodels (SBM)
*   **Cosa fa:** Raggruppa i 195 nodi del network in $Q$ blocchi (o cluster) latenti strutturalmente equivalenti. Due nodi nello stesso blocco avranno una probabilità simile di connettersi con i nodi di tutti gli altri blocchi.
*   **Cosa ci aspettiamo di osservare:** 
    *   L'algoritmo non supervisionato `estimateSimpleSBM()` troverà il numero ottimale di blocchi latenti.
    *   Incrociando i blocchi trovati con gli attributi noti (`type1` e `type2`) tramite tabelle di contingenza (`table()`), ci aspettiamo di osservare una forte corrispondenza biologica. Ad esempio, che un blocco concentri prevalentemente target eccitatori (`Postsynaptic excitatory target`) e un altro i target inibitori (`Postsynaptic inhibitory target`), validando il fatto che la struttura latente rispecchia la specializzazione funzionale sinaptica.

#### 2. Distance Latent Space Models (DLSM)
*   **Cosa fa:** Proietta i neuroni in uno spazio geometrico latente continuo (bidimensionale $d=2$ o tridimensionale $d=3$). La probabilità di connessione tra due nodi viene modellata come inversamente proporzionale alla loro distanza euclidea in questo spazio geometrico latente.
*   **Cosa ci aspettiamo di osservare:**
    *   I nodi che e' piu' probabile vedere connessi si posizioneranno geometricamente vicini nello spazio latente. 
    *   Visualizzando lo spazio latente con i colori corrispondenti alle classi biologiche (`type1` e `type2`), ci aspettiamo di osservare dei cluster spaziali visivamente separati (es. i frammenti dendritici eccitatori e inibitori localizzati in regioni distinte del grafico).
    *   Il confronto dell'indice BIC tra $d=2$ e $d=3$ ci permetterà di capire se la complessità relazionale della corteccia cerebrale del topo può essere riassunta in modo parsimonioso in un piano bidimensionale o se richiede coordinate tridimensionali per una corretta modellazione.

#### Osservazioni
- Il problema nella stima dell'ERGM (Modello M4 e successivi) era dovuto al termine mutual. Poiché la reciprocità empirica della rete è esattamente zero (0 diadi mutue), il termine mutual va in perfetta colinearità ed ergm ne fissa il coefficiente a -Inf. Questo bloccava irrimediabilmente l'algoritmo di MCMC per la stima.
- Per colpa della sparsità estrema della rete e della distribuzione del grado (max out-degree 31 ma media 1.1), l'algoritmo MCMC di ERGM entra in crisi quando includiamo i termini GW-degree per gli effetti strutturali (errore: MCMLE estimation stuck). È un comportamento purtroppo comune con le reti così sbilanciate. Per rendere lo script robusto senza farlo fallire interamente se i modelli complessi non convergono, ho inserito tutti i modelli con termini GW (M4, M5, M6) in blocchi try(). In questo modo, se MCMC non mixa, il programma lo segnala e prosegue sereno ignorandoli e portando a termine la Model Selection sui modelli M0-M3.