# =============================================================================
# GRÁFICO 3.3b — Assuntos Específicos da Nota de Rodapé 1 (Lollipop Temático)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 3.3 Principais Assuntos e sua Incidência Percentual
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Mapear com exclusividade a distribuição interna e frequência
#                      dos temas definidos na Nota de Rodapé 1 do relatório (saúde,
#                      segurança, integridade física/moral e adicionais).
# REQUISITOS DO USUÁRIO :
#   1. Nova figura gerada exclusivamente com os assuntos da Nota de Rodapé 1.
#   2. Padrão visual idêntico ao gráfico 3.3 (gráfico lollipop com rótulo N (PCT%)).
#   3. Sem caption/fonte.
# SAÍDA              : output/assuntos_nota_rodape.pdf e output/assuntos_nota_rodape.png
# =============================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(readxl)
  library(scales)
})

candidatos_dados <- c("../../dados", "../dados", "dados", "jurimetria-trt21/Gráficos Refeitos/dados")
pasta_dados <- candidatos_dados[dir.exists(candidatos_dados)][1]
if (is.na(pasta_dados)) stop("Pasta 'dados/' não encontrada.")

dir.create("output", showWarnings = FALSE)

candidatos_cons <- c(
  file.path(pasta_dados, "dados_processuais_trt21_consolidado_2020_2024.xlsx"),
  file.path(pasta_dados, "dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx")
)
arq_consolidado <- candidatos_cons[file.exists(candidatos_cons)][1]
if (is.na(arq_consolidado) || !file.exists(arq_consolidado)) stop("Arquivo consolidado não encontrado.")

df_raw <- read_excel(arq_consolidado, col_types = "text")
n_processos_base <- nrow(df_raw)

# Desagregação exclusiva dos temas da Nota de Rodapé 1
df_nota <- df_raw |>
  select(numeroProcesso, ano, assuntos_nota_rodape) |>
  filter(!is.na(assuntos_nota_rodape)) |>
  separate_rows(assuntos_nota_rodape, sep = "\\|") |>
  mutate(assunto = str_trim(assuntos_nota_rodape)) |>
  filter(nchar(assunto) > 0, assunto != "N/A — Casos sem codificação de assunto disponível")

total_mencoes_nota <- nrow(df_nota)

COR_AZUL_TRT <- "#003087"

# Contagem ordenada e condensação: a partir de 'Compensação em Atividade Insalubre',
# os assuntos são agrupados na categoria residual 'Outros'
df_contagem <- df_nota |>
  count(assunto, name = "mencoes", sort = TRUE)

idx_corte <- which(df_contagem$assunto == "Compensação em Atividade Insalubre")
if (length(idx_corte) == 0) stop("Assunto 'Compensação em Atividade Insalubre' não encontrado.")

assuntos_individuais <- df_contagem$assunto[1:(idx_corte - 1)]

df_top_nota <- df_nota |>
  mutate(assunto_condensado = if_else(assunto %in% assuntos_individuais, assunto, "Outros")) |>
  count(assunto = assunto_condensado, name = "mencoes") |>
  mutate(
    pct = mencoes / total_mencoes_nota * 100,
    label_completo = paste0(trimws(format(mencoes, big.mark = ".", decimal.mark = ",")), " (",
                            trimws(format(round(pct, 1), nsmall = 1, decimal.mark = ",")), "%)"),
    assunto_fator = factor(assunto, levels = c("Outros", rev(assuntos_individuais)))
  )

x_max <- max(df_top_nota$mencoes) * 1.25

grafico <- ggplot(df_top_nota, aes(x = mencoes, y = assunto_fator)) +
  geom_segment(aes(x = 0, xend = mencoes, yend = assunto_fator), linewidth = 0.9, color = "#CBD5E1") +
  geom_point(size = 4.0, color = COR_AZUL_TRT) +
  geom_text(
    aes(label = label_completo),
    hjust = -0.15, size = 3.4, fontface = "bold", color = "#1E293B", show.legend = FALSE
  ) +
  scale_x_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    limits = c(0, x_max),
    expand = expansion(mult = c(0, 0.03))
  ) +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = "Número de Menções Cadastradas",
    y        = NULL,
    caption  = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.background    = element_rect(fill = "white", color = NA),
    panel.background   = element_rect(fill = "#F8FAFC", color = NA),
    panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(color = "#E2E8F0", linewidth = 0.5),
    panel.grid.minor   = element_blank(),
    plot.title         = element_blank(),
    plot.subtitle      = element_blank(),
    plot.caption       = element_blank(),
    axis.title.x       = element_text(size = 10, face = "bold", color = "#1E293B", margin = margin(t = 8)),
    axis.text.y        = element_text(size = 9.8, face = "bold", color = "#1E293B"),
    axis.text.x        = element_text(size = 9.2, color = "#1E293B"),
    legend.position    = "none",
    plot.margin        = margin(t = 12, r = 30, b = 12, l = 16)
  )

ggsave(
  filename = "output/distribuicao_por_assunto.pdf",
  plot     = grafico,
  width    = 10.0,
  height   = 7.0,
  device   = if (capabilities("cairo")) cairo_pdf else "pdf"
)

ggsave(
  filename = "output/distribuicao_por_assunto.png",
  plot     = grafico,
  width    = 10.0,
  height   = 7.0,
  dpi      = 300,
  bg       = "white"
)

message("✓ Gráfico 3.3 (Distribuição por Assunto) gerado com sucesso.")
