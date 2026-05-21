# Criteri di Validazione

La feature "Report Accademico" sarà considerata completata con successo se soddisfa i seguenti requisiti:

1. **Assenza di Errori di Compilazione:** Il comando `rmarkdown::render("report_accademico.Rmd")` genera un documento output leggibile senza errori a runtime.
2. **Integrazione Dati:** Tutti i file PDF/PNG e i file CSV mappati in `plan.md` (e presenti in `output/`) vengono inglobati e presentati correttamente nel report (tramite `knitr::include_graphics` o parser di tabelle).
3. **Livello di Codice Corretto:** I blocchi di codice in cui si costruiscono le tabelle formattate, si importano le immagini o si convertono i data.frame sono invisibili nell'output finale. Viceversa, il codice cruciale dell'analisi (come la riga `ergm(net ~ edges + ...)`) è visibile.
4. **Fedeltà alle Interpretazioni:** Il testo del report rispecchia i concetti annotati nel file `output_interpretation.md` approvato.
