# =============================================================================
# GRÁFICO 4.2b — Evolução Temporal por Polo Jurisdicional (Facetas 2020–2024)
# =============================================================================
# SEÇÃO DO RELATÓRIO : 4.2 Perfil das Demandas por Vara
# BASE DE DADOS      : dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
#                      (Filtrada estritamente pelos assuntos da Nota de Rodapé 1)
# OBJETIVO           : Apresentar a trajetória temporal de ajuizamentos (2020–2024)
#                      em facetas individuais por polo/jurisdição do TRT21,
#                      eliminando a sobreposição de curvas e permitindo leitura
#                      clara do ritmo de cada comarca.
# REQUISITOS DO USUÁRIO :
#   1. Gráfico em facetas (facet_wrap por polo jurisdicional).
#   2. Paleta institucional em tons de azul (#003087), sem destaques em laranja.
#   3. Subtítulo padronizado com total de processos analisados (5.214).
#   4. Sem caption/fonte.
# SAÍDA              : output/evolucao_polos_facetas.pdf e .png
# =============================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(readxl)
  library(scales)
  library(ggrepel)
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

# Filtrar comarcas-polo de 1º grau (excluir tribunal 2ª instância / resíduos)
df_polos <- df_raw |>
  mutate(ano = as.integer(ano)) |>
  filter(
    !is.na(ano),
    !polo_jurisdicional %in% c("Tribunal (2ª Instância)", "Outros", "Não informado")
  )

# Contagem anual por polo
df_evo <- df_polos |>
  count(polo_jurisdicional, ano, name = "n_processos")

# Ordenar polos pelo volume total decrescente
ordem_polos <- df_polos |>
  count(polo_jurisdicional, sort = TRUE) |>
  pull(polo_jurisdicional)

df_evo <- df_evo |>
  mutate(
    polo = factor(polo_jurisdicional, levels = ordem_polos),
    label_n = format(n_processos, big.mark = ".", decimal.mark = ",")
  )

COR_AZUL_TRT   <- "#003087"
COR_AZUL_LINHA <- "#1D4ED8"
COR_FUNDO      <- "#F8FAFC"

grafico <- ggplot(df_evo, aes(x = ano, y = n_processos)) +
  # Linha de tendência suave e marcadores
  geom_line(color = COR_AZUL_LINHA, linewidth = 1.15) +
  geom_point(color = COR_AZUL_TRT, size = 3.6, shape = 21, fill = "white", stroke = 1.8) +
  # Rótulos com repulsão automática (geom_label_repel) e fundo branco para evitar sobreposição em barras/linhas
  geom_label_repel(
    aes(label = label_n),
    size = 3.2,
    fontface = "bold",
    color = "#1E293B",
    fill = alpha("white", 0.95),
    label.size = 0.2,
    label.padding = unit(0.14, "lines"),
    label.r = unit(0.12, "lines"),
    point.padding = 0.4,
    box.padding = 0.35,
    min.segment.length = 0.2,
    segment.size = 0.3,
    segment.color = "#94A3B8",
    seed = 42
  ) +
  scale_x_continuous(
    breaks = 2020:2024,
    labels = 2020:2024,
    expand = expansion(mult = c(0.08, 0.08))
  ) +
  scale_y_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    expand = expansion(mult = c(0.18, 0.28))
  ) +
  facet_wrap(~polo, nrow = 2, ncol = 4, scales = "free_y") +
  labs(
    title    = NULL,
    subtitle = NULL,
    x        = NULL,
    y        = "Número de Ações Distribuídas",
    caption  = NULL
  ) +
  theme_minimal(base_size = 10.5) +
  theme(
    plot.background      = element_rect(fill = "white", color = NA),
    panel.background     = element_rect(fill = COR_FUNDO, color = NA),
    panel.grid.major.y   = element_line(color = "#E2E8F0", linewidth = 0.4),
    panel.grid.major.x   = element_blank(),
    panel.grid.minor     = element_blank(),
    strip.background     = element_rect(fill = COR_AZUL_TRT, color = NA),
    strip.text           = element_text(color = "white", face = "bold", size = 9.5, margin = margin(t = 4, b = 4)),
    plot.title           = element_blank(),
    plot.subtitle        = element_blank(),
    plot.caption         = element_blank(),
    axis.title.y         = element_text(size = 9.8, face = "bold", color = "#1E293B", margin = margin(r = 8)),
    axis.text.x          = element_text(size = 8.8, face = "bold", color = "#1E293B"),
    axis.text.y          = element_text(size = 8.2, color = "#1E293B"),
    plot.margin          = margin(t = 12, r = 20, b = 12, l = 16)
  )

ggsave(
  filename = "output/evolucao_polos_facetas.pdf",
  plot     = grafico,
  width    = 11.5,
  height   = 6.5,
  device   = if (capabilities("cairo")) cairo_pdf else "pdf"
)

ggsave(
  filename = "output/evolucao_polos_facetas.png",
  plot     = grafico,
  width    = 11.5,
  height   = 6.5,
  dpi      = 300,
  bg       = "white"
)

message("✓ Gráfico 4.2b (Evolução por Polo em Facetas) gerado com sucesso.")
