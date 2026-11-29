# =============================================================================
# GRÁFICO 3.1 — Distribuição de Processos por Ano (2020–2024)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 3.1 Distribuição dos Processos por Ano
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_2020.xlsx a 2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Visualizar a evolução anual do volume de processos de saúde
#                      e segurança do trabalho distribuídos no TRT21 (2020–2024),
#                      destacando o volume absoluto e a taxa de variação ano a ano.
# REQUISITOS         : Sem caption/fonte. Eixo horizontal limpo sem ruído.
#                      Rótulos sem sobreposição.
# SAÍDA              : output/processos_por_ano.pdf e output/processos_por_ano.png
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

anos <- 2020:2024
df_anual <- bind_rows(lapply(anos, function(ano) {
  arq <- file.path(pasta_dados, paste0("dados_processuais_trt21_", ano, ".xlsx"))
  if (!file.exists(arq)) stop(paste("Arquivo não encontrado:", arq))
  df <- read_excel(arq, col_types = "text")
  tibble(ano = as.integer(ano), n_processos = nrow(df))
})) |>
  arrange(ano) |>
  mutate(
    variacao = (n_processos - lag(n_processos)) / lag(n_processos) * 100,
    rotulo_var = case_when(
      is.na(variacao) ~ "Ano base",
      variacao > 0    ~ paste0("+", trimws(format(round(variacao, 1), nsmall = 1, decimal.mark = ",")), "%"),
      TRUE            ~ paste0(trimws(format(round(variacao, 1), nsmall = 1, decimal.mark = ",")), "%")
    ),
    cor_var = case_when(
      is.na(variacao) ~ "#64748B",
      TRUE            ~ "#003087"
    )
  )

total_periodo <- sum(df_anual$n_processos)

COR_AZUL_TRT   <- "#003087"
COR_AZUL_LINHA <- "#1D4ED8"
COR_FUNDO      <- "#F8FAFC"
y_lim_max      <- max(df_anual$n_processos) * 1.28

grafico <- ggplot(df_anual, aes(x = factor(ano), y = n_processos)) +
  # Barras principais
  geom_col(fill = COR_AZUL_TRT, width = 0.58, alpha = 0.92) +
  # Linha e marcadores de tendência em azul institucional
  geom_line(aes(group = 1), color = COR_AZUL_LINHA, linewidth = 1.3) +
  geom_point(color = COR_AZUL_TRT, size = 4.5, shape = 21, fill = "white", stroke = 2.2) +
  # Volume absoluto dentro da barra (contraste branco, parte superior interna)
  geom_text(
    aes(y = n_processos * 0.88, label = format(n_processos, big.mark = ".", decimal.mark = ",")),
    color = "white", fontface = "bold", size = 4.3
  ) +
  # Taxa de variação com espaçamento vertical seguro acima do ponto para nunca colidir
  geom_text(
    aes(y = n_processos, label = rotulo_var, color = cor_var),
    vjust = -1.7, fontface = "bold", size = 3.9, show.legend = FALSE
  ) +
  scale_color_identity() +
  scale_y_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    limits = c(0, y_lim_max),
    expand = expansion(mult = c(0, 0.04))
  ) +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = NULL,
    y        = "Número de Processos",
    caption  = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.background    = element_rect(fill = "white", color = NA),
    panel.background   = element_rect(fill = COR_FUNDO, color = NA),
    panel.grid.major.y = element_line(color = "#E2E8F0", linewidth = 0.5),
    panel.grid.major.x = element_blank(),
    panel.grid.minor   = element_blank(),
    plot.title         = element_blank(),
    plot.subtitle      = element_blank(),
    plot.caption       = element_blank(),
    axis.title.y       = element_text(size = 10.5, face = "bold", color = "#1E293B", margin = margin(r = 8)),
    axis.text.x        = element_text(size = 11.5, face = "bold", color = "#1E293B"),
    axis.text.y        = element_text(size = 9.5, color = "#1E293B"),
    plot.margin        = margin(t = 12, r = 24, b = 12, l = 16)
  )

ggsave(
  filename = "output/processos_por_ano.pdf",
  plot     = grafico,
  width    = 9.2,
  height   = 5.4,
  device   = if (capabilities("cairo")) cairo_pdf else "pdf"
)

ggsave(
  filename = "output/processos_por_ano.png",
  plot     = grafico,
  width    = 9.2,
  height   = 5.4,
  dpi      = 300,
  bg       = "white"
)

message("✓ Gráfico 3.1 atualizado e gerado com sucesso.")
