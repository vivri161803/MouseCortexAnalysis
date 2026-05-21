# Script per la visualizzazione interattiva del network
# Richiede il pacchetto 'visNetwork'

if (!requireNamespace("visNetwork", quietly = TRUE)) {
  install.packages("visNetwork", repos = "https://cran.r-project.org/", quiet = TRUE)
}
library(igraph)
library(visNetwork)

#' Genera una visualizzazione interattiva HTML del grafo
#'
#' @param file_path Percorso del file graphml (es. "mouse_cortex.graphml")
#' @param color_by Attributo usato per colorare i nodi (es. "type1" o "type2")
#' @param output_html Percorso in cui salvare il file HTML interattivo
plot_interactive_network <- function(file_path = "mouse_cortex.graphml", 
                                     color_by = "type1", 
                                     output_html = "output/interactive_network.html") {
  
  cat("Caricamento del grafo da:", file_path, "\n")
  g <- read_graph(file_path, format = "graphml")
  
  # Risolve il disallineamento degli ID: igraph esporta gli archi usando il 'name' se esiste
  V(g)$name <- V(g)$id
  
  # Preparazione dei dati per visNetwork
  nodes <- data.frame(
    id = V(g)$id,
    label = V(g)$id,
    group = vertex_attr(g, color_by),
    title = paste0("<p><b>ID:</b> ", V(g)$id, 
                   "<br><b>Type1:</b> ", V(g)$type1, 
                   "<br><b>Type2:</b> ", V(g)$type2, "</p>")
  )
  
  edges <- as_data_frame(g, what = "edges")
  colnames(edges)[1:2] <- c("from", "to")
  
  # Mappatura colori per i gruppi (per renderli esteticamente piacevoli)
  colors <- c("#4ea8de", "#5390d9", "#5e60ce", "#7400b8", "#80ffdb")
  
  cat("Generazione del widget interattivo...\n")
  
  # Creazione del network interattivo
  vis_net <- visNetwork(nodes, edges, width = "100%", height = "800px", 
                        main = paste("Connettoma Interattivo Corteccia Topo - Colorato per", color_by)) %>%
    visNodes(size = 20, shadow = TRUE, 
             font = list(size = 14, color = "white"),
             borderWidth = 2) %>%
    visEdges(arrows = 'to', color = list(color = "#cccccc", highlight = "#ff0000"), 
             smooth = list(enabled = TRUE, type = "curvedCW")) %>%
    visOptions(highlightNearest = list(enabled = TRUE, degree = 1, hover = TRUE),
               selectedBy = "group",
               nodesIdSelection = TRUE) %>%
    visInteraction(navigationButtons = TRUE, hover = TRUE) %>%
    visIgraphLayout(layout = "layout_with_fr") # Usa un layout igraph statico anziché il motore fisico continuo
  
  # Salvataggio in HTML
  visSave(vis_net, file = output_html, selfcontained = TRUE)
  
  cat("Grafo interattivo salvato con successo in:", output_html, "\n")
  cat("Puoi aprirlo con qualsiasi browser web (es. Chrome, Safari, Firefox).\n")
  
  return(vis_net)
}

# Esecuzione automatica se lanciato come script
if (!interactive()) {
  plot_interactive_network()
}
