################################################################################
#=== PIPELINE DI ANALISI STATISTICA DEI NETWORK ===============================
#=== Dataset: mouse_cortex.graphml (corteccia cerebrale del topo)
#=== Fonte:   Bock et al. (2011), Nature, doi:10.1038/nature09802
#=== Struttura: Grafo diretto pesato – 195 nodi, 214 archi
################################################################################

#=== SEZIONE 0: SETUP =========================================================
# Installazione automatica dei pacchetti mancanti e configurazione globale
#===============================================================================

required_packages <- c("igraph", "network", "ergm", "latentnet",
                       "sbm", "intergraph")

for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    cat("Installazione pacchetto:", pkg, "\n")
    install.packages(pkg, repos = "https://cran.r-project.org/", quiet = TRUE)
  }
}

library(igraph)
library(network)
library(ergm)
library(latentnet)
library(sbm)
library(intergraph)

# Seed per riproducibilità
set.seed(42)

# Creazione directory output
if (!dir.exists("output")) dir.create("output")

cat("\n========================================\n")
cat("  Pipeline Analisi Network – Mouse Cortex\n")
cat("========================================\n\n")


#=== SEZIONE 1: CARICAMENTO E PREPARAZIONE DATI ===============================
#===============================================================================

cat("--- SEZIONE 1: Caricamento e Preparazione Dati ---\n\n")

# 1.2 Caricamento del grafo
g <- read_graph("mouse_cortex.graphml", format = "graphml")

# 1.3 Sommario del grafo
cat("Sommario del grafo:\n")
cat("  Nodi:", vcount(g), "\n")
cat("  Archi:", ecount(g), "\n")
cat("  Diretto:", is_directed(g), "\n")
cat("  Pesato:", is_weighted(g), "\n\n")

# 1.4 Estrazione e verifica attributi nodali
type1 <- V(g)$type1
type2 <- V(g)$type2

cat("Distribuzione type1:\n")
print(table(type1))
cat("\nDistribuzione type2:\n")
print(table(type2))

# Gestione NA in type2: i valori "NA" (stringa) → "Unknown"
type2[type2 == "NA"] <- "Unknown"
V(g)$type2 <- type2

cat("\nDistribuzione type2 (dopo pulizia NA → Unknown):\n")
print(table(V(g)$type2))
cat("\n")

# 1.5 Matrice di adiacenza binaria con diagonale NA
Y <- as.matrix(as_adjacency_matrix(g, sparse = FALSE))
Y[Y > 0] <- 1
diag(Y) <- NA

cat("Dimensioni matrice di adiacenza binaria:", dim(Y), "\n")
cat("Somma archi (escl. diagonale):", sum(Y, na.rm = TRUE), "\n\n")


#=== SEZIONE 2: ANALISI ESPLORATIVA ===========================================
#===============================================================================

cat("--- SEZIONE 2: Analisi Esplorativa ---\n\n")

# 2.1 Densità della rete
dens <- edge_density(g)
cat("Densità del network:", round(dens, 6), "\n\n")

# 2.2 Censimento diadico e reciprocità
dc <- dyad_census(g)
cat("Censimento diadico:\n")
cat("  Mutue:", dc$mut, "\n")
cat("  Asimmetriche:", dc$asym, "\n")
cat("  Nulle:", dc$null, "\n")

rec <- reciprocity(g)
cat("Reciprocità:", round(rec, 4), "\n\n")

# 2.3 Censimento triadico e transitività
tc <- triad_census(g)
names(tc) <- c("003","012","102","021D","021U","021C","111D","111U",
               "030T","030C","201","120D","120U","120C","210","300")
cat("Censimento triadico (nomenclatura MAN):\n")
print(tc)

trans <- transitivity(g, type = "global")
cat("\nTransitività globale:", round(trans, 4), "\n\n")

# 2.4 Assortatività per type1 e type2
# assortativity_nominal richiede un vettore numerico intero
assort_type1 <- assortativity_nominal(g, as.integer(as.factor(V(g)$type1)))
assort_type2 <- assortativity_nominal(g, as.integer(as.factor(V(g)$type2)))
cat("Assortatività (type1 - tipologia anatomica):", round(assort_type1, 4), "\n")
cat("Assortatività (type2 - classificazione funzionale):", round(assort_type2, 4), "\n\n")

# 2.5 Centralità a livello di nodo
deg_in  <- degree(g, mode = "in")
deg_out <- degree(g, mode = "out")
deg_all <- degree(g, mode = "all")

close_in  <- closeness(g, mode = "in")
close_out <- closeness(g, mode = "out")

betw <- betweenness(g, directed = TRUE)

cat("Statistiche Degree (in):", "media =", round(mean(deg_in), 2),
    "sd =", round(sd(deg_in), 2),
    "max =", max(deg_in), "\n")
cat("Statistiche Degree (out):", "media =", round(mean(deg_out), 2),
    "sd =", round(sd(deg_out), 2),
    "max =", max(deg_out), "\n")
cat("Statistiche Betweenness:", "media =", round(mean(betw), 2),
    "sd =", round(sd(betw), 2),
    "max =", round(max(betw), 2), "\n\n")

# Top-10 nodi per betweenness
top_betw <- sort(betw, decreasing = TRUE)[1:10]
cat("Top-10 nodi per Betweenness Centrality:\n")
print(round(top_betw, 2))
cat("\n")

# 2.6 Centralizzazione globale
centr_deg  <- centr_degree(g, mode = "all")$centralization
centr_clos <- centr_clo(g, mode = "all")$centralization
centr_betw_val <- centr_betw(g, directed = TRUE)$centralization
cat("Centralizzazione Degree:", round(centr_deg, 4), "\n")
cat("Centralizzazione Closeness:", round(centr_clos, 4), "\n")
cat("Centralizzazione Betweenness:", round(centr_betw_val, 4), "\n\n")

# 2.7 Plot: distribuzione dei gradi e top-K betweenness

# Plot distribuzione gradi (in e out)
pdf("output/degree_distribution.pdf", width = 10, height = 5)
par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))
hist(deg_in, breaks = 20, col = "steelblue", border = "white",
     main = "Distribuzione dell'In-Degree\n(Connessioni in ingresso)", xlab = "In-Degree", ylab = "Frequenza")
hist(deg_out, breaks = 20, col = "coral", border = "white",
     main = "Distribuzione dell'Out-Degree\n(Connessioni in uscita)", xlab = "Out-Degree", ylab = "Frequenza")
dev.off()
cat("Salvato: output/degree_distribution.pdf\n")

# Plot top-10 betweenness
pdf("output/top_betweenness.pdf", width = 8, height = 5)
par(mar = c(7, 4, 3, 1))
barplot(top_betw, las = 2, col = "darkgreen", border = "white",
        main = "Top-10 Neuroni per Betweenness Centrality\n(Nodi ponte critici nella corteccia)",
        ylab = "Betweenness")
dev.off()
cat("Salvato: output/top_betweenness.pdf\n")

# Salvataggio tabella centralità in CSV
centrality_df <- data.frame(
  node = V(g)$id,
  type1 = V(g)$type1,
  type2 = V(g)$type2,
  degree_in = deg_in,
  degree_out = deg_out,
  degree_total = deg_all,
  closeness_in = close_in,
  closeness_out = close_out,
  betweenness = betw
)
write.csv(centrality_df, "output/centrality_table.csv", row.names = FALSE)
cat("Salvato: output/centrality_table.csv\n\n")

# Salvataggio statistiche esplorative in CSV
exploratory_stats <- data.frame(
  Statistica = c("Densità", "Diadi mutue", "Diadi asimmetriche", "Diadi nulle",
                  "Reciprocità", "Transitività globale",
                  "Assortatività type1", "Assortatività type2",
                  "Centralizzazione Degree", "Centralizzazione Closeness",
                  "Centralizzazione Betweenness"),
  Valore = c(round(dens, 6), dc$mut, dc$asym, dc$null,
             round(rec, 4), round(trans, 4),
             round(assort_type1, 4), round(assort_type2, 4),
             round(centr_deg, 4), round(centr_clos, 4),
             round(centr_betw_val, 4))
)
write.csv(exploratory_stats, "output/exploratory_stats.csv", row.names = FALSE)
cat("Salvato: output/exploratory_stats.csv\n\n")


#=== SEZIONE 3: MODEL FITTING – ERGM ==========================================
#===============================================================================

cat("--- SEZIONE 3: Model Fitting – ERGM ---\n\n")

# 3.1 Conversione igraph → network
# Rimuoviamo i pesi per lavorare con un grafo binario per gli ERGM
g_bin <- delete_edge_attr(g, "weight")
net <- asNetwork(g_bin)

# 3.2 Assegnazione attributi nodali
net %v% "type1" <- V(g)$type1
net %v% "type2" <- V(g)$type2

cat("Oggetto network creato:\n")
print(net)
cat("\n")

# 3.3 Modello nullo (Erdős-Rényi)
cat("Stima M0: modello nullo (edges)...\n")
m0 <- ergm(net ~ edges)
cat("M0 completato.\n\n")

# 3.4 Modelli a indipendenza diadica
cat("Stima M1: edges + nodefactor('type1')...\n")
m1 <- ergm(net ~ edges + nodefactor("type1"))
cat("M1 completato.\n\n")

cat("Stima M2: edges + nodematch('type1')...\n")
m2 <- ergm(net ~ edges + nodematch("type1"))
cat("M2 completato.\n\n")

cat("Stima M3: edges + nodematch('type1') + nodematch('type2')...\n")
m3 <- ergm(net ~ edges + nodematch("type1") + nodematch("type2"))
cat("M3 completato.\n\n")

# 3.5 Modelli con effetti strutturali (GW terms)
cat("Stima M4: edges + gwidegree + gwodegree...\n")
m4 <- try(ergm(net ~ edges +
             gwidegree(0.5, fixed = TRUE) + gwodegree(0.5, fixed = TRUE),
           control = control.ergm(MCMLE.maxit = 60)),
          silent = FALSE)
cat("M4 completato.\n\n")

cat("Stima M5: edges + gwesp...\n")
m5 <- try(ergm(net ~ edges + gwesp(0.5, fixed = TRUE),
           control = control.ergm(MCMLE.maxit = 60)),
          silent = FALSE)
cat("M5 completato.\n\n")

cat("Stima M6: modello completo (nodematch + gwidegree + gwesp)...\n")
m6 <- try(ergm(net ~ edges + nodematch("type1") + nodematch("type2") +
                 gwidegree(0.5, fixed = TRUE) +
                 gwesp(0.5, fixed = TRUE),
               control = control.ergm(MCMLE.maxit = 60)),
          silent = FALSE)

models <- list(M0 = m0, M1 = m1, M2 = m2, M3 = m3)
if (!inherits(m4, "try-error")) models$M4 <- m4
if (!inherits(m5, "try-error")) models$M5 <- m5
if (!inherits(m6, "try-error")) models$M6 <- m6
cat("\n")

# 3.6 Model selection: tabella comparativa AIC/BIC
cat("--- Model Selection (AIC/BIC) ---\n\n")
model_comparison <- data.frame(
  Modello = names(models),
  AIC = sapply(models, AIC),
  BIC = sapply(models, BIC),
  row.names = NULL
)
model_comparison <- model_comparison[order(model_comparison$BIC), ]
cat("Tabella comparativa ordinata per BIC crescente:\n")
print(model_comparison)
cat("\n")

# Identificazione modello ottimo (BIC minimo)
best_name <- model_comparison$Modello[1]
best_model <- models[[best_name]]
cat("Modello ottimo selezionato:", best_name, "\n\n")

# Salvataggio tabella model selection in CSV
write.csv(model_comparison, "output/ergm_model_selection.csv", row.names = FALSE)
cat("Salvato: output/ergm_model_selection.csv\n\n")

# 3.7 Interpretazione del modello ottimo
cat("--- Interpretazione del Modello Ottimo (", best_name, ") ---\n\n")
cat("Summary del modello:\n")
print(summary(best_model))

# Coefficienti, odds ratio e probabilità
coefs <- coef(best_model)
cat("\nCoefficienti:\n")
print(round(coefs, 4))

cat("\nOdds Ratio (exp(coef)):\n")
print(round(exp(coefs), 4))

# Probabilità del tie dal termine edges (se presente)
if ("edges" %in% names(coefs)) {
  p_tie <- plogis(coefs["edges"])
  cat("\nProbabilità di base di un tie (da edges):", round(p_tie, 6), "\n")
}
cat("\n")

# Salvataggio coefficienti in CSV
coefs_df <- data.frame(
  Termine = names(coefs),
  Coefficiente = round(coefs, 4),
  OddsRatio = round(exp(coefs), 4),
  row.names = NULL
)
write.csv(coefs_df, "output/ergm_coefficients.csv", row.names = FALSE)
cat("Salvato: output/ergm_coefficients.csv\n\n")


#=== SEZIONE 4: DIAGNOSTICHE E GOF ============================================
#===============================================================================

cat("--- SEZIONE 4: Diagnostiche e GOF ---\n\n")

# 4.1-4.2 Diagnostiche MCMC
# Solo per modelli stimati via MCMC (non il modello nullo, che è MLE esatto)
cat("Diagnostiche MCMC del modello ottimo:\n")
pdf("output/mcmc_diagnostics.pdf", width = 10, height = 8)
try(mcmc.diagnostics(best_model), silent = TRUE)
dev.off()
cat("Salvato: output/mcmc_diagnostics.pdf\n\n")

# 4.3-4.4 Goodness of Fit
cat("Goodness of Fit del modello ottimo...\n")
gof_fit <- gof(best_model)

pdf("output/gof_plots.pdf", width = 10, height = 8)
par(mfrow = c(2, 2))
plot(gof_fit)
dev.off()
cat("Salvato: output/gof_plots.pdf\n\n")

cat("Sommario GOF:\n")
print(gof_fit)
cat("\n")


#=== SEZIONE 5: MODELLI A VARIABILI LATENTI – SBM =============================
#===============================================================================

cat("--- SEZIONE 5: Stochastic Block Models (SBM) ---\n\n")

# 5.1 Matrice simmetrizzata con diagonale NA
Y_sym <- pmax(Y, t(Y))
diag(Y_sym) <- NA
cat("Matrice simmetrizzata per SBM:", dim(Y_sym), "\n")
cat("Archi nella matrice simmetrizzata (escl. diag):", sum(Y_sym, na.rm = TRUE), "\n\n")

# 5.2 Stima SBM
cat("Stima SBM (modello Bernoulli)...\n")
sbm_fit <- estimateSimpleSBM(Y_sym, model = "bernoulli")
cat("SBM completato.\n\n")

# 5.3 Estrazione risultati
Q <- sbm_fit$nbBlocks
cat("Numero di blocchi identificati:", Q, "\n\n")

cat("Proporzioni dei blocchi:\n")
print(round(sbm_fit$blockProp, 4))
cat("\n")

cat("Matrice di connettività (probabilità inter-blocco):\n")
print(round(sbm_fit$connectParam$mean, 4))
cat("\n")

memberships <- sbm_fit$memberships

# 5.4 Visualizzazione
pdf("output/sbm_data_plot.pdf", width = 8, height = 8)
p_sbm <- plot(sbm_fit, type = "data")
# Il plot di sbm usa ggplot2, possiamo aggiungere un titolo
if (requireNamespace("ggplot2", quietly = TRUE)) {
  p_sbm <- p_sbm + ggplot2::ggtitle("Stochastic Block Model: Matrice di Adiacenza\n(Riordinata per i blocchi identificati)")
}
print(p_sbm)
dev.off()
cat("Salvato: output/sbm_data_plot.pdf\n\n")

# 5.5 Cross-tabulation blocchi SBM vs attributi
cat("Cross-tabulation Blocchi SBM vs type1:\n")
ct1 <- table(Blocco = memberships, type1 = V(g)$type1)
print(ct1)
cat("\n")

cat("Cross-tabulation Blocchi SBM vs type2:\n")
ct2 <- table(Blocco = memberships, type2 = V(g)$type2)
print(ct2)
cat("\n")

# Salvataggio cross-tabulation in CSV
write.csv(as.data.frame.matrix(ct1), "output/sbm_vs_type1.csv")
write.csv(as.data.frame.matrix(ct2), "output/sbm_vs_type2.csv")
cat("Salvato: output/sbm_vs_type1.csv, output/sbm_vs_type2.csv\n\n")


#=== SEZIONE 6: MODELLI A VARIABILI LATENTI – DLSM ============================
#===============================================================================

cat("--- SEZIONE 6: Distance Latent Space Models (DLSM) ---\n\n")

# 6.1 Preparazione oggetto network
# latentnet::ergmm supporta grafi diretti, usiamo l'oggetto net già creato
cat("Utilizzo dell'oggetto network diretto per latentnet.\n\n")

# 6.2 Stima DLSM 2D
cat("Stima DLSM con d=2...\n")
fit_d2 <- ergmm(net ~ euclidean(d = 2))
cat("DLSM d=2 completato.\n\n")

# 6.3 Stima DLSM 3D
cat("Stima DLSM con d=3...\n")
fit_d3 <- ergmm(net ~ euclidean(d = 3))
cat("DLSM d=3 completato.\n\n")

# 6.4 Selezione dimensionalità via BIC
bic_d2 <- bic.ergmm(fit_d2)$overall
bic_d3 <- bic.ergmm(fit_d3)$overall
cat("BIC (d=2):", round(bic_d2, 2), "\n")
cat("BIC (d=3):", round(bic_d3, 2), "\n")

if (bic_d2 <= bic_d3) {
  best_dlsm <- fit_d2
  best_d <- 2
  cat("Modello selezionato: d=2 (BIC inferiore)\n\n")
} else {
  best_dlsm <- fit_d3
  best_d <- 3
  cat("Modello selezionato: d=3 (BIC inferiore)\n\n")
}

# Salvataggio selezione DLSM in CSV
dlsm_selection <- data.frame(
  Dimensione = c(2, 3),
  BIC = c(round(bic_d2, 2), round(bic_d3, 2)),
  Selezionato = c(best_d == 2, best_d == 3)
)
write.csv(dlsm_selection, "output/dlsm_model_selection.csv", row.names = FALSE)
cat("Salvato: output/dlsm_model_selection.csv\n\n")

# 6.5 Plot delle posizioni latenti
pdf("output/dlsm_latent_positions.pdf", width = 10, height = 8)
plot(best_dlsm, main = paste("Spazio Latente (DLSM, d =", best_d, ")\nColorazione per Tipologia Anatomica (type1)"),
     vertex.col = as.integer(as.factor(V(g)$type1)))
legend("topright", legend = levels(as.factor(V(g)$type1)),
       col = 1:nlevels(as.factor(V(g)$type1)), pch = 19, cex = 0.8,
       title = "Tipologia Anatomica")
dev.off()
cat("Salvato: output/dlsm_latent_positions.pdf\n\n")

# Plot posizioni latenti colorato per type2
pdf("output/dlsm_latent_positions_type2.pdf", width = 10, height = 8)
plot(best_dlsm, main = paste("Spazio Latente (DLSM, d =", best_d, ")\nColorazione per Funzione (type2)"),
     vertex.col = as.integer(as.factor(V(g)$type2)))
legend("topright", legend = levels(as.factor(V(g)$type2)),
       col = 1:nlevels(as.factor(V(g)$type2)), pch = 19, cex = 0.8,
       title = "Funzione")
dev.off()
cat("Salvato: output/dlsm_latent_positions_type2.pdf\n\n")

# Diagnostiche MCMC per DLSM
pdf("output/dlsm_mcmc_diagnostics.pdf", width = 10, height = 8)
try(mcmc.diagnostics(best_dlsm), silent = TRUE)
dev.off()
cat("Salvato: output/dlsm_mcmc_diagnostics.pdf\n\n")


#=== SEZIONE 7: FINALIZZAZIONE ================================================
#===============================================================================

cat("\n========================================\n")
cat("  SOMMARIO DEI RISULTATI\n")
cat("========================================\n\n")

cat("ANALISI ESPLORATIVA:\n")
cat("  Densità:", round(dens, 6), "\n")
cat("  Reciprocità:", round(rec, 4), "\n")
cat("  Transitività:", round(trans, 4), "\n")
cat("  Assortatività type1:", round(assort_type1, 4), "\n")
cat("  Assortatività type2:", round(assort_type2, 4), "\n\n")

cat("ERGM – MODEL SELECTION:\n")
print(model_comparison)
cat("\n  Modello ottimo:", best_name, "\n")
cat("  BIC:", round(model_comparison$BIC[1], 2), "\n\n")

cat("SBM:\n")
cat("  Numero blocchi:", Q, "\n")
cat("  Proporzioni blocchi:", paste(round(sbm_fit$blockProp, 3), collapse = ", "), "\n\n")

cat("DLSM:\n")
cat("  Dimensione selezionata:", best_d, "\n")
cat("  BIC d=2:", round(bic_d2, 2), "\n")
cat("  BIC d=3:", round(bic_d3, 2), "\n\n")

cat("FILE DI OUTPUT GENERATI:\n")
output_files <- list.files("output/", full.names = TRUE)
for (f in output_files) cat("  ", f, "\n")

cat("\n========================================\n")
cat("  Pipeline completata con successo!\n")
cat("========================================\n")
