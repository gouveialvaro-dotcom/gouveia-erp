-- Uma unidade geradora pode ter mais de um inversor.
--
-- No iSolarCloud cada inversor costuma ser uma planta própria (ps_id), e uma
-- mesma UC junta várias: a usina de Parnamirim da Gouveia Engenharia são 4
-- plantas ("Gouveia Eng Parnamirim - 01" a "- 04"), um SG110CX cada. O unique
-- em "unidadeConsumidoraId" (013) assumia uma planta por UC e barrava o
-- cadastro do segundo inversor.
--
-- A partir daqui: USINA = unidade geradora; cada linha de UsinaMonitorada é um
-- INVERSOR (uma planta do iSolarCloud) dentro dela. O psId continua único.

drop index if exists public."UsinaMonitorada_uc_key";
create index if not exists "UsinaMonitorada_uc_idx"
  on public."UsinaMonitorada" ("unidadeConsumidoraId");
