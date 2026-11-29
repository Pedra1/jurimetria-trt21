# =============================================================================
# GRÁFICO 3.2a — Distribuição por Classe Processual / Rito (Volume Global)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 3.2 Distribuição por Classe Processual
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Apresentar a composição consolidada das ações por rito
#                      processual (Ordinário, Sumaríssimo, Sumário/Outros).
# REQUISITOS         : Sem caption/fonte. Rótulo unificado em linha única "N (PCT%)",
#                      eliminando qualquer sobreposição.
# SAÍDA              : output/3.2a_classe_total.pdf e output/3.2a_classe_total.png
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

total_acoes <- nrow(df_raw)

# Agrupamento e cálculo de percentuais
df_classe <- df_raw |>
  mutate(rito_processual = str_replace(rito_processual, "\\s*\\([Aa]lçada\\)", "")) |>
  count(rito_processual, name = "n") |>
  mutate(
    pct = n / total_acoes * 100,
    label_completo = paste0(format(n, big.mark = ".", decimal.mark = ","), " (",
                            trimws(format(round(pct, 1), nsmall = 1, decimal.mark = ",")), "%)"),
    rito_fator = fct_reorder(rito_processual, n)
  )

COR_AZUL_TRT <- "#003087"
COR_FUNDO    <- "#F8FAFC"
x_lim_max    <- max(df_classe$n) * 1.25

grafico <- ggplot(df_classe, aes(x = n, y = rito_fator)) +
  geom_col(fill = COR_AZUL_TRT, width = 0.55, alpha = 0.92) +
  geom_text(
    aes(label = label_completo),
    hjust = -0.12, size = 3.9, fontface = "bold", color = "#1E293B"
  ) +
  scale_x_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    limits = c(0, x_lim_max),
    expand = expansion(mult = c(0, 0.03))
  ) +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = "Número de Processos",
    y        = NULL,
    caption  = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.background    = element_rect(fill = "white", color = NA),
    panel.background   = element_rect(fill = COR_FUNDO, color = NA),
    panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(color = "#E2E8F0", linewidth = 0.5),
    panel.grid.minor   = element_blank(),
    plot.title         = element_blank(),
    plot.subtitle      = element_blank(),
    plot.caption       = element_blank(),
    axis.title.x       = element_text(size = 10, face = "bold", color = "#1E293B", margin = margin(t = 8)),
    axis.text.y        = element_text(size = 10.5, face = "bold", color = "#1E293B"),
    axis.text.x        = element_text(size = 9.5, color = "#1E293B"),
    plot.margin        = margin(t = 12, r = 24, b = 12, l = 16)
  )

ggsave(
  filename = "output/3.2a_classe_total.pdf",
  plot     = grafico,
  width    = 8.5,
  height   = 4.6,
  device   = if (capabilities("cairo")) cairo_pdf else "pdf"
)

ggsave(
  filename = "output/3.2a_classe_total.png",
  plot     = grafico,
  width    = 8.5,
  height   = 4.6,
  dpi      = 300,
  bg       = "white"
)

message("✓ Gráfico 3.2a gerado com sucesso em output/ (PDF e PNG).")
