# Carrega pacote
library(tidyverse)

# Importa dados da Receita - (https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/estudos/imposto-de-renda/estudos-por-ano/grandes-numeros-do-IRPF-2008-a-2025)
bd <- readxl::read_xlsx(here::here("dados/dados_brutos/GN_IRPF_AC2024.xlsx"), sheet = "Tab16") %>% 
  janitor::row_to_names(1)

# Filtra os dados para retirar pessoas do exterior e informações faltantes
bd_filtrado <- bd %>% 
  filter(qtde_contribuintes != "x") %>% 
  filter(uf != "Exterior")

# Banco processado por UF's
bd_processado_uf <- bd_filtrado %>% 
  mutate(across(
    .cols = c(qtde_contribuintes:doacoes_efetuadas),
    .fns = ~as.numeric(.)
  )) %>% 
  mutate(media_total_rend = (rendimento_tributavel_total + rend_isentos_e_nao_tributaveis + rend_sujeitos_a_tribut_exclusiva) / qtde_contribuintes) %>% 
  group_by(uf, ocupacao_principal) %>% 
  summarise(media_rend = mean(media_total_rend),
            media_rend_mensal = media_rend / 12,
            qtde_contribuintes = sum(qtde_contribuintes))

# Banco processado nacional (apenas para análise inicial, se desejar)
bd_processado_total <- bd_filtrado %>% 
  mutate(across(
    .cols = c(qtde_contribuintes:doacoes_efetuadas),
    .fns = ~as.numeric(.)
  )) %>% 
  mutate(media_total_rend = (rendimento_tributavel_total + rend_isentos_e_nao_tributaveis + rend_sujeitos_a_tribut_exclusiva) / qtde_contribuintes) %>% 
  group_by(ocupacao_principal) %>% 
  summarise(media_rend = mean(media_total_rend),
            media_rend_mensal = media_rend / 12,
            qtde_contribuintes = sum(qtde_contribuintes))

# Exporta banco
writexl::write_xlsx(bd_processado_uf, here::here("dados/dados_processados/banco_processado_uf.xlsx"))
