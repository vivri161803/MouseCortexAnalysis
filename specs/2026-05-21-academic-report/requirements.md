# Spec: Report Accademico

## Contesto e Obiettivo
Il progetto "Network Analysis of Mouse Cortex" entra nella Fase 2. L'obiettivo è generare un report accademico che documenti i risultati della pipeline statistica implementata nella Fase 1. 
Il report deve avere un rigoroso taglio universitario, focalizzandosi pesantemente sulla metodologia statistica e sull'interpretazione formale dei modelli di rete complessi (ERGM, SBM, DLSM).

## Vincoli di Formato
1. **Tecnologia:** RMarkdown (`.Rmd`)
2. **Output Target:** HTML o PDF generati dinamicamente via `knitr`.
3. **Visibilità del Codice R:** Solo i blocchi di codice metodologicamente rilevanti (es. `ergm(...)`, `estimateSimpleSBM(...)`) saranno inclusi nel report stampato (`echo=TRUE`). I blocchi di importazione dati, formattazione plot e manipolazione stringhe devono essere nascosti (`echo=FALSE` e `message=FALSE`).

## Target Audience
Professori Universitari e Commissione d'esame. È richiesto l'uso di un linguaggio formale, con giustificazioni statistiche precise (es. uso del BIC, diagnostiche MCMC, Odds Ratio) affiancate alla contestualizzazione biologica del cervello murino.
