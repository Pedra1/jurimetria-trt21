# Gráficos Refeitos — Jurimetria TRT-21 (Saúde e Segurança do Trabalho)

Este repositório contém a reestruturação metodológica e visual completa dos gráficos para o relatório de litigância do TRT-21, atendendo a todas as diretrizes da orientação acadêmica e aos critérios técnicos pactuados.

---

## 1. Princípios Metodológicos e Diretrizes Cumpridas

1. **Filtro Estrito por Assuntos da Nota de Rodapé 1**:
   - Conforme acordado e especificado no relatório (`RELATÓRIO LITIGÂNCIA.pdf`, pág. 5), o universo de análise foi filtrado previamente para conter **apenas** processos que contenham os assuntos expressamente pactuados (e seus respectivos códigos na Tabela Processual Unificada - TPU/CNJ):
     - `14016`: Acidente de Trabalho
     - `14018`: Assédio Moral
     - `14024`: Doença Ocupacional
     - `13983`: Estabilidade Acidentária
     - `13991`: Outras Hipóteses de Estabilidade
     - `13885`: Outros Agentes Insalubres
     - `14118`: Equipamento de Proteção Individual - EPI
     - `12612`: COVID-19
     - `14021`: Condições Degradantes
     - `14008`: Indenização por Dano Estético
     - `13883`: Lixo Urbano
     - `13988`: Gestante
     - `13963`: Morte
     - `13782`: Compensação em Atividade Insalubre
     - `13890`: Eletricitário
     - `13884`: Óleos Minerais
     - `13718`: Exame Médico Admissional/Demissional/Periódico
     - `13889`: Radiação Solar
     - `13881`: Agente Agressivo Físico/Químico/Biológico
     - `13878`: Calor
     - `13882`: Ruído / Eletricidade
     - `13880`: Umidade / Frio
     - `13879`: Vibração / Poeiras
     - `13888`: Agente Comunitário de Saúde / Combate a Endemias
     - `14022`: Assédio Sexual
   - **Resultado do Universo Filtrado**:
     - O universo bruto original de 78.353 registros foi reduzido para **5.214 processos únicos** estritamente pertinentes ao escopo temático da pesquisa.
     - 2020: 1.091 processos
     - 2021: 1.240 processos
     - 2022: 816 processos
     - 2023: 913 processos
     - 2024: 1.154 processos

2. **Nomenclatura Técnica e Descritiva das Bases**:
   - Abolido o termo informal `"capa"`. Todas as bases utilizam padronização técnica:
     - `dados/dados_processuais_trt21_saude_seguranca_2020.xlsx`
     - `dados/dados_processuais_trt21_saude_seguranca_2021.xlsx`
     - `dados/dados_processuais_trt21_saude_seguranca_2022.xlsx`
     - `dados/dados_processuais_trt21_saude_seguranca_2023.xlsx`
     - `dados/dados_processuais_trt21_saude_seguranca_2024.xlsx`
     - `dados/dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx`
     - `dados/referencia_varas_municipios_trt21.csv`

3. **Arquitetura Modular (1 Script por Gráfico)**:
   - Cada figura possui um script `.R` 100% autônomo, modular e reproduzível.
   - Cada pasta possui seu próprio subdiretório `output/` salvando simultaneamente a versão vetorial pura em `.pdf` (ideal para impressão e diagramação) e raster em `.png` (300 DPI, formato web/relatório).

4. **Padronização e Qualidade Visual**:
   - **Remoção de Captions/Fontes**: Todos os gráficos foram gerados sem caption (`caption = NULL`).
   - **Eliminação de Sobreposição de Dados**: Offset e alinhamentos verticais específicos aplicados em todas as curvas e barras para garantir legibilidade perfeita.
   - **Gráfico 3.2b**: Escala do eixo Y configurada de 10% em 10% (0% a 100%).
   - **Gráfico 3.3a**: Padronização visual em azul institucional (`#003087`), remoção de destaques em laranja e eliminação da legenda redundante de classificação temática.
   - **Gráfico 3.3b (Nova Figura)**: Gráfico de pirulito (*lollipop*) exclusivo para os assuntos pactuados na nota de rodapé.
   - **Gráfico 4.1a**: Natal sem destaque de cor artificial (padronizado no azul institucional `#003087`).
   - **Gráfico 4.1b (Facetas em 6 Blocos)**: Substituição integral do gráfico de pizza/donut por 6 painéis regionais com barras decrescentes ordenadas, incluindo Postos Avançados (Pau dos Ferros e Zona Norte de Natal).
   - **Exclusão da Seção 4.2**: Removido conforme orientação do professor.

---

## 2. Estrutura de Diretórios

```
Gráficos Refeitos/
├── README.md
├── executar_todos.R                                  # Script mestre para gerar todos os gráficos em lote
├── dados/                                            # Bases técnicas padronizadas e filtradas
│   ├── dados_processuais_trt21_saude_seguranca_2020.xlsx
│   ├── dados_processuais_trt21_saude_seguranca_2021.xlsx
│   ├── dados_processuais_trt21_saude_seguranca_2022.xlsx
│   ├── dados_processuais_trt21_saude_seguranca_2023.xlsx
│   ├── dados_processuais_trt21_saude_seguranca_2024.xlsx
│   ├── dados_processuais_trt21_saude_seguranca_consolidado_2020_2024.xlsx
│   └── referencia_varas_municipios_trt21.csv
│
├── secao_3_panorama/
│   ├── 3.1_processos_por_ano/
│   │   ├── grafico_3.1_processos_por_ano.R
│   │   └── output/
│   │       ├── processos_por_ano.pdf
│   │       └── processos_por_ano.png
│   ├── 3.2_classe_processual/
│   │   ├── grafico_3.2a_classe_total.R
│   │   ├── grafico_3.2b_evolucao_classe.R
│   │   └── output/
│   │       ├── 3.2a_classe_total.pdf
│   │       ├── 3.2a_classe_total.png
│   │       ├── 3.2b_evolucao_classe.pdf
│   │       └── 3.2b_evolucao_classe.png
│   └── 3.3_principais_assuntos/
│       ├── grafico_3.3_distribuicao_por_assunto.R   # Exclusivo temas da Nota de Rodapé 1
│       └── output/
│           ├── distribuicao_por_assunto.pdf
│           └── distribuicao_por_assunto.png
│
└── secao_4_varas/
    ├── 4.1_distribuicao_por_jurisdicao/
    │   ├── grafico_4.1_volume_jurisdicao.R          # Volume empírico comarcas-polo (Opção 2)
    │   └── output/
    │       ├── distribuicao_jurisdicao_volume.pdf
    │       └── distribuicao_jurisdicao_volume.png
    │
    └── 4.2_perfil_por_vara/
        ├── grafico_4.2a_distribuicao_regional_facetas.R # 6 Blocos Regionais em Facetas com Postos
        ├── grafico_4.2b_evolucao_polo_facetas.R         # Trajetória temporal anual dos Polos em Facetas
        ├── grafico_4.2c_classe_por_polo.R               # Heatmap de classes processuais por Polo
        └── output/
            ├── distribuicao_facetas_jurisdicao.pdf
            ├── distribuicao_facetas_jurisdicao.png
            ├── evolucao_polos_facetas.pdf
            ├── evolucao_polos_facetas.png
            ├── heatmap_classe_por_polo.pdf
            └── heatmap_classe_por_polo.png
```

---

## 3. Guia de Execução

### Opção A: Executar Todos os Gráficos de Uma Vez
Abra o R ou terminal e execute:
```bash
Rscript "Gráficos Refeitos/executar_todos.R"
```
O script processará os 7 gráficos sequencialmente e exibirá o relatório de status no console.

### Opção B: Executar Gráficos Individualmente
Basta abrir qualquer um dos scripts `.R` no RStudio ou executar via linha de comando:
```bash
Rscript "secao_3_panorama/3.1_processos_por_ano/grafico_3.1_processos_por_ano.R"
```
Cada script detecta dinamicamente sua própria pasta, carrega os dados centralizados de `dados/` e salva os outputs em seu subdiretório `output/`.

---

## 4. Rastreabilidade dos Backups
Antes de qualquer modificação, um backup completo do estado original do projeto foi preservado em:
- `c:/Users/pedro/Desktop/Pasta/Projeto ODSS/visu/backup_graficos_relatorio`
- `c:/Users/pedro/Desktop/Pasta/Projeto ODSS/visu/jurimetria-trt21/backup_graficos_relatorio`
