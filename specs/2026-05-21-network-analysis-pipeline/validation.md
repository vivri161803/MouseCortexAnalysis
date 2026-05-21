# Validation – Pipeline di Analisi Statistica dei Network

## Criteri di Accettazione

### V1 – Esecuzione End-to-End
Lo script `analysis_pipeline.R` deve eseguire senza errori bloccanti dall'inizio alla fine tramite:
```bash
Rscript analysis_pipeline.R
```
Eventuali warning non-critici (es. convergenza parziale) sono accettabili purché documentati nell'output.

### V2 – Output Analisi Esplorativa
- [ ] La densità della rete è calcolata e stampata (valore atteso: circa 0.0056 dato 214 archi su ~37830 possibili)
- [ ] Il censimento diadico produce un vettore con componenti `mut`, `asym`, `null`
- [ ] Il censimento triadico produce un vettore a 16 componenti (nomenclatura MAN)
- [ ] La reciprocità è calcolata e stampata
- [ ] La transitività globale è calcolata e stampata
- [ ] L'assortatività è calcolata per entrambi gli attributi categoriali
- [ ] Le metriche di centralità (degree, closeness, betweenness) sono calcolate per tutti i nodi
- [ ] Gli indici di centralizzazione globale sono calcolati e stampati

### V3 – Output ERGM
- [ ] Almeno 5 modelli ERGM sono stimati con successo (dal nullo al complesso)
- [ ] Una tabella comparativa AIC/BIC è prodotta
- [ ] Il modello ottimo è identificato (BIC minimo)
- [ ] I coefficienti del modello ottimo sono interpretati (segno, significatività, odds ratio)
- [ ] Le diagnostiche MCMC sono eseguite senza errori fatali
- [ ] I plot GOF sono generati e salvati

### V4 – Output SBM
- [ ] `estimateSimpleSBM()` converge e identifica un numero di blocchi ≥ 2
- [ ] Le probabilità di blocco e la matrice di connettività sono estratte
- [ ] La cross-tabulation tra blocchi e `type1`/`type2` è prodotta e commentata

### V5 – Output DLSM
- [ ] Almeno 2 modelli DLSM (d=2, d=3) sono stimati
- [ ] Il modello ottimo è selezionato via BIC
- [ ] Le posizioni latenti sono visualizzate e salvate

### V6 – Output Grafici
- [ ] La directory `output/` contiene almeno 8 file grafici (PDF o PNG):
  - Distribuzione dei gradi
  - Plot centralità
  - GOF ERGM
  - Diagnostiche MCMC
  - SBM data plot
  - Posizioni latenti DLSM
  - Cross-tabulation SBM

### V7 – Qualità Accademica
- [ ] Tutti i risultati numerici sono accompagnati da commenti interpretativi
- [ ] I seed random sono fissati per la riproducibilità
- [ ] Lo script è commentato con header di sezione chiari

## Procedura di Validazione

1. Eseguire `Rscript analysis_pipeline.R` in una sessione R pulita
2. Verificare che non ci siano errori fatali (exit code 0)
3. Verificare la presenza di tutti i file nella directory `output/`
4. Ispezionare i plot per qualità e leggibilità
5. Verificare che la tabella AIC/BIC sia coerente (il modello nullo dovrebbe avere AIC/BIC maggiore)
6. Verificare che i blocchi SBM abbiano corrispondenza con gli attributi noti
