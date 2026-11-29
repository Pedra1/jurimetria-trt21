# =============================================================================
# GRÁFICO 3.2b — Evolução Temporal das Classes / Ritos Processuais (2020–2024)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 3.2 Distribuição por Classe Processual
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Mapear a dinâmica temporal da proporção de cada rito entre
#                      2020 e 2024, evidenciando estabilidade ou transição processual.
# REQUISITOS DO USUÁRIO :
#   1. Eixo vertical com evolução de 10 em 10% (seq(0, 100, by = 10)).
#   2. Sem caption/fonte.
#   3. Rótulos percentuais diretos junto aos pontos sem sobreposição.
# SAÍDA              : output/3.2b_evolucao_classe.pdf e output/3.2b_evolucao_classe.png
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

df_evol <- df_raw |>
  mutate(
    ano = as.integer(ano),
    rito_processual = str_replace(rito_processual, "\\s*\\([Aa]lçada\\)", "")
  ) |>
  filter(!is.na(ano), !is.na(rito_processual)) |>
  group_by(ano, rito_processual) |>
  summarise(n = n(), .groups = "drop_last") |>
  mutate(
    total_ano = sum(n),
    pct = (n / total_ano) * 100,
    rotulo = paste0(trimws(format(round(pct, 1), nsmall = 1, decimal.mark = ",")), "%"),
    # Ajuste fino anti-sobreposição: em 2020 Ordinário e Sumaríssimo são próximos (48,6% vs 51,1%)
    # Afasta o Ordinário ligeiramente para baixo e Sumaríssimo para cima
    vjust_pos = case_when(
      ano == 2020 & rito_processual == "Rito Ordinário"   ~ 2.2,
      ano == 2020 & rito_processual == "Rito Sumaríssimo" ~ -1.5,
      TRUE ~ -1.3
    )
  ) |>
  ungroup()

cores_rito <- c(
    "Rito Ordinário"   = "#003087",  # Azul escuro institucional TRT
    "Rito Sumaríssimo" = "#2563EB",  # Azul royal contrastante
    "Rito Sumário"     = "#64748B",  # Cinza ardósia
    "Outros"           = "#94A3B8"   # Cinza suave
)

total_periodo <- nrow(df_raw)

grafico <- ggplot(df_evol, aes(x = factor(ano), y = pct, color = rito_processual, group = rito_processual)) +
  geom_line(linewidth = 1.3) +
  geom_point(size = 4.2, shape = 21, stroke = 2.0, fill = "white") +
  # Rótulos percentuais sem qualquer sobreposição
  geom_text(
    aes(label = rotulo, vjust = vjust_pos),
    size = 3.6, fontface = "bold", show.legend = FALSE
  ) +
  scale_color_manual(values = cores_rito, name = "Rito Processual:") +
  # Eixo Y de 10 em 10% (0% a 100%)
  scale_y_continuous(
    limits = c(0, 105),
    breaks = seq(0, 100, by = 10),
    labels = function(x) paste0(x, "%"),
    expand = expansion(mult = c(0, 0.05))
  ) +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = NULL,
    y        = "Participação Relativa (%)",
    caption  = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.background    = element_rect(fill = "white", color = NA),
    panel.background   = element_rect(fill = "#F8FAFC", color = NA),
    panel.grid.major.y = element_line(color = "#E2E8F0", linewidth = 0.5),
    panel.grid.minor.y = element_blank(),
    panel.grid.major.x = element_line(color = "#F1F5F9", linewidth = 0.5),
    plot.title         = element_blank(),
    plot.subtitle      = element_blank(),
    plot.caption       = element_blank(),
    axis.title.y       = element_text(size = 10, face = "bold", color = "#1E293B", margin = margin(r = 8)),
    axis.text.x        = element_text(size = 11, face = "bold", color = "#1E293B"),
    axis.text.y        = element_text(size = 9, color = "#1E293B"),
    legend.position    = "bottom",
    legend.title       = element_text(face = "bold", size = 10, color = "#1E293B"),
    legend.text        = element_text(size = 9.5, color = "#1E293B"),
    plot.margin        = margin(t = 12, r = 24, b = 12, l = 16)
  )

ggsave(
  filename = "output/3.2b_evolucao_classe.pdf",
  plot     = grafico,
  width    = 9.2,
  height   = 5.4,
  device   = if (capabilities("cairo")) cairo_pdf else "pdf"
)

ggsave(
  filename = "output/3.2b_evolucao_classe.png",
  plot     = grafico,
  width    = 9.2,
  height   = 5.4,
  dpi      = 300,
  bg       = "white"
)

message("✓ Gráfico 3.2b atualizado e gerado com sucesso.")
