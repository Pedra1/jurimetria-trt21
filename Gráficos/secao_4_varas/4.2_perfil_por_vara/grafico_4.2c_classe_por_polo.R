# =============================================================================
# GRÁFICO 4.2c — Heatmap: Perfil de Rito Processual por Polo (2020–2024)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 4.2 Perfil das Demandas por Vara
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Mapear a distribuição proporcional dos ritos em cada polo,
#                      revelando o perfil processual das comarcas da 21ª Região.
# REQUISITOS DO USUÁRIO :
#   1. Paleta de azul institucional (#F0F9FF a #003087).
#   2. Subtítulo padronizado com total de processos analisados (5.214).
#   3. Sem caption/fonte.
# SAÍDA              : output/heatmap_classe_por_polo.pdf e .png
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
total_geral <- nrow(df_raw)

# Mapeamento e limpeza de polo e rito
df_proc <- df_raw |>
  filter(!polo_jurisdicional %in% c("Tribunal (2ª Instância)", "Outros", "Não informado")) |>
  mutate(
    polo = polo_jurisdicional,
    rito = case_when(
      str_detect(toupper(rito_processual), "SUMAR") ~ "Rito Sumaríssimo",
      str_detect(toupper(rito_processual), "ORDIN") ~ "Rito Ordinário",
      TRUE                                          ~ "Outros Ritos"
    )
  ) |>
  filter(rito != "Outros Ritos")

df_heat <- df_proc |>
  count(polo, rito, name = "n") |>
  group_by(polo) |>
  mutate(
    total_polo = sum(n),
    pct = n / total_polo * 100
  ) |>
  ungroup()

# Ordenar polos pelo percentual de Rito Sumaríssimo
ordem_polo <- df_heat |>
  filter(rito == "Rito Sumaríssimo") |>
  arrange(desc(pct)) |>
  pull(polo)

df_heat <- df_heat |>
  mutate(
    polo = factor(polo, levels = rev(ordem_polo)),
    rito = factor(rito, levels = c("Rito Ordinário", "Rito Sumaríssimo")),
    label_pct = paste0(trimws(format(round(pct, 1), nsmall = 1, decimal.mark = ",")), "%"),
    cor_texto = if_else(pct > 55, "white", "#0F172A")
  )

grafico <- ggplot(df_heat, aes(x = rito, y = polo, fill = pct)) +
  geom_tile(color = "white", linewidth = 1.2) +
  geom_text(aes(label = label_pct, color = cor_texto), size = 4.2, fontface = "bold", show.legend = FALSE) +
  scale_color_identity() +
  scale_fill_gradient2(
    low = "#F0F9FF",
    mid = "#60A5FA",
    high = "#003087",
    midpoint = 50,
    name = "Participação\nno Polo (%)",
    labels = function(x) paste0(x, "%"),
    guide = guide_colorbar(barwidth = 1.2, barheight = 9)
  ) +
  scale_x_discrete(position = "top") +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = NULL,
    y        = NULL,
    caption  = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.background    = element_rect(fill = "white", color = NA),
    panel.grid         = element_blank(),
    plot.title         = element_blank(),
    plot.subtitle      = element_blank(),
    plot.caption       = element_blank(),
    axis.text.x.top    = element_text(size = 12, face = "bold", color = "#003087", margin = margin(b = 10)),
    axis.text.y        = element_text(size = 11, face = "bold", color = "#1E293B"),
    legend.title       = element_text(size = 9.5, face = "bold", color = "#1E293B"),
    legend.text        = element_text(size = 9, color = "#1E293B"),
    plot.margin        = margin(12, 22, 12, 18)
  )

ggsave("output/heatmap_classe_por_polo.pdf", grafico, width = 22, height = 16, units = "cm", device = if (capabilities("cairo")) cairo_pdf else "pdf")
ggsave("output/heatmap_classe_por_polo.png", grafico, width = 22, height = 16, units = "cm", dpi = 300, bg = "white")

message("✓ Gráfico 4.2c (Heatmap por Polo) gerado com sucesso.")
