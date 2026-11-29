# =============================================================================
# GRÁFICO 4.1a — Distribuição dos Processos por Jurisdição (Volume por Polo)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 4.1 Distribuição dos Processos por Jurisdição
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Exibir o volume de ações trabalhistas de saúde e segurança
#                      em cada comarca-polo do TRT da 21ª Região, agregando as varas locais.
# REQUISITOS DO USUÁRIO :
#   1. Tirar o destaque diferenciado de Natal (cor institucional padronizada para todas).
#   2. Escala com intervalos regulares límpidos e sem truncamento.
#   3. Sem caption/fonte.
#   4. Rótulos unificados em linha única "N (PCT%)" sem sobreposição.
# SAÍDA              : output/distribuicao_jurisdicao_volume.pdf e .png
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

# Contagem de varas por polo
n_varas_polo <- df_raw |>
  filter(!polo_jurisdicional %in% c("Tribunal (2ª Instância)", "Outros", "Não informado")) |>
  group_by(polo_jurisdicional) |>
  summarise(n_varas = n_distinct(orgaoJulgador_nome), .groups = "drop")

df_polo <- df_raw |>
  filter(!polo_jurisdicional %in% c("Tribunal (2ª Instância)", "Outros", "Não informado")) |>
  count(polo_jurisdicional, name = "n_processos") |>
  left_join(n_varas_polo, by = "polo_jurisdicional") |>
  mutate(
    pct = n_processos / sum(n_processos) * 100,
    polo_label = if_else(n_varas > 1, paste0(polo_jurisdicional, " (", n_varas, " Varas)"), paste0(polo_jurisdicional, " (1 Vara)")),
    label_completo = paste0(format(n_processos, big.mark = ".", decimal.mark = ","), " (",
                            trimws(format(round(pct, 1), nsmall = 1, decimal.mark = ",")), "%)"),
    polo_fator = fct_reorder(polo_label, n_processos)
  ) |>
  arrange(desc(n_processos))

total_jurisdicao <- sum(df_polo$n_processos)
x_lim_max <- max(df_polo$n_processos) * 1.25

# Cor padronizada TRT21 (sem destaque diferenciado para Natal)
COR_AZUL_TRT <- "#003087"

grafico <- ggplot(df_polo, aes(x = n_processos, y = polo_fator)) +
  geom_col(fill = COR_AZUL_TRT, width = 0.65, alpha = 0.92) +
  geom_text(
    aes(label = label_completo),
    hjust = -0.12, size = 3.8, fontface = "bold", color = "#1E293B"
  ) +
  scale_x_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    limits = c(0, x_lim_max),
    breaks = seq(0, 4000, by = 1000),
    expand = expansion(mult = c(0, 0.03))
  ) +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = "Número de Processos Ajuizados",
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
    axis.text.y        = element_text(size = 10.5, face = "bold", color = "#1E293B"),
    axis.text.x        = element_text(size = 9.5, color = "#1E293B"),
    plot.margin        = margin(t = 12, r = 24, b = 12, l = 16)
  )

ggsave(
  filename = "output/distribuicao_jurisdicao_volume.pdf",
  plot     = grafico,
  width    = 9.2,
  height   = 5.4,
  device   = if (capabilities("cairo")) cairo_pdf else "pdf"
)

ggsave(
  filename = "output/distribuicao_jurisdicao_volume.png",
  plot     = grafico,
  width    = 9.2,
  height   = 5.4,
  dpi      = 300,
  bg       = "white"
)

message("✓ Gráfico 4.1a gerado com sucesso em output/ (PDF e PNG).")
