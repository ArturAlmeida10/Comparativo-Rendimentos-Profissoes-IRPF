# Comparativo de Profissões: Rendimento Médio IRPF 2024
Este repositório contém uma aplicação interativa desenvolvida em R (Shiny) para analisar e comparar os rendimentos médios mensais das ocupações profissionais no Brasil. A análise é baseada nos microdados agregados da base de "Grandes Números IRPF", fornecida pela Receita Federal (Ano-Calendário 2024).

🔗 Acesse o Dashboard: https://artur-almeida.shinyapps.io/comparativo_salarios_brasil/

## 📊 Funcionalidades
O aplicativo está estruturado em três áreas principais de análise:

- **Gráfico - Top Profissões por agrupamento geográfico:** Gráfico das Top X profissões com maior rendimento. Permite o cruzamento dinâmico de dados entre diferentes Estados, Regiões e a média consolidada do Brasil.
- **Tabela - Top Profissões por agrupamento geográfico:** Acesso rápido aos dados tabulares (rendimento mensal médio e número de contribuintes) das ocupações mais rentáveis em cada recorte geográfico selecionado.
- **Tabela - Análise por Profissão:** Ferramenta de busca específica onde o usuário seleciona as profissões de seu interesse e visualiza como o rendimento e a quantidade de profissionais se comportam em cada estado ou região.
 
## 📁 Estrutura do Projeto

- `app.R`: Script principal que roda a interface e o servidor do Shiny
- `processa_dados.R`: Script de importação, limpeza e transformação dos dados
- `dados_brutos/GN_IRPF_AC2024.xlsx`: Base original da Receita Federal
- `dados_processados/banco_processado_uf.xlsx`: Base tratada e otimizada consumida pelo app.R (gerada pelo `processa_dados.R`)

## 🛠️ Tecnologias Utilizadas

- **Linguagem**: R
- **Framework**: Shiny
- **Visualização**: plotly

## 📚 Fonte dos Dados
Os dados brutos (`GN_IRPF_AC2024.xlsx`) foram extraídos do relatório de Grandes Números IRPF - Ano-Calendário 2024 (Tabela 16).
