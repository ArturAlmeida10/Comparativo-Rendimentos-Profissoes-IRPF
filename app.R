library(shiny)
library(tidyverse)
library(scales)
library(plotly)
library(DT)

# Importa dados
bd <- readxl::read_xlsx(here::here("dados/dados_processados/banco_processado_uf.xlsx"))

# Configuração de Regiões conforme Metadados da Tabela 16
regioes <- list(
  "Norte" = c("Acre", "Amapá", "Amazonas", "Pará", "Rondônia", "Roraima", "Tocantins"),
  "Nordeste" = c("Alagoas", "Bahia", "Ceará", "Maranhão", "Paraíba", "Pernambuco", "Piauí", "Rio Grande do Norte", "Sergipe"),
  "Centro-Oeste" = c("Distrito Federal", "Goiás", "Mato Grosso", "Mato Grosso do Sul"),
  "Sudeste" = c("Espírito Santo", "Minas Gerais", "Rio de Janeiro", "São Paulo"),
  "Sul" = c("Paraná", "Rio Grande do Sul", "Santa Catarina")
)

# Lista de ocupações disponíveis (para o select da nova aba)
ocupacoes_disponiveis <- sort(unique(bd$ocupacao_principal))

ui <- fluidPage(
  tags$head(
    tags$link(
      rel = "stylesheet",
      href = "https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:wght@700;900&display=swap"
    ),
    tags$style(HTML("
      :root {
        --azul-profundo: #0A2540;
        --azul-medio: #1E3A5F;
        --azul-claro: #4A6FA5;
        --dourado: #D4A574;
        --dourado-claro: #E8C9A0;
        --branco: #FFFFFF;
        --cinza-bg: #F7F8FC;
        --cinza-borda: #E5E7EB;
        --cinza-texto: #6B7280;
      }
      
      body {
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
        background: var(--cinza-bg);
        overflow: hidden;
        color: #1F2937;
      }
      
      .container-fluid { padding: 0 !important; }
      
      .header-principal {
        background: linear-gradient(135deg, var(--azul-profundo) 0%, var(--azul-medio) 100%);
        padding: 14px 40px 12px 40px;
        box-shadow: 0 2px 12px rgba(10, 37, 64, 0.15);
        border-bottom: 3px solid var(--dourado);
        position: relative;
        overflow: hidden;
      }
      
      .header-principal::before {
        content: '';
        position: absolute;
        top: -40px;
        right: -40px;
        width: 200px;
        height: 200px;
        background: radial-gradient(circle, rgba(212, 165, 116, 0.12) 0%, transparent 70%);
        border-radius: 50%;
      }
      
      .titulo-app {
        font-family: 'Playfair Display', serif;
        font-weight: 900;
        font-size: 24px;
        color: var(--branco);
        margin: 0;
        letter-spacing: -0.5px;
        line-height: 1.1;
      }
      
      .titulo-destaque { color: var(--dourado); }
      
      .subtitulo-app {
        font-family: 'Inter', sans-serif;
        font-size: 12px;
        color: rgba(255, 255, 255, 0.75);
        margin: 4px 0 0 0;
        font-weight: 400;
        letter-spacing: 0.3px;
      }
      
      .subtitulo-app .autor {
        color: var(--dourado-claro);
        font-weight: 500;
        text-decoration: underline;
        text-underline-offset: 3px;
        text-decoration-thickness: 1px;
        transition: color 0.2s ease, text-decoration-thickness 0.2s ease;
      }
      
      .subtitulo-app .autor:hover {
        color: var(--dourado);
        text-decoration: underline;
        text-decoration-thickness: 2px;
      }
      
      .conteudo-app { padding: 8px 32px 4px 32px; }
      
      .nav-tabs {
        border-bottom: 2px solid var(--cinza-borda);
        margin-bottom: 8px;
      }
      
      .nav-tabs > li > a {
        font-family: 'Inter', sans-serif;
        font-weight: 600;
        font-size: 13px;
        color: var(--cinza-texto);
        border: none;
        border-bottom: 3px solid transparent;
        margin-bottom: -2px;
        padding: 6px 20px;
        transition: all 0.2s ease;
        background: transparent !important;
      }
      
      .nav-tabs > li > a:hover {
        color: var(--azul-medio);
        border-bottom-color: var(--cinza-borda);
        background: transparent !important;
      }
      
      .nav-tabs > li.active > a,
      .nav-tabs > li.active > a:hover,
      .nav-tabs > li.active > a:focus {
        color: var(--azul-profundo) !important;
        border: none !important;
        border-bottom: 3px solid var(--dourado) !important;
        background: transparent !important;
        font-weight: 700;
      }
      
      .well {
        background: var(--branco);
        border: 1px solid var(--cinza-borda);
        border-radius: 6px;
        padding: 8px 16px 6px 16px;
        margin-bottom: 8px;
        box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
      }
      
      .control-label {
        font-family: 'Inter', sans-serif;
        font-weight: 600;
        font-size: 11px;
        color: var(--azul-medio);
        text-transform: uppercase;
        letter-spacing: 0.5px;
        margin-bottom: 3px;
      }
      
      .shiny-input-container { margin-bottom: 0px; }
      
      .form-control, .selectize-input {
        border: 1px solid var(--cinza-borda) !important;
        border-radius: 6px !important;
        font-family: 'Inter', sans-serif;
        font-size: 13px;
        transition: border-color 0.2s ease, box-shadow 0.2s ease;
      }
      
      .form-control:focus, .selectize-input.focus {
        border-color: var(--azul-claro) !important;
        box-shadow: 0 0 0 3px rgba(74, 111, 165, 0.15) !important;
      }
      
      .selectize-input > .item {
        background: var(--azul-medio) !important;
        color: var(--branco) !important;
        border: none !important;
        border-radius: 4px !important;
        font-weight: 500;
        padding: 2px 10px !important;
      }
      
      .irs--shiny .irs-bar {
        background: linear-gradient(90deg, var(--azul-medio), var(--azul-claro)) !important;
        border-color: transparent !important;
      }
      
      .irs--shiny .irs-handle {
        background: var(--branco) !important;
        border: 2px solid var(--azul-medio) !important;
        box-shadow: 0 2px 6px rgba(10, 37, 64, 0.2) !important;
      }
      
      .irs--shiny .irs-from, .irs--shiny .irs-to, .irs--shiny .irs-single {
        background: var(--azul-profundo) !important;
        color: var(--branco) !important;
        font-weight: 600;
        border-radius: 4px;
      }
      
      .irs--shiny .irs-min, .irs--shiny .irs-max {
        background: var(--cinza-bg) !important;
        color: var(--cinza-texto) !important;
        border-radius: 4px;
        font-weight: 500;
      }
      
      .dataTables_wrapper {
        font-family: 'Inter', sans-serif;
        font-size: 13px;
      }
      
      table.dataTable thead th {
        background: var(--azul-profundo) !important;
        color: var(--branco) !important;
        font-weight: 600 !important;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        font-size: 11px;
        padding: 12px 10px !important;
        border: none !important;
      }
      
      table.dataTable tbody tr:hover {
        background: rgba(74, 111, 165, 0.06) !important;
      }
      
      table.dataTable tbody td {
        padding: 10px !important;
        border-bottom: 1px solid var(--cinza-borda) !important;
      }
      
      .dataTables_filter input {
        border: 1px solid var(--cinza-borda) !important;
        border-radius: 4px !important;
        padding: 4px 8px !important;
      }
      
      /* Mensagem para quando não há profissões selecionadas */
      .mensagem-vazia {
        text-align: center;
        padding: 60px 20px;
        color: var(--cinza-texto);
        font-size: 14px;
        font-style: italic;
        background: var(--branco);
        border: 1px dashed var(--cinza-borda);
        border-radius: 6px;
        margin-top: 12px;
        line-height: 1.8;
      }
      
      .rodape-fonte {
        font-family: 'Inter', sans-serif;
        font-size: 11px;
        color: var(--cinza-texto);
        text-align: center;
        margin-top: 6px;
        font-style: italic;
        letter-spacing: 0.3px;
      }
    "))
  ),
  
  div(class = "header-principal",
      h1(class = "titulo-app",
         "Comparativo de Profissões:",
         tags$span(class = "titulo-destaque", " Rendimento Médio IRPF 2024")
      ),
      p(class = "subtitulo-app",
        "Feito por ", 
        tags$a(
          class = "autor",
          href = "https://sites.google.com/view/arturalmeida/in%C3%ADcio?authuser=1",
          target = "_blank",
          rel = "noopener noreferrer",
          "Artur Vidaurre de Almeida"
        )
      )
  ),
  
  div(class = "conteudo-app",
      tabsetPanel(
        id = "abas",
        
        # ---- ABA GRÁFICO ----
        tabPanel(
          title = "Gráfico - Top Profissões por agrupamento geográfico",
          value = "grafico",
          
          wellPanel(
            fluidRow(
              column(3, selectInput("nivel", "Filtrar por:", choices = c("Estados (UF)", "Regiões"))),
              column(5, uiOutput("selector_ui")),
              column(4, sliderInput("top_n", "Mostrar Top X Profissões:", min = 5, max = 30, value = 10, width = "100%", step = 5))
            )
          ),
          
          fluidRow(
            column(12, uiOutput("grafico_ui"))
          ),
          
          p(class = "rodape-fonte", "Fonte: Grandes Números IRPF 2024 — Tabela 16")
        ),
        
        # ---- ABA TABELAS (TOP POR UNIDADE) ----
        tabPanel(
          title = "Tabela - Top Profissões por agrupamento geográfico",
          value = "tabelas",
          
          wellPanel(
            fluidRow(
              column(4, selectInput("nivel_tab", "Visualizar:", choices = c("Estados (UF)", "Regiões"))),
              column(4, sliderInput("top_n_tab", "Mostrar Top X Profissões por unidade:", 
                                    min = 5, max = 15, value = 10, width = "100%", step = 1))
            )
          ),
          
          fluidRow(
            column(12,
                   div(style = "max-height: calc(100vh - 230px); overflow-y: auto;",
                       DTOutput("tabela_dados")
                   )
            )
          ),
          
          p(class = "rodape-fonte", "Fonte: Grandes Números IRPF 2024 — Tabela 16")
        ),
        
        # ---- ABA ANÁLISE POR PROFISSÃO (NOVA) ----
        tabPanel(
          title = "Tabela - Análise por Profissão",
          value = "profissoes",
          
          wellPanel(
            fluidRow(
              column(3, selectInput("nivel_prof", "Visualizar por:", 
                                    choices = c("Estados (UF)", "Regiões"))),
              column(9, selectizeInput("ocupacoes_sel", "Selecione as profissões:",
                                       choices = ocupacoes_disponiveis,
                                       multiple = TRUE,
                                       width = "100%",
                                       options = list(
                                         placeholder = "Digite ou selecione uma ou mais profissões..."
                                       )))
            )
          ),
          
          fluidRow(
            column(12,
                   div(style = "max-height: calc(100vh - 230px); overflow-y: auto;",
                       uiOutput("tabela_profissoes_ui")
                   )
            )
          ),
          
          p(class = "rodape-fonte", "Fonte: Grandes Números IRPF 2024 — Tabela 16")
        )
      )
  )
)

server <- function(input, output, session) {
  
  # ====================================================================
  # FUNÇÕES UTILITÁRIAS COMPARTILHADAS
  # ====================================================================
  
  formata_renda_k <- function(x) {
    paste0(format(round(x / 1000, 1), decimal.mark = ",", nsmall = 1, trim = TRUE), "k")
  }
  
  formata_contribuintes <- function(x) {
    format(x, big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)
  }
  
  # ====================================================================
  # ABA GRÁFICO
  # ====================================================================
  
  output$selector_ui <- renderUI({
    if (input$nivel == "Estados (UF)") {
      # "Brasil" sempre como primeira opção, seguido das UFs em ordem alfabética
      choices <- c("Brasil", sort(unique(bd$uf)))
      selectizeInput("selecao", "Selecione as UFs:", 
                     choices = choices, 
                     selected = NULL, 
                     multiple = TRUE, 
                     width = "100%",
                     options = list(placeholder = "Digite ou selecione um ou mais estados..."))
    } else {
      choices <- c("Brasil", names(regioes))
      selectizeInput("selecao", "Selecione as Regiões:", 
                     choices = choices, 
                     selected = NULL, 
                     multiple = TRUE, 
                     width = "100%",
                     options = list(placeholder = "Digite ou selecione uma ou mais regiões..."))
    }
  })
  
  # Renderização condicional do gráfico
  output$grafico_ui <- renderUI({
    if (is.null(input$selecao) || length(input$selecao) == 0) {
      div(class = "mensagem-vazia",
          "Selecione um ou mais estados/regiões acima para visualizar o gráfico.",
          tags$br(),
          "O primeiro estado/região selecionado será o padrão para a análise das Top X profissões.",
          tags$br(),
          'Você pode selecionar a opção "Brasil" para ver a comparação nacional.'
      )
    } else {
      plotlyOutput("distPlot", height = "calc(100vh - 230px)")
    }
  })
  
  dados_finais <- reactive({
    req(input$selecao)
    facet_var <- if(input$nivel == "Regiões") "regiao" else "uf"
    
    # ---- AGREGADO BRASIL (calculado se "Brasil" estiver na seleção) ----
    # Para o Brasil, ignoramos o filtro de UF/Região e agrupamos só por ocupação
    df_brasil <- if ("Brasil" %in% input$selecao) {
      bd %>%
        group_by(ocupacao_principal) %>%
        summarise(
          renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
          .groups = "drop"
        ) %>%
        mutate(!!sym(facet_var) := "Brasil")
    } else {
      NULL
    }
    
    # Demais unidades selecionadas (sem o "Brasil")
    selecao_sem_brasil <- setdiff(input$selecao, "Brasil")
    
    df_resumo <- if (length(selecao_sem_brasil) > 0) {
      df_base <- if (input$nivel == "Regiões") {
        mapa_reg <- stack(regioes) %>% rename(uf = values, regiao = ind)
        bd %>% inner_join(mapa_reg, by = "uf") %>% 
          filter(regiao %in% selecao_sem_brasil) %>% 
          group_by(regiao, ocupacao_principal)
      } else {
        bd %>% filter(uf %in% selecao_sem_brasil) %>% 
          group_by(uf, ocupacao_principal)
      }
      
      df_base %>%
        summarise(
          renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
          .groups = "drop"
        ) %>%
        mutate(!!sym(facet_var) := as.character(!!sym(facet_var)))
    } else {
      NULL
    }
    
    # Combina Brasil + demais unidades
    df_resumo <- bind_rows(df_brasil, df_resumo)
    
    unidade_ref <- input$selecao[1]
    
    top_ocupacoes_ref <- df_resumo %>%
      filter(!!sym(facet_var) == unidade_ref) %>%
      slice_max(order_by = renda_final, n = input$top_n, with_ties = FALSE) %>%
      arrange(renda_final) %>% 
      pull(ocupacao_principal)
    
    df_resumo %>%
      filter(ocupacao_principal %in% top_ocupacoes_ref) %>%
      mutate(
        ocupacao_principal = factor(ocupacao_principal, levels = top_ocupacoes_ref),
        !!sym(facet_var) := factor(!!sym(facet_var), levels = input$selecao),
        label_renda = paste0(format(round(renda_final / 1000, 1), decimal.mark = ","), "k")
      )
  })
  
  output$distPlot <- renderPlotly({
    df_plot <- dados_finais()
    req(nrow(df_plot) > 0)
    
    facet_var <- if(input$nivel == "Regiões") "regiao" else "uf"
    n_facets <- length(input$selecao)
    
    n_breaks <- dplyr::case_when(
      n_facets == 1 ~ 6, n_facets == 2 ~ 5, n_facets == 3 ~ 4, TRUE ~ 3
    )
    label_size <- dplyr::case_when(
      n_facets == 1 ~ 3.8, n_facets <= 3 ~ 3.3, n_facets <= 5 ~ 2.9, TRUE ~ 2.5
    )
    axis_text_size <- dplyr::case_when(
      n_facets <= 2 ~ 10, n_facets <= 4 ~ 8, n_facets <= 6 ~ 7, TRUE ~ 6
    )
    panel_spacing <- dplyr::case_when(n_facets <= 6 ~ 1, TRUE ~ 2)
    nudge_pct <- dplyr::case_when(
      n_facets == 1 ~ 0.05, n_facets == 2 ~ 0.1, n_facets <= 4 ~ 0.2,
      n_facets <= 6 ~ 0.3, TRUE ~ 0.35
    )
    expand_left <- dplyr::case_when(
      n_facets == 1 ~ 0.05, n_facets == 2 ~ 0.1, n_facets == 3 ~ 0.15,
      n_facets == 4 ~ 0.2, n_facets == 5 ~ 0.25, TRUE ~ 0.42
    )
    
    max_renda <- max(df_plot$renda_final, na.rm = TRUE)
    
    p <- ggplot(df_plot, aes(
      x = ocupacao_principal, y = renda_final,
      text = paste("Ocupação:", ocupacao_principal, 
                   "<br>Renda Média: R$", format(round(renda_final, 2), big.mark = ".", decimal.mark = ","))
    )) +
      geom_col(fill = "#1E3A5F") +
      geom_text(aes(y = 0, label = label_renda), 
                hjust = 1, nudge_y = -max_renda * nudge_pct,
                size = label_size, color = "#0A2540", fontface = "bold") +
      coord_flip(clip = "off") + 
      facet_wrap(as.formula(paste("~", facet_var)), ncol = n_facets, scales = "fixed") +
      scale_y_continuous(
        labels = label_number(scale = 1/1000, suffix = "k", prefix = "R$ ", 
                              big.mark = ".", decimal.mark = ","),
        breaks = function(x) {
          step_bruto <- max_renda / (n_breaks - 1)
          magnitude <- 10 ^ floor(log10(step_bruto))
          step_normalizado <- step_bruto / magnitude
          step_arredondado <- dplyr::case_when(
            step_normalizado < 1.5 ~ 1, step_normalizado < 3 ~ 2,
            step_normalizado < 7 ~ 5, TRUE ~ 10
          ) * magnitude
          seq(0, max_renda + step_arredondado, by = step_arredondado) %>%
            .[. <= max_renda * 1.05 & . >= 0]
        },
        expand = expansion(mult = c(expand_left, 0.05))
      ) +
      labs(title = NULL, x = NULL, y = "Rendimento Médio Mensal") +
      theme_minimal(base_family = "Inter") +
      theme(
        strip.text = element_text(face = "bold", size = 12, color = "#0A2540"),
        strip.background = element_rect(fill = "#F7F8FC", color = NA),
        panel.spacing.x = unit(panel_spacing, "lines"),
        panel.grid.major.y = element_blank(),
        panel.grid.major.x = element_line(color = "#E5E7EB", linewidth = 0.4),
        panel.grid.minor = element_blank(),
        axis.text.x = element_text(size = axis_text_size, color = "#6B7280"),
        axis.text.y = element_text(size = if (n_facets <= 2) 10 else 9, color = "#1F2937"),
        axis.title.x = element_text(size = 11, color = "#6B7280", margin = margin(t = 12, b = 5)),
        plot.background = element_rect(fill = "white", color = NA),
        panel.background = element_rect(fill = "white", color = NA),
        plot.margin = margin(t = 10, r = 10, b = 30, l = 10)
      )
    
    ggplotly(p, tooltip = "text") %>%
      layout(autosize = TRUE, margin = list(l = 50, r = 30, t = 40, b = 90, pad = 4)) %>%
      config(displayModeBar = FALSE)
  })
  
  # ====================================================================
  # ABA TABELAS (TOP POR UNIDADE)
  # ====================================================================
  
  dados_tabela <- reactive({
    facet_var <- if (input$nivel_tab == "Regiões") "regiao" else "uf"
    nome_coluna <- if (input$nivel_tab == "Regiões") "Região" else "Estado"
    
    df_resumo <- if (input$nivel_tab == "Regiões") {
      mapa_reg <- stack(regioes) %>% rename(uf = values, regiao = ind)
      bd %>% 
        inner_join(mapa_reg, by = "uf") %>%
        group_by(regiao, ocupacao_principal) %>%
        summarise(
          renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
          n_contribuintes = sum(qtde_contribuintes),
          .groups = "drop"
        )
    } else {
      bd %>%
        group_by(uf, ocupacao_principal) %>%
        summarise(
          renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
          n_contribuintes = sum(qtde_contribuintes),
          .groups = "drop"
        )
    }
    
    df_top <- df_resumo %>%
      group_by(!!sym(facet_var)) %>%
      slice_max(order_by = renda_final, n = input$top_n_tab, with_ties = FALSE) %>%
      arrange(!!sym(facet_var), desc(renda_final)) %>%
      mutate(
        posicao = row_number(),
        celula_texto = paste0(
          ocupacao_principal,
          " - R$", formata_renda_k(renda_final),
          "/mês (", formata_contribuintes(n_contribuintes), " contribuintes)"
        ),
        coluna = paste0("Top ", posicao)
      ) %>%
      ungroup()
    
    df_wide <- df_top %>%
      select(!!sym(facet_var), coluna, celula_texto) %>%
      pivot_wider(names_from = coluna, values_from = celula_texto)
    
    ordem_colunas <- c(facet_var, paste0("Top ", seq_len(input$top_n_tab)))
    ordem_colunas <- ordem_colunas[ordem_colunas %in% names(df_wide)]
    
    df_wide <- df_wide[, ordem_colunas]
    names(df_wide)[1] <- nome_coluna
    
    df_wide
  })
  
  output$tabela_dados <- renderDT({
    df <- dados_tabela()
    req(nrow(df) > 0)
    
    primeira_coluna <- names(df)[1]
    
    datatable(
      df,
      rownames = FALSE,
      filter = "top",
      escape = FALSE,
      options = list(
        paging = FALSE,
        scrollX = TRUE,
        scrollY = "calc(100vh - 320px)",
        scrollCollapse = TRUE,
        autoWidth = FALSE,
        dom = 'ft',
        order = list(list(0, "asc")),
        fixedColumns = list(leftColumns = 1),     # Fixa a coluna de estado/região
        language = list(
          search = "Buscar:",
          info = "Mostrando _START_ a _END_ de _TOTAL_ registros",
          infoEmpty = "Nenhum registro encontrado",
          infoFiltered = "(filtrado de _MAX_ registros)",
          zeroRecords = "Nenhum registro encontrado"
        ),
        columnDefs = list(
          list(width = "120px", targets = 0),
          list(width = "300px", targets = "_all", className = "dt-left")
        )
      ),
      extensions = "FixedColumns"
    ) %>%
      formatStyle(primeira_coluna, fontWeight = "bold", backgroundColor = "#f5f5f5")
  })
  
  # ====================================================================
  # ABA ANÁLISE POR PROFISSÃO (NOVA)
  # ====================================================================
  # Estrutura: linhas = profissões selecionadas, colunas = unidades
  # Cada célula: "Rendimento mensal de Xk com Y contribuintes"
  
  dados_profissoes <- reactive({
    req(input$ocupacoes_sel)
    
    facet_var <- if (input$nivel_prof == "Regiões") "regiao" else "uf"
    
    # Lista completa de todas as unidades possíveis (para garantir que todas
    # apareçam como colunas na tabela, mesmo as que não tenham dados para 
    # alguma profissão selecionada)
    todas_unidades <- if (input$nivel_prof == "Regiões") {
      names(regioes)
    } else {
      sort(unique(bd$uf))
    }
    
    # Agrega renda por unidade x ocupação, filtrando apenas as ocupações selecionadas
    df_resumo <- if (input$nivel_prof == "Regiões") {
      mapa_reg <- stack(regioes) %>% rename(uf = values, regiao = ind)
      bd %>%
        inner_join(mapa_reg, by = "uf") %>%
        filter(ocupacao_principal %in% input$ocupacoes_sel) %>%
        group_by(regiao, ocupacao_principal) %>%
        summarise(
          renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
          n_contribuintes = sum(qtde_contribuintes),
          .groups = "drop"
        ) %>%
        mutate(regiao = as.character(regiao))
    } else {
      bd %>%
        filter(ocupacao_principal %in% input$ocupacoes_sel) %>%
        group_by(uf, ocupacao_principal) %>%
        summarise(
          renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
          n_contribuintes = sum(qtde_contribuintes),
          .groups = "drop"
        )
    }
    
    # ---- AGREGADO BRASIL ----
    df_brasil <- bd %>%
      filter(ocupacao_principal %in% input$ocupacoes_sel) %>%
      group_by(ocupacao_principal) %>%
      summarise(
        renda_final = sum(media_rend_mensal * qtde_contribuintes) / sum(qtde_contribuintes),
        n_contribuintes = sum(qtde_contribuintes),
        .groups = "drop"
      ) %>%
      mutate(!!sym(facet_var) := "Brasil")
    
    # Combina Brasil + unidades regionais/estaduais
    df_resumo <- bind_rows(df_brasil, df_resumo)
    
    # ---- GARANTE TODAS AS COMBINAÇÕES PROFISSÃO x UNIDADE ----
    # Cross-join entre todas as profissões selecionadas e todas as unidades
    # (incluindo Brasil). Combinações sem dados terão NA, que viram "—" depois.
    grid_completo <- expand_grid(
      ocupacao_principal = input$ocupacoes_sel,
      !!sym(facet_var) := c("Brasil", todas_unidades)
    )
    
    df_resumo <- grid_completo %>%
      left_join(df_resumo, by = c("ocupacao_principal", facet_var))
    
    # Texto formatado: só cria texto se houver dados; senão deixa NA
    df_resumo <- df_resumo %>%
      mutate(
        celula_texto = if_else(
          is.na(renda_final),
          NA_character_,
          paste0(
            "R$", formata_renda_k(renda_final),
            "/mês (", formata_contribuintes(n_contribuintes), " contribuintes)"
          )
        )
      )
    
    # ---- TABELA VISÍVEL: linhas = profissão, colunas = unidades, células = texto ----
    df_wide <- df_resumo %>%
      select(ocupacao_principal, !!sym(facet_var), celula_texto) %>%
      pivot_wider(names_from = !!sym(facet_var), values_from = celula_texto)
    
    # ---- TABELA OCULTA DE VALORES NUMÉRICOS (para ordenação correta) ----
    # Para ordenar corretamente NAs vão como -Inf (ficam por último em desc)
    df_valores <- df_resumo %>%
      select(ocupacao_principal, !!sym(facet_var), renda_final) %>%
      mutate(renda_final = if_else(is.na(renda_final), -Inf, renda_final)) %>%
      pivot_wider(names_from = !!sym(facet_var), values_from = renda_final)
    
    # Renomeia as colunas numéricas com sufixo "_val" para diferenciá-las
    nomes_unidades_val <- setdiff(names(df_valores), "ocupacao_principal")
    names(df_valores)[match(nomes_unidades_val, names(df_valores))] <- paste0(nomes_unidades_val, "_val")
    
    # Combina visível + oculto pelo identificador da profissão
    df_combinado <- df_wide %>%
      left_join(df_valores, by = "ocupacao_principal")
    
    # ---- ORDENAÇÃO INICIAL: por rendimento no Brasil (descrescente) ----
    df_combinado <- df_combinado %>%
      arrange(desc(Brasil_val))
    
    # Ordena colunas: Profissão | Brasil | demais unidades alfabéticas | _val no final
    colunas_unidades <- setdiff(names(df_wide), c("ocupacao_principal", "Brasil"))
    colunas_visiveis <- c("ocupacao_principal", "Brasil", sort(colunas_unidades))
    colunas_ocultas <- paste0(c("Brasil", sort(colunas_unidades)), "_val")
    
    df_combinado <- df_combinado[, c(colunas_visiveis, colunas_ocultas)]
    
    # Renomeia a primeira coluna
    names(df_combinado)[1] <- "Profissão"
    
    df_combinado
  })
  
  # Renderização condicional: mostra mensagem se nada foi selecionado
  output$tabela_profissoes_ui <- renderUI({
    if (is.null(input$ocupacoes_sel) || length(input$ocupacoes_sel) == 0) {
      div(class = "mensagem-vazia",
          "Selecione uma ou mais profissões acima para visualizar a tabela.")
    } else {
      DTOutput("tabela_profissoes")
    }
  })
  
  output$tabela_profissoes <- renderDT({
    df <- dados_profissoes()
    req(nrow(df) > 0)
    
    # Substitui NAs por traço (profissão pode não existir em alguma unidade)
    df[is.na(df)] <- "—"
    
    # Identificadores das colunas
    colunas_todas <- names(df)
    colunas_val <- grep("_val$", colunas_todas, value = TRUE)
    colunas_visiveis <- setdiff(colunas_todas, colunas_val)
    
    # Índices (zero-based, padrão DataTables)
    idx_val <- match(colunas_val, colunas_todas) - 1L  # ocultas
    
    # Para cada coluna visível de unidade (Brasil, ACRE, ALAGOAS, ...),
    # cria mapping da coluna visível -> coluna _val correspondente.
    # A coluna "Profissão" (índice 0) usa ela mesma para ordenar (alfabético).
    column_defs <- list(
      # Esconde as colunas _val
      list(targets = idx_val, visible = FALSE, searchable = FALSE),
      # Larguras
      list(width = "280px", targets = 0, className = "dt-left"),
      list(width = "260px", targets = "_all", className = "dt-left")
    )
    
    # Para cada unidade visível (todas exceto a coluna Profissão),
    # vincula sua ordenação à coluna _val correspondente
    for (i in seq_along(colunas_visiveis)) {
      nome_col <- colunas_visiveis[i]
      if (nome_col == "Profissão") next
      
      idx_visivel <- i - 1L
      idx_ordenacao <- match(paste0(nome_col, "_val"), colunas_todas) - 1L
      
      column_defs <- c(column_defs, list(
        list(targets = idx_visivel, orderData = idx_ordenacao)
      ))
    }
    
    datatable(
      df,
      rownames = FALSE,
      filter = "top",
      escape = FALSE,
      options = list(
        paging = FALSE,
        scrollX = TRUE,
        scrollY = "calc(100vh - 320px)",
        scrollCollapse = TRUE,
        autoWidth = FALSE,
        dom = 'ft',
        ordering = TRUE,                          # Permite ordenação manual
        order = list(list(1, "desc")),            # Ordem inicial: por Brasil decrescente
        fixedColumns = list(leftColumns = 2),     # Fixa a coluna Profissão
        columnDefs = column_defs,
        language = list(
          search = "Buscar:",
          info = "Mostrando _START_ a _END_ de _TOTAL_ registros",
          infoEmpty = "Nenhum registro encontrado",
          infoFiltered = "(filtrado de _MAX_ registros)",
          zeroRecords = "Nenhum registro encontrado"
        )
      ),
      extensions = "FixedColumns"
    ) %>%
      formatStyle("Profissão", fontWeight = "bold", backgroundColor = "#f5f5f5") %>%
      formatStyle(
        "Brasil",
        fontWeight = "bold",
        backgroundColor = "#FBF6EE",
        borderRight = "2px solid #D4A574"
      )
  })
}

shinyApp(ui = ui, server = server)