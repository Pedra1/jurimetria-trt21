# =============================================================================
# EXECUTOR MESTRE — Suíte de Gráficos Refeitos TRT21 (2020–2024)
# =============================================================================
# ODSS / UFERSA — Projeto de Litigância Trabalhista em Saúde e Segurança
#
# Executa todos os 7 scripts individuais em R, gerando os respectivos arquivos
# em formato vetorial puro (PDF) e raster de alta fidelidade (PNG 300 DPI).
#
# ESTRUTURA DOS GRÁFICOS:
#   [G01] Seção 3.1: processos_por_ano.pdf / .png
#   [G02] Seção 3.2: 3.2a_classe_total.pdf / .png
#   [G03] Seção 3.2: 3.2b_evolucao_classe.pdf / .png
#   [G04] Seção 3.3: distribuicao_por_assunto.pdf / .png (Exclusivo temas da Nota 1)
#   [G05] Seção 4.1: distribuicao_jurisdicao_volume.pdf / .png (Opção 2 - Volume Comarcas-Polo)
#   [G06] Seção 4.2: evolucao_polos_facetas.pdf / .png (Evolução Temporal 2020–2024 em Facetas)
#   [G07] Seção 4.2: heatmap_classe_por_polo.pdf / .png (Heatmap de Ritos por Polo)
# =============================================================================

scripts <- list(
  list(
    id = "G01",
    secao = "3.1 Distribuição por Ano",
    dir = "secao_3_panorama/3.1_processos_por_ano",
    arquivo = "grafico_3.1_processos_por_ano.R",
    saidas = c("output/processos_por_ano.pdf", "output/processos_por_ano.png")
  ),
  list(
    id = "G02",
    secao = "3.2 Classe Processual (Total)",
    dir = "secao_3_panorama/3.2_classe_processual",
    arquivo = "grafico_3.2a_classe_total.R",
    saidas = c("output/3.2a_classe_total.pdf", "output/3.2a_classe_total.png")
  ),
  list(
    id = "G03",
    secao = "3.2 Classe Processual (Evolução)",
    dir = "secao_3_panorama/3.2_classe_processual",
    arquivo = "grafico_3.2b_evolucao_classe.R",
    saidas = c("output/3.2b_evolucao_classe.pdf", "output/3.2b_evolucao_classe.png")
  ),
  list(
    id = "G04",
    secao = "3.3 Distribuição por Assunto (Nota 1)",
    dir = "secao_3_panorama/3.3_principais_assuntos",
    arquivo = "grafico_3.3_distribuicao_por_assunto.R",
    saidas = c("output/distribuicao_por_assunto.pdf", "output/distribuicao_por_assunto.png")
  ),
  list(
    id = "G05",
    secao = "4.1 Volume por Jurisdição",
    dir = "secao_4_varas/4.1_distribuicao_por_jurisdicao",
    arquivo = "grafico_4.1_volume_jurisdicao.R",
    saidas = c("output/distribuicao_jurisdicao_volume.pdf", "output/distribuicao_jurisdicao_volume.png")
  ),
  list(
    id = "G06",
    secao = "4.2 Evolução por Polo (Facetas)",
    dir = "secao_4_varas/4.2_perfil_por_vara",
    arquivo = "grafico_4.2b_evolucao_polo_facetas.R",
    saidas = c("output/evolucao_polos_facetas.pdf", "output/evolucao_polos_facetas.png")
  ),
  list(
    id = "G07",
    secao = "4.2 Perfil de Classes por Polo",
    dir = "secao_4_varas/4.2_perfil_por_vara",
    arquivo = "grafico_4.2c_classe_por_polo.R",
    saidas = c("output/heatmap_classe_por_polo.pdf", "output/heatmap_classe_por_polo.png")
  )
)

dir_original <- getwd()
inicio_total <- Sys.time()

cat("\n=============================================================================\n")
cat("  EXECUÇÃO DA SUÍTE DE GRÁFICOS REFEITOS — TRT21 (2020–2024)\n")
cat("  ODSS / UFERSA — Litigância Trabalhista em Saúde e Segurança\n")
cat("=============================================================================\n\n")

resultados <- list()

for (s in scripts) {
  cat(sprintf("[%s] %s ... ", s$id, s$secao))
  caminho_dir <- file.path(dir_original, s$dir)
  
  if (!dir.exists(caminho_dir)) {
    cat("FALHA: Diretório não encontrado!\n")
    resultados[[s$id]] <- FALSE
    next
  }
  
  setwd(caminho_dir)
  
  t0 <- Sys.time()
  sucesso <- TRUE
  tryCatch({
    source(s$arquivo, local = new.env())
  }, error = function(e) {
    sucesso <<- FALSE
    cat(sprintf("\n    ERRO: %s\n", conditionMessage(e)))
  })
  
  dt <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 2)
  setwd(dir_original)
  
  if (sucesso) {
    cat(sprintf("OK (%.2fs)\n", dt))
    resultados[[s$id]] <- TRUE
  } else {
    resultados[[s$id]] <- FALSE
  }
}

tempo_total <- round(as.numeric(difftime(Sys.time(), inicio_total, units = "secs")), 2)

cat("\n-----------------------------------------------------------------------------\n")
cat(sprintf("Resumo: %d/%d gráficos gerados com sucesso em %.2f segundos.\n",
            sum(unlist(resultados)), length(scripts), tempo_total))
cat("-----------------------------------------------------------------------------\n\n")
