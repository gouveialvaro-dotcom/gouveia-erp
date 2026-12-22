-- Segurança: novos modelos de checklist, a partir do arquivo "Itens de check
-- list.docx" (22/12/2026), com os itens e os motivos de não conformidade.
--
-- Fora daqui: Caminhão Munck, Cinto e talabarte e Retroescavadeira, que já
-- existem (022) e ficam como estão. Também saíram as linhas em branco do
-- formulário original e os itens que o arquivo marca como duplicados.
--
-- Aditivo e numa transação só: se der erro, nada fica gravado. Rodar uma vez,
-- depois da 026. Depois, tudo se edita em Segurança → Modelos (código,
-- periodicidade, itens e motivos).
begin;

-- Categorias novas (as que já existem ficam como estão).
insert into public."CategoriaChecklist" (nome)
select nome from (values ($q$Veículos$q$), ($q$Equipamentos e ferramentas$q$), ($q$Espaço confinado$q$), ($q$Içamento de cargas$q$), ($q$Alojamento$q$), ($q$Máquinas$q$)) v(nome)
where not exists (select 1 from public."CategoriaChecklist" c where lower(btrim(c.nome)) = lower(v.nome));

-- FOR.CL.GOU.016 — Veículos (23 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 'FOR.CL.GOU.016', $q$Veículos$q$, $q$Veículos$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Veículos$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fccdc382-a885-4b17-99fc-7686ef4bdaa5', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 1, null, $q$A validade da CNH do condutor e a categoria estão de acordo?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fccdc382-a885-4b17-99fc-7686ef4bdaa5', 1, $q$CNH com validade vencida.$q$),
  ('fccdc382-a885-4b17-99fc-7686ef4bdaa5', 2, $q$Categoria da CNH incompatível com o tipo/porte do veículo conduzido (ex.: categoria B para veículo que exige C ou D).$q$),
  ('fccdc382-a885-4b17-99fc-7686ef4bdaa5', 3, $q$Condutor sem porte/apresentação da CNH válida (física ou digital).$q$),
  ('fccdc382-a885-4b17-99fc-7686ef4bdaa5', 4, $q$CNH suspensa, cassada ou com bloqueio judicial/administrativo.$q$),
  ('fccdc382-a885-4b17-99fc-7686ef4bdaa5', 5, $q$Ausência da observação "Exerce Atividade Remunerada (EAR)" quando exigida pela política interna ou legislação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('90699006-180d-4c59-bd7e-4ab282a6a722', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 2, null, $q$A documentação do veículo (CRLV) está em dia?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('90699006-180d-4c59-bd7e-4ab282a6a722', 1, $q$CRLV referente ao exercício vigente não emitido ou indisponível.$q$),
  ('90699006-180d-4c59-bd7e-4ab282a6a722', 2, $q$Licenciamento anual vencido.$q$),
  ('90699006-180d-4c59-bd7e-4ab282a6a722', 3, $q$Restrição administrativa, judicial ou bloqueio que impeça a circulação regular do veículo.$q$),
  ('90699006-180d-4c59-bd7e-4ab282a6a722', 4, $q$Divergência entre os dados do CRLV e os dados reais do veículo (cor, chassi, placa ou categoria).$q$),
  ('90699006-180d-4c59-bd7e-4ab282a6a722', 5, $q$Ausência de regularização de alteração de característica exigida por lei.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('102709b3-827d-4e36-8b53-ed33511db9d5', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 3, null, $q$O veículo possui logotipo da empresa em local visível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('102709b3-827d-4e36-8b53-ed33511db9d5', 1, $q$Ausência total de identificação visual/logotipo da empresa no veículo.$q$),
  ('102709b3-827d-4e36-8b53-ed33511db9d5', 2, $q$Logotipo encoberto por lama, poeira excessiva, carga ou objetos.$q$),
  ('102709b3-827d-4e36-8b53-ed33511db9d5', 3, $q$Adesivo/logotipo descascado, rasgado ou desbotado a ponto de impedir a identificação.$q$),
  ('102709b3-827d-4e36-8b53-ed33511db9d5', 4, $q$Logotipo aplicado em local de baixa visibilidade ou fora do padrão estabelecido pela empresa.$q$),
  ('102709b3-827d-4e36-8b53-ed33511db9d5', 5, $q$Uso de veículo particular/locado sem a identificação temporária ou padrão exigida para o serviço.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9c50e0f4-3fda-4f22-807d-566910aae3d3', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 4, null, $q$A placa do veículo está legível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9c50e0f4-3fda-4f22-807d-566910aae3d3', 1, $q$Placa encoberta por lama, poeira, graxa ou detritos.$q$),
  ('9c50e0f4-3fda-4f22-807d-566910aae3d3', 2, $q$Caracteres (letras ou números) apagados, descascados ou danificados.$q$),
  ('9c50e0f4-3fda-4f22-807d-566910aae3d3', 3, $q$Placa amassada, dobrada ou inclinada dificultando a leitura visual ou por câmera.$q$),
  ('9c50e0f4-3fda-4f22-807d-566910aae3d3', 4, $q$Ausência de uma das placas (dianteira ou traseira) ou lacração/fixação irregular.$q$),
  ('9c50e0f4-3fda-4f22-807d-566910aae3d3', 5, $q$Placa fora do padrão regulamentar (ex.: placa antiga não regularizada quando exigido ou adulteração).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0a2194f7-8bd7-4138-9d74-9bcd7f97dd66', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 5, null, $q$A lataria do veículo está sem danos significativos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0a2194f7-8bd7-4138-9d74-9bcd7f97dd66', 1, $q$Amassados profundos ou deformações estruturais em portas, laterais, teto ou capô.$q$),
  ('0a2194f7-8bd7-4138-9d74-9bcd7f97dd66', 2, $q$Pontos de corrosão/ferrugem avançada ou perfurações na chapa.$q$),
  ('0a2194f7-8bd7-4138-9d74-9bcd7f97dd66', 3, $q$Riscos profundos que expõem a chapa metálica ou comprometem a integridade da carroceria.$q$),
  ('0a2194f7-8bd7-4138-9d74-9bcd7f97dd66', 4, $q$Peças da lataria soltas, desalinhadas ou com frestas irregulares.$q$),
  ('0a2194f7-8bd7-4138-9d74-9bcd7f97dd66', 5, $q$Danos decorrentes de colisão anterior sem reparo adequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('05fd1974-852c-4117-b359-e8912c02dedc', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 6, null, $q$Para-choques dianteiros e traseiros em bom estado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('05fd1974-852c-4117-b359-e8912c02dedc', 1, $q$Para-choque trincado, quebrado ou com partes faltando.$q$),
  ('05fd1974-852c-4117-b359-e8912c02dedc', 2, $q$Fixação frouxa, solta ou desalinhada em relação à carroceria.$q$),
  ('05fd1974-852c-4117-b359-e8912c02dedc', 3, $q$Pontas cortantes, saliências perigosas ou deformações que comprometam a segurança.$q$),
  ('05fd1974-852c-4117-b359-e8912c02dedc', 4, $q$Ausência do para-choque (dianteiro ou traseiro) ou componente improvisado fora do padrão.$q$),
  ('05fd1974-852c-4117-b359-e8912c02dedc', 5, $q$Danos severos por impacto que afetem a absorção de energia ou o alinhamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e7163c8f-d737-4b5d-95e1-07d5b09b8842', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 7, null, $q$As portas estão em perfeito estado de funcionamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e7163c8f-d737-4b5d-95e1-07d5b09b8842', 1, $q$Porta não trava adequadamente ou abre acidentalmente com o veículo em movimento.$q$),
  ('e7163c8f-d737-4b5d-95e1-07d5b09b8842', 2, $q$Dobradiças com folga excessiva, rangidos severos ou desalinhamento que dificulte o fechamento.$q$),
  ('e7163c8f-d737-4b5d-95e1-07d5b09b8842', 3, $q$Vedação/borracha rompida causando entrada de água, poeira ou ruído excessivo.$q$),
  ('e7163c8f-d737-4b5d-95e1-07d5b09b8842', 4, $q$Porta emperrada, travada ou exigindo força excessiva para abrir/fechar.$q$),
  ('e7163c8f-d737-4b5d-95e1-07d5b09b8842', 5, $q$Limitador de abertura danificado fazendo a porta bater com violência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1064aee7-94f9-49f3-950c-85bdb15bf81f', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 8, null, $q$Para-brisa, limpador e esguicho estão em bom estado de uso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1064aee7-94f9-49f3-950c-85bdb15bf81f', 1, $q$Para-brisa trincado, estilhaçado ou com lascas na área de visão do condutor.$q$),
  ('1064aee7-94f9-49f3-950c-85bdb15bf81f', 2, $q$Palhetas do limpador ressecadas, rasgadas ou falhando na limpeza do vidro.$q$),
  ('1064aee7-94f9-49f3-950c-85bdb15bf81f', 3, $q$Esguicho d'água entupido, desregulado ou sem pressão para atingir o para-brisa.$q$),
  ('1064aee7-94f9-49f3-950c-85bdb15bf81f', 4, $q$Reservatório do limpador vazio ou sem fluido adequado.$q$),
  ('1064aee7-94f9-49f3-950c-85bdb15bf81f', 5, $q$Motor do limpador inoperante ou com funcionamento intermitente irregular.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b90c86a0-e978-4a8d-a8e3-0b3da10e4b4d', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 9, null, $q$Espelhos retrovisores (interno e externo) livres de danos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b90c86a0-e978-4a8d-a8e3-0b3da10e4b4d', 1, $q$Espelho retrovisor externo ou interno trincado, quebrado ou faltando.$q$),
  ('b90c86a0-e978-4a8d-a8e3-0b3da10e4b4d', 2, $q$Carcaça externa danificada, solta ou sem fixação firme.$q$),
  ('b90c86a0-e978-4a8d-a8e3-0b3da10e4b4d', 3, $q$Regulagem (manual ou elétrica) inoperante ou com folga que faça o espelho perder o ajuste.$q$),
  ('b90c86a0-e978-4a8d-a8e3-0b3da10e4b4d', 4, $q$Imagem distorcida, embaçada ou com perda do espelhamento.$q$),
  ('b90c86a0-e978-4a8d-a8e3-0b3da10e4b4d', 5, $q$Ausência de campo de visão adequado por ajuste travado ou avaria.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1595b4a7-aac7-4e3b-8872-dfd94917fabb', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 10, null, $q$Os faróis, setas dianteiras e traseiras, luz de freio e marcha a ré estão funcionando?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1595b4a7-aac7-4e3b-8872-dfd94917fabb', 1, $q$Farol baixo ou alto queimado, com foco desregulado ou lente opaca/trincada.$q$),
  ('1595b4a7-aac7-4e3b-8872-dfd94917fabb', 2, $q$Seta (indicador de direção) dianteira ou traseira queimada ou piscando em velocidade irregular.$q$),
  ('1595b4a7-aac7-4e3b-8872-dfd94917fabb', 3, $q$Luz de freio inoperante ou com lâmpada queimada.$q$),
  ('1595b4a7-aac7-4e3b-8872-dfd94917fabb', 4, $q$Luz de marcha a ré não acende ao engatar a marcha.$q$),
  ('1595b4a7-aac7-4e3b-8872-dfd94917fabb', 5, $q$Lanterna de posição ou iluminação de placa queimada/inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5d24351f-b190-4ddf-95d0-55ed4a9ea464', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 11, null, $q$Luz interna, forração de portas, trincos, maçanetas e vidro de janelas em boas condições?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5d24351f-b190-4ddf-95d0-55ed4a9ea464', 1, $q$Luz interna de cortesia queimada ou chave seletora com mau contato.$q$),
  ('5d24351f-b190-4ddf-95d0-55ed4a9ea464', 2, $q$Forração de porta rasgada, solta, úmida ou mal fixada.$q$),
  ('5d24351f-b190-4ddf-95d0-55ed4a9ea464', 3, $q$Trinco ou travamento interno/externo com defeito ou falta de firmeza.$q$),
  ('5d24351f-b190-4ddf-95d0-55ed4a9ea464', 4, $q$Maçaneta interna ou externa quebrada, frouxa ou inoperante.$q$),
  ('5d24351f-b190-4ddf-95d0-55ed4a9ea464', 5, $q$Vidro de janela trincado, riscado comprometendo a visibilidade ou mecanismo (manual/elétrico) travado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('488ff814-7451-4f59-898b-171a0ad6e77f', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 12, null, $q$Possui assentos fixos com cinto de segurança para todos os ocupantes?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('488ff814-7451-4f59-898b-171a0ad6e77f', 1, $q$Assento solto, com trilho travado/danificado ou sem fixação firme ao assoalho.$q$),
  ('488ff814-7451-4f59-898b-171a0ad6e77f', 2, $q$Ausência de cinto de segurança em algum assento ocupado ou previsto para ocupantes.$q$),
  ('488ff814-7451-4f59-898b-171a0ad6e77f', 3, $q$Cinto de segurança desfiado, cortado, torcido ou com trava/fecho com mau funcionamento.$q$),
  ('488ff814-7451-4f59-898b-171a0ad6e77f', 4, $q$Retrator do cinto não recolhe adequadamente ou trava sem motivo durante uso normal.$q$),
  ('488ff814-7451-4f59-898b-171a0ad6e77f', 5, $q$Quantidade de cintos/assentos inferior ao número de ocupantes transportados.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('71ead04f-f0e3-477d-8625-d3a95c96dfd2', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 13, null, $q$A instrumentação do painel está em condições operacionais?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('71ead04f-f0e3-477d-8625-d3a95c96dfd2', 1, $q$Velocímetro, hodômetro ou marcador de combustível inoperantes ou com leitura imprecisa.$q$),
  ('71ead04f-f0e3-477d-8625-d3a95c96dfd2', 2, $q$Luzes de advertência críticas acesas indicando falha (ex.: óleo, bateria, temperatura, freio, airbag ou injeção).$q$),
  ('71ead04f-f0e3-477d-8625-d3a95c96dfd2', 3, $q$Iluminação do painel queimada ou inoperante, impedindo leitura noturna.$q$),
  ('71ead04f-f0e3-477d-8625-d3a95c96dfd2', 4, $q$Display/painel digital com falhas de segmento, apagado ou travado.$q$),
  ('71ead04f-f0e3-477d-8625-d3a95c96dfd2', 5, $q$Indicadores sonoros de alerta (quando aplicáveis) inoperantes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d646ef94-4aba-4072-bc61-ce9f06cc4392', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 14, null, $q$As instalações elétricas como baterias e suas proteções estão em bom estado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d646ef94-4aba-4072-bc61-ce9f06cc4392', 1, $q$Bornes da bateria oxidados, frouxos ou com zinabre excessivo.$q$),
  ('d646ef94-4aba-4072-bc61-ce9f06cc4392', 2, $q$Ausência de tampa/proteção isolante nos polos positivo/negativo da bateria.$q$),
  ('d646ef94-4aba-4072-bc61-ce9f06cc4392', 3, $q$Bateria estufada, vazando solução ou sem fixação firme (solta no suporte).$q$),
  ('d646ef94-4aba-4072-bc61-ce9f06cc4392', 4, $q$Fiação elétrica exposta, ressecada, emendada de forma inadequada ou sem conduíte/proteção.$q$),
  ('d646ef94-4aba-4072-bc61-ce9f06cc4392', 5, $q$Fusíveis expostos, adaptados ("gambiarras") ou com risco de curto-circuito.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ec04b029-b83c-4251-83bf-0a4c5a847efe', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 15, null, $q$A buzina está funcionando?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ec04b029-b83c-4251-83bf-0a4c5a847efe', 1, $q$Buzina totalmente inoperante ao ser acionada.$q$),
  ('ec04b029-b83c-4251-83bf-0a4c5a847efe', 2, $q$Som da buzina baixo, rouco, distorcido ou fora do padrão audível.$q$),
  ('ec04b029-b83c-4251-83bf-0a4c5a847efe', 3, $q$Acionamento no volante/alavanca com mau contato ou exigindo esforço excessivo.$q$),
  ('ec04b029-b83c-4251-83bf-0a4c5a847efe', 4, $q$Botão/acionamento da buzina quebrado ou solto.$q$),
  ('ec04b029-b83c-4251-83bf-0a4c5a847efe', 5, $q$Falha intermitente no circuito da buzina.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8fcabebe-1da5-4a3a-84a0-80d47956b531', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 16, null, $q$As rodas possuem todos os parafusos, e os pneus estão bons, isentos de desgastes?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8fcabebe-1da5-4a3a-84a0-80d47956b531', 1, $q$Ausência de um ou mais parafusos/porcas de roda ou aperto inadequado/frouxo.$q$),
  ('8fcabebe-1da5-4a3a-84a0-80d47956b531', 2, $q$Pneu com desgaste além do limite legal (TWI atingido ou banda de rodagem lisa/"careca").$q$),
  ('8fcabebe-1da5-4a3a-84a0-80d47956b531', 3, $q$Pneu com bolhas, cortes profundos, rasgos ou arame/lona expostos.$q$),
  ('8fcabebe-1da5-4a3a-84a0-80d47956b531', 4, $q$Desgaste irregular acentuado (ex.: desgaste apenas nas bordas ou no centro por desalinhamento/calibragem).$q$),
  ('8fcabebe-1da5-4a3a-84a0-80d47956b531', 5, $q$Roda amassada, trincada ou com deformação que comprometa a vedação/segurança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('eddbf576-b8b8-443e-a883-f3ec2ead7983', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 17, null, $q$Sistema de freio, direção e suspensão funcionando?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('eddbf576-b8b8-443e-a883-f3ec2ead7983', 1, $q$Pedal de freio baixo, "borrachudo", vibrando excessivamente ou veículo puxando para um lado ao frear.$q$),
  ('eddbf576-b8b8-443e-a883-f3ec2ead7983', 2, $q$Folga excessiva na direção, direção pesada/dura (falha de assistência) ou desalinhamento severo.$q$),
  ('eddbf576-b8b8-443e-a883-f3ec2ead7983', 3, $q$Barulhos metálicos, estalos ou batidas secas na suspensão ao passar por irregularidades.$q$),
  ('eddbf576-b8b8-443e-a883-f3ec2ead7983', 4, $q$Amortecedores vazando óleo ou veículo quicando/balançando excessivamente.$q$),
  ('eddbf576-b8b8-443e-a883-f3ec2ead7983', 5, $q$Buchas, pivôs, terminais ou molas da suspensão danificados, estourados ou com folga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c5c715c7-2449-4821-aea7-bb2ea3766985', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 18, null, $q$O freio de estacionamento (freio de mão) encontra-se acionado quando estacionado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c5c715c7-2449-4821-aea7-bb2ea3766985', 1, $q$Veículo estacionado sem o freio de estacionamento acionado.$q$),
  ('c5c715c7-2449-4821-aea7-bb2ea3766985', 2, $q$Alavanca/pedal do freio de estacionamento com curso excessivo ou sem eficiência para segurar o veículo.$q$),
  ('c5c715c7-2449-4821-aea7-bb2ea3766985', 3, $q$Cabo ou mecanismo do freio de estacionamento solto, emperrado ou inoperante.$q$),
  ('c5c715c7-2449-4821-aea7-bb2ea3766985', 4, $q$Botão de travamento da alavanca com defeito, não mantendo o freio aplicado.$q$),
  ('c5c715c7-2449-4821-aea7-bb2ea3766985', 5, $q$Veículo se movimentando mesmo com o freio de estacionamento puxado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1b23a60e-0067-4f64-bcd9-7f26ad580e96', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 19, null, $q$O motor está em boas condições (sem vazamento de óleo ou combustível)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1b23a60e-0067-4f64-bcd9-7f26ad580e96', 1, $q$Vazamento visível de óleo do motor no bloco, cárter, juntas ou sob o veículo.$q$),
  ('1b23a60e-0067-4f64-bcd9-7f26ad580e96', 2, $q$Vazamento ou odor forte de combustível em mangueiras, conexões, bicos ou bomba.$q$),
  ('1b23a60e-0067-4f64-bcd9-7f26ad580e96', 3, $q$Ruídos mecânicos anormais severos no motor (batidas, raspagens metálicas excessivas).$q$),
  ('1b23a60e-0067-4f64-bcd9-7f26ad580e96', 4, $q$Fumaça anormal (ex.: fumaça azulada por queima de óleo, preta excessiva ou branca contínua).$q$),
  ('1b23a60e-0067-4f64-bcd9-7f26ad580e96', 5, $q$Mangueiras do sistema de arrefecimento/admissão ressecadas, estufadas ou vazando.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3b7fe60f-f4d7-462b-ae0a-25dc27b44cb6', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 20, null, $q$Há tacógrafo?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3b7fe60f-f4d7-462b-ae0a-25dc27b44cb6', 1, $q$Ausência de tacógrafo quando obrigatório para o veículo/operação.$q$),
  ('3b7fe60f-f4d7-462b-ae0a-25dc27b44cb6', 2, $q$Disco ou fita/bobina do tacógrafo ausente, rasgado, ilegível ou fora da validade/padrão.$q$),
  ('3b7fe60f-f4d7-462b-ae0a-25dc27b44cb6', 3, $q$Tacógrafo inoperante, travado ou sem registro contínuo.$q$),
  ('3b7fe60f-f4d7-462b-ae0a-25dc27b44cb6', 4, $q$Lacre do tacógrafo rompido, violado ou ausente.$q$),
  ('3b7fe60f-f4d7-462b-ae0a-25dc27b44cb6', 5, $q$Certificado de aferição/verificação do tacógrafo vencido ou irregular.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3afcdb35-ee0d-4533-9f11-44b21bffeb07', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 21, null, $q$Há rastreamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3afcdb35-ee0d-4533-9f11-44b21bffeb07', 1, $q$Ausência de dispositivo de rastreamento quando exigido pela empresa/operação.$q$),
  ('3afcdb35-ee0d-4533-9f11-44b21bffeb07', 2, $q$Rastreador sem comunicação/offline na central de monitoramento.$q$),
  ('3afcdb35-ee0d-4533-9f11-44b21bffeb07', 3, $q$Antena ou chicote do rastreador desconectado, danificado ou violado.$q$),
  ('3afcdb35-ee0d-4533-9f11-44b21bffeb07', 4, $q$Bateria de backup/reserva do rastreador descarregada ou com falha.$q$),
  ('3afcdb35-ee0d-4533-9f11-44b21bffeb07', 5, $q$Falha no envio de posição/telemetria impedindo o acompanhamento da rota.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4aae5858-3fd9-4c19-8491-515d4d907efc', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 22, null, $q$Os níveis de óleo do motor e água do radiador estão adequados?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4aae5858-3fd9-4c19-8491-515d4d907efc', 1, $q$Nível de óleo do motor abaixo do mínimo na vareta de medição.$q$),
  ('4aae5858-3fd9-4c19-8491-515d4d907efc', 2, $q$Nível de água/líquido de arrefecimento no reservatório de expansão ou radiador abaixo do mínimo.$q$),
  ('4aae5858-3fd9-4c19-8491-515d4d907efc', 3, $q$Uso de água pura no lugar de aditivo/fluido de arrefecimento quando exigido (ou líquido contaminado/enferrujado).$q$),
  ('4aae5858-3fd9-4c19-8491-515d4d907efc', 4, $q$Óleo do motor com aspecto muito degradado/contaminado (ex.: aspecto leitoso por água ou borra excessiva).$q$),
  ('4aae5858-3fd9-4c19-8491-515d4d907efc', 5, $q$Tampa do reservatório do radiador ou do óleo mal vedada, trincada ou ausente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7eefd300-837f-4d1c-8c62-9283f40a66f9', 'dcd3c2da-ce2a-4370-8875-0a95dc9ab1ca', 23, null, $q$Tem-se triângulo, chave de roda, estepe e macaco hidráulico?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7eefd300-837f-4d1c-8c62-9283f40a66f9', 1, $q$Ausência de qualquer um dos itens obrigatórios/exigidos: triângulo de sinalização, chave de roda, estepe ou macaco.$q$),
  ('7eefd300-837f-4d1c-8c62-9283f40a66f9', 2, $q$Estepe murcho, furado, careca ou em mau estado de conservação.$q$),
  ('7eefd300-837f-4d1c-8c62-9283f40a66f9', 3, $q$Macaco com vazamento, rosca/engrenagem espanada ou sem capacidade adequada para o veículo.$q$),
  ('7eefd300-837f-4d1c-8c62-9283f40a66f9', 4, $q$Triângulo quebrado, sem base de apoio ou sem faixa refletiva em bom estado.$q$),
  ('7eefd300-837f-4d1c-8c62-9283f40a66f9', 5, $q$Chave de roda espanada, empenada ou incompatível com as porcas/parafusos das rodas do veículo.$q$);

-- FOR.CL.GOU.017 — Gerador (15 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('e3711b3e-a78c-4c84-b451-d42748dc57cb', 'FOR.CL.GOU.017', $q$Gerador$q$, $q$Equipamentos e ferramentas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Equipamentos e ferramentas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fce22e47-9707-4559-8a3a-54ce366d8355', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 1, null, $q$Está em boas condições de uso, com a carcaça livre de avarias e danos, não apresentando ruídos ou vibrações anormais quando em funcionamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fce22e47-9707-4559-8a3a-54ce366d8355', 1, $q$Carcaça ou carenagem acústica com amassados profundos, trincas, perfurações ou corrosão severa.$q$),
  ('fce22e47-9707-4559-8a3a-54ce366d8355', 2, $q$Portas ou tampas de acesso da carenagem soltas, desalinhadas, sem fecho seguro ou sem vedação.$q$),
  ('fce22e47-9707-4559-8a3a-54ce366d8355', 3, $q$Ruídos mecânicos anormais, batidas metálicas, raspagens ou assobios durante o funcionamento.$q$),
  ('fce22e47-9707-4559-8a3a-54ce366d8355', 4, $q$Vibração excessiva na estrutura ou nos coxins/amortecedores de apoio.$q$),
  ('fce22e47-9707-4559-8a3a-54ce366d8355', 5, $q$Grade de ventilação ou proteção de partes quentes/móveis danificada, solta ou ausente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('464cd1a8-3d63-4bb4-b474-ec7b7d0beb95', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 2, null, $q$Os instrumentos como manômetros, amperímetros, horímetro, nível de combustível, etc. estão em bom estado de conservação?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('464cd1a8-3d63-4bb4-b474-ec7b7d0beb95', 1, $q$Manómetro (pressão de óleo/ar/combustível), amperímetro, voltímetro, frequencímetro ou horímetro inoperantes.$q$),
  ('464cd1a8-3d63-4bb4-b474-ec7b7d0beb95', 2, $q$Vidro/visor do instrumento trincado, partido, embaçado ou ilegível.$q$),
  ('464cd1a8-3d63-4bb4-b474-ec7b7d0beb95', 3, $q$Indicador de nível de combustível avariado, travado ou apresentando leitura inconsistente/imprecisa.$q$),
  ('464cd1a8-3d63-4bb4-b474-ec7b7d0beb95', 4, $q$Falta de iluminação no painel ou falha no controlador digital/display do grupo gerador.$q$),
  ('464cd1a8-3d63-4bb4-b474-ec7b7d0beb95', 5, $q$Sensor ou fiação de leitura do instrumento solta, danificada ou com mau contato.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('685f522d-be6e-4190-b640-2cb7eca59ea9', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 3, null, $q$A bateria está em bom estado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('685f522d-be6e-4190-b640-2cb7eca59ea9', 1, $q$Bornes ou terminais da bateria oxidados, com zinabre excessivo ou frouxos.$q$),
  ('685f522d-be6e-4190-b640-2cb7eca59ea9', 2, $q$Bateria estufada, trincada, com vazamento de solução ácida ou sem fixação firme na base.$q$),
  ('685f522d-be6e-4190-b640-2cb7eca59ea9', 3, $q$Ausência de proteção isolante nos polos (especialmente no polo positivo) ou tampa de proteção em falta.$q$),
  ('685f522d-be6e-4190-b640-2cb7eca59ea9', 4, $q$Carga insuficiente ou incapacidade de manter tensão adequada para a partida do gerador.$q$),
  ('685f522d-be6e-4190-b640-2cb7eca59ea9', 5, $q$Cabos da bateria ressecados, rachados ou com isolamento comprometido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1968b967-4108-4045-83c7-1803bb1320dd', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 4, null, $q$A carcaça está aterrada adequadamente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1968b967-4108-4045-83c7-1803bb1320dd', 1, $q$Ausência de ligação de aterramento na carcaça/estrutura metálica do gerador.$q$),
  ('1968b967-4108-4045-83c7-1803bb1320dd', 2, $q$Condutor de aterramento partido, desconectado, solto ou com oxidação severa no terminal.$q$),
  ('1968b967-4108-4045-83c7-1803bb1320dd', 3, $q$Bitola/secção do cabo de aterramento insuficiente ou fora do especificado no projeto/norma.$q$),
  ('1968b967-4108-4045-83c7-1803bb1320dd', 4, $q$Ausência de malha/haste de aterramento funcional ou valor de resistência de aterramento acima do admissível.$q$),
  ('1968b967-4108-4045-83c7-1803bb1320dd', 5, $q$Ligação de aterramento improvisada ou sem identificação adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('91e59087-55c4-4fe3-bc64-2b951129cbd8', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 5, null, $q$As chaves ou dispositivos de liga e desliga estão em boas condições?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('91e59087-55c4-4fe3-bc64-2b951129cbd8', 1, $q$Chave seletora, botão ou comando de liga/desliga travado, com mau contato ou inoperante.$q$),
  ('91e59087-55c4-4fe3-bc64-2b951129cbd8', 2, $q$Invólucro/carcaça do comando trincado, solto ou com grau de proteção comprometido (ex.: exposto à chuva/poeira).$q$),
  ('91e59087-55c4-4fe3-bc64-2b951129cbd8', 3, $q$Identificação das posições ("Liga/Desliga", "Manual/Automático", "0/1") apagada ou ausente.$q$),
  ('91e59087-55c4-4fe3-bc64-2b951129cbd8', 4, $q$Falha no acionamento elétrico ou mecânico que impeça a partida ou o desligamento seguro do equipamento.$q$),
  ('91e59087-55c4-4fe3-bc64-2b951129cbd8', 5, $q$Aquecimento anormal ou odor de queimado no dispositivo de acionamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6f99912c-fe97-4b3c-a012-275b75462878', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 6, null, $q$Há dispositivo de proteção por sobrecorrente (disjuntor)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6f99912c-fe97-4b3c-a012-275b75462878', 1, $q$Ausência de disjuntor ou dispositivo de proteção por sobrecorrente no circuito de saída do gerador.$q$),
  ('6f99912c-fe97-4b3c-a012-275b75462878', 2, $q$Disjuntor com capacidade nominal incompatível com a potência/corrente do gerador ou do circuito.$q$),
  ('6f99912c-fe97-4b3c-a012-275b75462878', 3, $q$Disjuntor com carcaça trincada, alavanca quebrada, travada ou sem atuação adequada (teste de disparo).$q$),
  ('6f99912c-fe97-4b3c-a012-275b75462878', 4, $q$Aquecimento excessivo, sinais de arco elétrico/queima ou terminais frouxos no disjuntor.$q$),
  ('6f99912c-fe97-4b3c-a012-275b75462878', 5, $q$Disjuntor instalado sem caixa de proteção/quadro adequado ou sem identificação do circuito.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cdf219aa-9ed8-4b43-8e28-169ffc76b01c', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 7, null, $q$Possui botoeira ou outro dispositivo de parada de emergência?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cdf219aa-9ed8-4b43-8e28-169ffc76b01c', 1, $q$Ausência de botoeira ou dispositivo de parada de emergência acessível.$q$),
  ('cdf219aa-9ed8-4b43-8e28-169ffc76b01c', 2, $q$Botão de emergência emperrado, quebrado, sem retenção ou inoperante ao ser pressionado.$q$),
  ('cdf219aa-9ed8-4b43-8e28-169ffc76b01c', 3, $q$Falta de sinalização/identificação visual clara (cor/etiqueta padrão de emergência) no dispositivo.$q$),
  ('cdf219aa-9ed8-4b43-8e28-169ffc76b01c', 4, $q$Circuito de parada de emergência com mau contato, cabo interrompido ou não cortando o funcionamento como previsto.$q$),
  ('cdf219aa-9ed8-4b43-8e28-169ffc76b01c', 5, $q$Dispositivo obstruído por materiais, ferramentas ou posicionado em local de difícil acesso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b72e951c-3920-48ac-8a78-5dbb965902dd', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 8, null, $q$As conexões, terminais, tomadas e plugues estão em boas condições de uso, devidamente fixadas e não apresentando nenhum tipo de problema?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b72e951c-3920-48ac-8a78-5dbb965902dd', 1, $q$Terminais ou conexões elétricas frouxos, oxidados, superaquecidos ou com sinais de derretimento/carbonização.$q$),
  ('b72e951c-3920-48ac-8a78-5dbb965902dd', 2, $q$Tomadas ou plugues com pinos empenados, partidos, folgados ou carcaça rachada/quebrada.$q$),
  ('b72e951c-3920-48ac-8a78-5dbb965902dd', 3, $q$Ausência de prensa-cabos, alívio de tração ou fixação firme nas conexões.$q$),
  ('b72e951c-3920-48ac-8a78-5dbb965902dd', 4, $q$Tomadas/plugues sem tampa de proteção ou incompatíveis com a tensão/corrente/grau de proteção exigido.$q$),
  ('b72e951c-3920-48ac-8a78-5dbb965902dd', 5, $q$Condutores expostos ou mal encaixados nos bornes/conectores.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3fc4b93d-197a-445f-9878-cfc10f99244a', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 9, null, $q$Os cabos utilizados estão em perfeito estado e são contínuos, sem danos na proteção ou emendas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3fc4b93d-197a-445f-9878-cfc10f99244a', 1, $q$Presença de emendas irregulares, fita isolante solta ou emendas não previstas/fora do padrão.$q$),
  ('3fc4b93d-197a-445f-9878-cfc10f99244a', 2, $q$Capa/isolação externa do cabo cortada, rasgada, ressecada, trincada ou com condutores internos expostos.$q$),
  ('3fc4b93d-197a-445f-9878-cfc10f99244a', 3, $q$Cabos não contínuos ou com comprimento insuficiente exigindo adaptação/junção provisória.$q$),
  ('3fc4b93d-197a-445f-9878-cfc10f99244a', 4, $q$Cabos estendidos no solo sem proteção mecânica, sujeitos a esmagamento por veículos/equipamentos ou atropelamento.$q$),
  ('3fc4b93d-197a-445f-9878-cfc10f99244a', 5, $q$Cabos passando sobre superfícies cortantes, quentes ou em contato com óleo/combustível sem proteção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('078af5ee-799e-4b56-ac7d-253023dc7872', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 10, null, $q$As mangueiras de interligação entre o tanque de combustível e a bomba de injeção do motor primário do grupo gerador são adequadas, em boas condições e sem vazamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('078af5ee-799e-4b56-ac7d-253023dc7872', 1, $q$Vazamento ou transpiração de combustível (diesel) nas mangueiras, conexões ou abraçadeiras.$q$),
  ('078af5ee-799e-4b56-ac7d-253023dc7872', 2, $q$Mangueiras ressecadas, rachadas, estufadas, amolecidas ou com fissuras visíveis.$q$),
  ('078af5ee-799e-4b56-ac7d-253023dc7872', 3, $q$Mangueira inadequada para combustível/pressão (ex.: mangueira de uso geral não compatível com diesel).$q$),
  ('078af5ee-799e-4b56-ac7d-253023dc7872', 4, $q$Abraçadeiras frouxas, corroídas, inadequadas ou ausentes nas extremidades.$q$),
  ('078af5ee-799e-4b56-ac7d-253023dc7872', 5, $q$Mangueira em atrito com partes móveis/cortantes ou próxima a fontes de calor sem proteção térmica.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('51c7bbc8-9a2f-465d-afa5-5de2f0990ba6', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 11, null, $q$O motor está sem sinais de vazamento de óleo ou derivados?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('51c7bbc8-9a2f-465d-afa5-5de2f0990ba6', 1, $q$Vazamento ou escorrimento visível de óleo lubrificante no bloco, cárter, juntas, filtro ou retentores.$q$),
  ('51c7bbc8-9a2f-465d-afa5-5de2f0990ba6', 2, $q$Vazamento de óleo diesel, óleo hidráulico ou fluido de arrefecimento no motor ou na base.$q$),
  ('51c7bbc8-9a2f-465d-afa5-5de2f0990ba6', 3, $q$Manchas recentes de óleo/combustível no piso ou na bacia sob o motor.$q$),
  ('51c7bbc8-9a2f-465d-afa5-5de2f0990ba6', 4, $q$Tampão de dreno, vareta de medição ou tampa de abastecimento de óleo frouxos, danificados ou sem vedação.$q$),
  ('51c7bbc8-9a2f-465d-afa5-5de2f0990ba6', 5, $q$Mangueiras ou conexões associadas ao lubrificante/combustível com umidade ou gotejamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c5b28fa4-8015-422f-a918-6639eb08283b', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 12, null, $q$O equipamento possui bacia de contenção que atenda a demanda de todo óleo em caso de vazamento (bacia externa ou interna)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c5b28fa4-8015-422f-a918-6639eb08283b', 1, $q$Ausência de bacia de contenção (interna ou externa) sob o gerador/tanque.$q$),
  ('c5b28fa4-8015-422f-a918-6639eb08283b', 2, $q$Capacidade volumétrica da bacia insuficiente para reter o volume total de óleo/líquidos em caso de vazamento/rompimento.$q$),
  ('c5b28fa4-8015-422f-a918-6639eb08283b', 3, $q$Bacia trincada, furada, corroída ou com dreno aberto/sem vedação estanque.$q$),
  ('c5b28fa4-8015-422f-a918-6639eb08283b', 4, $q$Acúmulo de água da chuva, resíduos, detritos ou óleo na bacia reduzindo sua capacidade útil.$q$),
  ('c5b28fa4-8015-422f-a918-6639eb08283b', 5, $q$Bacia danificada ou desalinhada permitindo extravasamento para o solo/área externa.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('52afdf29-0680-4e2e-b1a9-c9bb59bfe192', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 13, null, $q$Possui kit de mitigação para caso de emergências ambientais?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('52afdf29-0680-4e2e-b1a9-c9bb59bfe192', 1, $q$Ausência de kit de mitigação ambiental no local ou próximo ao grupo gerador.$q$),
  ('52afdf29-0680-4e2e-b1a9-c9bb59bfe192', 2, $q$Falta de insumos essenciais no kit (ex.: mantas/barreiras absorventes, turfa/serragem/absorvente, sacos de descarte, EPIs adequados).$q$),
  ('52afdf29-0680-4e2e-b1a9-c9bb59bfe192', 3, $q$Materiais absorventes vencidos, saturados, molhados ou degradados, perdendo eficiência.$q$),
  ('52afdf29-0680-4e2e-b1a9-c9bb59bfe192', 4, $q$Recipiente/bolsa/caixa do kit danificada, sem identificação ou em local de difícil acesso/obstruído.$q$),
  ('52afdf29-0680-4e2e-b1a9-c9bb59bfe192', 5, $q$Kit incompleto em relação ao volume de óleo/combustível armazenado no gerador.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('76cbf990-35ca-44b8-87c2-3714ff00d7a3', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 14, null, $q$Foi realizado teste de controle de emissão de gases poluentes na atmosfera?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('76cbf990-35ca-44b8-87c2-3714ff00d7a3', 1, $q$Ausência de teste/medição de emissão de gases poluentes realizado ou registrado.$q$),
  ('76cbf990-35ca-44b8-87c2-3714ff00d7a3', 2, $q$Teste de emissão vencido ou fora da periodicidade exigida pela legislação ambiental, norma ou procedimento interno.$q$),
  ('76cbf990-35ca-44b8-87c2-3714ff00d7a3', 3, $q$Resultados do teste acima dos limites permitidos ou reprovados.$q$),
  ('76cbf990-35ca-44b8-87c2-3714ff00d7a3', 4, $q$Falta de laudo, relatório ou comprovante válido da medição de emissões.$q$),
  ('76cbf990-35ca-44b8-87c2-3714ff00d7a3', 5, $q$Evidência visual de emissão excessiva de fumaça/poluentes sem avaliação/acompanhamento registrado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0237224d-530a-433b-bc78-9e18e53da4c9', 'e3711b3e-a78c-4c84-b451-d42748dc57cb', 15, null, $q$Existe extintor ou sistema de combate a incêndio próximo, adequado e em condições de uso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0237224d-530a-433b-bc78-9e18e53da4c9', 1, $q$Ausência de extintor ou sistema de combate a incêndio próximo ao gerador.$q$),
  ('0237224d-530a-433b-bc78-9e18e53da4c9', 2, $q$Extintor inadequado para a classe de incêndio aplicável (ex.: líquidos inflamáveis/combustíveis e equipamentos elétricos energizados).$q$),
  ('0237224d-530a-433b-bc78-9e18e53da4c9', 3, $q$Carga ou inspeção/manutenção do extintor com prazo de validade vencido ou manômetro fora da faixa adequada.$q$),
  ('0237224d-530a-433b-bc78-9e18e53da4c9', 4, $q$Lacre violado/ausente, mangueira/difusor danificado ou extintor sem suporte/sinalização/acesso livre.$q$),
  ('0237224d-530a-433b-bc78-9e18e53da4c9', 5, $q$Sistema fixo/automático de combate a incêndio (quando existente) inoperante, bloqueado ou sem manutenção em dia.$q$);

-- FOR.CL.GOU.018 — Espaço confinado (26 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 'FOR.CL.GOU.018', $q$Espaço confinado$q$, $q$Espaço confinado$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Espaço confinado$q$)), 'eventual', false, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('abc88dfd-e6b1-4297-9d2d-e28ad9cc75b0', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 1, null, $q$Trava-quedas (unidade(s))$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('abc88dfd-e6b1-4297-9d2d-e28ad9cc75b0', 1, $q$Trava-quedas ausente ou em quantidade inferior ao exigido para a atividade/trabalhadores.$q$),
  ('abc88dfd-e6b1-4297-9d2d-e28ad9cc75b0', 2, $q$Trava-quedas com cabo, fita ou corpo danificado, trincado, deformado ou com corrosão severa.$q$),
  ('abc88dfd-e6b1-4297-9d2d-e28ad9cc75b0', 3, $q$Mecanismo de travamento falhando, emperrado ou sem bloqueio rápido no teste de atuação.$q$),
  ('abc88dfd-e6b1-4297-9d2d-e28ad9cc75b0', 4, $q$Mosquetão/conector com trava defeituosa, mola fraca, empenado ou sem fecho automático seguro.$q$),
  ('abc88dfd-e6b1-4297-9d2d-e28ad9cc75b0', 5, $q$Falta de inspeção periódica, etiqueta de identificação ilegível ou indício de queda/sobrecarga anterior.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a0560891-79ce-4bd6-830f-a34bc9abdc15', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 2, null, $q$Cinto de segurança (unidade(s))$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a0560891-79ce-4bd6-830f-a34bc9abdc15', 1, $q$Cinto de segurança (tipo paraquedista/abdominal conforme aplicação) ausente ou em quantidade insuficiente.$q$),
  ('a0560891-79ce-4bd6-830f-a34bc9abdc15', 2, $q$Fitas cortadas, desfiadas, queimadas, contaminadas por produtos químicos ou com costuras rompidas.$q$),
  ('a0560891-79ce-4bd6-830f-a34bc9abdc15', 3, $q$Fivelas, argolas em "D" ou reguladores trincados, enferrujados, empenados ou com folga excessiva.$q$),
  ('a0560891-79ce-4bd6-830f-a34bc9abdc15', 4, $q$Tamanho/ajuste inadequado ao trabalhador ou utilização sem o devido ajuste nas pernas, peito e ombros.$q$),
  ('a0560891-79ce-4bd6-830f-a34bc9abdc15', 5, $q$Falta de registo de inspeção, identificação ilegível ou indício de retenção de queda anterior.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c897cb8e-bd75-4ada-957c-3a38364a64b1', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 3, null, $q$Talabarte Y (unidade(s))$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c897cb8e-bd75-4ada-957c-3a38364a64b1', 1, $q$Talabarte duplo em "Y" ausente ou em número insuficiente para os executantes.$q$),
  ('c897cb8e-bd75-4ada-957c-3a38364a64b1', 2, $q$Corda, fita ou absorvedor de energia rasgados, desfiados, ressecados, com costuras comprometidas ou acionados.$q$),
  ('c897cb8e-bd75-4ada-957c-3a38364a64b1', 3, $q$Conectores/ganchos com trava danificada, emperrada, trincada ou abertura fora do padrão.$q$),
  ('c897cb8e-bd75-4ada-957c-3a38364a64b1', 4, $q$Utilização de talabarte incompatível com a altura livre disponível ou com o ponto de ancoragem.$q$),
  ('c897cb8e-bd75-4ada-957c-3a38364a64b1', 5, $q$Ausência de identificação, inspeção válida ou armazenamento inadequado junto a solventes/cortantes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('02105ca4-ca08-4c51-84de-26169e6e2811', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 4, null, $q$Lanterna para capacete (unidade(s))$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('02105ca4-ca08-4c51-84de-26169e6e2811', 1, $q$Lanterna para capacete ausente ou em quantidade inferior à necessária.$q$),
  ('02105ca4-ca08-4c51-84de-26169e6e2811', 2, $q$Lanterna inoperante, com pilha/bateria descarregada ou iluminação insuficiente para o interior do espaço confinado.$q$),
  ('02105ca4-ca08-4c51-84de-26169e6e2811', 3, $q$Suporte/fixação no capacete quebrado, frouxo ou improvisado (ex.: fita adesiva fora do padrão).$q$),
  ('02105ca4-ca08-4c51-84de-26169e6e2811', 4, $q$Lente trincada, opaca, suja ou carcaça danificada sem vedação adequada.$q$),
  ('02105ca4-ca08-4c51-84de-26169e6e2811', 5, $q$Falta de certificação/adequação ao ambiente quando exigida classificação de segurança/área.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('55853d14-51e6-4225-a3db-209c1c37873e', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 5, null, $q$03 pares de luva látex$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('55853d14-51e6-4225-a3db-209c1c37873e', 1, $q$Quantidade inferior a 3 pares disponíveis ou luvas ausentes no kit/frente de serviço.$q$),
  ('55853d14-51e6-4225-a3db-209c1c37873e', 2, $q$Luvas rasgadas, furadas, perfuradas ou com microfuros que comprometam a barreira de proteção.$q$),
  ('55853d14-51e6-4225-a3db-209c1c37873e', 3, $q$Látex ressecado, quebradiço, pegajoso ou degradado por má conservação/exposição ao sol ou calor.$q$),
  ('55853d14-51e6-4225-a3db-209c1c37873e', 4, $q$Luvas sujas, contaminadas internamente ou reutilizadas sem condições higiénicas/seguras.$q$),
  ('55853d14-51e6-4225-a3db-209c1c37873e', 5, $q$Numeração/tamanho inadequado para os trabalhadores ou incompatibilidade com o risco/produto manuseado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5ca496f2-a173-4873-b255-0d480133c4cb', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 6, null, $q$01 unidade de Refletor$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5ca496f2-a173-4873-b255-0d480133c4cb', 1, $q$Refletor ausente no local ou na relação de equipamentos disponíveis.$q$),
  ('5ca496f2-a173-4873-b255-0d480133c4cb', 2, $q$Lâmpada/LED queimado, piscando ou com luminosidade insuficiente para iluminar a área/acesso.$q$),
  ('5ca496f2-a173-4873-b255-0d480133c4cb', 3, $q$Carcaça, vidro ou grade de proteção trincados, quebrados ou com fixação instável/frouxa.$q$),
  ('5ca496f2-a173-4873-b255-0d480133c4cb', 4, $q$Cabo de alimentação, plugue ou interruptor danificado, exposto ou com mau contato.$q$),
  ('5ca496f2-a173-4873-b255-0d480133c4cb', 5, $q$Posicionamento inadequado causando ofuscamento ou sem proteção contra queda/umidade/choque.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('43ee4391-e9fc-413a-8b4f-09a24153cf77', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 7, null, $q$01 unidade Tambor de 200 litros$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('43ee4391-e9fc-413a-8b4f-09a24153cf77', 1, $q$Tambor de 200 litros ausente quando previsto para armazenamento/resíduos/água/insumos.$q$),
  ('43ee4391-e9fc-413a-8b4f-09a24153cf77', 2, $q$Tambor amassado severamente, furado, trincado ou com corrosão que comprometa a estanqueidade.$q$),
  ('43ee4391-e9fc-413a-8b4f-09a24153cf77', 3, $q$Presença de resíduos químicos, óleos ou substâncias incompatíveis não identificadas no interior/exterior.$q$),
  ('43ee4391-e9fc-413a-8b4f-09a24153cf77', 4, $q$Tampa, anel de vedação ou fecho ausentes, danificados ou permitindo vazamento/derramamento.$q$),
  ('43ee4391-e9fc-413a-8b4f-09a24153cf77', 5, $q$Falta de rotulagem/identificação do conteúdo ou posicionamento instável/sem contenção quando exigido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ebee5a69-97b5-458a-bd03-98fb906c3917', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 8, null, $q$02 unidades Balde Plástico Preto$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ebee5a69-97b5-458a-bd03-98fb906c3917', 1, $q$Quantidade menor que 2 unidades ou baldes pretos ausentes no local.$q$),
  ('ebee5a69-97b5-458a-bd03-98fb906c3917', 2, $q$Balde rachado, trincado, furado ou com alça quebrada/solta.$q$),
  ('ebee5a69-97b5-458a-bd03-98fb906c3917', 3, $q$Plástico ressecado, quebradiço ou deformado pelo sol/calor/uso anterior.$q$),
  ('ebee5a69-97b5-458a-bd03-98fb906c3917', 4, $q$Baldes contaminados com resíduos perigosos ou sem limpeza adequada para o uso previsto.$q$),
  ('ebee5a69-97b5-458a-bd03-98fb906c3917', 5, $q$Falta de identificação ou uso indevido fora da finalidade prevista no procedimento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('607983e6-76a8-4598-8ac8-6e500688ca04', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 9, null, $q$01 unidade Bomba de água com mangueira$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('607983e6-76a8-4598-8ac8-6e500688ca04', 1, $q$Bomba de água ou mangueira ausente no local de trabalho.$q$),
  ('607983e6-76a8-4598-8ac8-6e500688ca04', 2, $q$Bomba inoperante, com vazamento, ruído anormal, superaquecimento ou falha elétrica/mecânica.$q$),
  ('607983e6-76a8-4598-8ac8-6e500688ca04', 3, $q$Mangueira furada, ressecada, rachada, esmagada ou com emendas improvisadas.$q$),
  ('607983e6-76a8-4598-8ac8-6e500688ca04', 4, $q$Conexões, braçadeiras ou engates rápidos frouxos, danificados ou vazando água.$q$),
  ('607983e6-76a8-4598-8ac8-6e500688ca04', 5, $q$Falta de proteção elétrica adequada (ex.: DR/aterramento/isolamento conforme o caso) ou mangueira obstruindo passagem.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7fa4ebed-3b48-41da-9f88-b9774e48efea', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 10, null, $q$01 unidade Moitão$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7fa4ebed-3b48-41da-9f88-b9774e48efea', 1, $q$Moitão ausente quando necessário para movimentação/içamento/resgate.$q$),
  ('7fa4ebed-3b48-41da-9f88-b9774e48efea', 2, $q$Roldanas travadas, com desgaste excessivo, trincas, ranhuras irregulares ou sem lubrificação.$q$),
  ('7fa4ebed-3b48-41da-9f88-b9774e48efea', 3, $q$Gancho, manilha, pino ou corpo do moitão deformados, trincados ou com trava de segurança defeituosa.$q$),
  ('7fa4ebed-3b48-41da-9f88-b9774e48efea', 4, $q$Capacidade nominal do moitão não identificada, ilegível ou inferior à carga prevista.$q$),
  ('7fa4ebed-3b48-41da-9f88-b9774e48efea', 5, $q$Ruídos anormais, folga excessiva no eixo ou ausência de inspeção prévia.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('84adaf81-fa08-48f2-b185-79aa5227ec77', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 11, null, $q$01 unidade tripé$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('84adaf81-fa08-48f2-b185-79aa5227ec77', 1, $q$Tripé de entrada/resgate ausente no local do espaço confinado.$q$),
  ('84adaf81-fa08-48f2-b185-79aa5227ec77', 2, $q$Pernas do tripé empenadas, trincadas, com corrosão ou pinos de travamento/regulagem danificados/faltando.$q$),
  ('84adaf81-fa08-48f2-b185-79aa5227ec77', 3, $q$Sapatas/bases de apoio sem estabilidade, sem borracha/aderência ou em terreno irregular/instável sem calçamento.$q$),
  ('84adaf81-fa08-48f2-b185-79aa5227ec77', 4, $q$Sistema de guincho/cabo acoplado (quando aplicável) com cabo danificado, travamento falho ou sem inspeção.$q$),
  ('84adaf81-fa08-48f2-b185-79aa5227ec77', 5, $q$Capacidade de carga não identificada ou tripé mal posicionado sobre a boca do espaço confinado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bb7d8689-631d-4005-b88c-ddfd4bd862ab', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 12, null, $q$01 unidade Insuflador$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bb7d8689-631d-4005-b88c-ddfd4bd862ab', 1, $q$Insuflador (ventilador de insuflação de ar) ausente no ponto de ventilação do espaço confinado.$q$),
  ('bb7d8689-631d-4005-b88c-ddfd4bd862ab', 2, $q$Equipamento inoperante, com vazão insuficiente, ruído anormal ou vibração excessiva.$q$),
  ('bb7d8689-631d-4005-b88c-ddfd4bd862ab', 3, $q$Grade de proteção frontal/traseira ausente, danificada ou permitindo contato com as pás.$q$),
  ('bb7d8689-631d-4005-b88c-ddfd4bd862ab', 4, $q$Duto/mangueira de insuflação rasgado, amassado, desconectado ou mal direcionado no interior.$q$),
  ('bb7d8689-631d-4005-b88c-ddfd4bd862ab', 5, $q$Posicionamento inadequado (ex.: próximo a fontes de gases/escapamento/poeira ou sem aterramento/proteção elétrica).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5d1973cc-7079-4f2d-9580-c33f49201782', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 13, null, $q$01 unidade Gerador$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5d1973cc-7079-4f2d-9580-c33f49201782', 1, $q$Gerador ausente quando necessário para alimentação dos equipamentos da atividade.$q$),
  ('5d1973cc-7079-4f2d-9580-c33f49201782', 2, $q$Gerador com vazamento de óleo/combustível, sem bacia/contenção quando exigido ou sem kit de mitigação próximo.$q$),
  ('5d1973cc-7079-4f2d-9580-c33f49201782', 3, $q$Falha de funcionamento, partida irregular, ruído/vibração anormal ou disjuntor/proteção inoperante.$q$),
  ('5d1973cc-7079-4f2d-9580-c33f49201782', 4, $q$Carcaça sem aterramento adequado, cabos com avarias/emendas ou tomadas/conexões defeituosas.$q$),
  ('5d1973cc-7079-4f2d-9580-c33f49201782', 5, $q$Posicionamento inadequado (ex.: em local fechado/sem ventilação ou próximo ao acesso do espaço confinado expondo trabalhadores a gases).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('116273e5-41d2-4edf-b251-dbc656490b0a', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 14, null, $q$Extensão mínimo 20 metros$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('116273e5-41d2-4edf-b251-dbc656490b0a', 1, $q$Extensão elétrica ausente ou com comprimento inferior ao mínimo de 20 metros exigido.$q$),
  ('116273e5-41d2-4edf-b251-dbc656490b0a', 2, $q$Cabo da extensão com capa cortada, rasgada, ressecada, emendas irregulares ou condutores expostos.$q$),
  ('116273e5-41d2-4edf-b251-dbc656490b0a', 3, $q$Plugue ou tomada com pinos partidos/frouxos, carcaça trincada ou sem grau de proteção adequado.$q$),
  ('116273e5-41d2-4edf-b251-dbc656490b0a', 4, $q$Extensão enrolada/amassada causando aquecimento ou estendida no chão sem proteção mecânica/elevação.$q$),
  ('116273e5-41d2-4edf-b251-dbc656490b0a', 5, $q$Bitola/capacidade do cabo incompatível com a corrente dos equipamentos ligados.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b4ca3fcb-2e35-4706-a01c-55151e58b2a6', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 15, null, $q$Corda auxiliar$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b4ca3fcb-2e35-4706-a01c-55151e58b2a6', 1, $q$Corda auxiliar ausente ou com comprimento/diâmetro inadequado para a tarefa.$q$),
  ('b4ca3fcb-2e35-4706-a01c-55151e58b2a6', 2, $q$Corda desfiada, cortada, queimada, endurecida, com nós inadequados ou sinais de degradação/umidade excessiva.$q$),
  ('b4ca3fcb-2e35-4706-a01c-55151e58b2a6', 3, $q$Ausência de extremidades devidamente arrematadas ou gancho/mosquetão compatível quando aplicável.$q$),
  ('b4ca3fcb-2e35-4706-a01c-55151e58b2a6', 4, $q$Uso de corda não específica/sem resistência adequada para amarração ou movimentação de materiais.$q$),
  ('b4ca3fcb-2e35-4706-a01c-55151e58b2a6', 5, $q$Armazenamento incorreto em contacto com óleos, produtos químicos ou superfícies cortantes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5f7a0e66-656d-443f-8842-958533909ee2', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 16, null, $q$Placa de advertência/Sinalização – Espaço confinado$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5f7a0e66-656d-443f-8842-958533909ee2', 1, $q$Placa de advertência/sinalização de espaço confinado ausente no acesso/entorno.$q$),
  ('5f7a0e66-656d-443f-8842-958533909ee2', 2, $q$Placa danificada, rasgada, desbotada, suja ou ilegível.$q$),
  ('5f7a0e66-656d-443f-8842-958533909ee2', 3, $q$Sinalização posicionada em local escondido, sem visibilidade ou fora da área de acesso.$q$),
  ('5f7a0e66-656d-443f-8842-958533909ee2', 4, $q$Mensagem incompleta ou divergente do risco real do espaço confinado.$q$),
  ('5f7a0e66-656d-443f-8842-958533909ee2', 5, $q$Falta de isolamento complementar (cones, fita, guarda-corpo) quando necessário para impedir acesso não autorizado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6a112dfa-9411-493b-bb99-d440e453dc4b', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 17, null, $q$Rádio de comunicação cliente$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6a112dfa-9411-493b-bb99-d440e453dc4b', 1, $q$Rádio de comunicação do cliente ausente ou em quantidade insuficiente para a equipe/vigia.$q$),
  ('6a112dfa-9411-493b-bb99-d440e453dc4b', 2, $q$Rádio sem bateria, com carga baixa, desligado ou sem funcionamento no teste de comunicação.$q$),
  ('6a112dfa-9411-493b-bb99-d440e453dc4b', 3, $q$Áudio baixo, chiado excessivo, microfone/PTT com defeito ou antena quebrada/ausente.$q$),
  ('6a112dfa-9411-493b-bb99-d440e453dc4b', 4, $q$Canal incorreto ou sem alcance/comunicação efetiva entre interior, vigia e apoio externo.$q$),
  ('6a112dfa-9411-493b-bb99-d440e453dc4b', 5, $q$Carregador/bateria reserva indisponível ou rádio sem clip/suporte seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fb9ad571-29b4-4366-b476-0de5867fbfd3', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 18, null, $q$01 unidade Kit de mitigação$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fb9ad571-29b4-4366-b476-0de5867fbfd3', 1, $q$Kit de mitigação ambiental/emergência ausente no local da atividade.$q$),
  ('fb9ad571-29b4-4366-b476-0de5867fbfd3', 2, $q$Falta de materiais essenciais (mantas/barreiras absorventes, absorvente granulado, sacos de contenção, EPIs).$q$),
  ('fb9ad571-29b4-4366-b476-0de5867fbfd3', 3, $q$Insumos vencidos, molhados, saturados ou degradados sem eficácia para contenção.$q$),
  ('fb9ad571-29b4-4366-b476-0de5867fbfd3', 4, $q$Caixa/bolsa do kit quebrada, sem identificação visível ou obstruída/de difícil acesso.$q$),
  ('fb9ad571-29b4-4366-b476-0de5867fbfd3', 5, $q$Kit subdimensionado para os riscos e líquidos presentes na operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5e867d08-a134-4d57-84c9-0ea4817d9547', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 19, null, $q$Cinta de içamento para suporte em retirada de material$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5e867d08-a134-4d57-84c9-0ea4817d9547', 1, $q$Cinta de içamento ausente ou inadequada para a retirada de materiais do espaço confinado.$q$),
  ('5e867d08-a134-4d57-84c9-0ea4817d9547', 2, $q$Cinta com cortes, rasgos, costuras rompidas, abrasão severa ou etiqueta de capacidade ilegível.$q$),
  ('5e867d08-a134-4d57-84c9-0ea4817d9547', 3, $q$Capacidade nominal inferior ao peso do material a ser içado ou ângulo de utilização desfavorável.$q$),
  ('5e867d08-a134-4d57-84c9-0ea4817d9547', 4, $q$Uso em cantos vivos sem proteção adequada, podendo cortar ou romper a cinta.$q$),
  ('5e867d08-a134-4d57-84c9-0ea4817d9547', 5, $q$Falta de inspeção pré-uso ou armazenamento incorreto.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('38b946b8-d4a1-4ccc-a155-8f3c997abe37', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 20, null, $q$01 Oxímetro$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('38b946b8-d4a1-4ccc-a155-8f3c997abe37', 1, $q$Oxímetro / detector de gases (medição de oxigénio/atmosfera) ausente no local.$q$),
  ('38b946b8-d4a1-4ccc-a155-8f3c997abe37', 2, $q$Aparelho desligado, sem bateria, com falha no visor/sensores ou sem alarme sonoro/visual funcional.$q$),
  ('38b946b8-d4a1-4ccc-a155-8f3c997abe37', 3, $q$Calibração vencida, certificado ausente ou teste de resposta ("bump test") não realizado/reprovado.$q$),
  ('38b946b8-d4a1-4ccc-a155-8f3c997abe37', 4, $q$Leitura instável, fora da faixa segura ou sensor obstruído/contaminado.$q$),
  ('38b946b8-d4a1-4ccc-a155-8f3c997abe37', 5, $q$Operador sem capacitação para interpretar as leituras ou medição realizada de forma incorreta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f4fc2233-7817-4538-ba49-268ba1db7cc4', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 21, null, $q$Documentação para liberação$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f4fc2233-7817-4538-ba49-268ba1db7cc4', 1, $q$Permissão de Entrada e Trabalho (PET) ou documentação de liberação ausente no local.$q$),
  ('f4fc2233-7817-4538-ba49-268ba1db7cc4', 2, $q$Documento não preenchido totalmente, sem assinaturas obrigatórias (responsável técnico, vigia, supervisor) ou com data/horário divergentes.$q$),
  ('f4fc2233-7817-4538-ba49-268ba1db7cc4', 3, $q$Ausência de monitorização atmosférica inicial registada ou condições de segurança não validadas antes da entrada.$q$),
  ('f4fc2233-7817-4538-ba49-268ba1db7cc4', 4, $q$Documentação vencida ou não revalidada quando há mudança de turno, pausa prolongada ou alteração das condições.$q$),
  ('f4fc2233-7817-4538-ba49-268ba1db7cc4', 5, $q$Falta de anexos exigidos (ex.: APR, procedimento da atividade, bloqueio/etiquetagem quando aplicável).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6e137436-9a73-44cc-b718-5a2569d6f363', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 22, null, $q$01 unidade Pá$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6e137436-9a73-44cc-b718-5a2569d6f363', 1, $q$Pá ausente no conjunto de ferramentas da atividade.$q$),
  ('6e137436-9a73-44cc-b718-5a2569d6f363', 2, $q$Cabo da pá rachado, frouxo, solto, farpado ou empenado.$q$),
  ('6e137436-9a73-44cc-b718-5a2569d6f363', 3, $q$Lâmina/concha da pá trincada, muito gasta, empenada ou com borda cortante/danificada.$q$),
  ('6e137436-9a73-44cc-b718-5a2569d6f363', 4, $q$Ferramenta suja com resíduos incompatíveis ou sem condição segura de uso.$q$),
  ('6e137436-9a73-44cc-b718-5a2569d6f363', 5, $q$Armazenamento inseguro com risco de queda ou tropeço no entorno do espaço confinado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('666cd841-5806-4808-b15e-98a0ff919af9', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 23, null, $q$01 unidade Vassoura$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('666cd841-5806-4808-b15e-98a0ff919af9', 1, $q$Vassoura ausente no local quando prevista para limpeza/organização.$q$),
  ('666cd841-5806-4808-b15e-98a0ff919af9', 2, $q$Cerdas muito gastas, soltas, deformadas ou ineficientes para a limpeza necessária.$q$),
  ('666cd841-5806-4808-b15e-98a0ff919af9', 3, $q$Cabo quebrado, solto, curto ou com farpas/avarias.$q$),
  ('666cd841-5806-4808-b15e-98a0ff919af9', 4, $q$Vassoura contaminada com substâncias químicas/óleos ou sem condição higiénica adequada.$q$),
  ('666cd841-5806-4808-b15e-98a0ff919af9', 5, $q$Deixada solta em área de circulação/acesso gerando risco de queda.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5be473a1-c08a-4325-94f5-e5dbc5728889', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 24, null, $q$Saco de lixo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5be473a1-c08a-4325-94f5-e5dbc5728889', 1, $q$Sacos de lixo ausentes ou em quantidade insuficiente para os resíduos gerados.$q$),
  ('5be473a1-c08a-4325-94f5-e5dbc5728889', 2, $q$Sacos finos, rasgados, furados ou sem resistência para o peso/tipo de resíduo.$q$),
  ('5be473a1-c08a-4325-94f5-e5dbc5728889', 3, $q$Ausência de sacos específicos/identificados quando houver separação de resíduos (comum, contaminado, perigoso).$q$),
  ('5be473a1-c08a-4325-94f5-e5dbc5728889', 4, $q$Falta de suporte/recipiente adequado para manter o saco aberto e estável sem derramamento.$q$),
  ('5be473a1-c08a-4325-94f5-e5dbc5728889', 5, $q$Acúmulo excessivo de resíduos além da capacidade do saco, impedindo o fechamento seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7da98986-f33b-4fed-b7ec-60b0b3bccdf0', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 25, null, $q$04 unidades Esponja$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7da98986-f33b-4fed-b7ec-60b0b3bccdf0', 1, $q$Quantidade inferior a 4 unidades ou esponjas ausentes.$q$),
  ('7da98986-f33b-4fed-b7ec-60b0b3bccdf0', 2, $q$Esponjas rasgadas, esfarelando, ressecadas ou sem capacidade de absorção/limpeza.$q$),
  ('7da98986-f33b-4fed-b7ec-60b0b3bccdf0', 3, $q$Esponjas contaminadas com produtos químicos ou resíduos perigosos sem descarte/substituição.$q$),
  ('7da98986-f33b-4fed-b7ec-60b0b3bccdf0', 4, $q$Uso de esponja inadequada para a superfície ou aplicação prevista.$q$),
  ('7da98986-f33b-4fed-b7ec-60b0b3bccdf0', 5, $q$Falta de acondicionamento adequado antes e após o uso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('805987ab-4327-4bd0-9eca-6a0ebe558817', '9dcc5f6f-a8a9-42ed-9573-e9eae731f3f3', 26, null, $q$Trapo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('805987ab-4327-4bd0-9eca-6a0ebe558817', 1, $q$Trapos de limpeza ausentes ou em quantidade insuficiente para a operação.$q$),
  ('805987ab-4327-4bd0-9eca-6a0ebe558817', 2, $q$Trapos excessivamente sujos, encharcados de óleo/combustível/solventes ou já saturados.$q$),
  ('805987ab-4327-4bd0-9eca-6a0ebe558817', 3, $q$Trapos contendo pregos, limalhas, arames ou materiais cortantes que possam ferir o trabalhador.$q$),
  ('805987ab-4327-4bd0-9eca-6a0ebe558817', 4, $q$Falta de recipiente fechado/identificado para descarte ou armazenamento de trapos contaminados com óleo/inflamáveis (risco de incêndio/ambiental).$q$),
  ('805987ab-4327-4bd0-9eca-6a0ebe558817', 5, $q$Uso de trapos desfiados perto de partes móveis ou equipamentos elétricos energizados.$q$);

-- FOR.CL.GOU.019 — Plano de carga (12 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 'FOR.CL.GOU.019', $q$Plano de carga$q$, $q$Içamento de cargas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Içamento de cargas$q$)), 'eventual', false, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6c787df8-031f-49ee-9e93-cf7c6345dc25', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 1, null, $q$A inspeção foi realizada pelo operador do guindaste/guindauto?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6c787df8-031f-49ee-9e93-cf7c6345dc25', 1, $q$Ausência de registo ou evidência de que a inspeção pré-operacional foi executada pelo operador designado.$q$),
  ('6c787df8-031f-49ee-9e93-cf7c6345dc25', 2, $q$Inspeção realizada por pessoa não habilitada/não autorizada ou sem assinatura/validação do operador.$q$),
  ('6c787df8-031f-49ee-9e93-cf7c6345dc25', 3, $q$Inspeção feita com data/horário divergentes ou fora da periodicidade exigida antes do içamento.$q$),
  ('6c787df8-031f-49ee-9e93-cf7c6345dc25', 4, $q$Preenchimento incompleto, rasurado ou com itens críticos deixados em branco sem justificativa.$q$),
  ('6c787df8-031f-49ee-9e93-cf7c6345dc25', 5, $q$Falha na execução das verificações operacionais e de segurança antes do início da movimentação de carga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3f0d7da8-a2a5-4eb9-8158-4416b3084bd4', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 2, null, $q$Foi realizada a inspeção dos acessórios de içamento? (cintas, anilhas, cabos de aço e etc);$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3f0d7da8-a2a5-4eb9-8158-4416b3084bd4', 1, $q$Ausência de inspeção prévia nos acessórios de içamento (cintas, manilhas/anilhas, cabos de aço, estropos, ganchos) antes da operação.$q$),
  ('3f0d7da8-a2a5-4eb9-8158-4416b3084bd4', 2, $q$Utilização de acessório com avaria visível não identificada ou ignorada (cabo com arames partidos/dobras, cinta cortada/desfiada, manilha deformada/sem trava).$q$),
  ('3f0d7da8-a2a5-4eb9-8158-4416b3084bd4', 3, $q$Acessório sem etiqueta ou identificação de capacidade nominal legível ou incompatível com o peso/ângulo da carga.$q$),
  ('3f0d7da8-a2a5-4eb9-8158-4416b3084bd4', 4, $q$Ausência de registo ou controle de inspeção dos acessórios utilizados na movimentação.$q$),
  ('3f0d7da8-a2a5-4eb9-8158-4416b3084bd4', 5, $q$Uso de acessório sem proteção contra cantos vivos ou fora das condições de uso seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4b1f4fba-8e74-4dcf-ba45-3d31edd47513', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 3, null, $q$Há sinalização de área;$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4b1f4fba-8e74-4dcf-ba45-3d31edd47513', 1, $q$Ausência de isolamento e sinalização de advertência ao redor da área de içamento e movimentação de carga.$q$),
  ('4b1f4fba-8e74-4dcf-ba45-3d31edd47513', 2, $q$Cones, fitas zebradas, correntes ou placas de advertência insuficientes, danificados ou de baixa visibilidade.$q$),
  ('4b1f4fba-8e74-4dcf-ba45-3d31edd47513', 3, $q$Sinalização posicionada de forma incorreta (muito próxima da carga/patolas ou permitindo circulação de pessoas/veículos sob a área de risco).$q$),
  ('4b1f4fba-8e74-4dcf-ba45-3d31edd47513', 4, $q$Falta de sinalização/bloqueio de acessos secundários ou passagens de pedestres próximas à zona de operação.$q$),
  ('4b1f4fba-8e74-4dcf-ba45-3d31edd47513', 5, $q$Material de sinalização instalado de forma improvisada, frouxa ou facilmente removível/deslocável.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ee8a5d4f-cf4f-4bfd-a0b0-a9aa0e774c22', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 4, null, $q$Há redes elétricas, transformadores e outras interferências aéreas? Se sim, paralise a operação e procure o encarregado/supervisor$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ee8a5d4f-cf4f-4bfd-a0b0-a9aa0e774c22', 1, $q$Presença de rede elétrica energizada (alta, média ou baixa tensão), transformador ou linha aérea dentro da zona de risco/alcance da lança ou carga.$q$),
  ('ee8a5d4f-cf4f-4bfd-a0b0-a9aa0e774c22', 2, $q$Operação mantida ou iniciada mesmo com interferência aérea identificada, sem paralisação imediata e acionamento do encarregado/supervisor.$q$),
  ('ee8a5d4f-cf4f-4bfd-a0b0-a9aa0e774c22', 3, $q$Distância de segurança insuficiente ou não avaliada em relação a cabos/equipamentos elétricos aéreos.$q$),
  ('ee8a5d4f-cf4f-4bfd-a0b0-a9aa0e774c22', 4, $q$Outras interferências aéreas (fios de telecomunicações, cabos estaiados, estruturas suspensas, luminárias) obstruindo ou oferecendo risco à trajetória da lança/carga.$q$),
  ('ee8a5d4f-cf4f-4bfd-a0b0-a9aa0e774c22', 5, $q$Falta de análise prévia ou medida de controle específica (isolamento, desligamento, bloqueio ou replanejamento) antes do içamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b340b040-9294-4ae4-8561-7be6318d283e', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 5, null, $q$Há corda guia disponível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b340b040-9294-4ae4-8561-7be6318d283e', 1, $q$Corda guia ausente no local da operação de içamento.$q$),
  ('b340b040-9294-4ae4-8561-7be6318d283e', 2, $q$Corda guia com comprimento insuficiente para manter o trabalhador a distância segura da carga e da área de risco.$q$),
  ('b340b040-9294-4ae4-8561-7be6318d283e', 3, $q$Corda desfiada, cortada, emendada de forma inadequada, molhada/escorregadia ou sem resistência compatível com a tarefa.$q$),
  ('b340b040-9294-4ae4-8561-7be6318d283e', 4, $q$Uso de material improvisado ou condutor/inadequado no lugar de corda guia apropriada.$q$),
  ('b340b040-9294-4ae4-8561-7be6318d283e', 5, $q$Corda sem fixação/manuseio adequado ou indisponível para controlar o giro/balanço da carga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('197c8ed5-6f71-42a7-86f4-49608ccb37ad', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 6, null, $q$A carga tem peso inferior a 10 t? Caso não, a operação deverá ser realizada com PLANO DE RINGGIN;$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('197c8ed5-6f71-42a7-86f4-49608ccb37ad', 1, $q$Carga com peso igual ou superior a 10 t sendo movimentada sem a elaboração e aplicação de Plano de Rigging formal.$q$),
  ('197c8ed5-6f71-42a7-86f4-49608ccb37ad', 2, $q$Peso real da carga desconhecido, não estimado/verificado com segurança ou superior ao informado na operação.$q$),
  ('197c8ed5-6f71-42a7-86f4-49608ccb37ad', 3, $q$Divergência entre o peso declarado da carga e a capacidade real do equipamento na configuração/raio do içamento.$q$),
  ('197c8ed5-6f71-42a7-86f4-49608ccb37ad', 4, $q$Plano de Rigging ausente no local, incompleto, não aprovado ou não seguido durante a execução.$q$),
  ('197c8ed5-6f71-42a7-86f4-49608ccb37ad', 5, $q$Operação de carga de 10 t ou mais conduzida apenas com o plano simplificado sem os cálculos e requisitos exigidos pelo Plano de Rigging.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('354f30b1-d71a-4494-a86d-2617db820472', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 7, null, $q$Existem edificações vizinhas, árvores e alguma outra interferência ao redor do local da operação?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('354f30b1-d71a-4494-a86d-2617db820472', 1, $q$Presença de edificações, muros, coberturas, andaimes ou estruturas vizinhas próximas ao raio de giro/lança ou queda de carga.$q$),
  ('354f30b1-d71a-4494-a86d-2617db820472', 2, $q$Árvores, galhos, postes, tubulações, equipamentos ou materiais empilhados interferindo no posicionamento, patolamento ou movimentação.$q$),
  ('354f30b1-d71a-4494-a86d-2617db820472', 3, $q$Espaço livre insuficiente para giro da lança, extensão das patolas ou movimentação segura da carga sem colisão.$q$),
  ('354f30b1-d71a-4494-a86d-2617db820472', 4, $q$Interferências laterais/periféricas não consideradas na definição da área de isolamento ou da trajetória do içamento.$q$),
  ('354f30b1-d71a-4494-a86d-2617db820472', 5, $q$Risco de queda ou projeção de objetos/galhos/detritos sobre terceiros ou estruturas adjacentes durante a manobra.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f8dc324f-1693-4a8f-bc24-1e4267c4439d', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 8, null, $q$O equipamento possui tabela de carga disponível visualmente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f8dc324f-1693-4a8f-bc24-1e4267c4439d', 1, $q$Tabela de cargas ausente no posto de operação/cabine ou no equipamento.$q$),
  ('f8dc324f-1693-4a8f-bc24-1e4267c4439d', 2, $q$Tabela rasgada, manchada, desbotada, coberta ou com caracteres ilegíveis.$q$),
  ('f8dc324f-1693-4a8f-bc24-1e4267c4439d', 3, $q$Tabela não visível ou de difícil leitura/acesso para o operador durante a operação.$q$),
  ('f8dc324f-1693-4a8f-bc24-1e4267c4439d', 4, $q$Tabela incompatível com o modelo, lança, contrapeso ou configuração atual do guindaste/guindauto.$q$),
  ('f8dc324f-1693-4a8f-bc24-1e4267c4439d', 5, $q$Falta de clareza ou ausência de informações essenciais (ângulos, raios, extensões ou capacidades máximas).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1312cacd-8db9-4bcf-b8fb-6a5af6b46ed1', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 9, null, $q$Há rádio de comunicação disponível para sinaleiro e operador, ou ampla visão entre dois?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1312cacd-8db9-4bcf-b8fb-6a5af6b46ed1', 1, $q$Ausência de rádio de comunicação entre sinaleiro/rigger e operador quando não há linha de visão direta e ampla.$q$),
  ('1312cacd-8db9-4bcf-b8fb-6a5af6b46ed1', 2, $q$Rádio sem bateria, com carga baixa, com interferência/ruído excessivo ou falhando na transmissão/recepção.$q$),
  ('1312cacd-8db9-4bcf-b8fb-6a5af6b46ed1', 3, $q$Visão do operador obstruída por obstáculos, ângulo morto, distância ou iluminação, sem comunicação por rádio funcional.$q$),
  ('1312cacd-8db9-4bcf-b8fb-6a5af6b46ed1', 4, $q$Falta de padronização ou falha no entendimento dos sinais/comandos entre operador e sinaleiro.$q$),
  ('1312cacd-8db9-4bcf-b8fb-6a5af6b46ed1', 5, $q$Rádio disponível apenas para uma das partes ou sem reserva/condição operacional para toda a duração do içamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('488c4365-f5fb-4f0a-9e37-12f1e284c277', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 10, null, $q$O solo está firme, com resistência para suportar as patolas implantadas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('488c4365-f5fb-4f0a-9e37-12f1e284c277', 1, $q$Solo fofo, arenoso, encharcado, aterro recente, instável ou sem resistência suficiente para suportar a pressão das patolas.$q$),
  ('488c4365-f5fb-4f0a-9e37-12f1e284c277', 2, $q$Presença de valas, galerias, tubulações subterrâneas, fossas, declive acentuado ou irregularidade severa sob o apoio das patolas.$q$),
  ('488c4365-f5fb-4f0a-9e37-12f1e284c277', 3, $q$Afundamento, recalque ou deslocamento do solo durante o patolamento ou início da elevação da carga.$q$),
  ('488c4365-f5fb-4f0a-9e37-12f1e284c277', 4, $q$Ausência de avaliação prévia das condições do terreno ou de reforço/distribuição de carga quando o solo exige.$q$),
  ('488c4365-f5fb-4f0a-9e37-12f1e284c277', 5, $q$Patolas apoiadas em superfície escorregadia, instável ou propensa a escorregamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f0e4b002-097f-4845-8d9d-b2d3bfc56b9a', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 11, null, $q$As sapatas estão disponíveis e em perfeitas estado físico (sem rachaduras, amassadas ou outras avarias)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f0e4b002-097f-4845-8d9d-b2d3bfc56b9a', 1, $q$Sapatas (ou pranchões/bases de apoio, conforme aplicável) ausentes ou em quantidade insuficiente para todas as patolas.$q$),
  ('f0e4b002-097f-4845-8d9d-b2d3bfc56b9a', 2, $q$Sapata trincada, rachada, amassada, empenada, corroída ou com deformação estrutural.$q$),
  ('f0e4b002-097f-4845-8d9d-b2d3bfc56b9a', 3, $q$Pino, dobradiça, articulação ou trava da sapata com folga excessiva, desgaste ou avaria.$q$),
  ('f0e4b002-097f-4845-8d9d-b2d3bfc56b9a', 4, $q$Base de apoio com superfície danificada, escorregadia ou sem aderência/estabilidade adequada.$q$),
  ('f0e4b002-097f-4845-8d9d-b2d3bfc56b9a', 5, $q$Dimensão ou resistência física da sapata incompatível com as cargas aplicadas pelas patolas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9181d57f-cebb-4c83-a6e6-1872439f1885', '3d932ebe-43e8-4436-83b7-aa9ff91f0ea0', 12, null, $q$Ausência de chuva ou neblina?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9181d57f-cebb-4c83-a6e6-1872439f1885', 1, $q$Ocorrência de chuva no local da operação comprometendo visibilidade, aderência do solo ou segurança da manobra.$q$),
  ('9181d57f-cebb-4c83-a6e6-1872439f1885', 2, $q$Presença de neblina, cerração ou névoa densa reduzindo a visibilidade da carga, da lança, da sinalização ou de redes aéreas.$q$),
  ('9181d57f-cebb-4c83-a6e6-1872439f1885', 3, $q$Ventos fortes associados a instabilidade climática ou piso escorregadio/encharcado tornando a operação insegura.$q$),
  ('9181d57f-cebb-4c83-a6e6-1872439f1885', 4, $q$Condição climática adversa iniciada durante o içamento sem interrupção preventiva da atividade.$q$),
  ('9181d57f-cebb-4c83-a6e6-1872439f1885', 5, $q$Falta de avaliação das condições meteorológicas locais antes do início ou da retomada da movimentação de carga.$q$);

-- FOR.CL.GOU.020 — Caminhão linha viva (66 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 'FOR.CL.GOU.020', $q$Caminhão linha viva$q$, $q$Veículos$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Veículos$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1c684082-e00e-45bd-9e38-73629d152e71', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 1, null, $q$O veículo se encontra limpo e lubrificado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1c684082-e00e-45bd-9e38-73629d152e71', 1, $q$Acúmulo excessivo de lama, poeira, graxa, resíduos ou sujidade na carroceria/estrutura.$q$),
  ('1c684082-e00e-45bd-9e38-73629d152e71', 2, $q$Pontos de articulação, dobradiças ou componentes mecânicos sem lubrificação adequada ou ressecados.$q$),
  ('1c684082-e00e-45bd-9e38-73629d152e71', 3, $q$Excesso de graxa ou óleo acumulado gerando risco de escorregamento, sujidade em EPIs/ferramentas ou atração de detritos.$q$),
  ('1c684082-e00e-45bd-9e38-73629d152e71', 4, $q$Presença de materiais soltos, lixo ou objetos que comprometam a limpeza e a organização do veículo.$q$),
  ('1c684082-e00e-45bd-9e38-73629d152e71', 5, $q$Falta de limpeza após exposição a ambientes agressivos (maresia, lama, poeira de obra ou agentes químicos).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9ac91ba3-59c8-4b79-9e9c-e0debf918ff0', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 2, null, $q$O equipamento cesto aéreo isolado está lubrificado, limpo seco e coberto?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9ac91ba3-59c8-4b79-9e9c-e0debf918ff0', 1, $q$Cesto aéreo isolado com umidade, água, respingos ou superfície molhada.$q$),
  ('9ac91ba3-59c8-4b79-9e9c-e0debf918ff0', 2, $q$Presença de sujeira, poeira condutiva, seiva, fuligem ou resíduos que comprometam o isolamento.$q$),
  ('9ac91ba3-59c8-4b79-9e9c-e0debf918ff0', 3, $q$Falta de lubrificação nos pontos previstos ou lubrificante inadequado/contaminado.$q$),
  ('9ac91ba3-59c8-4b79-9e9c-e0debf918ff0', 4, $q$Ausência de cobertura/capa protetora quando o equipamento não está em uso ou está exposto às intempéries.$q$),
  ('9ac91ba3-59c8-4b79-9e9c-e0debf918ff0', 5, $q$Cobertura rasgada, molhada, mal fixada ou permitindo entrada de água/sujidade no cesto.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('349510bd-0274-4d27-b0c1-268d57172bf2', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 3, null, $q$Os armários da carroceria estão limpos e com equipamentos e ferramentas inseridos em seus devidos lugares?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('349510bd-0274-4d27-b0c1-268d57172bf2', 1, $q$Armários sujos, empoeirados, com óleo/resíduos ou com acúmulo de detritos no interior.$q$),
  ('349510bd-0274-4d27-b0c1-268d57172bf2', 2, $q$Ferramentas e equipamentos espalhados, soltos ou fora de seus alojamentos/suportes designados.$q$),
  ('349510bd-0274-4d27-b0c1-268d57172bf2', 3, $q$Armazenamento desorganizado provocando atrito, impacto ou queda de ferramentas ao abrir as portas.$q$),
  ('349510bd-0274-4d27-b0c1-268d57172bf2', 4, $q$Portas ou travas dos armários com defeito, sem vedação ou permitindo entrada de água/poeira.$q$),
  ('349510bd-0274-4d27-b0c1-268d57172bf2', 5, $q$Falta de separação adequada entre ferramentas isoladas, EPIs e itens de uso geral.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e29927f3-7f5a-4270-a0cc-2511cdb02b33', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 4, null, $q$Depois de encerrada a tarefa, as luvas, mangas e outros acessórios individuais foram lavados? (Guardar seco).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e29927f3-7f5a-4270-a0cc-2511cdb02b33', 1, $q$Luvas isolantes, mangas isolantes ou outros acessórios guardados sem lavagem/higienização após o uso.$q$),
  ('e29927f3-7f5a-4270-a0cc-2511cdb02b33', 2, $q$Acessórios guardados molhados, úmidos ou com umidade residual no interior/exterior.$q$),
  ('e29927f3-7f5a-4270-a0cc-2511cdb02b33', 3, $q$Presença de suor, sujidade, poeira ou resíduos aderidos por falta de limpeza pós-tarefa.$q$),
  ('e29927f3-7f5a-4270-a0cc-2511cdb02b33', 4, $q$Armazenamento imediato em local fechado/abafado sem secagem prévia adequada.$q$),
  ('e29927f3-7f5a-4270-a0cc-2511cdb02b33', 5, $q$Uso de produto ou método de lavagem inadequado que possa danificar ou degradar o material isolante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a88ee562-257b-4df1-a40e-248fa5fb16b5', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 5, null, $q$Foi observado o odómetro para executar a manutenção do motor e outros componentes?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a88ee562-257b-4df1-a40e-248fa5fb16b5', 1, $q$Ausência de leitura ou registo da quilometragem do odómetro para controle das manutenções.$q$),
  ('a88ee562-257b-4df1-a40e-248fa5fb16b5', 2, $q$Manutenção preventiva do motor ou componentes vencida em relação à quilometragem indicada.$q$),
  ('a88ee562-257b-4df1-a40e-248fa5fb16b5', 3, $q$Odómetro inoperante, ilegível, travado ou com falha de visualização.$q$),
  ('a88ee562-257b-4df1-a40e-248fa5fb16b5', 4, $q$Divergência entre a quilometragem atual e o planeamento de revisão/troca de fluidos e filtros.$q$),
  ('a88ee562-257b-4df1-a40e-248fa5fb16b5', 5, $q$Falta de acompanhamento periódico do odómetro pela operação ou manutenção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6ae442e8-84fb-4b0a-866e-9502d2f8ea4b', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 6, null, $q$Foi realizado no equipamento inspeções e testes antes de subir na caçamba/ utilizando o comando inferior?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6ae442e8-84fb-4b0a-866e-9502d2f8ea4b', 1, $q$Ausência de inspeção pré-operacional ou teste funcional antes da elevação da caçamba ou uso do comando inferior.$q$),
  ('6ae442e8-84fb-4b0a-866e-9502d2f8ea4b', 2, $q$Falha ou não realização do teste de operação pelo comando inferior antes de iniciar os trabalhos.$q$),
  ('6ae442e8-84fb-4b0a-866e-9502d2f8ea4b', 3, $q$Início da movimentação mesmo com anomalia detectada nos testes preliminares.$q$),
  ('6ae442e8-84fb-4b0a-866e-9502d2f8ea4b', 4, $q$Falta de validação/registo das verificações de segurança antes da subida do trabalhador.$q$),
  ('6ae442e8-84fb-4b0a-866e-9502d2f8ea4b', 5, $q$Execução de testes sem isolamento da área ou sem condições seguras de operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('dce72aa1-8f3b-4be3-8b26-d9035a33547a', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 7, null, $q$O equipamento está sendo operado em solo firme, utilizando calço nas sapatas para evitar afundamento do solo?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('dce72aa1-8f3b-4be3-8b26-d9035a33547a', 1, $q$Operação realizada em solo fofo, arenoso, encharcado, instável ou sem resistência para suportar o patolamento.$q$),
  ('dce72aa1-8f3b-4be3-8b26-d9035a33547a', 2, $q$Ausência de calços/pranchões sob as sapatas das patolas quando o terreno exige distribuição de carga.$q$),
  ('dce72aa1-8f3b-4be3-8b26-d9035a33547a', 3, $q$Calços inadequados, trincados, empenados, escorregadios ou mal posicionados sob as sapatas.$q$),
  ('dce72aa1-8f3b-4be3-8b26-d9035a33547a', 4, $q$Afundamento, recalque ou deslocamento das sapatas/calços durante o patolamento ou operação.$q$),
  ('dce72aa1-8f3b-4be3-8b26-d9035a33547a', 5, $q$Patolamento próximo a valas, taludes, redes subterrâneas ou desníveis sem critério de segurança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('39a45d83-369d-489b-b58e-f710f595a94e', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 8, null, $q$Em atividades com área em declive, a lança está sendo estendida pelo lado mais alto?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('39a45d83-369d-489b-b58e-f710f595a94e', 1, $q$Lança estendida ou movimentada para o lado mais baixo em terreno inclinado/declive, comprometendo a estabilidade.$q$),
  ('39a45d83-369d-489b-b58e-f710f595a94e', 2, $q$Falta de avaliação da inclinação do terreno antes da extensão da lança em área com declive.$q$),
  ('39a45d83-369d-489b-b58e-f710f595a94e', 3, $q$Posicionamento do veículo ou giro da lança elevando o risco de tombamento ou perda de estabilidade.$q$),
  ('39a45d83-369d-489b-b58e-f710f595a94e', 4, $q$Descumprimento da orientação operacional em declives sem adoção de medida compensatória aprovada.$q$),
  ('39a45d83-369d-489b-b58e-f710f595a94e', 5, $q$Movimentação brusca ou extensão excessiva em aclive/declive além do limite seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7e4ea3ed-c6a2-409f-a344-0035e07524f9', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 9, null, $q$Está sendo respeitada a capacidade de carga das caçambas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7e4ea3ed-c6a2-409f-a344-0035e07524f9', 1, $q$Carga total na caçamba (trabalhadores, ferramentas e materiais) excedendo a capacidade nominal permitida.$q$),
  ('7e4ea3ed-c6a2-409f-a344-0035e07524f9', 2, $q$Distribuição desigual ou concentrada do peso na caçamba ultrapassando o limite de um dos lados/ocupantes.$q$),
  ('7e4ea3ed-c6a2-409f-a344-0035e07524f9', 3, $q$Ausência de verificação ou conferência do peso dos materiais/ferramentas colocados na caçamba.$q$),
  ('7e4ea3ed-c6a2-409f-a344-0035e07524f9', 4, $q$Placa ou indicação de capacidade máxima da caçamba ausente, ilegível ou desrespeitada.$q$),
  ('7e4ea3ed-c6a2-409f-a344-0035e07524f9', 5, $q$Utilização de suporte/acessório externo na caçamba sem consideração do peso adicional.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('233b455d-6649-4198-92cf-4abc70b472a2', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 10, null, $q$Mensalmente está sendo realizado o reaperto dos estabilizadores, base, torre de giro e articulações?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('233b455d-6649-4198-92cf-4abc70b472a2', 1, $q$Ausência de registo ou evidência do reaperto mensal nos estabilizadores, base, torre de giro e articulações.$q$),
  ('233b455d-6649-4198-92cf-4abc70b472a2', 2, $q$Reaperto mensal atrasado ou fora da periodicidade estabelecida.$q$),
  ('233b455d-6649-4198-92cf-4abc70b472a2', 3, $q$Parafusos ou porcas dos estabilizadores, base, torre de giro ou articulações frouxos ou com perda de torque.$q$),
  ('233b455d-6649-4198-92cf-4abc70b472a2', 4, $q$Uso de torquímetro sem calibração ou sem aplicação do torque especificado.$q$),
  ('233b455d-6649-4198-92cf-4abc70b472a2', 5, $q$Falta de inspeção visual conjunta de trincas ou folgas durante a execução do reaperto.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b9aee4eb-6d21-4ae2-a018-d10c1c0169f4', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 11, null, $q$Está sendo realizado o engraxamento conforme informado no manual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b9aee4eb-6d21-4ae2-a018-d10c1c0169f4', 1, $q$Engraxamento ausente ou em atraso em relação à frequência prevista no manual do fabricante.$q$),
  ('b9aee4eb-6d21-4ae2-a018-d10c1c0169f4', 2, $q$Uso de graxa diferente da especificada no manual ou contaminada.$q$),
  ('b9aee4eb-6d21-4ae2-a018-d10c1c0169f4', 3, $q$Pontos de lubrificação/graxeiras entupidos, danificados, ausentes ou não engraxados integralmente.$q$),
  ('b9aee4eb-6d21-4ae2-a018-d10c1c0169f4', 4, $q$Falta de registo de execução do engraxamento no controle de manutenção.$q$),
  ('b9aee4eb-6d21-4ae2-a018-d10c1c0169f4', 5, $q$Excesso ou falta de graxa comprometendo vedações ou causando acúmulo indevido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('25da5082-8a28-4372-9046-0c9ad6b32843', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 12, null, $q$Está sendo realizada a limpeza da lança isolada conforme informado no manual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('25da5082-8a28-4372-9046-0c9ad6b32843', 1, $q$Limpeza da lança isolada não realizada ou fora da periodicidade/procedimento do manual.$q$),
  ('25da5082-8a28-4372-9046-0c9ad6b32843', 2, $q$Utilização de produto químico, solvente ou material abrasivo não recomendado pelo manual, danificando o isolamento.$q$),
  ('25da5082-8a28-4372-9046-0c9ad6b32843', 3, $q$Presença de sujeira, poeira, fuligem, umidade ou contaminantes na superfície isolante da lança.$q$),
  ('25da5082-8a28-4372-9046-0c9ad6b32843', 4, $q$Limpeza feita sem secagem adequada ou sem inspeção visual posterior da superfície.$q$),
  ('25da5082-8a28-4372-9046-0c9ad6b32843', 5, $q$Ausência de registo ou acompanhamento da limpeza conforme o plano de manutenção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e2b8df00-6205-4ec5-bd83-58d25b079f78', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 13, null, $q$Após o término dos serviços e durante a locomoção está sendo inserida as capas de proteção da lança e das caçambas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e2b8df00-6205-4ec5-bd83-58d25b079f78', 1, $q$Ausência das capas de proteção na lança e/ou nas caçambas após o término do serviço ou durante o deslocamento.$q$),
  ('e2b8df00-6205-4ec5-bd83-58d25b079f78', 2, $q$Capas de proteção rasgadas, molhadas, sujas, deformadas ou sem fixação segura durante a locomoção.$q$),
  ('e2b8df00-6205-4ec5-bd83-58d25b079f78', 3, $q$Deslocamento do veículo com capas soltas podendo se soltar na via ou atingir terceiros/estrutura.$q$),
  ('e2b8df00-6205-4ec5-bd83-58d25b079f78', 4, $q$Colocação das capas antes da conclusão segura ou sem verificação das condições do equipamento.$q$),
  ('e2b8df00-6205-4ec5-bd83-58d25b079f78', 5, $q$Falta de disponibilidade das capas no veículo no encerramento da atividade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5d9ab467-6c10-4881-af5c-c9a51e61d15c', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 14, null, $q$No ato de subida na caçamba está sendo inserido o talabarte fixado no olhal no braço superior e só retirando após os braços da lança estarem apoiados no suporte de descanso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5d9ab467-6c10-4881-af5c-c9a51e61d15c', 1, $q$Trabalhador subindo ou permanecendo na caçamba sem o talabarte devidamente fixado no olhal do braço superior.$q$),
  ('5d9ab467-6c10-4881-af5c-c9a51e61d15c', 2, $q$Desconexão/retirada do talabarte antes de os braços da lança estarem totalmente apoiados e seguros no suporte de descanso.$q$),
  ('5d9ab467-6c10-4881-af5c-c9a51e61d15c', 3, $q$Fixação do talabarte em ponto incorreto ou sem trava de segurança devidamente fechada.$q$),
  ('5d9ab467-6c10-4881-af5c-c9a51e61d15c', 4, $q$Descida ou movimentação na caçamba sem seguir a sequência segura de ancoragem e apoio.$q$),
  ('5d9ab467-6c10-4881-af5c-c9a51e61d15c', 5, $q$Falta de verificação da integridade do olhal de ancoragem antes do uso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b95f5cc2-0008-4e25-887c-860c41b1997e', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 15, null, $q$O nível de óleo deve estar no mínimo no centro do visor?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b95f5cc2-0008-4e25-887c-860c41b1997e', 1, $q$Nível de óleo abaixo do centro do visor ou abaixo do limite mínimo indicado.$q$),
  ('b95f5cc2-0008-4e25-887c-860c41b1997e', 2, $q$Visor de nível sujo, opaco, trincado ou ilegível impossibilitando a conferência visual.$q$),
  ('b95f5cc2-0008-4e25-887c-860c41b1997e', 3, $q$Nível de óleo excessivamente alto (acima do máximo) ou com aspecto contaminado/leitoso/escuro.$q$),
  ('b95f5cc2-0008-4e25-887c-860c41b1997e', 4, $q$Vazamento visível associado à perda de nível no reservatório/sistema.$q$),
  ('b95f5cc2-0008-4e25-887c-860c41b1997e', 5, $q$Verificação feita com equipamento em posição inadequada ou sem aguardar estabilização conforme orientação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0c8f7d61-ff62-4976-8669-caf83033d31d', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 16, null, $q$Os óleos estão sendo trocados a cada 1400 (12 horas)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0c8f7d61-ff62-4976-8669-caf83033d31d', 1, $q$Troca de óleo não realizada no intervalo/critério estabelecido no item (1400 / 12 horas, conforme regra interna do checklist).$q$),
  ('0c8f7d61-ff62-4976-8669-caf83033d31d', 2, $q$Registo de troca ausente, incompleto ou com horas/datas inconsistentes.$q$),
  ('0c8f7d61-ff62-4976-8669-caf83033d31d', 3, $q$Utilização de óleo fora da especificação técnica ou de procedência não verificada.$q$),
  ('0c8f7d61-ff62-4976-8669-caf83033d31d', 4, $q$Atraso na substituição do óleo expondo componentes a desgaste ou contaminação.$q$),
  ('0c8f7d61-ff62-4976-8669-caf83033d31d', 5, $q$Falta de substituição simultânea de filtro/vedação quando exigido na troca.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e9780b69-2b35-4e1b-aa5c-233ba546244a', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 17, null, $q$O filtro do óleo (troca ou limpeza) e filtro de ar está sendo realizado a cada 800 horas (08 meses)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e9780b69-2b35-4e1b-aa5c-233ba546244a', 1, $q$Troca ou limpeza do filtro de óleo e/ou filtro de ar não realizada a cada 800 horas ou 8 meses.$q$),
  ('e9780b69-2b35-4e1b-aa5c-233ba546244a', 2, $q$Prazo de horas ou meses vencido sem execução ou registo da manutenção.$q$),
  ('e9780b69-2b35-4e1b-aa5c-233ba546244a', 3, $q$Filtro de ar obstruído, sujo, rasgado, mal vedado ou com carcaça danificada permitindo passagem de poeira.$q$),
  ('e9780b69-2b35-4e1b-aa5c-233ba546244a', 4, $q$Filtro de óleo com vazamento, amassado, mal apertado ou fora da especificação.$q$),
  ('e9780b69-2b35-4e1b-aa5c-233ba546244a', 5, $q$Ausência de evidência/registo da intervenção no histórico do equipamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fa19a574-63db-4d57-b145-e6dc2f2fb1e4', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 18, null, $q$Foram realizadas inspeções visuais procurando encontrar trincas, corrosões, desgastes excessivos, parafusos deformados, pinos, eixos, porcas, dispositivos de bloqueio e coberturas deformadas,$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fa19a574-63db-4d57-b145-e6dc2f2fb1e4', 1, $q$Ausência de inspeção visual periódica nos componentes estruturais, de fixação e de bloqueio listados.$q$),
  ('fa19a574-63db-4d57-b145-e6dc2f2fb1e4', 2, $q$Presença de trincas, corrosão avançada ou desgaste excessivo não reportados ou não tratados.$q$),
  ('fa19a574-63db-4d57-b145-e6dc2f2fb1e4', 3, $q$Parafusos, porcas, pinos ou eixos deformados, alongados, com folga, sem trava ou com perda de rosca.$q$),
  ('fa19a574-63db-4d57-b145-e6dc2f2fb1e4', 4, $q$Dispositivos de bloqueio ou coberturas amassadas, trincadas, desalinhadas ou sem função.$q$),
  ('fa19a574-63db-4d57-b145-e6dc2f2fb1e4', 5, $q$Falha na identificação ou registo das não conformidades encontradas durante a inspeção visual.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('124f69cc-e67c-484d-a2d1-6d5b999bc16b', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 19, null, $q$As mangueiras e conexões hidráulicas foram inspecionadas (a cada 04 meses)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('124f69cc-e67c-484d-a2d1-6d5b999bc16b', 1, $q$Inspeção quadrimestral (a cada 04 meses) das mangueiras e conexões hidráulicas não realizada ou sem registo.$q$),
  ('124f69cc-e67c-484d-a2d1-6d5b999bc16b', 2, $q$Presença de vazamento, umidade, abrasão, bolhas, ressecamento ou trincas em mangueiras.$q$),
  ('124f69cc-e67c-484d-a2d1-6d5b999bc16b', 3, $q$Conexões, niples ou abraçadeiras frouxos, oxidados, espanados ou com vazamento de fluido hidráulico.$q$),
  ('124f69cc-e67c-484d-a2d1-6d5b999bc16b', 4, $q$Inspeção vencida em relação ao intervalo de 4 meses previsto.$q$),
  ('124f69cc-e67c-484d-a2d1-6d5b999bc16b', 5, $q$Falta de substituição ou correção de mangueira/conexão avariada identificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c4dbe843-425f-4b5d-810f-168c74cc3750', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 20, null, $q$Os torques recomendados para conexões estão sendo seguidas para manter uma perfeita vedação entre os terminais prensados das mangueiras?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c4dbe843-425f-4b5d-810f-168c74cc3750', 1, $q$Torque das conexões fora do valor recomendado pelo fabricante/especificação técnica.$q$),
  ('c4dbe843-425f-4b5d-810f-168c74cc3750', 2, $q$Vazamento ou transpiração de óleo hidráulico nos terminais prensados ou conexões.$q$),
  ('c4dbe843-425f-4b5d-810f-168c74cc3750', 3, $q$Aperto insuficiente causando folga/vazamento ou aperto excessivo danificando roscas/terminais/vedações.$q$),
  ('c4dbe843-425f-4b5d-810f-168c74cc3750', 4, $q$Ausência de uso de torquímetro calibrado ou falta de registo do torque aplicado.$q$),
  ('c4dbe843-425f-4b5d-810f-168c74cc3750', 5, $q$Terminais prensados com deformação, trinca, corrosão ou montagem desalinhada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9e646ec4-73c8-4a9f-add4-f03f5db5ebef', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 21, null, $q$Está sendo verificada a pressão do sistema hidráulico (até 180 bar a cada 12 meses).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9e646ec4-73c8-4a9f-add4-f03f5db5ebef', 1, $q$Verificação anual (a cada 12 meses) da pressão do sistema hidráulico não realizada ou sem registo.$q$),
  ('9e646ec4-73c8-4a9f-add4-f03f5db5ebef', 2, $q$Pressão do sistema acima ou abaixo do limite/faixa especificada (até 180 bar, conforme parâmetro do item).$q$),
  ('9e646ec4-73c8-4a9f-add4-f03f5db5ebef', 3, $q$Manómetro ou instrumento de medição sem calibração válida ou com leitura imprecisa/defeituosa.$q$),
  ('9e646ec4-73c8-4a9f-add4-f03f5db5ebef', 4, $q$Falha nas válvulas de alívio/controle provocando picos ou perda de pressão operacional.$q$),
  ('9e646ec4-73c8-4a9f-add4-f03f5db5ebef', 5, $q$Prazo de 12 meses vencido sem execução ou laudo/registo da aferição.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0eb5f40e-f708-440e-81cf-4c54040d922d', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 22, null, $q$Os pontos de articulações e pinos estão sendo lubrificados e apresentam ruídos nas operações?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0eb5f40e-f708-440e-81cf-4c54040d922d', 1, $q$Pontos de articulação e pinos sem lubrificação adequada ou ressecados.$q$),
  ('0eb5f40e-f708-440e-81cf-4c54040d922d', 2, $q$Presença de ruídos anormais, estalos, rangidos ou batidas metálicas durante as manobras.$q$),
  ('0eb5f40e-f708-440e-81cf-4c54040d922d', 3, $q$Folga excessiva, desgaste acentuado ou travamento nos pinos/buchas das articulações.$q$),
  ('0eb5f40e-f708-440e-81cf-4c54040d922d', 4, $q$Graxeiras danificadas, obstruídas ou sem retenção adequada de graxa.$q$),
  ('0eb5f40e-f708-440e-81cf-4c54040d922d', 5, $q$Operação mantida mesmo com ruídos anormais ou falta de lubrificação nos pontos críticos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2bb71e76-43e1-41a6-b543-ca24b11a4d78', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 23, null, $q$O rolamento de giro está sendo lubrificado ao menos 2 vezes por semana?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2bb71e76-43e1-41a6-b543-ca24b11a4d78', 1, $q$Lubrificação do rolamento de giro realizada menos de 2 vezes por semana ou sem frequência regular.$q$),
  ('2bb71e76-43e1-41a6-b543-ca24b11a4d78', 2, $q$Ausência de registo ou controle das lubrificações semanais do rolamento de giro.$q$),
  ('2bb71e76-43e1-41a6-b543-ca24b11a4d78', 3, $q$Presença de ruídos, travamento, ressecamento ou folga anormal no giro.$q$),
  ('2bb71e76-43e1-41a6-b543-ca24b11a4d78', 4, $q$Utilização de graxa inadequada ou aplicação incompleta em todo o perímetro do rolamento.$q$),
  ('2bb71e76-43e1-41a6-b543-ca24b11a4d78', 5, $q$Falta de limpeza/remoção de contaminantes antes da lubrificação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('91832b32-bcd5-4aa0-9e09-6e449e1dd8fe', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 24, null, $q$O nível de óleo do redutor está sendo completado a cada dois meses quando está abaixo do nível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('91832b32-bcd5-4aa0-9e09-6e449e1dd8fe', 1, $q$Nível de óleo do redutor abaixo do nível adequado sem reposição/complementação.$q$),
  ('91832b32-bcd5-4aa0-9e09-6e449e1dd8fe', 2, $q$Complementação bimestral (a cada dois meses) não realizada ou sem registo quando necessária.$q$),
  ('91832b32-bcd5-4aa0-9e09-6e449e1dd8fe', 3, $q$Vazamento no redutor, respiro ou retentores provocando perda recorrente de óleo.$q$),
  ('91832b32-bcd5-4aa0-9e09-6e449e1dd8fe', 4, $q$Uso de óleo com viscosidade/especificação incorreta ou contaminado ao completar.$q$),
  ('91832b32-bcd5-4aa0-9e09-6e449e1dd8fe', 5, $q$Bujão de nível/respiro obstruído, danificado ou sem vedação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('eb75df38-3cf5-4272-9f63-00c73d1a654e', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 25, null, $q$Foi realizada inspeção visual nos itens soldados quinzenalmente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('eb75df38-3cf5-4272-9f63-00c73d1a654e', 1, $q$Inspeção visual quinzenal nos itens soldados não realizada ou sem registo.$q$),
  ('eb75df38-3cf5-4272-9f63-00c73d1a654e', 2, $q$Presença de fissuras, trincas, porosidade, corrosão ou deformação em cordões de solda/regiões soldadas.$q$),
  ('eb75df38-3cf5-4272-9f63-00c73d1a654e', 3, $q$Falta de acompanhamento de soldas sujeitas a esforços cíclicos, vibração ou elevação.$q$),
  ('eb75df38-3cf5-4272-9f63-00c73d1a654e', 4, $q$Prazo quinzenal vencido sem verificação visual documentada.$q$),
  ('eb75df38-3cf5-4272-9f63-00c73d1a654e', 5, $q$Ausência de bloqueio/interdição ou reparo adequado ao identificar anomalia em solda.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f74ec904-7824-4d5c-b972-a56163c12cf7', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 26, null, $q$Foram realizadas inspeções do torque de aperto de parafusos e porcas mensalmente de acordo com tabela do manual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f74ec904-7824-4d5c-b972-a56163c12cf7', 1, $q$Inspeção mensal do torque de parafusos e porcas não realizada ou sem registo.$q$),
  ('f74ec904-7824-4d5c-b972-a56163c12cf7', 2, $q$Torque abaixo ou acima dos valores indicados na tabela do manual do equipamento.$q$),
  ('f74ec904-7824-4d5c-b972-a56163c12cf7', 3, $q$Uso de tabela desatualizada, incorreta ou de outro modelo/versão.$q$),
  ('f74ec904-7824-4d5c-b972-a56163c12cf7', 4, $q$Parafusos ou porcas espanados, trincados, enferrujados ou sem elemento de travamento quando exigido.$q$),
  ('f74ec904-7824-4d5c-b972-a56163c12cf7', 5, $q$Ferramenta de torque sem calibração válida ou utilizada de forma inadequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f740daf2-5fc9-4b04-99de-8628e40bcf93', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 27, null, $q$A verificação da isolação elétrica por meio de ensaios elétricos está sendo realizada a cada 1000 horas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f740daf2-5fc9-4b04-99de-8628e40bcf93', 1, $q$Ensaio elétrico de isolação não realizado a cada 1000 horas de operação ou fora do prazo.$q$),
  ('f740daf2-5fc9-4b04-99de-8628e40bcf93', 2, $q$Ausência de certificado, relatório ou laudo válido do ensaio elétrico de isolação.$q$),
  ('f740daf2-5fc9-4b04-99de-8628e40bcf93', 3, $q$Resultado do ensaio elétrico reprovado ou abaixo dos padrões de isolação exigidos.$q$),
  ('f740daf2-5fc9-4b04-99de-8628e40bcf93', 4, $q$Horímetro ou controle de horas não acompanhado para disparar a verificação a cada 1000 horas.$q$),
  ('f740daf2-5fc9-4b04-99de-8628e40bcf93', 5, $q$Equipamento operando em linha viva com ensaio de isolação vencido ou pendente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('666eb1c2-6388-42de-b008-7a859a84e0ed', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 28, null, $q$Todas as atividades de manutenção estão sendo registradas no livro individual do equipamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('666eb1c2-6388-42de-b008-7a859a84e0ed', 1, $q$Atividades de manutenção executadas sem registo no livro individual do equipamento.$q$),
  ('666eb1c2-6388-42de-b008-7a859a84e0ed', 2, $q$Livro individual ausente no veículo/frente de serviço ou extraviado/incompleto.$q$),
  ('666eb1c2-6388-42de-b008-7a859a84e0ed', 3, $q$Registos sem data, descrição clara, assinatura do responsável ou identificação das peças/serviços.$q$),
  ('666eb1c2-6388-42de-b008-7a859a84e0ed', 4, $q$Divergência entre manutenções realizadas e o que consta lançado no livro.$q$),
  ('666eb1c2-6388-42de-b008-7a859a84e0ed', 5, $q$Falta de atualização contínua após intervenções corretivas ou preventivas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('87770f4d-2ed4-4761-88f2-bfdc53286115', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 29, null, $q$No caso de chuvas, gerando umidade na lança, em linhas energizadas a atividade é paralisada?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('87770f4d-2ed4-4761-88f2-bfdc53286115', 1, $q$Atividade em linha energizada mantida ou iniciada durante chuva ou com umidade presente na lança.$q$),
  ('87770f4d-2ed4-4761-88f2-bfdc53286115', 2, $q$Ausência de paralisação imediata quando há ocorrência de chuva ou condição úmida na estrutura isolante.$q$),
  ('87770f4d-2ed4-4761-88f2-bfdc53286115', 3, $q$Falta de critério/verificação das condições climáticas e de umidade antes e durante a intervenção em linha energizada.$q$),
  ('87770f4d-2ed4-4761-88f2-bfdc53286115', 4, $q$Retomada da atividade sem secagem/verificação adequada após chuva ou névoa/umidade intensa.$q$),
  ('87770f4d-2ed4-4761-88f2-bfdc53286115', 5, $q$Descumprimento da ordem de paralisação por chuva em rede energizada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5db1e629-d7dd-4659-9406-6f546b4ad805', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 30, null, $q$A lança está protegida contra intempéries?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5db1e629-d7dd-4659-9406-6f546b4ad805', 1, $q$Lança exposta a sol intenso, chuva, maresia ou poeira sem proteção adequada quando fora de operação.$q$),
  ('5db1e629-d7dd-4659-9406-6f546b4ad805', 2, $q$Proteção/capa da lança rasgada, solta, molhada, deslocada ou mal instalada.$q$),
  ('5db1e629-d7dd-4659-9406-6f546b4ad805', 3, $q$Ausência de proteção contra intempéries durante estacionamento prolongado ou pernoite.$q$),
  ('5db1e629-d7dd-4659-9406-6f546b4ad805', 4, $q$Degradação superficial ou perda de integridade por exposição contínua sem proteção.$q$),
  ('5db1e629-d7dd-4659-9406-6f546b4ad805', 5, $q$Uso de cobertura improvisada ou inadequada para a lança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1822f4d8-33db-4a00-b8bf-604cc32d6f3c', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 31, null, $q$Possui ponto de aterramento com os equipamentos necessários?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1822f4d8-33db-4a00-b8bf-604cc32d6f3c', 1, $q$Ausência de ponto de aterramento ou falta de equipamentos/materiais necessários para aterramento.$q$),
  ('1822f4d8-33db-4a00-b8bf-604cc32d6f3c', 2, $q$Cabos, grampos, hastes, conectores ou varas de aterramento danificados, oxidados, soltos ou incompletos.$q$),
  ('1822f4d8-33db-4a00-b8bf-604cc32d6f3c', 3, $q$Continuidade elétrica ou conexão do aterramento comprometida/insegura.$q$),
  ('1822f4d8-33db-4a00-b8bf-604cc32d6f3c', 4, $q$Equipamentos de aterramento sem inspeção periódica ou incompatíveis com a operação.$q$),
  ('1822f4d8-33db-4a00-b8bf-604cc32d6f3c', 5, $q$Ponto de aterramento inacessível, danificado ou sem identificação adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('09380262-566e-40b4-8792-4e9e2980842e', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 32, null, $q$O para-brisa e o limpador estão em bom estado de uso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('09380262-566e-40b4-8792-4e9e2980842e', 1, $q$Para-brisa trincado, estilhaçado, riscado ou com lascas prejudicando a visão do motorista/operador.$q$),
  ('09380262-566e-40b4-8792-4e9e2980842e', 2, $q$Palhetas do limpador ressecadas, rasgadas, deformadas ou falhando na limpeza do vidro.$q$),
  ('09380262-566e-40b4-8792-4e9e2980842e', 3, $q$Sistema de esguicho/lavador inoperante, entupido, desregulado ou sem fluido.$q$),
  ('09380262-566e-40b4-8792-4e9e2980842e', 4, $q$Motor ou braço do limpador inoperante, com folga ou movimento irregular.$q$),
  ('09380262-566e-40b4-8792-4e9e2980842e', 5, $q$Vedação da borracha do para-brisa ressecada, solta ou permitindo infiltração de água.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8d32f4de-18af-449d-b9bb-7a3e97bf96a4', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 33, null, $q$Os espelhos retrovisores estão isentos de avarias?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8d32f4de-18af-449d-b9bb-7a3e97bf96a4', 1, $q$Espelho retrovisor trincado, quebrado, ausente ou com superfície embaçada/oxidada.$q$),
  ('8d32f4de-18af-449d-b9bb-7a3e97bf96a4', 2, $q$Suporte, haste ou carcaça solta, trincada, empenada ou sem fixação firme.$q$),
  ('8d32f4de-18af-449d-b9bb-7a3e97bf96a4', 3, $q$Regulagem manual ou elétrica travada, inoperante ou perdendo o ajuste com vibração.$q$),
  ('8d32f4de-18af-449d-b9bb-7a3e97bf96a4', 4, $q$Campo de visão prejudicado por sujeira, obstrução ou posicionamento incorreto.$q$),
  ('8d32f4de-18af-449d-b9bb-7a3e97bf96a4', 5, $q$Falta de espelho retrovisor obrigatório em qualquer lado do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cb33afdf-f3fd-461a-8ec4-32f59835197b', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 34, null, $q$Os faróis e as lanternas estão em perfeito estado e funcionando?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cb33afdf-f3fd-461a-8ec4-32f59835197b', 1, $q$Faróis baixos/altos ou lanternas traseiras queimados, apagados ou com falha de funcionamento.$q$),
  ('cb33afdf-f3fd-461a-8ec4-32f59835197b', 2, $q$Lentes trincadas, quebradas, opacas, descoloridas ou cobertas por lama/sujeira.$q$),
  ('cb33afdf-f3fd-461a-8ec4-32f59835197b', 3, $q$Luz de freio, seta (indicador de direção), luz de ré ou luz de posição inoperantes.$q$),
  ('cb33afdf-f3fd-461a-8ec4-32f59835197b', 4, $q$Foco dos faróis desregulado ou iluminação de placa com defeito.$q$),
  ('cb33afdf-f3fd-461a-8ec4-32f59835197b', 5, $q$Chicotes, conectores ou interruptores com mau contato, oxidação ou fiação exposta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('65abbcb5-92ca-4185-850e-9f642bafff8d', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 35, null, $q$Possui assentos fixos com cinto de segurança para todos os ocupantes?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('65abbcb5-92ca-4185-850e-9f642bafff8d', 1, $q$Assento solto, com fixação comprometida, trilho travado ou ajuste defeituoso.$q$),
  ('65abbcb5-92ca-4185-850e-9f642bafff8d', 2, $q$Falta de cinto de segurança em assento ocupado ou previsto para ocupantes.$q$),
  ('65abbcb5-92ca-4185-850e-9f642bafff8d', 3, $q$Cinto desfiado, cortado, torcido, manchado ou com fivela/trava com mau funcionamento.$q$),
  ('65abbcb5-92ca-4185-850e-9f642bafff8d', 4, $q$Retrator do cinto inoperante ou travando indevidamente.$q$),
  ('65abbcb5-92ca-4185-850e-9f642bafff8d', 5, $q$Quantidade de cintos ou assentos inferior ao número de pessoas transportadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('56ab8c2e-4457-4019-afaa-ea0e4fcb548b', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 36, null, $q$Os pneus encontram-se isentos de desgastes e com calibragem adequada?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('56ab8c2e-4457-4019-afaa-ea0e4fcb548b', 1, $q$Banda de rodagem gasta além do limite permitido (TWI atingido ou pneu liso).$q$),
  ('56ab8c2e-4457-4019-afaa-ea0e4fcb548b', 2, $q$Calibragem incorreta (abaixo ou acima da pressão recomendada para o veículo/carga).$q$),
  ('56ab8c2e-4457-4019-afaa-ea0e4fcb548b', 3, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('56ab8c2e-4457-4019-afaa-ea0e4fcb548b', 4, $q$Desgaste irregular acentuado, rodas danificadas ou parafusos/porcas frouxos ou faltando.$q$),
  ('56ab8c2e-4457-4019-afaa-ea0e4fcb548b', 5, $q$Objetos encravados na banda de rodagem ou válvula de enchimento danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ab237059-7ed2-485a-93e5-de074e3fa486', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 37, null, $q$A parte elétrica do veículo encontra-se em boas condições?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ab237059-7ed2-485a-93e5-de074e3fa486', 1, $q$Bornes da bateria oxidados, frouxos, com zinabre ou sem proteção isolante adequada.$q$),
  ('ab237059-7ed2-485a-93e5-de074e3fa486', 2, $q$Bateria estufada, vazando solução ou sem fixação firme no suporte.$q$),
  ('ab237059-7ed2-485a-93e5-de074e3fa486', 3, $q$Fiação elétrica exposta, ressecada, emendada de forma irregular ou sem proteção/conduíte.$q$),
  ('ab237059-7ed2-485a-93e5-de074e3fa486', 4, $q$Fusíveis, relés ou chicotes com mau contato, adaptação ("gambiarra") ou superaquecimento.$q$),
  ('ab237059-7ed2-485a-93e5-de074e3fa486', 5, $q$Falha no alternador, carga da bateria ou sistema de partida/iluminação do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('031dab8b-0861-4106-bca5-580c145d2fac', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 38, null, $q$Possui alarme sonoro de marcha ré?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('031dab8b-0861-4106-bca5-580c145d2fac', 1, $q$Alarme sonoro de marcha ré ausente ou inoperante ao engatar a ré.$q$),
  ('031dab8b-0861-4106-bca5-580c145d2fac', 2, $q$Volume insuficiente ou abafado para alertar em ambiente ruidoso de obra/via.$q$),
  ('031dab8b-0861-4106-bca5-580c145d2fac', 3, $q$Funcionamento intermitente ou falha ao acionar a marcha à ré.$q$),
  ('031dab8b-0861-4106-bca5-580c145d2fac', 4, $q$Dispositivo, alto-falante, sensor ou fiação soltos, danificados ou sem proteção.$q$),
  ('031dab8b-0861-4106-bca5-580c145d2fac', 5, $q$Alarme acionado continuamente sem que a marcha à ré esteja engatada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('96bea85d-48aa-42a7-ae2a-18e57736d183', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 39, null, $q$Tem-se triângulo, chave de roda, estepe e macaco?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('96bea85d-48aa-42a7-ae2a-18e57736d183', 1, $q$Ausência de qualquer um dos itens: triângulo de sinalização, chave de roda, estepe ou macaco.$q$),
  ('96bea85d-48aa-42a7-ae2a-18e57736d183', 2, $q$Estepe murcho, furado, careca, danificado ou sem condições de uso imediato.$q$),
  ('96bea85d-48aa-42a7-ae2a-18e57736d183', 3, $q$Macaco com vazamento, rosca/engrenagem espanada ou sem capacidade para o peso do veículo.$q$),
  ('96bea85d-48aa-42a7-ae2a-18e57736d183', 4, $q$Triângulo quebrado, sem base estável ou com faixa refletiva danificada/apagada.$q$),
  ('96bea85d-48aa-42a7-ae2a-18e57736d183', 5, $q$Chave de roda espanada, empenada ou incompatível com as porcas/parafusos das rodas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('65c1c6a8-7595-4f36-a548-e9b32188a308', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 40, null, $q$A documentação do veículo (CRLV) está em dia?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('65c1c6a8-7595-4f36-a548-e9b32188a308', 1, $q$CRLV do exercício vigente não emitido ou indisponível para apresentação.$q$),
  ('65c1c6a8-7595-4f36-a548-e9b32188a308', 2, $q$Licenciamento anual vencido.$q$),
  ('65c1c6a8-7595-4f36-a548-e9b32188a308', 3, $q$Restrição judicial, administrativa ou bloqueio que impeça a circulação regular.$q$),
  ('65c1c6a8-7595-4f36-a548-e9b32188a308', 4, $q$Divergência entre os dados do CRLV e as características/identificação do veículo.$q$),
  ('65c1c6a8-7595-4f36-a548-e9b32188a308', 5, $q$Alteração de característica do veículo sem regularização documental exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4aae98b7-b11c-49df-a05b-3ff96456a630', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 41, null, $q$O horímetro está funcionando?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4aae98b7-b11c-49df-a05b-3ff96456a630', 1, $q$Horímetro totalmente inoperante ou travado sem contabilizar horas de operação.$q$),
  ('4aae98b7-b11c-49df-a05b-3ff96456a630', 2, $q$Visor/mostrador do horímetro ilegível, trincado, apagado ou com falha de segmentos.$q$),
  ('4aae98b7-b11c-49df-a05b-3ff96456a630', 3, $q$Conexão, sensor ou alimentação elétrica do horímetro com mau contato ou interrompida.$q$),
  ('4aae98b7-b11c-49df-a05b-3ff96456a630', 4, $q$Leitura inconsistente ou perda de registro das horas de trabalho.$q$),
  ('4aae98b7-b11c-49df-a05b-3ff96456a630', 5, $q$Impossibilidade de controlar intervalos de manutenção baseados em horas de uso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3b757aed-0ffd-423d-a33a-5b6ca641a386', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 42, null, $q$Todos os controles claramente identificados quanto a suas funções e protegidos contra uso inadvertido e acidental?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3b757aed-0ffd-423d-a33a-5b6ca641a386', 1, $q$Controles/alavancas/botões sem identificação clara ou com etiquetas/símbolos apagados, trocados ou ilegíveis.$q$),
  ('3b757aed-0ffd-423d-a33a-5b6ca641a386', 2, $q$Ausência de guarda/proteção/trava contra acionamento acidental ou inadvertido dos comandos.$q$),
  ('3b757aed-0ffd-423d-a33a-5b6ca641a386', 3, $q$Proteção ou trava de segurança quebrada, frouxa ou inoperante.$q$),
  ('3b757aed-0ffd-423d-a33a-5b6ca641a386', 4, $q$Identificação ambígua ou confusa entre funções de movimentação/operação.$q$),
  ('3b757aed-0ffd-423d-a33a-5b6ca641a386', 5, $q$Controles expostos a esbarrões involuntários durante o acesso ou movimentação do operador.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5878d506-8571-4a41-a053-2ae865dbe2e5', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 43, null, $q$Há dispositivo de parada de emergência nos comandos superior e inferior, devendo manter-se funcionais em ambos os casos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5878d506-8571-4a41-a053-2ae865dbe2e5', 1, $q$Ausência de dispositivo de parada de emergência no comando superior e/ou no comando inferior.$q$),
  ('5878d506-8571-4a41-a053-2ae865dbe2e5', 2, $q$Botão/chave de emergência emperrado, quebrado, sem retenção ou não interrompendo o funcionamento no teste.$q$),
  ('5878d506-8571-4a41-a053-2ae865dbe2e5', 3, $q$Parada de emergência funcional apenas em um dos comandos (superior ou inferior) e falhando no outro.$q$),
  ('5878d506-8571-4a41-a053-2ae865dbe2e5', 4, $q$Falta de identificação visual clara ou acesso obstruído ao dispositivo de emergência.$q$),
  ('5878d506-8571-4a41-a053-2ae865dbe2e5', 5, $q$Circuito ou fiação da parada de emergência com mau contato ou falha de atuação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('60558076-4d5e-467e-8860-0f8293e42330', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 44, null, $q$Fase Tester$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('60558076-4d5e-467e-8860-0f8293e42330', 1, $q$Equipamento/detector de fase (fase tester) ausente no conjunto de ferramentas da equipe.$q$),
  ('60558076-4d5e-467e-8860-0f8293e42330', 2, $q$Aparelho inoperante, sem bateria, com falha no indicador luminoso/sonoro ou sem resposta no teste.$q$),
  ('60558076-4d5e-467e-8860-0f8293e42330', 3, $q$Pontas de prova, cabos ou isolamento danificados, trincados, expostos ou com mau contato.$q$),
  ('60558076-4d5e-467e-8860-0f8293e42330', 4, $q$Teste de funcionamento pré-uso não realizado ou reprovado antes da atividade.$q$),
  ('60558076-4d5e-467e-8860-0f8293e42330', 5, $q$Equipamento sem classificação/tensão adequada ou sem inspeção/calibração quando exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6d1c6442-60ac-42e5-b13d-d389a4b6f379', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 45, null, $q$Lençol Isolante Inteiriço Classe 2$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6d1c6442-60ac-42e5-b13d-d389a4b6f379', 1, $q$Lençol isolante inteiriço Classe 2 ausente quando necessário para proteção/isolamento.$q$),
  ('6d1c6442-60ac-42e5-b13d-d389a4b6f379', 2, $q$Presença de furos, rasgos, cortes, perfurações, bolhas, ressecamento ou trincas no lençol.$q$),
  ('6d1c6442-60ac-42e5-b13d-d389a4b6f379', 3, $q$Superfície suja, contaminada por óleo/graxa/produtos químicos ou úmida/molhada.$q$),
  ('6d1c6442-60ac-42e5-b13d-d389a4b6f379', 4, $q$Ensaio elétrico/inspeção vencida, etiqueta de classe/identificação ausente ou ilegível, ou indício de dano.$q$),
  ('6d1c6442-60ac-42e5-b13d-d389a4b6f379', 5, $q$Armazenamento ou manuseio inadequado (dobras acentuadas, objetos pontiagudos ou calor excessivo).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f34402ff-58fc-4d3f-832b-06459dec2ba8', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 46, null, $q$Lençol Isolante Partido Classe 2$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f34402ff-58fc-4d3f-832b-06459dec2ba8', 1, $q$Lençol isolante partido Classe 2 ausente ou incompleto quando exigido.$q$),
  ('f34402ff-58fc-4d3f-832b-06459dec2ba8', 2, $q$Rasgos, cortes, perfurações, fissuras, abrasão ou degradação do material isolante.$q$),
  ('f34402ff-58fc-4d3f-832b-06459dec2ba8', 3, $q$Fechamento, encaixe ou fendas comprometidas reduzindo a barreira de isolamento.$q$),
  ('f34402ff-58fc-4d3f-832b-06459dec2ba8', 4, $q$Sujidade, contaminação ou umidade na superfície do lençol.$q$),
  ('f34402ff-58fc-4d3f-832b-06459dec2ba8', 5, $q$Falta de identificação de classe/ensaio válido ou armazenamento incorreto.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('317d64bc-ca54-4893-91e2-01dbafa09720', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 47, null, $q$Liner Isolante (Cesto)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('317d64bc-ca54-4893-91e2-01dbafa09720', 1, $q$Liner isolante do cesto ausente, mal encaixado ou não instalado quando exigido.$q$),
  ('317d64bc-ca54-4893-91e2-01dbafa09720', 2, $q$Trincas, fissuras, perfurações, desgaste acentuado ou deformação no liner.$q$),
  ('317d64bc-ca54-4893-91e2-01dbafa09720', 3, $q$Presença de sujeira condutiva, umidade, água ou resíduos no interior/superfície do liner.$q$),
  ('317d64bc-ca54-4893-91e2-01dbafa09720', 4, $q$Borda superior ou fixação do liner danificada, solta ou comprometendo o isolamento.$q$),
  ('317d64bc-ca54-4893-91e2-01dbafa09720', 5, $q$Falta de inspeção/ensaio elétrico válido ou avaria não comunicada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('91443b86-d7e1-444b-afb1-15fb292b47c9', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 48, null, $q$Lança Isolante 69KV$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('91443b86-d7e1-444b-afb1-15fb292b47c9', 1, $q$Lança isolante de 69 kV com trincas, fissuras, riscos profundos, amassados ou danos na superfície isolante.$q$),
  ('91443b86-d7e1-444b-afb1-15fb292b47c9', 2, $q$Contaminação, sujeira, umidade ou perda das propriedades isolantes da lança.$q$),
  ('91443b86-d7e1-444b-afb1-15fb292b47c9', 3, $q$Ensaio elétrico/manutenção vencido ou sem comprovação de conformidade para 69 kV.$q$),
  ('91443b86-d7e1-444b-afb1-15fb292b47c9', 4, $q$Falha estrutural, folga excessiva ou avaria em componentes/articulações associadas.$q$),
  ('91443b86-d7e1-444b-afb1-15fb292b47c9', 5, $q$Limpeza ou proteção inadequada comprometendo a segurança na classe de tensão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0a99e431-9f5f-4b0b-952b-b7c3a5df8365', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 49, null, $q$LoadBuster$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0a99e431-9f5f-4b0b-952b-b7c3a5df8365', 1, $q$Ferramenta LoadBuster ausente quando necessária para abertura de chave/carga conforme procedimento.$q$),
  ('0a99e431-9f5f-4b0b-952b-b7c3a5df8365', 2, $q$Equipamento danificado, trincado, com mecanismo de atuação travado, frouxo ou com falha operacional.$q$),
  ('0a99e431-9f5f-4b0b-952b-b7c3a5df8365', 3, $q$Isolação/corpo com avarias, sujeira ou umidade comprometendo o uso seguro.$q$),
  ('0a99e431-9f5f-4b0b-952b-b7c3a5df8365', 4, $q$Falta de teste/inspeção prévia, manutenção vencida ou incapacidade de operar na condição prevista.$q$),
  ('0a99e431-9f5f-4b0b-952b-b7c3a5df8365', 5, $q$Utilização fora da especificação ou sem verificação de funcionamento antes da tarefa.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('699de668-8d6f-4aa8-b83e-0fbfe1a3eba0', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 50, null, $q$Luva Isolante Classe 2 20kv$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('699de668-8d6f-4aa8-b83e-0fbfe1a3eba0', 1, $q$Luva isolante Classe 2 (20 kV) ausente ou em número insuficiente para os executantes.$q$),
  ('699de668-8d6f-4aa8-b83e-0fbfe1a3eba0', 2, $q$Presença de furos, cortes, rasgos, perfurações, bolhas, ressecamento ou perda de elasticidade.$q$),
  ('699de668-8d6f-4aa8-b83e-0fbfe1a3eba0', 3, $q$Teste de inflagem (ar) reprovado, vazamento de ar ou dano não identificado antes do uso.$q$),
  ('699de668-8d6f-4aa8-b83e-0fbfe1a3eba0', 4, $q$Contaminação por óleo, graxa, solvente, umidade interna/externa ou falta de luva de cobertura de couro quando exigida.$q$),
  ('699de668-8d6f-4aa8-b83e-0fbfe1a3eba0', 5, $q$Ensaio dielétrico/validade vencido, numeração/classe ilegível ou tamanho inadequado ao trabalhador.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4c001229-4bcf-4dca-b505-22d22b566c18', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 51, null, $q$Luva Isolante Classe 4 40kv$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4c001229-4bcf-4dca-b505-22d22b566c18', 1, $q$Luva isolante Classe 4 (40 kV) ausente ou em quantidade inferior à necessária para a atividade.$q$),
  ('4c001229-4bcf-4dca-b505-22d22b566c18', 2, $q$Furos, rasgos, cortes, fissuras, ressecamento ou degradação visível no material isolante.$q$),
  ('4c001229-4bcf-4dca-b505-22d22b566c18', 3, $q$Falha no teste de inflagem ou vazamento de ar antes da utilização.$q$),
  ('4c001229-4bcf-4dca-b505-22d22b566c18', 4, $q$Sujidade, umidade, contaminação química/oleosa ou uso sem proteção mecânica/cobertura adequada quando aplicável.$q$),
  ('4c001229-4bcf-4dca-b505-22d22b566c18', 5, $q$Ensaio elétrico/inspeção vencido, identificação da classe/tensão ilegível ou ajuste inadequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6c210fe8-6d6a-46cb-9510-982587799ee3', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 52, null, $q$Manga Isolante Classe 2 20kv$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6c210fe8-6d6a-46cb-9510-982587799ee3', 1, $q$Manga isolante Classe 2 (20 kV) ausente ou insuficiente para os trabalhadores envolvidos.$q$),
  ('6c210fe8-6d6a-46cb-9510-982587799ee3', 2, $q$Cortes, rasgos, furos, trincas, ressecamento ou desgaste no corpo da manga.$q$),
  ('6c210fe8-6d6a-46cb-9510-982587799ee3', 3, $q$Presilhas, tiras ou sistemas de fixação danificados, frouxos, ausentes ou causando aperto excessivo/desconforto.$q$),
  ('6c210fe8-6d6a-46cb-9510-982587799ee3', 4, $q$Manga úmida, suja, contaminada por óleo/produtos químicos ou armazenada incorretamente.$q$),
  ('6c210fe8-6d6a-46cb-9510-982587799ee3', 5, $q$Ensaio de isolação vencido, marcação da classe/tensão ausente ou ilegível, ou tamanho inadequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('99c8eab6-5bcc-4f54-99bf-bb3ed360f7bc', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 53, null, $q$Manta Isolante BT$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('99c8eab6-5bcc-4f54-99bf-bb3ed360f7bc', 1, $q$Manta isolante de baixa tensão (BT) ausente quando necessária para isolamento de partes energizadas.$q$),
  ('99c8eab6-5bcc-4f54-99bf-bb3ed360f7bc', 2, $q$Furos, rasgos, cortes, fissuras, ressecamento ou deformação na manta.$q$),
  ('99c8eab6-5bcc-4f54-99bf-bb3ed360f7bc', 3, $q$Manta suja, úmida, contaminada por óleo/graxa ou sem flexibilidade adequada.$q$),
  ('99c8eab6-5bcc-4f54-99bf-bb3ed360f7bc', 4, $q$Fixação instável ou deslocamento fácil sobre o ponto energizado durante a operação.$q$),
  ('99c8eab6-5bcc-4f54-99bf-bb3ed360f7bc', 5, $q$Falta de identificação, inspeção/ensaio vencido ou armazenamento inadequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b7adf301-1b4f-446c-8d12-46178bcdddc8', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 54, null, $q$Mastro de Cruzeta$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b7adf301-1b4f-446c-8d12-46178bcdddc8', 1, $q$Mastro de cruzeta ausente ou incompleto quando exigido para sustentação/elevação/operação.$q$),
  ('b7adf301-1b4f-446c-8d12-46178bcdddc8', 2, $q$Estrutura empenada, trincada, com corrosão severa, soldas comprometidas ou deformação.$q$),
  ('b7adf301-1b4f-446c-8d12-46178bcdddc8', 3, $q$Pinos, travas, parafusos ou conexões com folga excessiva, desgaste ou faltando.$q$),
  ('b7adf301-1b4f-446c-8d12-46178bcdddc8', 4, $q$Fixação ou acoplamento frouxo/instável no equipamento.$q$),
  ('b7adf301-1b4f-446c-8d12-46178bcdddc8', 5, $q$Capacidade ou condição estrutural duvidosa sem inspeção/liberação prévia.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('470d72a1-c6f5-4aeb-9205-196b6804f74a', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 55, null, $q$Suporte By-Pass$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('470d72a1-c6f5-4aeb-9205-196b6804f74a', 1, $q$Suporte de by-pass ausente ou incompleto quando necessário para manobra/derivação.$q$),
  ('470d72a1-c6f5-4aeb-9205-196b6804f74a', 2, $q$Estrutura, grampos, isoladores ou componentes com trincas, empenamentos, corrosão ou folga.$q$),
  ('470d72a1-c6f5-4aeb-9205-196b6804f74a', 3, $q$Fixação frouxa, instável ou sem travamento seguro durante o uso.$q$),
  ('470d72a1-c6f5-4aeb-9205-196b6804f74a', 4, $q$Isolação ou partes condutoras danificadas, sujas ou com mau contato.$q$),
  ('470d72a1-c6f5-4aeb-9205-196b6804f74a', 5, $q$Falta de inspeção prévia ou incompatibilidade com a configuração/tensão da rede.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ce732e42-983d-4613-a710-313684d03b8d', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 56, null, $q$Tesourão Isolado$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ce732e42-983d-4613-a710-313684d03b8d', 1, $q$Tesourão isolado ausente ou indisponível na dotação de ferramentas.$q$),
  ('ce732e42-983d-4613-a710-313684d03b8d', 2, $q$Lâminas cegas, trincadas, empenadas, com folga excessiva ou sem corte limpo/seguro.$q$),
  ('ce732e42-983d-4613-a710-313684d03b8d', 3, $q$Cabo/haste isolante com trincas, riscos profundos, desgaste, sujeira ou umidade.$q$),
  ('ce732e42-983d-4613-a710-313684d03b8d', 4, $q$Articulação ou pino central com folga excessiva, oxidação ou travamento.$q$),
  ('ce732e42-983d-4613-a710-313684d03b8d', 5, $q$Falta de proteção/capa nas lâminas durante transporte/armazenamento ou ensaio/inspeção vencido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d2219d48-5c70-434b-9c42-d4518b2697e8', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 57, null, $q$Vara de Manobra Seccionável Elemento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d2219d48-5c70-434b-9c42-d4518b2697e8', 1, $q$Elementos da vara de manobra seccionável ausentes, incompletos ou incompatíveis entre si.$q$),
  ('d2219d48-5c70-434b-9c42-d4518b2697e8', 2, $q$Tubo isolante com trincas, fissuras, riscos profundos, desgaste superficial, sujeira ou umidade.$q$),
  ('d2219d48-5c70-434b-9c42-d4518b2697e8', 3, $q$Engates/travas entre elementos com folga excessiva, travamento difícil ou sem engate seguro.$q$),
  ('d2219d48-5c70-434b-9c42-d4518b2697e8', 4, $q$Cabeçote/ponta de manobra danificado, frouxo, oxidado ou sem fixação firme.$q$),
  ('d2219d48-5c70-434b-9c42-d4518b2697e8', 5, $q$Ensaio elétrico/inspeção vencido ou armazenamento sem proteção/bolsa adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c84850a3-e778-4544-981d-32cce19a7267', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 58, null, $q$Banqueta Isolada$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c84850a3-e778-4544-981d-32cce19a7267', 1, $q$Banqueta isolada ausente quando necessária para isolação do trabalhador em relação ao solo.$q$),
  ('c84850a3-e778-4544-981d-32cce19a7267', 2, $q$Pés, isoladores ou base com trincas, fissuras, desgaste excessivo, sujidade ou umidade.$q$),
  ('c84850a3-e778-4544-981d-32cce19a7267', 3, $q$Estrutura instável, com balanço, folga ou pés de apoio danificados/faltando.$q$),
  ('c84850a3-e778-4544-981d-32cce19a7267', 4, $q$Superfície superior escorregadia, danificada ou sem aderência segura.$q$),
  ('c84850a3-e778-4544-981d-32cce19a7267', 5, $q$Ensaio elétrico/inspeção vencido ou capacidade/tensão não verificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e713b744-bda2-4b00-adfa-9ffee7dba2f7', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 59, null, $q$Bastão Pega Tudo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e713b744-bda2-4b00-adfa-9ffee7dba2f7', 1, $q$Bastão "pega tudo" ausente ou sem os acessórios/ganchos necessários para a operação.$q$),
  ('e713b744-bda2-4b00-adfa-9ffee7dba2f7', 2, $q$Haste isolante com trincas, fissuras, arranhões profundos, sujeira ou umidade.$q$),
  ('e713b744-bda2-4b00-adfa-9ffee7dba2f7', 3, $q$Mecanismo de acionamento/trava/garra emperrado, frouxo, com folga ou falhando no travamento.$q$),
  ('e713b744-bda2-4b00-adfa-9ffee7dba2f7', 4, $q$Ponteira ou conexão com desgaste excessivo, oxidação ou fixação insegura.$q$),
  ('e713b744-bda2-4b00-adfa-9ffee7dba2f7', 5, $q$Ensaio elétrico/inspeção vencido ou falta de proteção/acondicionamento adequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e5a8e939-6a44-4445-8098-8f4b0ad78bca', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 60, null, $q$Cobertura Flexível Condutor Classe 2$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e5a8e939-6a44-4445-8098-8f4b0ad78bca', 1, $q$Cobertura flexível para condutor Classe 2 ausente ou em quantidade insuficiente.$q$),
  ('e5a8e939-6a44-4445-8098-8f4b0ad78bca', 2, $q$Rasgos, cortes, perfurações, fissuras, ressecamento ou degradação do material isolante.$q$),
  ('e5a8e939-6a44-4445-8098-8f4b0ad78bca', 3, $q$Fechamento ou encaixe comprometido, abrindo ou não envolvendo adequadamente o condutor.$q$),
  ('e5a8e939-6a44-4445-8098-8f4b0ad78bca', 4, $q$Cobertura suja, contaminada por óleo/resíduos ou úmida/molhada.$q$),
  ('e5a8e939-6a44-4445-8098-8f4b0ad78bca', 5, $q$Ensaio/inspeção vencido, identificação de classe ilegível ou armazenamento inadequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ea1c1aef-fc5c-446c-8d41-1641f74d73ee', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 61, null, $q$Cobertura Rígida Circular 300mm$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ea1c1aef-fc5c-446c-8d41-1641f74d73ee', 1, $q$Cobertura rígida circular de 300 mm ausente ou incompleta quando exigida.$q$),
  ('ea1c1aef-fc5c-446c-8d41-1641f74d73ee', 2, $q$Trincas, fissuras, quebras, empenamentos ou perda de rigidez/integridade na peça.$q$),
  ('ea1c1aef-fc5c-446c-8d41-1641f74d73ee', 3, $q$Sistema de travamento/fechamento danificado, solto ou sem retenção segura.$q$),
  ('ea1c1aef-fc5c-446c-8d41-1641f74d73ee', 4, $q$Sujidade, contaminação superficial ou umidade comprometendo o isolamento.$q$),
  ('ea1c1aef-fc5c-446c-8d41-1641f74d73ee', 5, $q$Falta de identificação/inspeção válida ou armazenamento inadequado com risco de quebra.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bb8e0f11-9fb7-405f-ad2a-940866cb988b', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 62, null, $q$Cobertura Rígida Circular 600mm$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bb8e0f11-9fb7-405f-ad2a-940866cb988b', 1, $q$Cobertura rígida circular de 600 mm ausente ou indisponível para a aplicação prevista.$q$),
  ('bb8e0f11-9fb7-405f-ad2a-940866cb988b', 2, $q$Fissuras, trincas, lascas, deformações ou avarias estruturais no corpo rígido.$q$),
  ('bb8e0f11-9fb7-405f-ad2a-940866cb988b', 3, $q$Travas ou fechos com defeito, folga ou risco de abertura acidental durante o uso.$q$),
  ('bb8e0f11-9fb7-405f-ad2a-940866cb988b', 4, $q$Superfície suja, engordurada, úmida ou degradada.$q$),
  ('bb8e0f11-9fb7-405f-ad2a-940866cb988b', 5, $q$Ausência de inspeção/ensaio válido ou acondicionamento inseguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('dd89419a-6c22-4af3-90b1-25140d90269b', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 63, null, $q$Cobertura Rígida Circular 1800mm$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('dd89419a-6c22-4af3-90b1-25140d90269b', 1, $q$Cobertura rígida circular de 1800 mm ausente ou sem condições de uso no local.$q$),
  ('dd89419a-6c22-4af3-90b1-25140d90269b', 2, $q$Trincas, fissuras, empenamentos, quebras ou pontos de fragilidade ao longo do comprimento.$q$),
  ('dd89419a-6c22-4af3-90b1-25140d90269b', 3, $q$Dispositivos de travamento/junção avariados, frouxos ou inoperantes.$q$),
  ('dd89419a-6c22-4af3-90b1-25140d90269b', 4, $q$Contaminação, poeira condutiva, umidade ou danos superficiais.$q$),
  ('dd89419a-6c22-4af3-90b1-25140d90269b', 5, $q$Falta de inspeção/ensaio válido ou manuseio/transporte inadequado gerando risco de queda/quebra.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2e916a20-8972-41e1-9253-b8daa24c6189', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 64, null, $q$Cobertura Rígida Condutor MT$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2e916a20-8972-41e1-9253-b8daa24c6189', 1, $q$Cobertura rígida para condutor de média tensão (MT) ausente ou insuficiente.$q$),
  ('2e916a20-8972-41e1-9253-b8daa24c6189', 2, $q$Trincas, fissuras, perfurações, quebras ou desgaste comprometendo a isolação em MT.$q$),
  ('2e916a20-8972-41e1-9253-b8daa24c6189', 3, $q$Fechamento ou trava sem engate firme, permitindo deslocamento ou exposição do condutor.$q$),
  ('2e916a20-8972-41e1-9253-b8daa24c6189', 4, $q$Sujidade, umidade ou contaminação na superfície isolante.$q$),
  ('2e916a20-8972-41e1-9253-b8daa24c6189', 5, $q$Ensaio/inspeção vencido ou incompatibilidade com o diâmetro/classe do condutor.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0fc313b1-b3fe-4f97-bacd-520c09995739', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 65, null, $q$Cruzeta Auxiliar$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0fc313b1-b3fe-4f97-bacd-520c09995739', 1, $q$Cruzeta auxiliar ausente ou incompleta quando necessária para a configuração/operação.$q$),
  ('0fc313b1-b3fe-4f97-bacd-520c09995739', 2, $q$Estrutura empenada, trincada, com corrosão severa, soldas comprometidas ou deformação.$q$),
  ('0fc313b1-b3fe-4f97-bacd-520c09995739', 3, $q$Ferragens, pinos, parafusos ou travas frouxos, desgastados, danificados ou faltando.$q$),
  ('0fc313b1-b3fe-4f97-bacd-520c09995739', 4, $q$Fixação instável ou sem resistência/alinhamento adequado.$q$),
  ('0fc313b1-b3fe-4f97-bacd-520c09995739', 5, $q$Falta de inspeção visual prévia ou avaria estrutural não tratada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c7a67fa0-cafa-4dcf-b381-93a6b4aacb4f', 'ac5b4dc6-298b-4655-8bac-b7a9372eb0a5', 66, null, $q$Detector de Tensão AT$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c7a67fa0-cafa-4dcf-b381-93a6b4aacb4f', 1, $q$Detector de tensão de alta tensão (AT) ausente ou indisponível para a equipe.$q$),
  ('c7a67fa0-cafa-4dcf-b381-93a6b4aacb4f', 2, $q$Aparelho inoperante, sem bateria/carga, com falha no sinal sonoro/luminoso ou sem resposta no autoteste.$q$),
  ('c7a67fa0-cafa-4dcf-b381-93a6b4aacb4f', 3, $q$Isolação, corpo, ponta de contato ou compartimento de bateria trincados, soltos ou danificados.$q$),
  ('c7a67fa0-cafa-4dcf-b381-93a6b4aacb4f', 4, $q$Calibração/ensaio/verificação vencida ou autoteste pré-uso não realizado/reprovado.$q$),
  ('c7a67fa0-cafa-4dcf-b381-93a6b4aacb4f', 5, $q$Faixa de tensão inadequada para a AT envolvida ou operação sem verificação de funcionamento.$q$);

-- FOR.CL.GOU.021 — Alojamento (32 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 'FOR.CL.GOU.021', $q$Alojamento$q$, $q$Alojamento$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Alojamento$q$)), 'diaria', false, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aca58309-6451-4a5c-9735-2ecbaa053554', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 1, null, $q$Piso revestido de material resistente, lavável e antiderrapante$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aca58309-6451-4a5c-9735-2ecbaa053554', 1, $q$Piso com revestimento não antiderrapante ou muito liso/escorregadio (especialmente em áreas molhadas ou de circulação).$q$),
  ('aca58309-6451-4a5c-9735-2ecbaa053554', 2, $q$Piso com trincas, rachaduras, lascas, desníveis, buracos ou placas soltas.$q$),
  ('aca58309-6451-4a5c-9735-2ecbaa053554', 3, $q$Revestimento poroso, desgastado ou de material não lavável/difícil higienização.$q$),
  ('aca58309-6451-4a5c-9735-2ecbaa053554', 4, $q$Acúmulo de água empoçada, gordura, lama ou sujidade incrustada por falha de caimento ou limpeza.$q$),
  ('aca58309-6451-4a5c-9735-2ecbaa053554', 5, $q$Rodapés ou junções danificadas permitindo infiltração ou acúmulo de resíduos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8d148c80-2481-47b4-8eed-d97470c6ae13', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 2, null, $q$Paredes com pintura em cores claras, laváveis$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8d148c80-2481-47b4-8eed-d97470c6ae13', 1, $q$Paredes com pintura escura ou sem acabamento em cor clara conforme exigido.$q$),
  ('8d148c80-2481-47b4-8eed-d97470c6ae13', 2, $q$Superfície com tinta descascada, empolada, manchada, mofada ou com infiltração de umidade.$q$),
  ('8d148c80-2481-47b4-8eed-d97470c6ae13', 3, $q$Acabamento não lavável ou degradado que impeça limpeza/higienização adequada.$q$),
  ('8d148c80-2481-47b4-8eed-d97470c6ae13', 4, $q$Fissuras, trincas, furos ou danos mecânicos nas paredes.$q$),
  ('8d148c80-2481-47b4-8eed-d97470c6ae13', 5, $q$Sujidade generalizada, riscos ou respingos não removidos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b9ef0b2d-cb93-455c-9f0f-6961824d1da1', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 3, null, $q$Ventilação natural e/ou sistema de ventilação adequada$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b9ef0b2d-cb93-455c-9f0f-6961824d1da1', 1, $q$Ambientes sem janelas/aberturas eficientes e sem ventilação mecânica/forçada adequada.$q$),
  ('b9ef0b2d-cb93-455c-9f0f-6961824d1da1', 2, $q$Janelas travadas, emperradas, sem abertura suficiente ou bloqueadas por móveis/cortinas/objetos.$q$),
  ('b9ef0b2d-cb93-455c-9f0f-6961824d1da1', 3, $q$Ventiladores, exaustores ou sistemas de climatização/ventilação inoperantes, com ruído anormal ou sem vazão suficiente.$q$),
  ('b9ef0b2d-cb93-455c-9f0f-6961824d1da1', 4, $q$Ar abafado, quente, com odor desagradável ou renovação de ar insuficiente para a ocupação do espaço.$q$),
  ('b9ef0b2d-cb93-455c-9f0f-6961824d1da1', 5, $q$Filtros ou grades de ventilação obstruídos por poeira ou sujidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('811d5039-2b11-491b-8242-5d2013ba3527', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 4, null, $q$Iluminação suficiente (natural e artificial)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('811d5039-2b11-491b-8242-5d2013ba3527', 1, $q$Iluminação artificial insuficiente, com lâmpadas/luminárias queimadas, piscando ou em quantidade inadequada.$q$),
  ('811d5039-2b11-491b-8242-5d2013ba3527', 2, $q$Ausência de iluminação natural adequada durante o dia ou aberturas obstruídas.$q$),
  ('811d5039-2b11-491b-8242-5d2013ba3527', 3, $q$Luminárias com difusor/proteção trincada, solta, suja ou com risco elétrico.$q$),
  ('811d5039-2b11-491b-8242-5d2013ba3527', 4, $q$Falta de iluminação de emergência ou de circulação em corredores/áreas comuns quando aplicável.$q$),
  ('811d5039-2b11-491b-8242-5d2013ba3527', 5, $q$Sombras excessivas ou ofuscamento comprometendo a visibilidade e a segurança nos ambientes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f056c0a6-89b0-41f0-a18d-cc26af01a6dc', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 5, null, $q$Saídas de emergência desobstruídas e sinalizadas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f056c0a6-89b0-41f0-a18d-cc26af01a6dc', 1, $q$Saída de emergência bloqueada ou obstruída por móveis, camas, caixas, equipamentos, lixo ou materiais.$q$),
  ('f056c0a6-89b0-41f0-a18d-cc26af01a6dc', 2, $q$Ausência de placa ou sinalização visual clara indicando a saída de emergência e/ou rota de fuga.$q$),
  ('f056c0a6-89b0-41f0-a18d-cc26af01a6dc', 3, $q$Porta de saída de emergência trancada com chave/cadeado, emperrada ou abrindo no sentido incorreto/com dificuldade.$q$),
  ('f056c0a6-89b0-41f0-a18d-cc26af01a6dc', 4, $q$Sinalização apagada, danificada, mal posicionada ou sem visibilidade em baixa luminosidade.$q$),
  ('f056c0a6-89b0-41f0-a18d-cc26af01a6dc', 5, $q$Caminho até a saída de emergência estreito, escorregadio ou com obstáculos que atrasem a evacuação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0408f99d-5b38-4d64-914d-2513a51ba0f8', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 6, null, $q$Extintores e equipamentos de combate a incêndio em locais acessíveis$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0408f99d-5b38-4d64-914d-2513a51ba0f8', 1, $q$Extintor ou equipamento de combate a incêndio ausente no alojamento ou em área exigida.$q$),
  ('0408f99d-5b38-4d64-914d-2513a51ba0f8', 2, $q$Acesso ao extintor obstruído por objetos, materiais ou equipamentos, ou instalado em local elevado/difícil alcance.$q$),
  ('0408f99d-5b38-4d64-914d-2513a51ba0f8', 3, $q$Carga ou inspeção/manutenção do extintor com prazo de validade vencido ou manômetro fora da faixa adequada.$q$),
  ('0408f99d-5b38-4d64-914d-2513a51ba0f8', 4, $q$Lacre rompido/ausente, mangueira/difusor avariado, suporte solto ou sem sinalização indicativa.$q$),
  ('0408f99d-5b38-4d64-914d-2513a51ba0f8', 5, $q$Tipo de extintor incompatível com os riscos presentes no alojamento ou mangueiras/hidrantes (quando existentes) sem condições de uso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('72ccb6a5-3388-487e-b8af-10bd93f9ec99', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 7, null, $q$Instalações elétricas protegidas, aterradas e em boas condições$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('72ccb6a5-3388-487e-b8af-10bd93f9ec99', 1, $q$Fiação elétrica exposta, desencapada, ressecada, emendada de forma irregular ou sem eletroduto/canaleta de proteção.$q$),
  ('72ccb6a5-3388-487e-b8af-10bd93f9ec99', 2, $q$Ausência de aterramento adequado ou falha na proteção elétrica (ex.: disjuntores/DR ausentes, inoperantes ou mal dimensionados).$q$),
  ('72ccb6a5-3388-487e-b8af-10bd93f9ec99', 3, $q$Tomadas, interruptores ou quadros elétricos com tampa faltando, quebrada, solta, aquecendo ou com faíscas/mau contato.$q$),
  ('72ccb6a5-3388-487e-b8af-10bd93f9ec99', 4, $q$Uso de extensões improvisadas, benjamins/T's sobrecarregados ou cabos passando em áreas molhadas/de passagem sem proteção.$q$),
  ('72ccb6a5-3388-487e-b8af-10bd93f9ec99', 5, $q$Quadro elétrico sem identificação dos circuitos, destravado ou com acesso facilitado indevidamente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a224e23d-08cc-41ca-aefd-ade4e9b4001c', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 8, null, $q$Beliches com distância mínima de 1,20m entre as camas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a224e23d-08cc-41ca-aefd-ade4e9b4001c', 1, $q$Distância entre beliches/camas inferior a 1,20 m.$q$),
  ('a224e23d-08cc-41ca-aefd-ade4e9b4001c', 2, $q$Beliches encostados uns aos outros ou com espaço de circulação reduzido comprometendo acesso e segurança.$q$),
  ('a224e23d-08cc-41ca-aefd-ade4e9b4001c', 3, $q$Medição irregular devido a reorganização não autorizada ou inclusão de cama extra no dormitório.$q$),
  ('a224e23d-08cc-41ca-aefd-ade4e9b4001c', 4, $q$Dificuldade de saída/circulação ou risco de impacto entre ocupantes por proximidade excessiva.$q$),
  ('a224e23d-08cc-41ca-aefd-ade4e9b4001c', 5, $q$Ausência de verificação/conformidade do layout dos dormitórios frente ao limite mínimo de 1,20 m.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7eedf73c-aff4-4e7d-ad6a-8bb5cf079f6c', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 9, null, $q$Altura mínima do pé-direito: 2,50m$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7eedf73c-aff4-4e7d-ad6a-8bb5cf079f6c', 1, $q$Pé-direito com altura inferior a 2,50 m no alojamento/dormitórios.$q$),
  ('7eedf73c-aff4-4e7d-ad6a-8bb5cf079f6c', 2, $q$Rebaixamento de teto, forro, vigas ou tubulações reduzindo a altura livre abaixo de 2,50 m na área de circulação/permanência.$q$),
  ('7eedf73c-aff4-4e7d-ad6a-8bb5cf079f6c', 3, $q$Sensação de confinamento, calor excessivo ou dificuldade de ventilação associada ao pé-direito baixo.$q$),
  ('7eedf73c-aff4-4e7d-ad6a-8bb5cf079f6c', 4, $q$Risco de batida de cabeça ou interferência com beliches/luminárias por altura insuficiente.$q$),
  ('7eedf73c-aff4-4e7d-ad6a-8bb5cf079f6c', 5, $q$Alteração estrutural ou de forro sem conformidade com a altura mínima exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('558a627f-0ed9-44eb-b9cf-aeb84b545687', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 10, null, $q$Área mínima por trabalhador: 3,00 m²$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('558a627f-0ed9-44eb-b9cf-aeb84b545687', 1, $q$Área útil disponível por trabalhador inferior a 3,00 m² no dormitório/alojamento.$q$),
  ('558a627f-0ed9-44eb-b9cf-aeb84b545687', 2, $q$Excesso de camas ou ocupantes acima da capacidade permitida para a metragem do ambiente.$q$),
  ('558a627f-0ed9-44eb-b9cf-aeb84b545687', 3, $q$Área comprometida por acúmulo de móveis, volumes ou objetos que reduzam o espaço útil por pessoa.$q$),
  ('558a627f-0ed9-44eb-b9cf-aeb84b545687', 4, $q$Falta de controle/dimensionamento da lotação máxima de cada quarto/alojamento.$q$),
  ('558a627f-0ed9-44eb-b9cf-aeb84b545687', 5, $q$Sobrelotação temporária sem realocação adequada dos trabalhadores.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d57c944c-a36f-4daa-8b44-7e0392233cf8', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 11, null, $q$Colchões e camas em bom estado e com dimensão adequada$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d57c944c-a36f-4daa-8b44-7e0392233cf8', 1, $q$Colchão deformado, afundado, com molas/espuma vencida, rasgado, manchado ou sem firmeza.$q$),
  ('d57c944c-a36f-4daa-8b44-7e0392233cf8', 2, $q$Dimensão da cama ou colchão inadequada/incompatível com o padrão exigido ou com o tamanho dos usuários.$q$),
  ('d57c944c-a36f-4daa-8b44-7e0392233cf8', 3, $q$Estrutura da cama/beliche bamba, rangendo, trincada, enferrujada, sem travamento ou sem escada/proteção lateral quando aplicável.$q$),
  ('d57c944c-a36f-4daa-8b44-7e0392233cf8', 4, $q$Colchão úmido, mofado, sujo ou sem capa/proteção higiênica adequada.$q$),
  ('d57c944c-a36f-4daa-8b44-7e0392233cf8', 5, $q$Falta de cama ou colchão para algum trabalhador alojado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('04aa5a0f-7883-4e9c-96b4-eb2c2bae2f8f', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 12, null, $q$Armário individual para cada trabalhador$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('04aa5a0f-7883-4e9c-96b4-eb2c2bae2f8f', 1, $q$Ausência de armário individual para um ou mais trabalhadores alojados.$q$),
  ('04aa5a0f-7883-4e9c-96b4-eb2c2bae2f8f', 2, $q$Armário com porta empenada, dobradiça quebrada, trava/fecho defeituoso ou sem possibilidade de cadeado/segurança.$q$),
  ('04aa5a0f-7883-4e9c-96b4-eb2c2bae2f8f', 3, $q$Interior do armário sujo, úmido, enferrujado, mofado ou com prateleiras/cabideiro quebrados.$q$),
  ('04aa5a0f-7883-4e9c-96b4-eb2c2bae2f8f', 4, $q$Armário com tamanho insuficiente para guardar pertences e roupas de forma organizada.$q$),
  ('04aa5a0f-7883-4e9c-96b4-eb2c2bae2f8f', 5, $q$Armário solto, instável ou danificado estruturalmente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('14d2e671-4a90-4e06-bd5b-f4ef66d6ca24', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 13, null, $q$Roupa de cama limpa e em boas condições$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('14d2e671-4a90-4e06-bd5b-f4ef66d6ca24', 1, $q$Roupa de cama (lençóis, fronhas, cobertores) suja, manchada, com odor ou sem lavagem/higienização recente.$q$),
  ('14d2e671-4a90-4e06-bd5b-f4ef66d6ca24', 2, $q$Peças rasgadas, desfiadas, furadas, desgastadas ou em mau estado de conservação.$q$),
  ('14d2e671-4a90-4e06-bd5b-f4ef66d6ca24', 3, $q$Falta de roupa de cama completa ou reserva/troca periódica disponível para os trabalhadores.$q$),
  ('14d2e671-4a90-4e06-bd5b-f4ef66d6ca24', 4, $q$Roupa de cama úmida, mal seca ou armazenada em local sujo/úmido.$q$),
  ('14d2e671-4a90-4e06-bd5b-f4ef66d6ca24', 5, $q$Material de qualidade inadequada ou insuficiente para as condições do local.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('595b17f3-6c44-4c24-9c75-707c9d3216eb', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 14, null, $q$Separação entre áreas femininas e masculinas, se aplicável$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('595b17f3-6c44-4c24-9c75-707c9d3216eb', 1, $q$Ausência de separação adequada entre áreas/dormitórios/sanitários femininos e masculinos quando há ocupação mista.$q$),
  ('595b17f3-6c44-4c24-9c75-707c9d3216eb', 2, $q$Falta de privacidade visual ou de acesso restrito/identificado entre os espaços feminino e masculino.$q$),
  ('595b17f3-6c44-4c24-9c75-707c9d3216eb', 3, $q$Compartilhamento indevido de dormitórios ou instalações sanitárias sem separação prevista.$q$),
  ('595b17f3-6c44-4c24-9c75-707c9d3216eb', 4, $q$Sinalização ou identificação das áreas feminina e masculina ausente, confusa ou desrespeitada.$q$),
  ('595b17f3-6c44-4c24-9c75-707c9d3216eb', 5, $q$Falha no controle de acesso ou de organização das áreas separadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('657df336-62bb-4245-b013-c5a3ecf72277', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 15, null, $q$Banheiros com sanitários em número suficiente (1 para cada 10 trabalhadores)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('657df336-62bb-4245-b013-c5a3ecf72277', 1, $q$Quantidade de vasos sanitários/bacias inferior à proporção de 1 para cada 10 trabalhadores.$q$),
  ('657df336-62bb-4245-b013-c5a3ecf72277', 2, $q$Vaso sanitário entupido, sem descarga funcional, vazando, trincado ou sem assento/tampa em boas condições.$q$),
  ('657df336-62bb-4245-b013-c5a3ecf72277', 3, $q$Falta de privacidade (porta sem trinco/fecho, divisória baixa ou danificada).$q$),
  ('657df336-62bb-4245-b013-c5a3ecf72277', 4, $q$Sanitários interditados ou fora de uso reduzindo a disponibilidade abaixo do mínimo exigido.$q$),
  ('657df336-62bb-4245-b013-c5a3ecf72277', 5, $q$Aumento do efetivo no alojamento sem ampliação correspondente dos sanitários.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('15ca4c39-8b9b-445a-b807-925b08441e94', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 16, null, $q$Instalações com lavatórios e espelhos adequados$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('15ca4c39-8b9b-445a-b807-925b08441e94', 1, $q$Lavatórios/pias ausentes, entupidos, vazando, trincados ou com torneira quebrada/sem água.$q$),
  ('15ca4c39-8b9b-445a-b807-925b08441e94', 2, $q$Espelhos ausentes, trincados, quebrados, manchados ou em altura/posição inadequada.$q$),
  ('15ca4c39-8b9b-445a-b807-925b08441e94', 3, $q$Lavatórios em quantidade insuficiente ou sem escoamento/sifão adequado.$q$),
  ('15ca4c39-8b9b-445a-b807-925b08441e94', 4, $q$Bancada ou suporte do lavatório/espelho solto, danificado ou sem higienização.$q$),
  ('15ca4c39-8b9b-445a-b807-925b08441e94', 5, $q$Falta de limpeza ou acúmulo de água/resíduos ao redor das pias.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0aac687f-deec-41a8-b0b6-40be5a3bdfb6', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 17, null, $q$Duchas/chuveiros em número suficiente (1 para cada 10 trabalhadores)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0aac687f-deec-41a8-b0b6-40be5a3bdfb6', 1, $q$Quantidade de duchas/chuveiros inferior à proporção de 1 para cada 10 trabalhadores.$q$),
  ('0aac687f-deec-41a8-b0b6-40be5a3bdfb6', 2, $q$Chuveiro queimado, entupido, vazando, com jato fraco/irregular ou sem água/aquecimento quando aplicável.$q$),
  ('0aac687f-deec-41a8-b0b6-40be5a3bdfb6', 3, $q$Ralo entupido ou sem escoamento causando alagamento/acúmulo de água no box.$q$),
  ('0aac687f-deec-41a8-b0b6-40be5a3bdfb6', 4, $q$Risco elétrico (ex.: fiação exposta ou instalação irregular em chuveiro elétrico).$q$),
  ('0aac687f-deec-41a8-b0b6-40be5a3bdfb6', 5, $q$Chuveiros interditados ou sem divisória/cortina/porta adequada para privacidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('114b2fd7-ec11-4c10-aa84-e3a483da125b', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 18, null, $q$Ventilação e iluminação nos sanitários$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('114b2fd7-ec11-4c10-aa84-e3a483da125b', 1, $q$Banheiros/sanitários sem ventilação natural ou exaustão/ventilação mecânica eficaz, retendo umidade e odores.$q$),
  ('114b2fd7-ec11-4c10-aa84-e3a483da125b', 2, $q$Iluminação ausente, fraca, com lâmpada queimada ou luminária sem proteção contra umidade.$q$),
  ('114b2fd7-ec11-4c10-aa84-e3a483da125b', 3, $q$Interruptor ou instalação elétrica nos sanitários sem proteção adequada contra respingos/umidade.$q$),
  ('114b2fd7-ec11-4c10-aa84-e3a483da125b', 4, $q$Mofo, umidade excessiva ou condensação nas paredes/teto por ventilação deficiente.$q$),
  ('114b2fd7-ec11-4c10-aa84-e3a483da125b', 5, $q$Ventilador/exaustor do sanitário desligado, quebrado ou obstruído.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7bb82c71-2137-4329-b93e-872b1b87935c', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 19, null, $q$Limpeza periódica das instalações sanitárias$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7bb82c71-2137-4329-b93e-872b1b87935c', 1, $q$Sanitários sujos, com resíduos, mau cheiro, piso engordurado/molhado ou falta de limpeza na rotina prevista.$q$),
  ('7bb82c71-2137-4329-b93e-872b1b87935c', 2, $q$Cronograma ou registo de limpeza sanitária ausente, atrasado ou não cumprido.$q$),
  ('7bb82c71-2137-4329-b93e-872b1b87935c', 3, $q$Falta de higienização de vasos sanitários, pias, chuveiros, ralos, portas e maçanetas.$q$),
  ('7bb82c71-2137-4329-b93e-872b1b87935c', 4, $q$Lixeiras dos sanitários transbordando ou sem troca regular.$q$),
  ('7bb82c71-2137-4329-b93e-872b1b87935c', 5, $q$Aspecto insalubre ou condições precárias de higiene nos banheiros.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('133e0037-1322-4053-ba49-e108f3b12f5e', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 20, null, $q$Disponibilidade de papel higiênico, sabonete e toalhas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('133e0037-1322-4053-ba49-e108f3b12f5e', 1, $q$Falta de papel higiênico nos sanitários ou dispenser vazio/danificado.$q$),
  ('133e0037-1322-4053-ba49-e108f3b12f5e', 2, $q$Ausência de sabonete (líquido ou em barra) nos lavatórios ou saboneteira vazia/quebrada.$q$),
  ('133e0037-1322-4053-ba49-e108f3b12f5e', 3, $q$Falta de toalhas de papel ou toalhas adequadas (ou toalheiro/secador indisponível/inoperante quando aplicável).$q$),
  ('133e0037-1322-4053-ba49-e108f3b12f5e', 4, $q$Reposição irregular deixando os insumos acabarem durante o uso.$q$),
  ('133e0037-1322-4053-ba49-e108f3b12f5e', 5, $q$Itens armazenados ou disponibilizados sem higiene ou em local molhado/inadequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('770cce60-a427-4ca7-a9b1-52c0a9ebc238', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 21, null, $q$Bebedouros com água potável e filtrada, em número adequado$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('770cce60-a427-4ca7-a9b1-52c0a9ebc238', 1, $q$Ausência de bebedouro ou quantidade insuficiente para atender os trabalhadores do alojamento.$q$),
  ('770cce60-a427-4ca7-a9b1-52c0a9ebc238', 2, $q$Água sem filtragem adequada, com gosto/odor/cor alterados ou sem potabilidade comprovada/manutenção do filtro.$q$),
  ('770cce60-a427-4ca7-a9b1-52c0a9ebc238', 3, $q$Bebedouro desligado, sem refrigeração quando aplicável, vazando, com torneira quebrada ou sujo.$q$),
  ('770cce60-a427-4ca7-a9b1-52c0a9ebc238', 4, $q$Filtro com vida útil/troca vencida ou sem registo de higienização e análise/controle da água.$q$),
  ('770cce60-a427-4ca7-a9b1-52c0a9ebc238', 5, $q$Copos descartáveis ou recipiente adequado indisponíveis junto ao bebedouro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('38c751b6-5f57-43ee-8fc7-596f9273546b', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 22, null, $q$Cozinha ou refeitório limpos e organizados$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('38c751b6-5f57-43ee-8fc7-596f9273546b', 1, $q$Cozinha ou refeitório com sujeira, restos de alimentos, gordura, piso sujo ou mesas/bancadas sem higienização.$q$),
  ('38c751b6-5f57-43ee-8fc7-596f9273546b', 2, $q$Utensílios, panelas, pratos, talheres ou equipamentos sujos, mal guardados ou sem organização.$q$),
  ('38c751b6-5f57-43ee-8fc7-596f9273546b', 3, $q$Desorganização geral, objetos fora do lugar, caixas/insumos espalhados ou falta de fluxo limpo/organizado.$q$),
  ('38c751b6-5f57-43ee-8fc7-596f9273546b', 4, $q$Ausência de limpeza periódica ou acúmulo de lixo/resíduos na cozinha ou refeitório.$q$),
  ('38c751b6-5f57-43ee-8fc7-596f9273546b', 5, $q$Condições de higiene comprometidas favorecendo contaminação alimentar ou atração de pragas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('95943e48-787d-4b1d-9f9c-582e684e1a19', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 23, null, $q$Equipamentos de conservação de alimentos em boas condições (geladeira, freezer, etc.)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('95943e48-787d-4b1d-9f9c-582e684e1a19', 1, $q$Geladeira, freezer ou refrigerador com temperatura inadequada (não resfria/não congela corretamente).$q$),
  ('95943e48-787d-4b1d-9f9c-582e684e1a19', 2, $q$Equipamento sujo por dentro ou por fora, com mofo, derramamento de líquidos, mau odor ou acúmulo excessivo de gelo.$q$),
  ('95943e48-787d-4b1d-9f9c-582e684e1a19', 3, $q$Borracha de vedação da porta rasgada, ressecada ou sem vedação firme, ou porta/prateleira quebrada.$q$),
  ('95943e48-787d-4b1d-9f9c-582e684e1a19', 4, $q$Vazamento de água/fluido, ruído excessivo ou falha elétrica/fiação danificada.$q$),
  ('95943e48-787d-4b1d-9f9c-582e684e1a19', 5, $q$Alimentos mal acondicionados, sem identificação/validade ou armazenados em equipamento sem higiene adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('045a2ec1-16cf-4608-9542-af48f218e4e9', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 24, null, $q$Disponibilidade de local para refeições separado dos dormitórios$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('045a2ec1-16cf-4608-9542-af48f218e4e9', 1, $q$Ausência de local específico para refeições separado dos dormitórios (trabalhadores fazendo refeições dentro dos quartos).$q$),
  ('045a2ec1-16cf-4608-9542-af48f218e4e9', 2, $q$Área de refeições integrada ou sem separação física adequada em relação aos dormitórios.$q$),
  ('045a2ec1-16cf-4608-9542-af48f218e4e9', 3, $q$Local de refeições sem assentos/mesas adequadas ou em condições insalubres.$q$),
  ('045a2ec1-16cf-4608-9542-af48f218e4e9', 4, $q$Restos de comida e odores de alimentos presentes nos dormitórios por falta de área separada.$q$),
  ('045a2ec1-16cf-4608-9542-af48f218e4e9', 5, $q$Uso indevido dos dormitórios como refeitório sem controle ou estrutura apropriada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('05c5f488-278f-4f4e-80bd-77631a28eb1f', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 25, null, $q$Água potável disponível e em quantidade suficiente$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('05c5f488-278f-4f4e-80bd-77631a28eb1f', 1, $q$Falta de água potável ou interrupção/racionamento sem abastecimento alternativo seguro.$q$),
  ('05c5f488-278f-4f4e-80bd-77631a28eb1f', 2, $q$Quantidade de água potável insuficiente para a demanda de consumo, higiene e preparo de alimentos dos ocupantes.$q$),
  ('05c5f488-278f-4f4e-80bd-77631a28eb1f', 3, $q$Reservatório/caixa d'água sem tampa, sujo, com infiltração, sem limpeza/higienização periódica ou sem potabilidade.$q$),
  ('05c5f488-278f-4f4e-80bd-77631a28eb1f', 4, $q$Alteração nas características da água (turva, colorida, com odor/sabor estranho) ou ausência de controle de qualidade.$q$),
  ('05c5f488-278f-4f4e-80bd-77631a28eb1f', 5, $q$Pressão ou vazão insuficiente comprometendo o fornecimento contínuo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ce8b65f0-7d6a-4a0f-a045-e26a334d06ff', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 26, null, $q$Depósito para lixo, com tampa e esvaziamento regular$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ce8b65f0-7d6a-4a0f-a045-e26a334d06ff', 1, $q$Depósito/lixeira sem tampa, com tampa quebrada ou que não feche adequadamente.$q$),
  ('ce8b65f0-7d6a-4a0f-a045-e26a334d06ff', 2, $q$Lixeira transbordando ou sem esvaziamento regular, gerando acúmulo de lixo e mau odor.$q$),
  ('ce8b65f0-7d6a-4a0f-a045-e26a334d06ff', 3, $q$Depósito danificado, furado, vazando chorume/líquidos ou sem higienização periódica.$q$),
  ('ce8b65f0-7d6a-4a0f-a045-e26a334d06ff', 4, $q$Tampa mantida aberta de forma contínua permitindo acesso de insetos, roedores ou animais.$q$),
  ('ce8b65f0-7d6a-4a0f-a045-e26a334d06ff', 5, $q$Quantidade ou capacidade do depósito insuficiente para o volume de resíduos gerados.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d9bbb1f7-7da6-406e-9de0-cf5089876cfc', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 27, null, $q$Destinação correta de lixo e resíduos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d9bbb1f7-7da6-406e-9de0-cf5089876cfc', 1, $q$Descarte de lixo ou resíduos em local inadequado, a céu aberto, no solo, em áreas verdes ou fora da coleta/destinação correta.$q$),
  ('d9bbb1f7-7da6-406e-9de0-cf5089876cfc', 2, $q$Mistura de resíduos incompatíveis ou falta de segregação quando exigida (comum, reciclável, orgânico, perigoso/contaminado).$q$),
  ('d9bbb1f7-7da6-406e-9de0-cf5089876cfc', 3, $q$Ausência de registo, comprovante ou destinação ambientalmente adequada conforme procedimento/legislação.$q$),
  ('d9bbb1f7-7da6-406e-9de0-cf5089876cfc', 4, $q$Resíduos acumulados na área externa ou interna aguardando destinação de forma irregular/insegura.$q$),
  ('d9bbb1f7-7da6-406e-9de0-cf5089876cfc', 5, $q$Falta de orientação ou descumprimento do fluxo correto de descarte pelos ocupantes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9403985b-fac3-49e1-8fad-36035eeb2801', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 28, null, $q$Controle de pragas e vetores no alojamento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9403985b-fac3-49e1-8fad-36035eeb2801', 1, $q$Evidência de presença de insetos (baratas, mosquitos, formigas), roedores (ratos) ou outros vetores/pragas no alojamento.$q$),
  ('9403985b-fac3-49e1-8fad-36035eeb2801', 2, $q$Ausência de programa, serviço ou registo de dedetização/desratização/controle de pragas dentro do prazo.$q$),
  ('9403985b-fac3-49e1-8fad-36035eeb2801', 3, $q$Frestas, ralos sem tela/fecho, aberturas ou acúmulo de lixo/restos favorecendo a entrada e proliferação de pragas.$q$),
  ('9403985b-fac3-49e1-8fad-36035eeb2801', 4, $q$Armadilhas ou dispositivos de controle danificados, ausentes ou sem acompanhamento.$q$),
  ('9403985b-fac3-49e1-8fad-36035eeb2801', 5, $q$Falta de ação corretiva após identificação de vestígios ou ocorrência de pragas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('16625d57-ef04-4c0c-b9bb-cab4556c6c51', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 29, null, $q$Manutenção preventiva das instalações (elétrica, hidráulica, etc.)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('16625d57-ef04-4c0c-b9bb-cab4556c6c51', 1, $q$Ausência de plano, cronograma ou registo de manutenção preventiva das instalações elétricas, hidráulicas ou prediais.$q$),
  ('16625d57-ef04-4c0c-b9bb-cab4556c6c51', 2, $q$Manutenções preventivas vencidas ou atrasadas sem execução ou justificativa formal.$q$),
  ('16625d57-ef04-4c0c-b9bb-cab4556c6c51', 3, $q$Falhas recorrentes em instalações hidráulicas (vazamentos, registros travados, tubulações) ou elétricas sem prevenção.$q$),
  ('16625d57-ef04-4c0c-b9bb-cab4556c6c51', 4, $q$Componentes desgastados ou degradados por falta de acompanhamento preventivo.$q$),
  ('16625d57-ef04-4c0c-b9bb-cab4556c6c51', 5, $q$Intervenções realizadas sem registo técnico ou sem verificação de qualidade após o serviço.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e0dec680-d8d6-46df-bd37-346863cd500b', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 30, null, $q$As dimensões mínimas das camas são de 0,80m (oitenta centímetros) por 1,90m (um metro e noventa centímetros), dispondo ainda de colchão com densidade D-28?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e0dec680-d8d6-46df-bd37-346863cd500b', 1, $q$Camas com largura inferior a 0,80 m ou comprimento inferior a 1,90 m.$q$),
  ('e0dec680-d8d6-46df-bd37-346863cd500b', 2, $q$Colchões com densidade diferente/inferior a D-28 ou sem comprovação/etiqueta/especificação compatível com D-28.$q$),
  ('e0dec680-d8d6-46df-bd37-346863cd500b', 3, $q$Colchão deformado, afundado ou sem as condições mínimas de densidade/suporte exigidas.$q$),
  ('e0dec680-d8d6-46df-bd37-346863cd500b', 4, $q$Divergência entre o padrão das camas/colchões instalados e as dimensões/densidade mínimas previstas.$q$),
  ('e0dec680-d8d6-46df-bd37-346863cd500b', 5, $q$Presença de camas/colchões avulsos ou antigos fora da especificação sem substituição.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a81d3a32-53a7-4a95-b8c3-8e39763f91f6', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 31, null, $q$As camas dispõem de lençol, fronha e travesseiro, bem como cobertor, quando as condições climáticas assim o exigirem, e estes são higienizados semanalmente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a81d3a32-53a7-4a95-b8c3-8e39763f91f6', 1, $q$Falta de lençol, fronha, travesseiro ou cobertor (quando exigido pelas condições climáticas).$q$),
  ('a81d3a32-53a7-4a95-b8c3-8e39763f91f6', 2, $q$Higienização não realizada semanalmente ou sem controle/frequência adequada de lavagem.$q$),
  ('a81d3a32-53a7-4a95-b8c3-8e39763f91f6', 3, $q$Itens sujos, manchados, com odor, úmidos ou em mau estado de conservação.$q$),
  ('a81d3a32-53a7-4a95-b8c3-8e39763f91f6', 4, $q$Travesseiro sem capa/fronha limpa, deformado, embolorado ou sem higienização periódica.$q$),
  ('a81d3a32-53a7-4a95-b8c3-8e39763f91f6', 5, $q$Ausência de reposição/troca semanal ou falta de disponibilização aos trabalhadores.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('351c41a2-20c6-48da-9691-3126133ddc96', '1e65884f-a1a9-4ae1-a5cb-2576c705a8f7', 32, null, $q$Animais no ambiente de trabalho?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('351c41a2-20c6-48da-9691-3126133ddc96', 1, $q$Presença de animais domésticos, silvestres ou de criação no alojamento/ambiente de trabalho.$q$),
  ('351c41a2-20c6-48da-9691-3126133ddc96', 2, $q$Acesso de animais não autorizados às áreas internas, dormitórios, cozinha ou refeitório.$q$),
  ('351c41a2-20c6-48da-9691-3126133ddc96', 3, $q$Risco de mordedura, arranhão, alergia, contaminação ou transmissão de zoonoses pela presença de animais.$q$),
  ('351c41a2-20c6-48da-9691-3126133ddc96', 4, $q$Falta de isolamento, contenção ou controle de acesso impedindo a entrada de animais.$q$),
  ('351c41a2-20c6-48da-9691-3126133ddc96', 5, $q$Vestígios de animais (fezes, pelos, pegadas) ou descumprimento da restrição no local.$q$);

-- FOR.CL.GOU.022 — Equipamentos de guindar (cinta, cabo de aço e manilha) (16 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('ee06198d-adde-428a-98a3-b7bb0f26cacd', 'FOR.CL.GOU.022', $q$Equipamentos de guindar (cinta, cabo de aço e manilha)$q$, $q$Içamento de cargas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Içamento de cargas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('adbde110-6539-431a-9849-d588b9f6cdae', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 1, $q$Cinta$q$, $q$Olhal$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('adbde110-6539-431a-9849-d588b9f6cdae', 1, $q$Rasgos, cortes ou abrasão severa na área interna ou nas bordas do olhal.$q$),
  ('adbde110-6539-431a-9849-d588b9f6cdae', 2, $q$Costuras de reforço ou de fechamento do olhal rompidas, soltas ou desfiadas.$q$),
  ('adbde110-6539-431a-9849-d588b9f6cdae', 3, $q$Deformação permanente ou esmagamento causado por uso em pinos/ganchos de diâmetro inadequado.$q$),
  ('adbde110-6539-431a-9849-d588b9f6cdae', 4, $q$Queimaduras químicas, térmicas ou sinais de derretimento/chamuscamento nas fibras do olhal.$q$),
  ('adbde110-6539-431a-9849-d588b9f6cdae', 5, $q$Presença de nós, torções fixas ou sujeira incrustada/rígida que comprometa a flexibilidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('09e3183b-7795-4293-8278-323b76bf9fd3', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 2, $q$Cinta$q$, $q$Costura em geral$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('09e3183b-7795-4293-8278-323b76bf9fd3', 1, $q$Linhas da costura rompidas, puxadas, desfiadas ou cortadas em qualquer ponto do corpo da cinta.$q$),
  ('09e3183b-7795-4293-8278-323b76bf9fd3', 2, $q$Falha ou abertura nos pontos de costura principais (sustentação) ou de reforço.$q$),
  ('09e3183b-7795-4293-8278-323b76bf9fd3', 3, $q$Desgaste por abrasão severa deixando a costura exposta e fragilizada.$q$),
  ('09e3183b-7795-4293-8278-323b76bf9fd3', 4, $q$Degradação química ou biológica (mofo, umidade excessiva, produtos ácidos/alcalinos) enfraquecendo os fios.$q$),
  ('09e3183b-7795-4293-8278-323b76bf9fd3', 5, $q$Tentativa de reparo ou costura improvisada fora do fabricante original.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0360cd38-5cae-4100-a996-8fc60afa68e7', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 3, $q$Cinta$q$, $q$Etiqueta informativa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0360cd38-5cae-4100-a996-8fc60afa68e7', 1, $q$Etiqueta de identificação ausente ou arrancada da cinta.$q$),
  ('0360cd38-5cae-4100-a996-8fc60afa68e7', 2, $q$Informações essenciais (capacidade de carga/CMT, fator de segurança, material, fabricante, data) apagadas ou ilegíveis.$q$),
  ('0360cd38-5cae-4100-a996-8fc60afa68e7', 3, $q$Etiqueta rasgada, queimada ou coberta por tinta/óleo impedindo a leitura segura.$q$),
  ('0360cd38-5cae-4100-a996-8fc60afa68e7', 4, $q$Divergência entre a cor/capacidade indicada na etiqueta e o padrão/norma do fabricante.$q$),
  ('0360cd38-5cae-4100-a996-8fc60afa68e7', 5, $q$Ausência de número de série (NS) para rastreabilidade e controle de inspeção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6940ba95-90ae-47d4-bbcd-206e18761dd8', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 4, $q$Cinta$q$, $q$Corte em seu corpo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6940ba95-90ae-47d4-bbcd-206e18761dd8', 1, $q$Cortes transversais ou longitudinais nas bordas ou no centro do corpo da cinta.$q$),
  ('6940ba95-90ae-47d4-bbcd-206e18761dd8', 2, $q$Perfurações, furos ou penetração de objetos pontiagudos nas fibras.$q$),
  ('6940ba95-90ae-47d4-bbcd-206e18761dd8', 3, $q$Desfiamento excessivo ou abrasão profunda atingindo as camadas internas de carga.$q$),
  ('6940ba95-90ae-47d4-bbcd-206e18761dd8', 4, $q$Sinais de esmagamento, cisalhamento ou dano por contato com cantos vivos sem proteção.$q$),
  ('6940ba95-90ae-47d4-bbcd-206e18761dd8', 5, $q$Marcas de queimadura (faíscas de solda, calor excessivo ou atrito).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4e06b50c-0e62-4e93-a501-4e240c3a97ad', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 5, $q$Cinta$q$, $q$Capa de proteção$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4e06b50c-0e62-4e93-a501-4e240c3a97ad', 1, $q$Ausência de capa/luva de proteção quando a cinta é utilizada em contato com cantos vivos ou superfícies abrasivas.$q$),
  ('4e06b50c-0e62-4e93-a501-4e240c3a97ad', 2, $q$Capa de proteção rasgada, furada, cortada ou excessivamente desgastada.$q$),
  ('4e06b50c-0e62-4e93-a501-4e240c3a97ad', 3, $q$Capa solta, deslocada ou sem fixação adequada deixando a cinta exposta no ponto de apoio.$q$),
  ('4e06b50c-0e62-4e93-a501-4e240c3a97ad', 4, $q$Material da capa inadequado ou sem resistência suficiente para o tipo de carga/atrito.$q$),
  ('4e06b50c-0e62-4e93-a501-4e240c3a97ad', 5, $q$Acúmulo de sujeira abrasiva, limalhas ou resíduos cortantes entre a capa e a cinta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0654d412-6b38-4d7e-92fa-693f16399cdc', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 6, $q$Cabo de aço$q$, $q$Existência de gaiola$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0654d412-6b38-4d7e-92fa-693f16399cdc', 1, $q$Formação de "gaiola de passarinho" (abertura/afastamento das pernas externas em relação à alma) por alívio brusco de tensão.$q$),
  ('0654d412-6b38-4d7e-92fa-693f16399cdc', 2, $q$Distorção severa na geometria do cabo impedindo o enrolamento ou passagem correta nas polias.$q$),
  ('0654d412-6b38-4d7e-92fa-693f16399cdc', 3, $q$Alma do cabo saltada ou exposta para fora das pernas.$q$),
  ('0654d412-6b38-4d7e-92fa-693f16399cdc', 4, $q$Desequilíbrio de torção evidenciado por ondulação ou deformação estrutural localizada.$q$),
  ('0654d412-6b38-4d7e-92fa-693f16399cdc', 5, $q$Continuidade de uso do cabo após ocorrência de impacto ou choque mecânico que gerou a gaiola.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('11b56c34-7dc2-49d9-9ba9-2b58fd0b5a06', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 7, $q$Cabo de aço$q$, $q$Existência de amassamento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('11b56c34-7dc2-49d9-9ba9-2b58fd0b5a06', 1, $q$Esmagamento ou achatamento transversal do cabo alterando seu formato circular.$q$),
  ('11b56c34-7dc2-49d9-9ba9-2b58fd0b5a06', 2, $q$Amassamento severo por sobreposição irregular no tambor do guincho ou esmagamento por carga/veículo.$q$),
  ('11b56c34-7dc2-49d9-9ba9-2b58fd0b5a06', 3, $q$Redução acentuada do diâmetro nominal na região amassada.$q$),
  ('11b56c34-7dc2-49d9-9ba9-2b58fd0b5a06', 4, $q$Deformação das pernas impedindo a acomodação adequada em ganchos, olhais ou roldanas.$q$),
  ('11b56c34-7dc2-49d9-9ba9-2b58fd0b5a06', 5, $q$Presença de vincos ou marcas profundas de impacto mecânico.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e8ae25eb-1533-4d67-85e0-25289220ec75', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 8, $q$Cabo de aço$q$, $q$Existência de corrosão$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e8ae25eb-1533-4d67-85e0-25289220ec75', 1, $q$Oxidação/ferrugem severa (corrosão externa) com perda visível de material nos arames.$q$),
  ('e8ae25eb-1533-4d67-85e0-25289220ec75', 2, $q$Sinais de corrosão interna (pó avermelhado/escuro saindo entre as pernas ou rigidez anormal).$q$),
  ('e8ae25eb-1533-4d67-85e0-25289220ec75', 3, $q$Corrosão por pites (perfurações/cavidades) enfraquecendo a resistência metálica.$q$),
  ('e8ae25eb-1533-4d67-85e0-25289220ec75', 4, $q$Ausência de lubrificação adequada favorecendo o avanço da oxidação e desgaste por atrito.$q$),
  ('e8ae25eb-1533-4d67-85e0-25289220ec75', 5, $q$Degradação química acelerada por exposição a ambientes salinos, ácidos ou contaminantes sem proteção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c3f74972-dd46-4486-8cdb-cf61fa3769ee', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 9, $q$Cabo de aço$q$, $q$Desgaste$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c3f74972-dd46-4486-8cdb-cf61fa3769ee', 1, $q$Desgaste por abrasão nos arames externos reduzindo o diâmetro do cabo além do limite permitido (geralmente acima de 10% do nominal, conforme norma).$q$),
  ('c3f74972-dd46-4486-8cdb-cf61fa3769ee', 2, $q$Polimento ou achatamento acentuado na superfície dos arames por atrito contínuo em roldanas ou cantos.$q$),
  ('c3f74972-dd46-4486-8cdb-cf61fa3769ee', 3, $q$Folga excessiva entre as pernas indicando desgaste interno severo.$q$),
  ('c3f74972-dd46-4486-8cdb-cf61fa3769ee', 4, $q$Perda de flexibilidade ou enrijecimento localizado devido ao atrito interno sem lubrificação.$q$),
  ('c3f74972-dd46-4486-8cdb-cf61fa3769ee', 5, $q$Desgaste desigual acentuado em trechos específicos de dobra ou amarração.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d3dd7edc-1f09-41fe-8c6f-20aceb45ef18', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 10, $q$Cabo de aço$q$, $q$Arame arrebentado e dobra$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d3dd7edc-1f09-41fe-8c6f-20aceb45ef18', 1, $q$Quantidade de arames partidos/arrebentados acima do limite máximo admissível pela norma aplicável (em um passo ou em um determinado comprimento).$q$),
  ('d3dd7edc-1f09-41fe-8c6f-20aceb45ef18', 2, $q$Presença de arames partidos concentrados na mesma perna ou na região próxima aos terminais/soquetes.$q$),
  ('d3dd7edc-1f09-41fe-8c6f-20aceb45ef18', 3, $q$Existência de dobras acentuadas, "nós" ou "cocas" (torção permanente) que danifiquem a estrutura das pernas.$q$),
  ('d3dd7edc-1f09-41fe-8c6f-20aceb45ef18', 4, $q$Arames soltos/salientes ("farpas") oferecendo risco de corte às mãos do operador/sinaleiro.$q$),
  ('d3dd7edc-1f09-41fe-8c6f-20aceb45ef18', 5, $q$Fratura por fadiga devido a flexões repetitivas em polias com diâmetro inadequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9145cee3-ebc5-4399-bdab-91e6c1b8dcdd', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 11, $q$Manilha$q$, $q$Corrosão$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9145cee3-ebc5-4399-bdab-91e6c1b8dcdd', 1, $q$Presença de ferrugem/oxidação severa no corpo ou no pino da manilha.$q$),
  ('9145cee3-ebc5-4399-bdab-91e6c1b8dcdd', 2, $q$Corrosão por pites (cavidades) ou escamação reduzindo a secção transversal da peça.$q$),
  ('9145cee3-ebc5-4399-bdab-91e6c1b8dcdd', 3, $q$Corrosão travando o pino roscado e impedindo o aperto ou desmontagem normal.$q$),
  ('9145cee3-ebc5-4399-bdab-91e6c1b8dcdd', 4, $q$Perda do revestimento protetor (galvanização/pintura) expondo o aço à degradação rápida.$q$),
  ('9145cee3-ebc5-4399-bdab-91e6c1b8dcdd', 5, $q$Contaminação química ou marinha sem limpeza e conservação adequadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b5ca7b2b-9a8a-4136-a5f7-ad58660b5429', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 12, $q$Manilha$q$, $q$Trinco$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b5ca7b2b-9a8a-4136-a5f7-ad58660b5429', 1, $q$Presença de trincas, fissuras ou fendas visíveis no arco (corpo) da manilha.$q$),
  ('b5ca7b2b-9a8a-4136-a5f7-ad58660b5429', 2, $q$Trincas localizadas nas regiões de maior concentração de tensão (olhais, curvas ou base da rosca).$q$),
  ('b5ca7b2b-9a8a-4136-a5f7-ad58660b5429', 3, $q$Lascas, sulcos profundos ou sinais de início de fratura por fadiga.$q$),
  ('b5ca7b2b-9a8a-4136-a5f7-ad58660b5429', 4, $q$Pontos de solda, preenchimentos ou aquecimento não autorizado indicando tentativa de reparo em trinca.$q$),
  ('b5ca7b2b-9a8a-4136-a5f7-ad58660b5429', 5, $q$Sinais de escoamento ou abertura de fissuras em ensaio visual ou não destrutivo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('99e2ca49-436b-47ff-b5e0-109252ae1d30', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 13, $q$Manilha$q$, $q$A abertura da manilha está fora do seu formato original?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('99e2ca49-436b-47ff-b5e0-109252ae1d30', 1, $q$Abertura entre os olhais alargada/estirada devido a sobrecarga ou esforço lateral indevido.$q$),
  ('99e2ca49-436b-47ff-b5e0-109252ae1d30', 2, $q$Corpo/arco da manilha torcido, empenado ou desalinhado em relação ao eixo original.$q$),
  ('99e2ca49-436b-47ff-b5e0-109252ae1d30', 3, $q$Desgaste acentuado no topo do arco ou na região dos olhais alterando as dimensões geométricas.$q$),
  ('99e2ca49-436b-47ff-b5e0-109252ae1d30', 4, $q$Deformação impedindo o encaixe livre e alinhado do pino entre os dois olhais.$q$),
  ('99e2ca49-436b-47ff-b5e0-109252ae1d30', 5, $q$Uso de manilha com abertura forçada ou modificada artesanalmente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9fd3c46e-e9a9-4533-bcd1-e1626df04316', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 14, $q$Manilha$q$, $q$As dimensões do pino estão comprometidas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9fd3c46e-e9a9-4533-bcd1-e1626df04316', 1, $q$Pino desgastado ou com redução de diâmetro (afinamento) na região central de apoio da carga.$q$),
  ('9fd3c46e-e9a9-4533-bcd1-e1626df04316', 2, $q$Pino empenado, torto ou torcido dificultando o rosqueamento ou a passagem pelos olhais.$q$),
  ('9fd3c46e-e9a9-4533-bcd1-e1626df04316', 3, $q$Folga excessiva entre o pino e os olhais da manilha.$q$),
  ('9fd3c46e-e9a9-4533-bcd1-e1626df04316', 4, $q$Utilização de pino improvisado (parafuso comum, barra de ferro) em substituição ao pino original do fabricante.$q$),
  ('9fd3c46e-e9a9-4533-bcd1-e1626df04316', 5, $q$Pino com deformação na cabeça/olhal impedindo o aperto ou travamento adequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('06039062-0e20-4d84-a772-a86f24781868', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 15, $q$Manilha$q$, $q$A rosca do pino está danificada?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('06039062-0e20-4d84-a772-a86f24781868', 1, $q$Fios de rosca espanados, amassados, achatados ou corroídos impedindo o aperto firme.$q$),
  ('06039062-0e20-4d84-a772-a86f24781868', 2, $q$Dificuldade ou travamento ao rosquear o pino até o final do curso (encosto total).$q$),
  ('06039062-0e20-4d84-a772-a86f24781868', 3, $q$Ausência de porca ou contrapino/cupilha de segurança em manilhas do tipo pino com porca e trava.$q$),
  ('06039062-0e20-4d84-a772-a86f24781868', 4, $q$Folga excessiva na rosca permitindo o desrosqueamento acidental durante a movimentação.$q$),
  ('06039062-0e20-4d84-a772-a86f24781868', 5, $q$Danos mecânicos na rosca interna do olhal da manilha comprometendo o travamento do pino.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6c0dabfe-2b66-426d-8a0f-a8e9c52c0cbe', 'ee06198d-adde-428a-98a3-b7bb0f26cacd', 16, $q$Manilha$q$, $q$A manilha tem identificação visível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6c0dabfe-2b66-426d-8a0f-a8e9c52c0cbe', 1, $q$Ausência de gravação ou marcação em alto/baixo relevo no corpo ou no pino da manilha.$q$),
  ('6c0dabfe-2b66-426d-8a0f-a8e9c52c0cbe', 2, $q$Carga Máxima de Trabalho (CMT / WLL) apagada, corroída, coberta por tinta ou ilegível.$q$),
  ('6c0dabfe-2b66-426d-8a0f-a8e9c52c0cbe', 3, $q$Falta de identificação do fabricante, grau do aço ou diâmetro nominal.$q$),
  ('6c0dabfe-2b66-426d-8a0f-a8e9c52c0cbe', 4, $q$Ausência de número de série (NS) ou marcação de rastreabilidade para controle de inspeção.$q$),
  ('6c0dabfe-2b66-426d-8a0f-a8e9c52c0cbe', 5, $q$Divergência entre a identificação gravada no corpo da manilha e a especificação do pino utilizado.$q$);

-- FOR.CL.GOU.023 — Ferramentas portáteis (18 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 'FOR.CL.GOU.023', $q$Ferramentas portáteis$q$, $q$Equipamentos e ferramentas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Equipamentos e ferramentas$q$)), 'diaria', true, $q$Vale para martelete, esmerilhadeira, furadeira, serra circular, lixadeira, martelete perfurador/rompedor e similares. Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8063c76c-5f9a-47fe-a34a-62c222c2aa0b', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 1, null, $q$IDENTIFICAÇÃO, INTEGRIDADE ESTRUTURAL E LIMPEZA GERAL$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8063c76c-5f9a-47fe-a34a-62c222c2aa0b', 1, $q$Carcaça trincada, quebrada, com frestas ou sem identificação/patrimônio legível.$q$),
  ('8063c76c-5f9a-47fe-a34a-62c222c2aa0b', 2, $q$Acúmulo excessivo de pó, graxa, óleo, cavacos ou umidade comprometendo o uso.$q$),
  ('8063c76c-5f9a-47fe-a34a-62c222c2aa0b', 3, $q$Parafusos da carcaça faltando, frouxos ou espanados.$q$),
  ('8063c76c-5f9a-47fe-a34a-62c222c2aa0b', 4, $q$Peças estruturais empenadas ou com desgaste severo.$q$),
  ('8063c76c-5f9a-47fe-a34a-62c222c2aa0b', 5, $q$Ferramenta sem condição física segura de operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cf33818e-d201-461b-99b0-5dc3fc1ca209', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 2, null, $q$Empunhaduras, cabos auxiliares e ergonomia$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cf33818e-d201-461b-99b0-5dc3fc1ca209', 1, $q$Empunhadura principal ou auxiliar ausente, trincada, solta ou danificada.$q$),
  ('cf33818e-d201-461b-99b0-5dc3fc1ca209', 2, $q$Revestimento antiderrapante desgastado, liso ou solto.$q$),
  ('cf33818e-d201-461b-99b0-5dc3fc1ca209', 3, $q$Rosca ou ponto de fixação do cabo auxiliar espanado ou sem firmeza.$q$),
  ('cf33818e-d201-461b-99b0-5dc3fc1ca209', 4, $q$Posicionamento/ajuste da empunhadura comprometido ou inseguro.$q$),
  ('cf33818e-d201-461b-99b0-5dc3fc1ca209', 5, $q$Dificuldade de empunhadura firme e estável durante o manuseio.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c34112c2-1ef7-42de-ba2f-3a32e92593a1', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 3, null, $q$Gatilho, chave liga/desliga e trava de segurança$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c34112c2-1ef7-42de-ba2f-3a32e92593a1', 1, $q$Gatilho ou chave liga/desliga travado, emperrado ou com retorno falho.$q$),
  ('c34112c2-1ef7-42de-ba2f-3a32e92593a1', 2, $q$Trava de segurança do gatilho inoperante, quebrada ou ausente quando exigida.$q$),
  ('c34112c2-1ef7-42de-ba2f-3a32e92593a1', 3, $q$Acionamento falhando, com mau contato ou disparando sem comando.$q$),
  ('c34112c2-1ef7-42de-ba2f-3a32e92593a1', 4, $q$Botão/chave com frestas, trincas ou sem proteção contra acionamento acidental.$q$),
  ('c34112c2-1ef7-42de-ba2f-3a32e92593a1', 5, $q$Falha no desligamento imediato da ferramenta quando solto o comando.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('80d39240-b6cd-4abf-aafe-b634c6a16475', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 4, null, $q$Dispositivos de proteção e guarda (coifa, capa, protetor de disco/lâmina)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('80d39240-b6cd-4abf-aafe-b634c6a16475', 1, $q$Coifa ou protetor de disco/lâmina/parte móvel ausente ou removido.$q$),
  ('80d39240-b6cd-4abf-aafe-b634c6a16475', 2, $q$Protetor trincado, empenado, solto ou com ajuste/travamento defeituoso.$q$),
  ('80d39240-b6cd-4abf-aafe-b634c6a16475', 3, $q$Guarda móvel/retrátil travada ou não retornando à posição de proteção.$q$),
  ('80d39240-b6cd-4abf-aafe-b634c6a16475', 4, $q$Modificação ou corte não autorizado na proteção original do fabricante.$q$),
  ('80d39240-b6cd-4abf-aafe-b634c6a16475', 5, $q$Área de corte ou peça rotativa exposta além do limite seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('65b607d0-049c-48c4-96f5-2a08550abc21', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 5, null, $q$Sistema de fixação e acoplamento da ferramenta de trabalho (mandril, bucha, flange, porca, engate)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('65b607d0-049c-48c4-96f5-2a08550abc21', 1, $q$Mandril, bucha, flange, porca de aperto ou engate rápido com folga excessiva ou desgaste.$q$),
  ('65b607d0-049c-48c4-96f5-2a08550abc21', 2, $q$Rosca danificada, espanada ou sem aperto firme do acessório.$q$),
  ('65b607d0-049c-48c4-96f5-2a08550abc21', 3, $q$Falta de chave de mandril/aperto adequada ou pino/trava de retenção ausente/defeituoso.$q$),
  ('65b607d0-049c-48c4-96f5-2a08550abc21', 4, $q$Acoplamento desalinhado, travado ou soltando o acessório durante o teste.$q$),
  ('65b607d0-049c-48c4-96f5-2a08550abc21', 5, $q$Sistema de fixação incompatível com o acessório montado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7c154463-aa60-499f-9c01-f4adfa2c6a4f', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 6, null, $q$Acessórios de corte, impacto ou perfuração (disco, lâmina, broca, ponteiro, talhadeira)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7c154463-aa60-499f-9c01-f4adfa2c6a4f', 1, $q$Disco, lâmina, broca, ponteiro ou talhadeira trincado, lascado, cego, empenado ou desgastado além do limite.$q$),
  ('7c154463-aa60-499f-9c01-f4adfa2c6a4f', 2, $q$Acessório com rotação máxima (RPM) ou especificação incompatível com a ferramenta.$q$),
  ('7c154463-aa60-499f-9c01-f4adfa2c6a4f', 3, $q$Ponta/fio de corte ou impacto deformado, com "cogumelo" ou perda de geometria.$q$),
  ('7c154463-aa60-499f-9c01-f4adfa2c6a4f', 4, $q$Acessório com origem duvidosa, sem identificação ou visivelmente danificado.$q$),
  ('7c154463-aa60-499f-9c01-f4adfa2c6a4f', 5, $q$Presença de trincas ou sinais de fadiga no acessório montado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5f671ed0-bbfd-4031-9365-0bcb5165e423', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 7, null, $q$Cabo de alimentação elétrica e isolamento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5f671ed0-bbfd-4031-9365-0bcb5165e423', 1, $q$Capa externa do cabo cortada, rasgada, ressecada, trincada ou com condutores expostos.$q$),
  ('5f671ed0-bbfd-4031-9365-0bcb5165e423', 2, $q$Presença de emendas irregulares, fita isolante ou reparos fora do padrão.$q$),
  ('5f671ed0-bbfd-4031-9365-0bcb5165e423', 3, $q$Cabo curto, torcido, esmagado ou com perda de isolamento próximo à carcaça/plugue.$q$),
  ('5f671ed0-bbfd-4031-9365-0bcb5165e423', 4, $q$Passa-cabos/alívio de tração ausente, solto ou danificado na entrada da ferramenta.$q$),
  ('5f671ed0-bbfd-4031-9365-0bcb5165e423', 5, $q$Cabo em contato com bordas cortantes, superfícies quentes ou umidade sem proteção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8b7cd979-c10c-445a-b7c6-14186acf0618', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 8, null, $q$Plugue / conector de alimentação (3 pinos / padrão exigido)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8b7cd979-c10c-445a-b7c6-14186acf0618', 1, $q$Plugue sem o pino terra (3º pino ausente ou quebrado) quando exigido.$q$),
  ('8b7cd979-c10c-445a-b7c6-14186acf0618', 2, $q$Pinos empenados, frouxos, oxidados, queimados ou com mau contato.$q$),
  ('8b7cd979-c10c-445a-b7c6-14186acf0618', 3, $q$Carcaça do plugue trincada, quebrada, solta ou com fios expostos.$q$),
  ('8b7cd979-c10c-445a-b7c6-14186acf0618', 4, $q$Plugue improvisado ou incompatível com a tomada/tensão da rede.$q$),
  ('8b7cd979-c10c-445a-b7c6-14186acf0618', 5, $q$Falta de aperto firme na conexão elétrica.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('44ae9710-2000-46ed-9372-cbe27efc026d', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 9, null, $q$Bateria, carregador e autonomia (quando ferramenta a bateria)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('44ae9710-2000-46ed-9372-cbe27efc026d', 1, $q$Bateria estufada, trincada, vazando, com terminais oxidados ou sem trava firme na ferramenta.$q$),
  ('44ae9710-2000-46ed-9372-cbe27efc026d', 2, $q$Carregador com cabo/plugue danificado, aquecimento anormal ou falha de carga.$q$),
  ('44ae9710-2000-46ed-9372-cbe27efc026d', 3, $q$Carga insuficiente ou queda brusca de autonomia comprometendo a execução segura.$q$),
  ('44ae9710-2000-46ed-9372-cbe27efc026d', 4, $q$Bateria incompatível com a tensão/modelo da ferramenta ou sem identificação.$q$),
  ('44ae9710-2000-46ed-9372-cbe27efc026d', 5, $q$Encaixe frouxo permitindo que a bateria se solte durante o uso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3808b6ce-f3b9-457a-a77b-c308d3526dbf', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 10, null, $q$Mangueiras, conexões e engates rápidos (quando ferramenta pneumática/hidráulica)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3808b6ce-f3b9-457a-a77b-c308d3526dbf', 1, $q$Mangueira ressecada, rachada, estufada, cortada ou com vazamento de ar/fluido.$q$),
  ('3808b6ce-f3b9-457a-a77b-c308d3526dbf', 2, $q$Engate rápido, conexão ou abraçadeira frouxa, danificada, vazando ou sem trava de segurança.$q$),
  ('3808b6ce-f3b9-457a-a77b-c308d3526dbf', 3, $q$Mangueira sem proteção contra chicoteamento/desacoplamento ou sem alívio de pressão.$q$),
  ('3808b6ce-f3b9-457a-a77b-c308d3526dbf', 4, $q$Bitola ou pressão de trabalho inadequada para a ferramenta.$q$),
  ('3808b6ce-f3b9-457a-a77b-c308d3526dbf', 5, $q$Mangueira exposta a esmagamento, corte ou calor excessivo na área.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7a61ad6a-5361-4105-9864-a606632623b9', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 11, null, $q$Aterramento / dupla isolação e proteção da fonte de energia$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7a61ad6a-5361-4105-9864-a606632623b9', 1, $q$Ausência de aterramento adequado ou falha no circuito/tomada/fonte de energia.$q$),
  ('7a61ad6a-5361-4105-9864-a606632623b9', 2, $q$Ferramenta sem dupla isolação íntegra quando aplicável ou com proteção elétrica comprometida.$q$),
  ('7a61ad6a-5361-4105-9864-a606632623b9', 3, $q$Ligação em fonte/extensão sem proteção adequada (DR, disjuntor, tomada compatível).$q$),
  ('7a61ad6a-5361-4105-9864-a606632623b9', 4, $q$Tensão da fonte incompatível com a tensão nominal da ferramenta.$q$),
  ('7a61ad6a-5361-4105-9864-a606632623b9', 5, $q$Risco de choque elétrico evidente na alimentação ou na carcaça.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cb665fa6-f641-4df7-8da4-2eefce79c281', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 12, null, $q$Nível de ruído, vibração e amortecimento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cb665fa6-f641-4df7-8da4-2eefce79c281', 1, $q$Vibração excessiva ou anormal durante o funcionamento em vazio ou teste.$q$),
  ('cb665fa6-f641-4df7-8da4-2eefce79c281', 2, $q$Sistema anti-vibração ou amortecedor desgastado, danificado ou inoperante.$q$),
  ('cb665fa6-f641-4df7-8da4-2eefce79c281', 3, $q$Ruído mecânico anormal (batidas, raspagens, rangidos ou zumbido excessivo).$q$),
  ('cb665fa6-f641-4df7-8da4-2eefce79c281', 4, $q$Desbalanceamento do acessório ou componente rotativo gerando trepidação severa.$q$),
  ('cb665fa6-f641-4df7-8da4-2eefce79c281', 5, $q$Condição vibratória/sonora acima do aceitável para operação contínua segura.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1fc14b6f-1990-4aa7-aff3-5d6af1d44248', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 13, null, $q$Ausência de aquecimento anormal, centelhamento ou odor de queimado$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1fc14b6f-1990-4aa7-aff3-5d6af1d44248', 1, $q$Aquecimento excessivo da carcaça, motor ou engrenagens em curto período de teste.$q$),
  ('1fc14b6f-1990-4aa7-aff3-5d6af1d44248', 2, $q$Centelhamento excessivo/anormal nas escovas ou motor elétrico.$q$),
  ('1fc14b6f-1990-4aa7-aff3-5d6af1d44248', 3, $q$Odor de queimado, fumaça ou superaquecimento de componentes/cabos.$q$),
  ('1fc14b6f-1990-4aa7-aff3-5d6af1d44248', 4, $q$Ventilação do motor obstruída ou com fluxo de ar insuficiente.$q$),
  ('1fc14b6f-1990-4aa7-aff3-5d6af1d44248', 5, $q$Indício de falha elétrica ou mecânica interna iminente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0bb06e46-03b6-4192-948b-9380ecbb0ec3', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 14, null, $q$Presença e integridade de etiquetas / plaqueta de identificação e RPM/tensão$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0bb06e46-03b6-4192-948b-9380ecbb0ec3', 1, $q$Plaqueta ou etiqueta de identificação ausente, ilegível, raspada ou coberta.$q$),
  ('0bb06e46-03b6-4192-948b-9380ecbb0ec3', 2, $q$Falta de informação clara sobre tensão, potência, RPM máximo ou sentido de rotação.$q$),
  ('0bb06e46-03b6-4192-948b-9380ecbb0ec3', 3, $q$Dados divergentes ou apagados impedindo a conferência da compatibilidade.$q$),
  ('0bb06e46-03b6-4192-948b-9380ecbb0ec3', 4, $q$Etiqueta de patrimônio/inspeção ausente ou ilegível quando exigida.$q$),
  ('0bb06e46-03b6-4192-948b-9380ecbb0ec3', 5, $q$Risco de uso em tensão ou RPM incorretos por falta de informação legível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('80b13797-d648-4140-9e02-44733de0d500', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 15, null, $q$Condições do local de trabalho e isolamento / afastamento de riscos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('80b13797-d648-4140-9e02-44733de0d500', 1, $q$Área de trabalho sem isolamento, sinalização ou controle de acesso quando necessário.$q$),
  ('80b13797-d648-4140-9e02-44733de0d500', 2, $q$Piso escorregadio, irregular, instável ou com obstruções que causem tropeço/queda.$q$),
  ('80b13797-d648-4140-9e02-44733de0d500', 3, $q$Proximidade de materiais inflamáveis, combustíveis, redes energizadas ou terceiros sem controle.$q$),
  ('80b13797-d648-4140-9e02-44733de0d500', 4, $q$Iluminação ou ventilação do local insuficiente para a tarefa com a ferramenta.$q$),
  ('80b13797-d648-4140-9e02-44733de0d500', 5, $q$Posicionamento inadequado (ex.: risco de projeção de partículas ou corte próximo aos pés/membros).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('50b56e19-9bf5-4f44-a239-ee6ff12cedb6', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 16, null, $q$Capacitação / habilitação do trabalhador para a ferramenta e tarefa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('50b56e19-9bf5-4f44-a239-ee6ff12cedb6', 1, $q$Trabalhador sem capacitação, treinamento ou autorização formal para operar a ferramenta.$q$),
  ('50b56e19-9bf5-4f44-a239-ee6ff12cedb6', 2, $q$Falta de orientação específica sobre os riscos daquela ferramenta ou da atividade.$q$),
  ('50b56e19-9bf5-4f44-a239-ee6ff12cedb6', 3, $q$Operador sem familiaridade com os comandos, travas ou procedimentos de parada.$q$),
  ('50b56e19-9bf5-4f44-a239-ee6ff12cedb6', 4, $q$Autorização/habilitação vencida ou incompatível com o tipo de intervenção.$q$),
  ('50b56e19-9bf5-4f44-a239-ee6ff12cedb6', 5, $q$Ausência de supervisão/acompanhamento quando exigido para a tarefa.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ddc6d040-0d74-40b7-9e97-20e62176556c', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 17, null, $q$Uso de EPIs específicos obrigatórios (óculos, protetor auditivo, luvas, máscara, etc.)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ddc6d040-0d74-40b7-9e97-20e62176556c', 1, $q$Falta de óculos de segurança (ou protetor facial quando exigido contra projeções).$q$),
  ('ddc6d040-0d74-40b7-9e97-20e62176556c', 2, $q$Falta de protetor auditivo adequado ao nível de ruído da ferramenta.$q$),
  ('ddc6d040-0d74-40b7-9e97-20e62176556c', 3, $q$Uso de luva inadequada (ex.: luva que possa enroscar em partes rotativas ou sem proteção mecânica/anti-vibração).$q$),
  ('ddc6d040-0d74-40b7-9e97-20e62176556c', 4, $q$Falta de proteção respiratória (máscara/respirador) em operações com poeira, névoa ou partículas.$q$),
  ('ddc6d040-0d74-40b7-9e97-20e62176556c', 5, $q$Calçado ou vestimenta inadequada para a operação com a ferramenta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2dea3031-f9ee-4e9e-9507-5ba75e5125bf', 'c6d46aa8-626a-4194-9a4e-d58ca94d26e3', 18, null, $q$Inspeção pré-uso e histórico / registro de manutenção$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2dea3031-f9ee-4e9e-9507-5ba75e5125bf', 1, $q$Ausência de inspeção pré-uso antes de iniciar o trabalho com a ferramenta.$q$),
  ('2dea3031-f9ee-4e9e-9507-5ba75e5125bf', 2, $q$Checklist ou registro anterior apontando falha crítica não corrigida.$q$),
  ('2dea3031-f9ee-4e9e-9507-5ba75e5125bf', 3, $q$Manutenção preventiva ou corretiva pendente/vencida sem liberação segura.$q$),
  ('2dea3031-f9ee-4e9e-9507-5ba75e5125bf', 4, $q$Ferramenta retirada de uso/bloqueada sendo utilizada indevidamente.$q$),
  ('2dea3031-f9ee-4e9e-9507-5ba75e5125bf', 5, $q$Falta de rastreabilidade/controle de inspeção periódica do equipamento.$q$);

-- FOR.CL.GOU.024 — Caminhão basculante (29 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('28b57d61-56a3-4131-aad2-d7478fa1002d', 'FOR.CL.GOU.024', $q$Caminhão basculante$q$, $q$Veículos$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Veículos$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c8c859fc-1429-4715-b38b-654100cf55cf', '28b57d61-56a3-4131-aad2-d7478fa1002d', 1, null, $q$Verificar existência e regularidade do CRLV / IPVA.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c8c859fc-1429-4715-b38b-654100cf55cf', 1, $q$CRLV referente ao exercício vigente não emitido ou indisponível no veículo.$q$),
  ('c8c859fc-1429-4715-b38b-654100cf55cf', 2, $q$IPVA ou licenciamento anual vencido/em atraso.$q$),
  ('c8c859fc-1429-4715-b38b-654100cf55cf', 3, $q$Restrição judicial, administrativa ou bloqueio impedindo a circulação regular.$q$),
  ('c8c859fc-1429-4715-b38b-654100cf55cf', 4, $q$Divergência entre os dados do documento (placa, chassi, cor, capacidade) e o veículo real.$q$),
  ('c8c859fc-1429-4715-b38b-654100cf55cf', 5, $q$Alteração de característica (ex.: troca de caçamba/eixo) não regularizada no documento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ef702e91-4945-45b4-942a-e4500f9218b6', '28b57d61-56a3-4131-aad2-d7478fa1002d', 2, null, $q$Verificar se o motorista/operador possui habilitação compatível e dentro da validade.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ef702e91-4945-45b4-942a-e4500f9218b6', 1, $q$CNH com prazo de validade vencido.$q$),
  ('ef702e91-4945-45b4-942a-e4500f9218b6', 2, $q$Categoria da CNH incompatível com o porte do caminhão (ex.: exigência de categoria C, D ou E).$q$),
  ('ef702e91-4945-45b4-942a-e4500f9218b6', 3, $q$Condutor sem porte/apresentação da CNH válida (física ou digital).$q$),
  ('ef702e91-4945-45b4-942a-e4500f9218b6', 4, $q$CNH suspensa, cassada ou com bloqueio administrativo/judicial.$q$),
  ('ef702e91-4945-45b4-942a-e4500f9218b6', 5, $q$Ausência da observação "Exerce Atividade Remunerada (EAR)" quando exigida pela empresa ou legislação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fa096bc3-f35b-4abd-b60e-7d25c1bd1723', '28b57d61-56a3-4131-aad2-d7478fa1002d', 3, null, $q$Verificar a existência de vazamentos de água, óleo e/ou combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fa096bc3-f35b-4abd-b60e-7d25c1bd1723', 1, $q$Vazamento visível de óleo do motor, câmbio ou diferencial no chassi ou sob o veículo.$q$),
  ('fa096bc3-f35b-4abd-b60e-7d25c1bd1723', 2, $q$Vazamento ou gotejamento de óleo hidráulico no cilindro telescópico, bomba ou mangueiras da báscula.$q$),
  ('fa096bc3-f35b-4abd-b60e-7d25c1bd1723', 3, $q$Vazamento de água/líquido de arrefecimento no radiador, mangueiras ou reservatório.$q$),
  ('fa096bc3-f35b-4abd-b60e-7d25c1bd1723', 4, $q$Vazamento ou cheiro forte de óleo diesel em tanques, filtros, conexões ou bomba injetora.$q$),
  ('fa096bc3-f35b-4abd-b60e-7d25c1bd1723', 5, $q$Manchas recentes de fluidos no solo logo após o estacionamento do caminhão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('11ed7389-f1e2-43a5-9585-3e0d22268a21', '28b57d61-56a3-4131-aad2-d7478fa1002d', 4, null, $q$Verificar existência e condições de uso da chave de roda, macaco e triângulo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('11ed7389-f1e2-43a5-9585-3e0d22268a21', 1, $q$Ausência de qualquer um dos três itens obrigatórios: chave de roda, macaco ou triângulo.$q$),
  ('11ed7389-f1e2-43a5-9585-3e0d22268a21', 2, $q$Macaco hidráulico com vazamento de óleo, haste danificada ou sem capacidade para o peso do caminhão.$q$),
  ('11ed7389-f1e2-43a5-9585-3e0d22268a21', 3, $q$Chave de roda ou alavanca espanada, empenada ou incompatível com as porcas do caminhão.$q$),
  ('11ed7389-f1e2-43a5-9585-3e0d22268a21', 4, $q$Triângulo de sinalização quebrado, sem base de apoio estável ou com faixa refletiva danificada.$q$),
  ('11ed7389-f1e2-43a5-9585-3e0d22268a21', 5, $q$Itens armazenados soltos na cabine (risco de projeção em freadas) ou travados em local inacessível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d869b1d8-bda4-4a12-a126-a1b7eea631a5', '28b57d61-56a3-4131-aad2-d7478fa1002d', 5, null, $q$Verificar condições de uso dos pneus e rodas, inclusive estepe.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d869b1d8-bda4-4a12-a126-a1b7eea631a5', 1, $q$Pneu com desgaste além do limite legal (TWI atingido / banda de rodagem "careca").$q$),
  ('d869b1d8-bda4-4a12-a126-a1b7eea631a5', 2, $q$Pneu com bolhas, cortes profundos, rasgos, deslocamento de banda ou lonas/arames expostos.$q$),
  ('d869b1d8-bda4-4a12-a126-a1b7eea631a5', 3, $q$Ausência de porcas/prisioneiros de roda, aperto inadequado ou aro/roda trincado ou amassado.$q$),
  ('d869b1d8-bda4-4a12-a126-a1b7eea631a5', 4, $q$Estepe murcho, furado, careca, vencido ou sem fixação segura no suporte.$q$),
  ('d869b1d8-bda4-4a12-a126-a1b7eea631a5', 5, $q$Desgaste irregular acentuado ou calibragem visivelmente abaixo do recomendado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c31fc230-6617-4f47-abe6-573c67b706e9', '28b57d61-56a3-4131-aad2-d7478fa1002d', 6, null, $q$Verificar estado e condições de funcionamento das portas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c31fc230-6617-4f47-abe6-573c67b706e9', 1, $q$Porta não fecha ou não trava corretamente, com risco de abrir com o veículo em movimento.$q$),
  ('c31fc230-6617-4f47-abe6-573c67b706e9', 2, $q$Maçaneta interna ou externa quebrada, frouxa ou inoperante.$q$),
  ('c31fc230-6617-4f47-abe6-573c67b706e9', 3, $q$Dobradiças com folga excessiva, desalinhamento ou exigindo força anormal para abrir/fechar.$q$),
  ('c31fc230-6617-4f47-abe6-573c67b706e9', 4, $q$Borracha de vedação rasgada ou ausente, permitindo entrada excessiva de poeira ou água.$q$),
  ('c31fc230-6617-4f47-abe6-573c67b706e9', 5, $q$Limitador de abertura da porta danificado ou quebrado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fe6c26aa-3d96-430c-a12d-2be4cca5fbea', '28b57d61-56a3-4131-aad2-d7478fa1002d', 7, null, $q$Verificar estado de conservação dos vidros e condições de funcionamento dos sistemas de elevação.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fe6c26aa-3d96-430c-a12d-2be4cca5fbea', 1, $q$Para-brisa ou vidros laterais trincados, estilhaçados ou com lascas na área de visão.$q$),
  ('fe6c26aa-3d96-430c-a12d-2be4cca5fbea', 2, $q$Mecanismo de elevação (manual ou elétrico) travado, quebrado ou não mantendo o vidro na posição.$q$),
  ('fe6c26aa-3d96-430c-a12d-2be4cca5fbea', 3, $q$Manivela de vidro ausente/solta ou botão elétrico inoperante.$q$),
  ('fe6c26aa-3d96-430c-a12d-2be4cca5fbea', 4, $q$Vidro com película danificada, bolhas, sujeira impregnada ou riscos que prejudiquem a visibilidade.$q$),
  ('fe6c26aa-3d96-430c-a12d-2be4cca5fbea', 5, $q$Ausência de algum vidro lateral ou traseiro da cabine.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3b2d68ed-ed41-44b2-b625-b237931f4a77', '28b57d61-56a3-4131-aad2-d7478fa1002d', 8, null, $q$Verificar estado e funcionamento do freio de mão.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3b2d68ed-ed41-44b2-b625-b237931f4a77', 1, $q$Freio de estacionamento (maneco/freio de mão) inoperante ou não segurando o caminhão em rampa/aclives.$q$),
  ('3b2d68ed-ed41-44b2-b625-b237931f4a77', 2, $q$Alavanca/válvula do freio de mão quebrada, travada ou com vazamento de ar (sistema pneumático).$q$),
  ('3b2d68ed-ed41-44b2-b625-b237931f4a77', 3, $q$Falha na retenção fazendo o caminhão se deslocar mesmo com o freio acionado.$q$),
  ('3b2d68ed-ed41-44b2-b625-b237931f4a77', 4, $q$Luz indicadora no painel não acende ao acionar o freio de estacionamento.$q$),
  ('3b2d68ed-ed41-44b2-b625-b237931f4a77', 5, $q$Uso do caminhão estacionado sem acionamento do freio de mão (e sem calços quando exigido).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e027da96-b4c4-4021-8a01-ca0376ded203', '28b57d61-56a3-4131-aad2-d7478fa1002d', 9, null, $q$Verificar existência, validade, condições do casco, carga e fixação do extintor de incêndio adequado ao veículo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e027da96-b4c4-4021-8a01-ca0376ded203', 1, $q$Extintor ausente ou com classe/capacidade inadequada para o veículo.$q$),
  ('e027da96-b4c4-4021-8a01-ca0376ded203', 2, $q$Prazo de validade da carga ou do teste hidrostático/inspeção vencido.$q$),
  ('e027da96-b4c4-4021-8a01-ca0376ded203', 3, $q$Ponteiro do manômetro na faixa vermelha (despressurizado) ou lacre/pino de segurança violado ou ausente.$q$),
  ('e027da96-b4c4-4021-8a01-ca0376ded203', 4, $q$Casco amassado, com corrosão severa, mangueira/difusor rachado ou obstruído.$q$),
  ('e027da96-b4c4-4021-8a01-ca0376ded203', 5, $q$Suporte de fixação quebrado, solto ou dificultando a retirada rápida em emergência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c22659e2-f713-48c3-8105-6d9339399064', '28b57d61-56a3-4131-aad2-d7478fa1002d', 10, null, $q$Verificar existências de todos os cintos de segurança, bem como seu perfeito funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c22659e2-f713-48c3-8105-6d9339399064', 1, $q$Ausência de cinto de segurança em qualquer assento ocupado ou previsto na cabine.$q$),
  ('c22659e2-f713-48c3-8105-6d9339399064', 2, $q$Fita do cinto desfiada, cortada, queimada, suja com graxa/óleo ou excessivamente torcida.$q$),
  ('c22659e2-f713-48c3-8105-6d9339399064', 3, $q$Fivela ou fecho quebrado, não travando adequadamente ou soltando sozinho.$q$),
  ('c22659e2-f713-48c3-8105-6d9339399064', 4, $q$Retrator não recolhe a fita ou trava constantemente impedindo o uso.$q$),
  ('c22659e2-f713-48c3-8105-6d9339399064', 5, $q$Fixação do cinto na estrutura da cabine solta ou com parafuso frouxo/corroído.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('adc60388-35d7-4bfe-8bbf-837584263ca2', '28b57d61-56a3-4131-aad2-d7478fa1002d', 11, null, $q$Verificar existência e condições de funcionamento dos espelhos retrovisores interno e externos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('adc60388-35d7-4bfe-8bbf-837584263ca2', 1, $q$Espelho retrovisor (externo, auxiliar/rampa ou interno) quebrado, trincado ou ausente.$q$),
  ('adc60388-35d7-4bfe-8bbf-837584263ca2', 2, $q$Suporte ou braço do retrovisor frouxo, torto ou vibrando a ponto de distorcer a imagem.$q$),
  ('adc60388-35d7-4bfe-8bbf-837584263ca2', 3, $q$Espelho sem regulagem funcional ou perdendo a posição com o movimento do caminhão.$q$),
  ('adc60388-35d7-4bfe-8bbf-837584263ca2', 4, $q$Superfície espelhada oxidada, manchada, opaca ou embaçada prejudicando a visão.$q$),
  ('adc60388-35d7-4bfe-8bbf-837584263ca2', 5, $q$Ausência de espelho auxiliar (ponto cego) quando obrigatório para o modelo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9c2b9797-034a-4f57-9b82-f9d9051087b4', '28b57d61-56a3-4131-aad2-d7478fa1002d', 12, null, $q$Verificar a existência de fitas refletivas nas áreas externas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9c2b9797-034a-4f57-9b82-f9d9051087b4', 1, $q$Ausência de faixas/fitas refletivas nas laterais ou no para-choque/traseira da caçamba.$q$),
  ('9c2b9797-034a-4f57-9b82-f9d9051087b4', 2, $q$Fitas refletivas descoladas, rasgadas, falhadas ou em quantidade abaixo do padrão legal.$q$),
  ('9c2b9797-034a-4f57-9b82-f9d9051087b4', 3, $q$Fitas apagadas, queimadas de sol ou sem poder de reflexão noturna.$q$),
  ('9c2b9797-034a-4f57-9b82-f9d9051087b4', 4, $q$Fitas cobertas por lama, óleo, tinta ou resíduos que impeçam a visualização.$q$),
  ('9c2b9797-034a-4f57-9b82-f9d9051087b4', 5, $q$Aplicação fora das cores ou do posicionamento regulamentar exigido pelo CONTRAN.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ceadf361-a321-448c-af5a-b22599048154', '28b57d61-56a3-4131-aad2-d7478fa1002d', 13, null, $q$Verificar funcionamento do ar condicionado.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ceadf361-a321-448c-af5a-b22599048154', 1, $q$Sistema de ar-condicionado totalmente inoperante (não liga ou não ventila).$q$),
  ('ceadf361-a321-448c-af5a-b22599048154', 2, $q$Falta de refrigeração (saindo apenas ar quente ou em temperatura ambiente).$q$),
  ('ceadf361-a321-448c-af5a-b22599048154', 3, $q$Botões de comando, seletor de velocidade ou saídas de ar quebrados/travados.$q$),
  ('ceadf361-a321-448c-af5a-b22599048154', 4, $q$Odor forte de mofo, combustível ou poeira excessiva saindo pelos difusores.$q$),
  ('ceadf361-a321-448c-af5a-b22599048154', 5, $q$Vazamento de água/condensado dentro da cabine ou ruído anormal no ventilador/compressor.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('785ac695-8b48-4b2d-92c3-1e263269df00', '28b57d61-56a3-4131-aad2-d7478fa1002d', 14, null, $q$Verificar funcionamento do velocímetro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('785ac695-8b48-4b2d-92c3-1e263269df00', 1, $q$Velocímetro inoperante (ponteiro/display parado em zero com o veículo em movimento).$q$),
  ('785ac695-8b48-4b2d-92c3-1e263269df00', 2, $q$Leitura instável, oscilando bruscamente ou claramente imprecisa.$q$),
  ('785ac695-8b48-4b2d-92c3-1e263269df00', 3, $q$Vidro do painel trincado, opaco ou iluminação queimada impedindo a leitura noturna.$q$),
  ('785ac695-8b48-4b2d-92c3-1e263269df00', 4, $q$Falha no sensor de velocidade ou chicote elétrico associado.$q$),
  ('785ac695-8b48-4b2d-92c3-1e263269df00', 5, $q$Aviso de erro no painel digital comprometendo a visualização da velocidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9638dee5-6d42-4c6e-92b0-513a73556923', '28b57d61-56a3-4131-aad2-d7478fa1002d', 15, null, $q$Verificar funcionamento da buzina.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9638dee5-6d42-4c6e-92b0-513a73556923', 1, $q$Buzina totalmente inoperante ao acionar o comando.$q$),
  ('9638dee5-6d42-4c6e-92b0-513a73556923', 2, $q$Som muito baixo, rouco, falhando ou insuficiente para alerta no trânsito/obra.$q$),
  ('9638dee5-6d42-4c6e-92b0-513a73556923', 3, $q$Botão/acionamento da buzina no volante ou alavanca quebrado ou com mau contato.$q$),
  ('9638dee5-6d42-4c6e-92b0-513a73556923', 4, $q$Funcionamento intermitente (funciona apenas às vezes).$q$),
  ('9638dee5-6d42-4c6e-92b0-513a73556923', 5, $q$Buzina a ar com vazamento ou sem pressão adequada para acionamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fd7d4878-ba58-4770-8b42-df57e6bbdc1c', '28b57d61-56a3-4131-aad2-d7478fa1002d', 16, null, $q$Verificar funcionamento do farol alto.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fd7d4878-ba58-4770-8b42-df57e6bbdc1c', 1, $q$Uma ou ambas as lâmpadas do farol alto queimadas ou inoperantes.$q$),
  ('fd7d4878-ba58-4770-8b42-df57e6bbdc1c', 2, $q$Lente do farol trincada, quebrada, opaca ou com infiltração de água.$q$),
  ('fd7d4878-ba58-4770-8b42-df57e6bbdc1c', 3, $q$Chave seletora (alto/baixo) com defeito, não mantendo o farol alto acionado.$q$),
  ('fd7d4878-ba58-4770-8b42-df57e6bbdc1c', 4, $q$Foco do farol completamente desregulado ou fiação com mau contato.$q$),
  ('fd7d4878-ba58-4770-8b42-df57e6bbdc1c', 5, $q$Luz indicadora de farol alto no painel inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('82f428d8-b727-4cd7-bed9-e7e8a9e07f1b', '28b57d61-56a3-4131-aad2-d7478fa1002d', 17, null, $q$Verificar funcionamento do farol baixo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('82f428d8-b727-4cd7-bed9-e7e8a9e07f1b', 1, $q$Uma ou ambas as lâmpadas do farol baixo queimadas ou não acendem.$q$),
  ('82f428d8-b727-4cd7-bed9-e7e8a9e07f1b', 2, $q$Lente quebrada, amarelada/opaca ou encoberta por barro/poeira reduzindo a iluminação.$q$),
  ('82f428d8-b727-4cd7-bed9-e7e8a9e07f1b', 3, $q$Foco desregulado (muito baixo ou ofuscando veículos no sentido contrário).$q$),
  ('82f428d8-b727-4cd7-bed9-e7e8a9e07f1b', 4, $q$Mau contato no interruptor, relé ou conector elétrico do farol.$q$),
  ('82f428d8-b727-4cd7-bed9-e7e8a9e07f1b', 5, $q$Bloco óptico solto ou vibrando excessivamente na fixação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('57c560cd-d219-46d5-a46f-0ba75be69016', '28b57d61-56a3-4131-aad2-d7478fa1002d', 18, null, $q$Verificar funcionamento das luzes de lanternas dianteiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('57c560cd-d219-46d5-a46f-0ba75be69016', 1, $q$Lâmpada da lanterna dianteira (meia-luz) queimada em um ou ambos os lados.$q$),
  ('57c560cd-d219-46d5-a46f-0ba75be69016', 2, $q$Lente da lanterna trincada, solta, ausente ou com infiltração.$q$),
  ('57c560cd-d219-46d5-a46f-0ba75be69016', 3, $q$Luzes de delimitação superior (quando existentes) apagadas ou danificadas.$q$),
  ('57c560cd-d219-46d5-a46f-0ba75be69016', 4, $q$Fiação exposta, oxidada ou com mau contato no soquete.$q$),
  ('57c560cd-d219-46d5-a46f-0ba75be69016', 5, $q$Cor da luz fora do padrão regulamentar.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d83173a6-0532-402a-8622-b81789ca2092', '28b57d61-56a3-4131-aad2-d7478fa1002d', 19, null, $q$Verificar funcionamento das luzes de lanternas traseiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d83173a6-0532-402a-8622-b81789ca2092', 1, $q$Uma ou ambas as lanternas traseiras (posição) queimadas ou inoperantes.$q$),
  ('d83173a6-0532-402a-8622-b81789ca2092', 2, $q$Lente traseira quebrada, trincada ou coberta por lama/terra impedindo a visualização.$q$),
  ('d83173a6-0532-402a-8622-b81789ca2092', 3, $q$Carcaça da lanterna solta, pendurada ou sem proteção contra impactos/pedras.$q$),
  ('d83173a6-0532-402a-8622-b81789ca2092', 4, $q$Mau contato elétrico, fusível queimado ou chicote danificado próximo à traseira.$q$),
  ('d83173a6-0532-402a-8622-b81789ca2092', 5, $q$Luz de placa traseira queimada ou inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1526cf70-1a04-4f38-9b65-f871a71994c9', '28b57d61-56a3-4131-aad2-d7478fa1002d', 20, null, $q$Verificar funcionamento das luzes indicadoras de setas (pisca).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1526cf70-1a04-4f38-9b65-f871a71994c9', 1, $q$Seta dianteira, lateral ou traseira queimada/inoperante em um ou ambos os lados.$q$),
  ('1526cf70-1a04-4f38-9b65-f871a71994c9', 2, $q$Frequência de piscagem irregular (muito rápida ou travada acesa).$q$),
  ('1526cf70-1a04-4f38-9b65-f871a71994c9', 3, $q$Lente âmbar quebrada, ausente ou desbotada (emitindo luz branca).$q$),
  ('1526cf70-1a04-4f38-9b65-f871a71994c9', 4, $q$Alavanca de seta com defeito (não arma ou não desarma corretamente).$q$),
  ('1526cf70-1a04-4f38-9b65-f871a71994c9', 5, $q$Mau contato no conector elétrico ou relé de pisca defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2970cb2b-6d6c-4076-ac52-3118fbf97372', '28b57d61-56a3-4131-aad2-d7478fa1002d', 21, null, $q$Verificar funcionamento das luzes de emergência (pisca alerta).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2970cb2b-6d6c-4076-ac52-3118fbf97372', 1, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('2970cb2b-6d6c-4076-ac52-3118fbf97372', 2, $q$Apenas um dos lados ou apenas parte das lâmpadas pisca ao acionar o alerta.$q$),
  ('2970cb2b-6d6c-4076-ac52-3118fbf97372', 3, $q$Falha no relé fazendo o sistema parar de piscar ou piscar irregularmente.$q$),
  ('2970cb2b-6d6c-4076-ac52-3118fbf97372', 4, $q$Ausência de sinalização visual no botão/painel indicando que o alerta está ligado.$q$),
  ('2970cb2b-6d6c-4076-ac52-3118fbf97372', 5, $q$Lâmpadas queimadas ou lentes danificadas comprometendo a visibilidade em parada de emergência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aa44081d-f99b-4265-9c49-0a29945542a5', '28b57d61-56a3-4131-aad2-d7478fa1002d', 22, null, $q$Verificar a existência e funcionamento do tacógrafo, bem como existência de disco / fita para impressão de dados.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aa44081d-f99b-4265-9c49-0a29945542a5', 1, $q$Tacógrafo ausente, inoperante ou travado sem registrar velocidade/tempo/distância.$q$),
  ('aa44081d-f99b-4265-9c49-0a29945542a5', 2, $q$Ausência de disco-diagrama ou fita/bobina de papel para impressão de dados.$q$),
  ('aa44081d-f99b-4265-9c49-0a29945542a5', 3, $q$Disco/fita preenchido de forma incorreta, rasgado ou vencido (sem troca no prazo).$q$),
  ('aa44081d-f99b-4265-9c49-0a29945542a5', 4, $q$Lacre do tacógrafo rompido, violado ou ausente.$q$),
  ('aa44081d-f99b-4265-9c49-0a29945542a5', 5, $q$Certificado de aferição/verificação metrológica (INMETRO) vencido ou indisponível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6984f78d-69fa-4712-ac16-8925fd23d2eb', '28b57d61-56a3-4131-aad2-d7478fa1002d', 23, null, $q$Verificar estado geral da carroceria.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6984f78d-69fa-4712-ac16-8925fd23d2eb', 1, $q$Caçamba (báscula) com furos, rachaduras, amassados severos ou corrosão estrutural.$q$),
  ('6984f78d-69fa-4712-ac16-8925fd23d2eb', 2, $q$Laterais, assoalho ou longarinas da caçamba empenados ou com soldas trincadas.$q$),
  ('6984f78d-69fa-4712-ac16-8925fd23d2eb', 3, $q$Saliências metálicas, pontas cortantes ou chapas soltas com risco de ferimento.$q$),
  ('6984f78d-69fa-4712-ac16-8925fd23d2eb', 4, $q$Acúmulo excessivo de material endurecido/resíduos na caçamba prejudicando o basculamento e o peso.$q$),
  ('6984f78d-69fa-4712-ac16-8925fd23d2eb', 5, $q$Para-lamas ou lameiros rasgados, soltos ou ausentes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('670a1fd7-3a92-4852-ac98-64d4e637fa9d', '28b57d61-56a3-4131-aad2-d7478fa1002d', 24, null, $q$Verificar fixação dos para-choques.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('670a1fd7-3a92-4852-ac98-64d4e637fa9d', 1, $q$Para-choque dianteiro ou traseiro solto, frouxo, desalinhado ou com parafusos faltando.$q$),
  ('670a1fd7-3a92-4852-ac98-64d4e637fa9d', 2, $q$Para-choque traseiro (anti-intrusão) torto, trincado, quebrado ou fora da altura regulamentar.$q$),
  ('670a1fd7-3a92-4852-ac98-64d4e637fa9d', 3, $q$Ausência do para-choque dianteiro ou traseiro.$q$),
  ('670a1fd7-3a92-4852-ac98-64d4e637fa9d', 4, $q$Pontas cortantes ou deformações por impacto sem reparo.$q$),
  ('670a1fd7-3a92-4852-ac98-64d4e637fa9d', 5, $q$Falta de sinalização/faixas refletivas obrigatórias no para-choque traseiro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ebc117d8-fc09-4a2e-a3d7-3d3cce36cd70', '28b57d61-56a3-4131-aad2-d7478fa1002d', 25, null, $q$Verificar condições de funcionamento dos limpadores e lavadores de para-brisa dianteiro e traseiro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ebc117d8-fc09-4a2e-a3d7-3d3cce36cd70', 1, $q$Palhetas do limpador dianteiro ressecadas, rasgadas ou falhando na limpeza do vidro.$q$),
  ('ebc117d8-fc09-4a2e-a3d7-3d3cce36cd70', 2, $q$Motor ou braço do limpador inoperante, com folga excessiva ou velocidade irregular.$q$),
  ('ebc117d8-fc09-4a2e-a3d7-3d3cce36cd70', 3, $q$Esguicho/lavador de água entupido, desregulado ou reservatório vazio.$q$),
  ('ebc117d8-fc09-4a2e-a3d7-3d3cce36cd70', 4, $q$Botão/alavanca de acionamento do limpador/lavador com mau contato ou quebrado.$q$),
  ('ebc117d8-fc09-4a2e-a3d7-3d3cce36cd70', 5, $q$(Observação: para "traseiro", marcar como NA na maioria dos basculantes que não possuem vidro/limpador traseiro.)$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('95a95d37-b5de-4076-9b62-293268967445', '28b57d61-56a3-4131-aad2-d7478fa1002d', 26, null, $q$Verificar existência e condições de uso do pino de trava e sistema de trava da tampa da báscula.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('95a95d37-b5de-4076-9b62-293268967445', 1, $q$Ausência do pino de trava ou de trava de segurança da tampa traseira da caçamba.$q$),
  ('95a95d37-b5de-4076-9b62-293268967445', 2, $q$Sistema de abertura/fechamento da tampa emperrado, torto, desgastado ou com folga excessiva.$q$),
  ('95a95d37-b5de-4076-9b62-293268967445', 3, $q$Ganchos, correntes ou travas inferiores não fechando completamente (risco de queda de material na via).$q$),
  ('95a95d37-b5de-4076-9b62-293268967445', 4, $q$Pino de trava improvisado (ex.: arame ou vergalhão) sem segurança mecânica.$q$),
  ('95a95d37-b5de-4076-9b62-293268967445', 5, $q$Dobradiças ou eixos superiores da tampa trincados, corroídos ou sem lubrificação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b3b40777-aaf7-43a3-a000-9b6561e7700b', '28b57d61-56a3-4131-aad2-d7478fa1002d', 27, null, $q$Verificar funcionamento de dispositivo inibidor de acionamento indevido da báscula.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b3b40777-aaf7-43a3-a000-9b6561e7700b', 1, $q$Dispositivo/trava inibidora (mecânica ou pneumática) ausente, removido ou inoperante.$q$),
  ('b3b40777-aaf7-43a3-a000-9b6561e7700b', 2, $q$Alavanca/comando da tomada de força (PTO) ou báscula permitindo acionamento acidental sem liberação da trava.$q$),
  ('b3b40777-aaf7-43a3-a000-9b6561e7700b', 3, $q$Trava com folga ou retorno falho, não bloqueando o comando em posição de descanso.$q$),
  ('b3b40777-aaf7-43a3-a000-9b6561e7700b', 4, $q$Modificação ou "bypass" (gambiarra) no sistema de segurança da alavanca.$q$),
  ('b3b40777-aaf7-43a3-a000-9b6561e7700b', 5, $q$Falta de identificação clara das posições (ligado/desligado/subir/descer) no comando.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ac321ee0-87f6-48c1-9fab-ffbd870311d5', '28b57d61-56a3-4131-aad2-d7478fa1002d', 28, null, $q$Verificar funcionamento de dispositivo indicador de posição de báscula.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ac321ee0-87f6-48c1-9fab-ffbd870311d5', 1, $q$Ausência de luz/alarme sonoro indicador de caçamba levantada (basculada) no painel da cabine.$q$),
  ('ac321ee0-87f6-48c1-9fab-ffbd870311d5', 2, $q$Luz ou alerta sonoro inoperante mesmo com a caçamba fora da posição de descanso (risco de colisão em fios/viadutos).$q$),
  ('ac321ee0-87f6-48c1-9fab-ffbd870311d5', 3, $q$Sensor de fim de curso da báscula quebrado, deslocado, sujo ou desconectado.$q$),
  ('ac321ee0-87f6-48c1-9fab-ffbd870311d5', 4, $q$Alarme disparando continuamente mesmo com a caçamba totalmente abaixada.$q$),
  ('ac321ee0-87f6-48c1-9fab-ffbd870311d5', 5, $q$Sinalização visual/sonora fraca ou imperceptível durante a operação normal.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ea98a481-3624-4689-a73e-529dce3edce6', '28b57d61-56a3-4131-aad2-d7478fa1002d', 29, null, $q$Verificar funcionamento do sistema hidráulico de elevação da caçamba.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ea98a481-3624-4689-a73e-529dce3edce6', 1, $q$Cilindro hidráulico (pistão telescópico) com vazamento de óleo, haste riscada, empenada ou batendo seco.$q$),
  ('ea98a481-3624-4689-a73e-529dce3edce6', 2, $q$Elevação ou descida lenta, com trancos, ruído anormal ou sem força para bascular a carga.$q$),
  ('ea98a481-3624-4689-a73e-529dce3edce6', 3, $q$Tomada de força (PTO) ou bomba hidráulica falhando, vazando ou desarmando sozinha.$q$),
  ('ea98a481-3624-4689-a73e-529dce3edce6', 4, $q$Mangueiras hidráulicas ressecadas, abrasadas, com bolhas ou vazando óleo nas conexões.$q$),
  ('ea98a481-3624-4689-a73e-529dce3edce6', 5, $q$Nível de óleo no reservatório hidráulico abaixo do mínimo ou tampa/respiro danificado.$q$);

-- FOR.CL.GOU.025 — Caminhão pipa (29 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('0912bc74-4c18-477e-9d80-ba41ce4d928e', 'FOR.CL.GOU.025', $q$Caminhão pipa$q$, $q$Veículos$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Veículos$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aab2b3b1-4691-4fde-a046-0f326aa78112', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 1, null, $q$Verificar existência e regularidade do CRLV / IPVA.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aab2b3b1-4691-4fde-a046-0f326aa78112', 1, $q$CRLV referente ao exercício vigente não emitido ou indisponível.$q$),
  ('aab2b3b1-4691-4fde-a046-0f326aa78112', 2, $q$IPVA ou licenciamento anual vencido ou pendente.$q$),
  ('aab2b3b1-4691-4fde-a046-0f326aa78112', 3, $q$Restrição administrativa, judicial ou bloqueio que impeça a circulação regular.$q$),
  ('aab2b3b1-4691-4fde-a046-0f326aa78112', 4, $q$Divergência entre os dados do documento e a identificação/características reais do camião.$q$),
  ('aab2b3b1-4691-4fde-a046-0f326aa78112', 5, $q$Alteração estrutural ou do conjunto tanque sem a regularização documental exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a535f9ff-05f5-4475-b25c-d84bd4861248', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 2, null, $q$Verificar se o motorista/operador possui habilitação compatível e dentro da validade.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a535f9ff-05f5-4475-b25c-d84bd4861248', 1, $q$CNH com prazo de validade vencido.$q$),
  ('a535f9ff-05f5-4475-b25c-d84bd4861248', 2, $q$Categoria da CNH incompatível com o porte ou classificação do camião.$q$),
  ('a535f9ff-05f5-4475-b25c-d84bd4861248', 3, $q$Condutor sem porte ou apresentação da CNH válida (física ou digital).$q$),
  ('a535f9ff-05f5-4475-b25c-d84bd4861248', 4, $q$CNH suspensa, cassada ou com impedimento legal/administrativo.$q$),
  ('a535f9ff-05f5-4475-b25c-d84bd4861248', 5, $q$Ausência da observação "Exerce Atividade Remunerada (EAR)" quando exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ed3b7ef0-4bc1-4af8-a3c1-7f10e2097dc2', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 3, null, $q$Verificar a existência de vazamentos de água, óleo e/ou combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ed3b7ef0-4bc1-4af8-a3c1-7f10e2097dc2', 1, $q$Vazamento visível de óleo lubrificante do motor, caixa de câmbio ou diferencial.$q$),
  ('ed3b7ef0-4bc1-4af8-a3c1-7f10e2097dc2', 2, $q$Vazamento ou gotejamento de óleo diesel em tanque, mangueiras, filtros ou bomba injetora.$q$),
  ('ed3b7ef0-4bc1-4af8-a3c1-7f10e2097dc2', 3, $q$Vazamento de fluido de arrefecimento (água/aditivo) em radiador, mangueiras ou conexões.$q$),
  ('ed3b7ef0-4bc1-4af8-a3c1-7f10e2097dc2', 4, $q$Vazamento de óleo lubrificante na tomada de força (PTO), bomba d'água ou redutores.$q$),
  ('ed3b7ef0-4bc1-4af8-a3c1-7f10e2097dc2', 5, $q$Manchas recentes de fluidos no piso após o estacionamento do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2ae9e3e1-94b4-4fac-9a77-69cabb6dbfbb', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 4, null, $q$Verificar existência e condições de uso da chave de roda, macaco e triângulo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2ae9e3e1-94b4-4fac-9a77-69cabb6dbfbb', 1, $q$Ausência de qualquer um dos itens: chave de roda, macaco ou triângulo.$q$),
  ('2ae9e3e1-94b4-4fac-9a77-69cabb6dbfbb', 2, $q$Macaco com vazamento, rosca/haste danificada ou capacidade insuficiente para o camião.$q$),
  ('2ae9e3e1-94b4-4fac-9a77-69cabb6dbfbb', 3, $q$Chave de roda ou alavanca espanada, empenada ou incompatível com as porcas das rodas.$q$),
  ('2ae9e3e1-94b4-4fac-9a77-69cabb6dbfbb', 4, $q$Triângulo de sinalização quebrado, sem base estável ou com faixa refletiva avariada.$q$),
  ('2ae9e3e1-94b4-4fac-9a77-69cabb6dbfbb', 5, $q$Itens soltos na cabine ou em local de difícil acesso/travado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('830f4191-8de6-409b-85f1-182004ba2aba', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 5, null, $q$Verificar condições de uso dos pneus e rodas, inclusive estepe.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('830f4191-8de6-409b-85f1-182004ba2aba', 1, $q$Pneu com desgaste além do limite permitido (TWI atingido ou banda de rodagem gasta).$q$),
  ('830f4191-8de6-409b-85f1-182004ba2aba', 2, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos nos pneus.$q$),
  ('830f4191-8de6-409b-85f1-182004ba2aba', 3, $q$Falta de porcas/prisioneiros de roda, aperto inadequado ou roda/aro trincado ou empenado.$q$),
  ('830f4191-8de6-409b-85f1-182004ba2aba', 4, $q$Estepe murcho, furado, desgastado ou sem fixação segura no suporte.$q$),
  ('830f4191-8de6-409b-85f1-182004ba2aba', 5, $q$Desgaste irregular acentuado ou calibragem incorreta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1c1938c5-89f9-4a4c-8316-c9042cea8729', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 6, null, $q$Verificar estado e condições de funcionamento das portas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1c1938c5-89f9-4a4c-8316-c9042cea8729', 1, $q$Porta não trava adequadamente ou apresenta risco de abertura com o veículo em movimento.$q$),
  ('1c1938c5-89f9-4a4c-8316-c9042cea8729', 2, $q$Maçaneta interna ou externa quebrada, frouxa ou inoperante.$q$),
  ('1c1938c5-89f9-4a4c-8316-c9042cea8729', 3, $q$Dobradiças com folga excessiva, desalinhamento ou exigindo esforço anormal.$q$),
  ('1c1938c5-89f9-4a4c-8316-c9042cea8729', 4, $q$Borracha de vedação rasgada ou ausente, permitindo entrada de água, poeira ou ruído.$q$),
  ('1c1938c5-89f9-4a4c-8316-c9042cea8729', 5, $q$Limitador de abertura danificado ou ausente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('59fda8ff-995d-4a0f-bb16-a8a4f033b7c5', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 7, null, $q$Verificar estado de conservação dos vidros e condições de funcionamento dos sistemas de elevação.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('59fda8ff-995d-4a0f-bb16-a8a4f033b7c5', 1, $q$Para-brisa ou vidros laterais trincados, estilhaçados ou com lascas na área de visão.$q$),
  ('59fda8ff-995d-4a0f-bb16-a8a4f033b7c5', 2, $q$Mecanismo de elevação dos vidros (manual ou elétrico) travado, quebrado ou sem retenção.$q$),
  ('59fda8ff-995d-4a0f-bb16-a8a4f033b7c5', 3, $q$Manivela ausente/solta ou comando elétrico inoperante.$q$),
  ('59fda8ff-995d-4a0f-bb16-a8a4f033b7c5', 4, $q$Vidros sujos, embaçados, riscados ou com película danificada prejudicando a visibilidade.$q$),
  ('59fda8ff-995d-4a0f-bb16-a8a4f033b7c5', 5, $q$Ausência de vidro previsto na cabine.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d39cbbbd-35e6-4345-b3c6-ca94bd52b473', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 8, null, $q$Verificar estado e funcionamento do freio de mão.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d39cbbbd-35e6-4345-b3c6-ca94bd52b473', 1, $q$Freio de estacionamento inoperante ou sem eficiência para manter o camião imóvel.$q$),
  ('d39cbbbd-35e6-4345-b3c6-ca94bd52b473', 2, $q$Alavanca ou válvula de acionamento quebrada, emperrada ou com vazamento de ar.$q$),
  ('d39cbbbd-35e6-4345-b3c6-ca94bd52b473', 3, $q$Falha na retenção permitindo deslocamento do veículo mesmo com o freio acionado.$q$),
  ('d39cbbbd-35e6-4345-b3c6-ca94bd52b473', 4, $q$Luz indicadora do freio de estacionamento no painel não acende ou apresenta falha.$q$),
  ('d39cbbbd-35e6-4345-b3c6-ca94bd52b473', 5, $q$Veículo estacionado sem acionamento do freio de mão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('502f8331-4451-47b3-af11-09daaa1eff8d', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 9, null, $q$Verificar existência, validade, condições do casco, carga e fixação do extintor de incêndio adequado ao veículo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('502f8331-4451-47b3-af11-09daaa1eff8d', 1, $q$Extintor ausente ou com classe/capacidade inadequada para o veículo.$q$),
  ('502f8331-4451-47b3-af11-09daaa1eff8d', 2, $q$Validade da carga, inspeção ou manutenção vencida.$q$),
  ('502f8331-4451-47b3-af11-09daaa1eff8d', 3, $q$Manómetro na faixa vermelha (sem pressão) ou lacre/pino de segurança violado ou ausente.$q$),
  ('502f8331-4451-47b3-af11-09daaa1eff8d', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('502f8331-4451-47b3-af11-09daaa1eff8d', 5, $q$Suporte de fixação solto, quebrado ou impedindo acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('839c1f6c-b0d1-4145-a3c1-f375a289ecd1', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 10, null, $q$Verificar existências de todos os cintos de segurança, bem como seu perfeito funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('839c1f6c-b0d1-4145-a3c1-f375a289ecd1', 1, $q$Ausência de cinto de segurança em assento ocupado ou previsto na cabine.$q$),
  ('839c1f6c-b0d1-4145-a3c1-f375a289ecd1', 2, $q$Fita desfiada, cortada, queimada, suja com graxa/óleo ou torcida.$q$),
  ('839c1f6c-b0d1-4145-a3c1-f375a289ecd1', 3, $q$Fivela ou fecho defeituoso, não travando ou soltando indevidamente.$q$),
  ('839c1f6c-b0d1-4145-a3c1-f375a289ecd1', 4, $q$Retrator não recolhe a fita ou trava sem motivo durante o uso.$q$),
  ('839c1f6c-b0d1-4145-a3c1-f375a289ecd1', 5, $q$Fixação na estrutura da cabine frouxa ou com parafuso danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('455716dd-35f1-40dc-ac62-309c61e632be', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 11, null, $q$Verificar existência e condições de funcionamento dos espelhos retrovisores interno e externos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('455716dd-35f1-40dc-ac62-309c61e632be', 1, $q$Espelho retrovisor quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('455716dd-35f1-40dc-ac62-309c61e632be', 2, $q$Suporte ou braço frouxo, torto ou vibrando excessivamente.$q$),
  ('455716dd-35f1-40dc-ac62-309c61e632be', 3, $q$Regulagem manual ou elétrica inoperante ou perdendo o ajuste com a vibração.$q$),
  ('455716dd-35f1-40dc-ac62-309c61e632be', 4, $q$Campo de visão comprometido por sujeira, obstrução ou posicionamento incorreto.$q$),
  ('455716dd-35f1-40dc-ac62-309c61e632be', 5, $q$Falta de espelho auxiliar (ponto cego) quando exigido para o modelo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('125acd26-db3f-45ce-848f-a4d403ec1e66', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 12, null, $q$Verificar a existência de fitas refletivas nas áreas externas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('125acd26-db3f-45ce-848f-a4d403ec1e66', 1, $q$Ausência de fitas refletivas nas laterais, traseira ou para-choque.$q$),
  ('125acd26-db3f-45ce-848f-a4d403ec1e66', 2, $q$Fitas descoladas, rasgadas, falhadas ou em quantidade inferior ao exigido.$q$),
  ('125acd26-db3f-45ce-848f-a4d403ec1e66', 3, $q$Fitas desbotadas, queimadas ou sem reflexão adequada à noite.$q$),
  ('125acd26-db3f-45ce-848f-a4d403ec1e66', 4, $q$Fitas encobertas por lama, óleo, poeira ou tinta.$q$),
  ('125acd26-db3f-45ce-848f-a4d403ec1e66', 5, $q$Aplicação fora das cores ou do posicionamento regulamentar.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('99d8a453-5181-4861-90b5-4443804b0715', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 13, null, $q$Verificar funcionamento do ar condicionado.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('99d8a453-5181-4861-90b5-4443804b0715', 1, $q$Ar-condicionado totalmente inoperante (não liga ou não ventila).$q$),
  ('99d8a453-5181-4861-90b5-4443804b0715', 2, $q$Falta de refrigeração ou fluxo de ar insuficiente na cabine.$q$),
  ('99d8a453-5181-4861-90b5-4443804b0715', 3, $q$Botões, seletor ou saídas de ar quebrados, travados ou com mau contato.$q$),
  ('99d8a453-5181-4861-90b5-4443804b0715', 4, $q$Odor forte de mofo, combustível ou poeira ao ligar o sistema.$q$),
  ('99d8a453-5181-4861-90b5-4443804b0715', 5, $q$Vazamento de água/condensado na cabine ou ruído/vibração anormal.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8a6f6c46-1102-4ff6-ac12-a9fb7ebb5fc5', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 14, null, $q$Verificar funcionamento do velocímetro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8a6f6c46-1102-4ff6-ac12-a9fb7ebb5fc5', 1, $q$Velocímetro inoperante ou travado com o veículo em movimento.$q$),
  ('8a6f6c46-1102-4ff6-ac12-a9fb7ebb5fc5', 2, $q$Leitura oscilando bruscamente, atrasada ou imprecisa.$q$),
  ('8a6f6c46-1102-4ff6-ac12-a9fb7ebb5fc5', 3, $q$Vidro do painel trincado, opaco ou iluminação queimada impedindo a leitura noturna.$q$),
  ('8a6f6c46-1102-4ff6-ac12-a9fb7ebb5fc5', 4, $q$Falha no sensor de velocidade ou chicote elétrico associado.$q$),
  ('8a6f6c46-1102-4ff6-ac12-a9fb7ebb5fc5', 5, $q$Mensagem de erro ou falha no display do velocímetro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a96e8323-441c-429a-915b-b24871d40644', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 15, null, $q$Verificar funcionamento da buzina.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a96e8323-441c-429a-915b-b24871d40644', 1, $q$Buzina totalmente inoperante ao ser acionada.$q$),
  ('a96e8323-441c-429a-915b-b24871d40644', 2, $q$Som baixo, rouco, falhando ou insuficiente para alerta no trânsito/obra.$q$),
  ('a96e8323-441c-429a-915b-b24871d40644', 3, $q$Botão ou acionamento no volante/alavanca quebrado ou com mau contato.$q$),
  ('a96e8323-441c-429a-915b-b24871d40644', 4, $q$Funcionamento intermitente.$q$),
  ('a96e8323-441c-429a-915b-b24871d40644', 5, $q$Buzina a ar com vazamento ou pressão insuficiente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6b1e10b1-3c19-4b77-95b4-24437504ef59', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 16, null, $q$Verificar funcionamento do farol alto.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6b1e10b1-3c19-4b77-95b4-24437504ef59', 1, $q$Lâmpada(s) do farol alto queimada(s) ou inoperante(s).$q$),
  ('6b1e10b1-3c19-4b77-95b4-24437504ef59', 2, $q$Lente trincada, quebrada, opaca ou com infiltração de água/umidade.$q$),
  ('6b1e10b1-3c19-4b77-95b4-24437504ef59', 3, $q$Chave seletora (alto/baixo) com defeito ou não mantendo o farol alto ligado.$q$),
  ('6b1e10b1-3c19-4b77-95b4-24437504ef59', 4, $q$Foco desregulado ou fiação/conector com mau contato.$q$),
  ('6b1e10b1-3c19-4b77-95b4-24437504ef59', 5, $q$Indicador de farol alto no painel inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('99923e41-c88c-4b6c-8705-9f97d1db8f37', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 17, null, $q$Verificar funcionamento do farol baixo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('99923e41-c88c-4b6c-8705-9f97d1db8f37', 1, $q$Lâmpada(s) do farol baixo queimada(s) ou não acende(m).$q$),
  ('99923e41-c88c-4b6c-8705-9f97d1db8f37', 2, $q$Lente quebrada, amarelada/opaca ou encoberta por lama/poeira.$q$),
  ('99923e41-c88c-4b6c-8705-9f97d1db8f37', 3, $q$Foco desregulado (muito baixo ou ofuscando outros condutores).$q$),
  ('99923e41-c88c-4b6c-8705-9f97d1db8f37', 4, $q$Mau contato em interruptor, relé ou conector elétrico.$q$),
  ('99923e41-c88c-4b6c-8705-9f97d1db8f37', 5, $q$Bloco óptico frouxo ou com fixação danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('899dc316-2608-49c3-9fc5-9b8098184997', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 18, null, $q$Verificar funcionamento das luzes de lanternas dianteiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('899dc316-2608-49c3-9fc5-9b8098184997', 1, $q$Lanterna dianteira (meia-luz) queimada em um ou ambos os lados.$q$),
  ('899dc316-2608-49c3-9fc5-9b8098184997', 2, $q$Lente trincada, solta, ausente ou com infiltração.$q$),
  ('899dc316-2608-49c3-9fc5-9b8098184997', 3, $q$Luzes de delimitação superior (quando existentes) apagadas ou danificadas.$q$),
  ('899dc316-2608-49c3-9fc5-9b8098184997', 4, $q$Fiação exposta, oxidada ou com mau contato no soquete.$q$),
  ('899dc316-2608-49c3-9fc5-9b8098184997', 5, $q$Cor da luz divergente do padrão regulamentar.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6c245c19-d4ed-408b-972f-8810340b07a4', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 19, null, $q$Verificar funcionamento das luzes de lanternas traseiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6c245c19-d4ed-408b-972f-8810340b07a4', 1, $q$Lanterna(s) traseira(s) de posição queimada(s) ou inoperante(s).$q$),
  ('6c245c19-d4ed-408b-972f-8810340b07a4', 2, $q$Lente traseira quebrada, trincada ou coberta por lama/água/poeira.$q$),
  ('6c245c19-d4ed-408b-972f-8810340b07a4', 3, $q$Carcaça solta, danificada ou sem proteção contra projeções.$q$),
  ('6c245c19-d4ed-408b-972f-8810340b07a4', 4, $q$Mau contato elétrico, fusível queimado ou chicote avariado.$q$),
  ('6c245c19-d4ed-408b-972f-8810340b07a4', 5, $q$Luz de placa traseira queimada ou inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6370e0ce-6825-4804-aed7-52e0cea10c83', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 20, null, $q$Verificar funcionamento das luzes indicadoras de setas (pisca).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6370e0ce-6825-4804-aed7-52e0cea10c83', 1, $q$Seta dianteira, lateral ou traseira queimada/inoperante em algum lado.$q$),
  ('6370e0ce-6825-4804-aed7-52e0cea10c83', 2, $q$Velocidade de piscagem irregular (muito rápida ou travada sem piscar).$q$),
  ('6370e0ce-6825-4804-aed7-52e0cea10c83', 3, $q$Lente âmbar quebrada, ausente ou desbotada.$q$),
  ('6370e0ce-6825-4804-aed7-52e0cea10c83', 4, $q$Alavanca de seta falhando no acionamento ou no retorno automático.$q$),
  ('6370e0ce-6825-4804-aed7-52e0cea10c83', 5, $q$Mau contato no conector ou relé de pisca defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8414ae9e-bfc7-48a2-8805-a1d08285a7ae', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 21, null, $q$Verificar funcionamento das luzes de emergência (pisca alerta).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8414ae9e-bfc7-48a2-8805-a1d08285a7ae', 1, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('8414ae9e-bfc7-48a2-8805-a1d08285a7ae', 2, $q$Apenas parte das luzes ou apenas um lado pisca ao acionar o alerta.$q$),
  ('8414ae9e-bfc7-48a2-8805-a1d08285a7ae', 3, $q$Falha no relé fazendo o sistema parar ou piscar de forma irregular.$q$),
  ('8414ae9e-bfc7-48a2-8805-a1d08285a7ae', 4, $q$Indicador visual do botão/painel inoperante ao ligar o alerta.$q$),
  ('8414ae9e-bfc7-48a2-8805-a1d08285a7ae', 5, $q$Lâmpadas queimadas ou lentes danificadas reduzindo a visibilidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('97735aff-d4e7-4fa3-9e37-c43cd07b5d88', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 22, null, $q$Verificar a existência e funcionamento do tacógrafo, bem como existência de disco / fita para impressão de dados.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('97735aff-d4e7-4fa3-9e37-c43cd07b5d88', 1, $q$Tacógrafo ausente, inoperante ou travado sem registrar dados.$q$),
  ('97735aff-d4e7-4fa3-9e37-c43cd07b5d88', 2, $q$Ausência de disco-diagrama ou fita/bobina para impressão de dados.$q$),
  ('97735aff-d4e7-4fa3-9e37-c43cd07b5d88', 3, $q$Disco ou fita rasgado, mal preenchido ou vencido/sem troca no prazo.$q$),
  ('97735aff-d4e7-4fa3-9e37-c43cd07b5d88', 4, $q$Lacre do tacógrafo rompido, violado ou ausente.$q$),
  ('97735aff-d4e7-4fa3-9e37-c43cd07b5d88', 5, $q$Certificado de aferição/verificação metrológica vencido ou indisponível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7b144470-cdbf-4592-9e09-46de7df9da3a', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 23, null, $q$Verificar estado geral da carroceria.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7b144470-cdbf-4592-9e09-46de7df9da3a', 1, $q$Estrutura de fixação do tanque, chassi auxiliar, para-lamas ou suportes com trincas, corrosão severa ou empenamento.$q$),
  ('7b144470-cdbf-4592-9e09-46de7df9da3a', 2, $q$Soldas trincadas ou parafusos/grampos de fixação frouxos ou faltando.$q$),
  ('7b144470-cdbf-4592-9e09-46de7df9da3a', 3, $q$Saliências metálicas, chapas soltas ou pontas cortantes oferecendo risco.$q$),
  ('7b144470-cdbf-4592-9e09-46de7df9da3a', 4, $q$Lameiros/para-lamas rasgados, soltos ou ausentes.$q$),
  ('7b144470-cdbf-4592-9e09-46de7df9da3a', 5, $q$Acúmulo excessivo de lama, detritos ou sujidade generalizada na estrutura.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3387c473-fa3c-4321-a4e4-f028f4f14ec4', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 24, null, $q$Verificar fixação dos para-choques.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3387c473-fa3c-4321-a4e4-f028f4f14ec4', 1, $q$Para-choque dianteiro ou traseiro solto, frouxo, desalinhado ou sem parafusos adequados.$q$),
  ('3387c473-fa3c-4321-a4e4-f028f4f14ec4', 2, $q$Para-choque traseiro torto, trincado, quebrado ou fora da altura regulamentar.$q$),
  ('3387c473-fa3c-4321-a4e4-f028f4f14ec4', 3, $q$Ausência de para-choque dianteiro ou traseiro.$q$),
  ('3387c473-fa3c-4321-a4e4-f028f4f14ec4', 4, $q$Pontas cortantes ou deformações por impacto sem reparo.$q$),
  ('3387c473-fa3c-4321-a4e4-f028f4f14ec4', 5, $q$Ausência ou avaria das faixas refletivas obrigatórias no para-choque traseiro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4b7deb7f-ce60-4ccb-94f7-4a6ffdfb2a58', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 25, null, $q$Verificar condições de funcionamento dos limpadores e lavadores de para-brisa dianteiro e traseiro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4b7deb7f-ce60-4ccb-94f7-4a6ffdfb2a58', 1, $q$Palhetas do limpador dianteiro ressecadas, rasgadas ou falhando na limpeza.$q$),
  ('4b7deb7f-ce60-4ccb-94f7-4a6ffdfb2a58', 2, $q$Motor ou braço do limpador inoperante, com folga excessiva ou movimento irregular.$q$),
  ('4b7deb7f-ce60-4ccb-94f7-4a6ffdfb2a58', 3, $q$Esguicho/lavador de água entupido, desregulado ou reservatório vazio.$q$),
  ('4b7deb7f-ce60-4ccb-94f7-4a6ffdfb2a58', 4, $q$Botão ou alavanca de acionamento com mau contato ou quebrado.$q$),
  ('4b7deb7f-ce60-4ccb-94f7-4a6ffdfb2a58', 5, $q$(Observação: para "traseiro", marcar como NA quando o camião pipa não possuir limpador/lavador traseiro.)$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4b55b7d8-ce41-4b49-a827-ee98153eab53', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 26, null, $q$Inspecionar a Escadas de Acesso | Corrimões.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4b55b7d8-ce41-4b49-a827-ee98153eab53', 1, $q$Escada de acesso ou corrimões ausentes, soltos, empenados, trincados ou com corrosão severa.$q$),
  ('4b55b7d8-ce41-4b49-a827-ee98153eab53', 2, $q$Degraus escorregadios, desgastados, estreitos, faltando ou sem aderência segura.$q$),
  ('4b55b7d8-ce41-4b49-a827-ee98153eab53', 3, $q$Altura ou espaçamento irregular dos degraus dificultando subida/descida segura.$q$),
  ('4b55b7d8-ce41-4b49-a827-ee98153eab53', 4, $q$Corrimão sem firmeza, com ponta cortante ou interrompido no acesso ao topo do tanque.$q$),
  ('4b55b7d8-ce41-4b49-a827-ee98153eab53', 5, $q$Acúmulo de água, óleo, lama ou objetos nos degraus/corrimões.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4a49c890-6ed4-4276-8088-4a57b9dbfc71', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 27, null, $q$Inspecionar o Compressor de Ar.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4a49c890-6ed4-4276-8088-4a57b9dbfc71', 1, $q$Compressor de ar inoperante, sem pressão suficiente ou com ruído/vibração anormal.$q$),
  ('4a49c890-6ed4-4276-8088-4a57b9dbfc71', 2, $q$Vazamento de ar comprimido ou óleo em mangueiras, conexões, válvulas ou no próprio compressor.$q$),
  ('4a49c890-6ed4-4276-8088-4a57b9dbfc71', 3, $q$Correia do compressor frouxa, ressecada, trincada ou sem proteção/grade adequada.$q$),
  ('4a49c890-6ed4-4276-8088-4a57b9dbfc71', 4, $q$Acúmulo excessivo de água/óleo no reservatório de ar ou válvula de drenagem/segurança com defeito.$q$),
  ('4a49c890-6ed4-4276-8088-4a57b9dbfc71', 5, $q$Falha no acionamento ou regulagem de pressão do sistema pneumático.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8e7e146d-e020-4437-81ec-5371b12a2617', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 28, null, $q$Inspecionar as Condições do Reservatório de Água.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8e7e146d-e020-4437-81ec-5371b12a2617', 1, $q$Tanque/reservatório de água com trincas, fissuras, furos, vazamentos, amassados severos ou corrosão avançada.$q$),
  ('8e7e146d-e020-4437-81ec-5371b12a2617', 2, $q$Tampa de inspeção/abastecimento superior ausente, solta, sem vedação ou sem trava segura.$q$),
  ('8e7e146d-e020-4437-81ec-5371b12a2617', 3, $q$Quebra-ondas internos (chicanas) ou suportes de fixação do tanque com folga, ruído ou trinca.$q$),
  ('8e7e146d-e020-4437-81ec-5371b12a2617', 4, $q$Acúmulo de lodo, limo, ferrugem ou resíduos no interior comprometendo a água transportada.$q$),
  ('8e7e146d-e020-4437-81ec-5371b12a2617', 5, $q$Respiro/ladrão do tanque obstruído, danificado ou sem funcionamento adequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c2574f02-616f-46f3-bfc7-c74e86575e5e', '0912bc74-4c18-477e-9d80-ba41ce4d928e', 29, null, $q$Inspecionar os Acessórios (Mangote, Válvulas e outros).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c2574f02-616f-46f3-bfc7-c74e86575e5e', 1, $q$Mangote de sucção/abastecimento ou mangueiras de descarga com trincas, rasgos, furos, ressecamento ou emendas irregulares.$q$),
  ('c2574f02-616f-46f3-bfc7-c74e86575e5e', 2, $q$Válvulas (de esfera, retenção, gaveta, descarga ou aspersão) travadas, vazando, sem manopla ou com vedação gasta.$q$),
  ('c2574f02-616f-46f3-bfc7-c74e86575e5e', 3, $q$Acoplamentos, engates rápidos ou abraçadeiras frouxos, corroídos, deformados ou vazando sob pressão.$q$),
  ('c2574f02-616f-46f3-bfc7-c74e86575e5e', 4, $q$Bicos aspersores ou canhão d'água entupidos, quebrados, desalinhados ou sem controle de jato.$q$),
  ('c2574f02-616f-46f3-bfc7-c74e86575e5e', 5, $q$Acessórios armazenados soltos sem suporte adequado ou sem tampas de proteção nas extremidades.$q$);

-- FOR.CL.GOU.026 — Caminhão tanque (53 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('954f4de4-8490-4857-8a80-22d93cc0f26f', 'FOR.CL.GOU.026', $q$Caminhão tanque$q$, $q$Veículos$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Veículos$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('65ae1751-8900-4ca5-b754-13fbe8a6417f', '954f4de4-8490-4857-8a80-22d93cc0f26f', 1, null, $q$Verificar existência e regularidade do CRLV / IPVA.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('65ae1751-8900-4ca5-b754-13fbe8a6417f', 1, $q$CRLV do exercício vigente não emitido ou indisponível.$q$),
  ('65ae1751-8900-4ca5-b754-13fbe8a6417f', 2, $q$IPVA ou licenciamento anual vencido ou pendente.$q$),
  ('65ae1751-8900-4ca5-b754-13fbe8a6417f', 3, $q$Restrição administrativa, judicial ou bloqueio impedindo a circulação.$q$),
  ('65ae1751-8900-4ca5-b754-13fbe8a6417f', 4, $q$Divergência entre dados do documento e características/identificação do veículo.$q$),
  ('65ae1751-8900-4ca5-b754-13fbe8a6417f', 5, $q$Alteração do conjunto tanque ou veículo sem regularização documental.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a6c001de-b08a-4645-9d62-460dd618f387', '954f4de4-8490-4857-8a80-22d93cc0f26f', 2, null, $q$Verificar existência de Registro na ANTT e de adesivos deste Registro nas laterais da cabine.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a6c001de-b08a-4645-9d62-460dd618f387', 1, $q$Registro na ANTT (RNTRC) ausente, vencido, suspenso ou irregular.$q$),
  ('a6c001de-b08a-4645-9d62-460dd618f387', 2, $q$Adesivos/identificação do registro ANTT ausentes nas laterais da cabine.$q$),
  ('a6c001de-b08a-4645-9d62-460dd618f387', 3, $q$Adesivos rasgados, desbotados, cobertos ou ilegíveis.$q$),
  ('a6c001de-b08a-4645-9d62-460dd618f387', 4, $q$Dados do adesivo divergentes do cadastro ativo na ANTT.$q$),
  ('a6c001de-b08a-4645-9d62-460dd618f387', 5, $q$Aplicação fora do local visível ou fora do padrão exigido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9cd61806-c304-4b30-8784-2a81b29a6cc9', '954f4de4-8490-4857-8a80-22d93cc0f26f', 3, null, $q$Verificar se o motorista possui Curso de MOPP$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9cd61806-c304-4b30-8784-2a81b29a6cc9', 1, $q$Motorista sem curso MOPP (Movimentação e Operação de Produtos Perigosos) quando exigido.$q$),
  ('9cd61806-c304-4b30-8784-2a81b29a6cc9', 2, $q$Certificação/registro MOPP vencido ou sem comprovação válida.$q$),
  ('9cd61806-c304-4b30-8784-2a81b29a6cc9', 3, $q$Curso incompatível com a operação ou com a categoria da CNH.$q$),
  ('9cd61806-c304-4b30-8784-2a81b29a6cc9', 4, $q$Falta de renovação ou atualização do curso no prazo legal.$q$),
  ('9cd61806-c304-4b30-8784-2a81b29a6cc9', 5, $q$Ausência de evidência/registro válido no prontuário ou documento do condutor.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3668d400-7fa8-406f-8b9c-e86187f47fc2', '954f4de4-8490-4857-8a80-22d93cc0f26f', 4, null, $q$Verificar existência e condições de uso da chave de roda, macaco e triângulo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3668d400-7fa8-406f-8b9c-e86187f47fc2', 1, $q$Ausência de chave de roda, macaco ou triângulo no veículo.$q$),
  ('3668d400-7fa8-406f-8b9c-e86187f47fc2', 2, $q$Macaco vazando óleo, com rosca/haste danificada ou sem capacidade adequada.$q$),
  ('3668d400-7fa8-406f-8b9c-e86187f47fc2', 3, $q$Chave de roda espanada, empenada ou incompatível com as porcas.$q$),
  ('3668d400-7fa8-406f-8b9c-e86187f47fc2', 4, $q$Triângulo quebrado, sem base estável ou com faixa refletiva danificada.$q$),
  ('3668d400-7fa8-406f-8b9c-e86187f47fc2', 5, $q$Itens soltos na cabine ou em local travado/inacessível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f4ef836f-c389-4754-9a3e-14630be6692b', '954f4de4-8490-4857-8a80-22d93cc0f26f', 5, null, $q$Verificar condições de uso dos pneus e rodas, inclusive estepe.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f4ef836f-c389-4754-9a3e-14630be6692b', 1, $q$Pneu com desgaste além do limite permitido (TWI atingido ou banda gasta).$q$),
  ('f4ef836f-c389-4754-9a3e-14630be6692b', 2, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('f4ef836f-c389-4754-9a3e-14630be6692b', 3, $q$Falta de porcas/prisioneiros, aperto inadequado ou aro/roda trincado/empenado.$q$),
  ('f4ef836f-c389-4754-9a3e-14630be6692b', 4, $q$Estepe murcho, furado, desgastado ou sem fixação firme.$q$),
  ('f4ef836f-c389-4754-9a3e-14630be6692b', 5, $q$Desgaste irregular acentuado ou calibragem incorreta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a28cc086-3b0e-4238-8fde-05916dc6f3eb', '954f4de4-8490-4857-8a80-22d93cc0f26f', 6, null, $q$Verificar estado e condições de funcionamento das maçanetas das portas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a28cc086-3b0e-4238-8fde-05916dc6f3eb', 1, $q$Maçaneta interna ou externa quebrada, trincada, frouxa ou ausente.$q$),
  ('a28cc086-3b0e-4238-8fde-05916dc6f3eb', 2, $q$Mecanismo da maçaneta travado, duro ou falhando ao destravar/abrir a porta.$q$),
  ('a28cc086-3b0e-4238-8fde-05916dc6f3eb', 3, $q$Folga excessiva ou fixação solta na folha da porta.$q$),
  ('a28cc086-3b0e-4238-8fde-05916dc6f3eb', 4, $q$Retorno falho da maçaneta após acionamento.$q$),
  ('a28cc086-3b0e-4238-8fde-05916dc6f3eb', 5, $q$Risco de travamento ou dificuldade de saída rápida da cabine.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4b9b30ac-4b95-4e33-8c6d-4ee3db5b8bf2', '954f4de4-8490-4857-8a80-22d93cc0f26f', 7, null, $q$Verificar estado e condições de funcionamento das portas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4b9b30ac-4b95-4e33-8c6d-4ee3db5b8bf2', 1, $q$Porta não fecha ou não trava com segurança, podendo abrir em movimento.$q$),
  ('4b9b30ac-4b95-4e33-8c6d-4ee3db5b8bf2', 2, $q$Dobradiças com folga excessiva, desalinhadas ou fazendo ruído/rangido severo.$q$),
  ('4b9b30ac-4b95-4e33-8c6d-4ee3db5b8bf2', 3, $q$Borracha de vedação rasgada ou ausente, permitindo entrada de poeira/água/gases.$q$),
  ('4b9b30ac-4b95-4e33-8c6d-4ee3db5b8bf2', 4, $q$Porta emperrada ou exigindo força excessiva para abrir/fechar.$q$),
  ('4b9b30ac-4b95-4e33-8c6d-4ee3db5b8bf2', 5, $q$Limitador de abertura danificado ou ausente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1b24dcbd-2093-4a9f-8209-2dcf9a87475d', '954f4de4-8490-4857-8a80-22d93cc0f26f', 8, null, $q$Verificar estado de conservação dos vidros e condições de funcionamento dos sistemas de elevação.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1b24dcbd-2093-4a9f-8209-2dcf9a87475d', 1, $q$Para-brisa ou vidros laterais trincados, estilhaçados ou com lascas na linha de visão.$q$),
  ('1b24dcbd-2093-4a9f-8209-2dcf9a87475d', 2, $q$Sistema de elevação (manual ou elétrico) travado, quebrado ou sem retenção.$q$),
  ('1b24dcbd-2093-4a9f-8209-2dcf9a87475d', 3, $q$Manivela solta/ausente ou botão elétrico com defeito/mau contato.$q$),
  ('1b24dcbd-2093-4a9f-8209-2dcf9a87475d', 4, $q$Vidros sujos, embaçados, riscados ou com película danificada prejudicando a visão.$q$),
  ('1b24dcbd-2093-4a9f-8209-2dcf9a87475d', 5, $q$Ausência de vidro previsto na cabine.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c7fafbbb-5168-4eaa-b5ae-072fe3a56952', '954f4de4-8490-4857-8a80-22d93cc0f26f', 9, null, $q$Verificar estado e funcionamento do freio de mão.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c7fafbbb-5168-4eaa-b5ae-072fe3a56952', 1, $q$Freio de estacionamento inoperante ou sem eficiência para imobilizar o caminhão.$q$),
  ('c7fafbbb-5168-4eaa-b5ae-072fe3a56952', 2, $q$Alavanca ou válvula do freio de mão quebrada, emperrada ou com vazamento de ar.$q$),
  ('c7fafbbb-5168-4eaa-b5ae-072fe3a56952', 3, $q$Falha na retenção fazendo o caminhão se mover mesmo com o freio acionado.$q$),
  ('c7fafbbb-5168-4eaa-b5ae-072fe3a56952', 4, $q$Luz indicadora no painel não acende ou apresenta falha.$q$),
  ('c7fafbbb-5168-4eaa-b5ae-072fe3a56952', 5, $q$Caminhão estacionado sem acionamento do freio de mão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('423386ee-6480-41f7-8439-ffe773a12974', '954f4de4-8490-4857-8a80-22d93cc0f26f', 10, null, $q$Verificar estado e funcionamento do freio de pedal.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('423386ee-6480-41f7-8439-ffe773a12974', 1, $q$Pedal de freio com curso excessivo, "borrachudo", baixo ou sem pressão adequada.$q$),
  ('423386ee-6480-41f7-8439-ffe773a12974', 2, $q$Resposta de frenagem atrasada, reduzida ou veículo puxando para um lado.$q$),
  ('423386ee-6480-41f7-8439-ffe773a12974', 3, $q$Vazamento de ar ou fluido no sistema de freio.$q$),
  ('423386ee-6480-41f7-8439-ffe773a12974', 4, $q$Ruídos metálicos, trepidação severa ou aquecimento anormal nas rodas/frenos.$q$),
  ('423386ee-6480-41f7-8439-ffe773a12974', 5, $q$Falha no alerta de baixa pressão do sistema de freio no painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('26f176d5-35db-41a3-bb64-faf3c1b64b1e', '954f4de4-8490-4857-8a80-22d93cc0f26f', 11, null, $q$Verificar funcionamento do ar condicionado.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('26f176d5-35db-41a3-bb64-faf3c1b64b1e', 1, $q$Sistema de ar-condicionado totalmente inoperante.$q$),
  ('26f176d5-35db-41a3-bb64-faf3c1b64b1e', 2, $q$Falta de refrigeração ou ventilação insuficiente na cabine.$q$),
  ('26f176d5-35db-41a3-bb64-faf3c1b64b1e', 3, $q$Botões, seletor ou difusores quebrados, travados ou com mau contato.$q$),
  ('26f176d5-35db-41a3-bb64-faf3c1b64b1e', 4, $q$Odor forte de combustível, mofo ou poeira ao ligar o sistema.$q$),
  ('26f176d5-35db-41a3-bb64-faf3c1b64b1e', 5, $q$Vazamento de água/condensado na cabine ou ruído/vibração anormal.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f424ebd9-2961-466f-ba28-71d6d659c180', '954f4de4-8490-4857-8a80-22d93cc0f26f', 12, null, $q$Verificar estado de limpeza (estofamentos), conservação e fixação dos bancos e encostos de cabeça.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f424ebd9-2961-466f-ba28-71d6d659c180', 1, $q$Estofamento rasgado, manchado, sujo, encharcado ou com espuma degradada.$q$),
  ('f424ebd9-2961-466f-ba28-71d6d659c180', 2, $q$Banco solto, com trilho travado, inclinação defeituosa ou fixação insegura.$q$),
  ('f424ebd9-2961-466f-ba28-71d6d659c180', 3, $q$Encosto de cabeça ausente, solto, trincado ou sem regulagem funcional.$q$),
  ('f424ebd9-2961-466f-ba28-71d6d659c180', 4, $q$Presença de óleo, combustível ou sujeira impregnada no assento/encosto.$q$),
  ('f424ebd9-2961-466f-ba28-71d6d659c180', 5, $q$Falta de firmeza estrutural no banco durante condução.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aeef3574-876a-4167-875e-571884805721', '954f4de4-8490-4857-8a80-22d93cc0f26f', 13, null, $q$Verificar regularidade de acendimento das luzes de painel.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aeef3574-876a-4167-875e-571884805721', 1, $q$Iluminação do painel apagada, fraca ou com lâmpadas/LEDs queimados.$q$),
  ('aeef3574-876a-4167-875e-571884805721', 2, $q$Luzes de advertência críticas acesas indicando falha (óleo, bateria, temperatura, freio, etc.).$q$),
  ('aeef3574-876a-4167-875e-571884805721', 3, $q$Oscilação, piscagem irregular ou falha no regulador de intensidade da iluminação.$q$),
  ('aeef3574-876a-4167-875e-571884805721', 4, $q$Visibilidade noturna do painel prejudicada por falta de iluminação.$q$),
  ('aeef3574-876a-4167-875e-571884805721', 5, $q$Fusível ou circuito da iluminação do painel com mau contato.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('62e6983c-fe7c-4ea3-b7e2-4bc659f860b9', '954f4de4-8490-4857-8a80-22d93cc0f26f', 14, null, $q$Verificar funcionamento da iluminação interna.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('62e6983c-fe7c-4ea3-b7e2-4bc659f860b9', 1, $q$Luz interna da cabine queimada ou não acendendo ao abrir portas ou acionar chave.$q$),
  ('62e6983c-fe7c-4ea3-b7e2-4bc659f860b9', 2, $q$Interruptor/seletor com mau contato, quebrado ou travado.$q$),
  ('62e6983c-fe7c-4ea3-b7e2-4bc659f860b9', 3, $q$Lente ou cobertura da luminária trincada, solta ou ausente.$q$),
  ('62e6983c-fe7c-4ea3-b7e2-4bc659f860b9', 4, $q$Fiação exposta ou risco de curto-circuito na luminária interna.$q$),
  ('62e6983c-fe7c-4ea3-b7e2-4bc659f860b9', 5, $q$Iluminação insuficiente para leitura ou conferência interna.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('76755330-1e57-490e-b87e-a737edde4aa1', '954f4de4-8490-4857-8a80-22d93cc0f26f', 15, null, $q$Verificar funcionamento do velocímetro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('76755330-1e57-490e-b87e-a737edde4aa1', 1, $q$Velocímetro inoperante ou travado com o veículo em movimento.$q$),
  ('76755330-1e57-490e-b87e-a737edde4aa1', 2, $q$Leitura instável, oscilando bruscamente ou imprecisa.$q$),
  ('76755330-1e57-490e-b87e-a737edde4aa1', 3, $q$Vidro/visor trincado, embaçado ou sem iluminação adequada.$q$),
  ('76755330-1e57-490e-b87e-a737edde4aa1', 4, $q$Falha no sensor de velocidade ou chicote elétrico.$q$),
  ('76755330-1e57-490e-b87e-a737edde4aa1', 5, $q$Erro ou travamento no indicador digital de velocidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('648b1c86-cc94-4dbe-b3dd-973302e0b80f', '954f4de4-8490-4857-8a80-22d93cc0f26f', 16, null, $q$Verificar funcionamento do indicador de nível do tanque de combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('648b1c86-cc94-4dbe-b3dd-973302e0b80f', 1, $q$Marcador de combustível inoperante ou travado.$q$),
  ('648b1c86-cc94-4dbe-b3dd-973302e0b80f', 2, $q$Leitura imprecisa ou inconsistente em relação ao abastecimento real.$q$),
  ('648b1c86-cc94-4dbe-b3dd-973302e0b80f', 3, $q$Alerta de reserva inoperante quando o nível está baixo.$q$),
  ('648b1c86-cc94-4dbe-b3dd-973302e0b80f', 4, $q$Falha na boia, sensor ou fiação do tanque de combustível.$q$),
  ('648b1c86-cc94-4dbe-b3dd-973302e0b80f', 5, $q$Visor ou ponteiro ilegível/danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('80e44069-893e-4499-8d94-423e95680aec', '954f4de4-8490-4857-8a80-22d93cc0f26f', 17, null, $q$Verificar funcionamento da buzina.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('80e44069-893e-4499-8d94-423e95680aec', 1, $q$Buzina totalmente inoperante ao ser acionada.$q$),
  ('80e44069-893e-4499-8d94-423e95680aec', 2, $q$Som baixo, rouco, falhando ou insuficiente para alerta.$q$),
  ('80e44069-893e-4499-8d94-423e95680aec', 3, $q$Botão/acionamento no volante ou alavanca quebrado ou com mau contato.$q$),
  ('80e44069-893e-4499-8d94-423e95680aec', 4, $q$Funcionamento intermitente.$q$),
  ('80e44069-893e-4499-8d94-423e95680aec', 5, $q$Buzina a ar com vazamento ou pressão insuficiente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('89279d35-258e-4ce0-aaae-fe75b4be8b3a', '954f4de4-8490-4857-8a80-22d93cc0f26f', 18, null, $q$Verificar funcionamento do farol alto.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('89279d35-258e-4ce0-aaae-fe75b4be8b3a', 1, $q$Lâmpada(s) do farol alto queimada(s) ou inoperante(s).$q$),
  ('89279d35-258e-4ce0-aaae-fe75b4be8b3a', 2, $q$Lente trincada, quebrada, opaca ou com infiltração de água.$q$),
  ('89279d35-258e-4ce0-aaae-fe75b4be8b3a', 3, $q$Chave seletora (alto/baixo) com defeito ou não mantendo o farol alto aceso.$q$),
  ('89279d35-258e-4ce0-aaae-fe75b4be8b3a', 4, $q$Foco desregulado ou fiação/conector com mau contato.$q$),
  ('89279d35-258e-4ce0-aaae-fe75b4be8b3a', 5, $q$Indicador de farol alto no painel inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('db573aaf-da8e-449f-a1f6-8e4d8ed160bc', '954f4de4-8490-4857-8a80-22d93cc0f26f', 19, null, $q$Verificar funcionamento do farol baixo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('db573aaf-da8e-449f-a1f6-8e4d8ed160bc', 1, $q$Lâmpada(s) do farol baixo queimada(s) ou não acende(m).$q$),
  ('db573aaf-da8e-449f-a1f6-8e4d8ed160bc', 2, $q$Lente quebrada, amarelada/opaca ou coberta por lama/poeira.$q$),
  ('db573aaf-da8e-449f-a1f6-8e4d8ed160bc', 3, $q$Foco desregulado (baixo demais ou ofuscando outros motoristas).$q$),
  ('db573aaf-da8e-449f-a1f6-8e4d8ed160bc', 4, $q$Mau contato em interruptor, relé ou conector elétrico.$q$),
  ('db573aaf-da8e-449f-a1f6-8e4d8ed160bc', 5, $q$Bloco óptico solto ou com fixação danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b68a96d8-0407-4ddd-900b-6f0b0b59fa24', '954f4de4-8490-4857-8a80-22d93cc0f26f', 20, null, $q$Verificar funcionamento das luzes de lanternas dianteiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b68a96d8-0407-4ddd-900b-6f0b0b59fa24', 1, $q$Lanterna dianteira (meia-luz) queimada em um ou ambos os lados.$q$),
  ('b68a96d8-0407-4ddd-900b-6f0b0b59fa24', 2, $q$Lente trincada, solta, ausente ou com infiltração.$q$),
  ('b68a96d8-0407-4ddd-900b-6f0b0b59fa24', 3, $q$Luzes de delimitação superior (quando existentes) apagadas ou avariadas.$q$),
  ('b68a96d8-0407-4ddd-900b-6f0b0b59fa24', 4, $q$Fiação exposta, oxidada ou com mau contato no soquete.$q$),
  ('b68a96d8-0407-4ddd-900b-6f0b0b59fa24', 5, $q$Cor da luz fora do padrão regulamentar.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1aa8ba22-50fe-458b-906c-d2e76857ed50', '954f4de4-8490-4857-8a80-22d93cc0f26f', 21, null, $q$Verificar funcionamento das luzes de lanternas traseiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1aa8ba22-50fe-458b-906c-d2e76857ed50', 1, $q$Lanterna(s) traseira(s) de posição queimada(s) ou inoperante(s).$q$),
  ('1aa8ba22-50fe-458b-906c-d2e76857ed50', 2, $q$Lente traseira quebrada, trincada ou coberta por sujeira/lama.$q$),
  ('1aa8ba22-50fe-458b-906c-d2e76857ed50', 3, $q$Carcaça solta, danificada ou sem proteção contra impactos.$q$),
  ('1aa8ba22-50fe-458b-906c-d2e76857ed50', 4, $q$Mau contato elétrico, fusível queimado ou chicote danificado.$q$),
  ('1aa8ba22-50fe-458b-906c-d2e76857ed50', 5, $q$Luz de placa traseira queimada ou inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('178a8e81-ea26-4555-8362-ed07f676ae61', '954f4de4-8490-4857-8a80-22d93cc0f26f', 22, null, $q$Verificar funcionamento das luzes indicadoras de setas (pisca).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('178a8e81-ea26-4555-8362-ed07f676ae61', 1, $q$Seta dianteira, lateral ou traseira queimada/inoperante em algum lado.$q$),
  ('178a8e81-ea26-4555-8362-ed07f676ae61', 2, $q$Velocidade de piscagem irregular (muito rápida ou travada).$q$),
  ('178a8e81-ea26-4555-8362-ed07f676ae61', 3, $q$Lente âmbar quebrada, ausente ou desbotada.$q$),
  ('178a8e81-ea26-4555-8362-ed07f676ae61', 4, $q$Alavanca de seta falhando no acionamento ou no retorno.$q$),
  ('178a8e81-ea26-4555-8362-ed07f676ae61', 5, $q$Mau contato no conector ou relé de pisca defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('84fdaf30-983d-452f-b060-e1cd516aeacf', '954f4de4-8490-4857-8a80-22d93cc0f26f', 23, null, $q$Verificar funcionamento das luzes de emergência (pisca alerta).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('84fdaf30-983d-452f-b060-e1cd516aeacf', 1, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('84fdaf30-983d-452f-b060-e1cd516aeacf', 2, $q$Apenas parte das luzes ou um lado pisca ao acionar o alerta.$q$),
  ('84fdaf30-983d-452f-b060-e1cd516aeacf', 3, $q$Falha no relé fazendo o sistema parar ou piscar irregularmente.$q$),
  ('84fdaf30-983d-452f-b060-e1cd516aeacf', 4, $q$Indicador visual do botão/painel inoperante.$q$),
  ('84fdaf30-983d-452f-b060-e1cd516aeacf', 5, $q$Lâmpadas queimadas ou lentes danificadas reduzindo a visibilidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1831fdfb-a907-4663-ba4e-d246cfdb9353', '954f4de4-8490-4857-8a80-22d93cc0f26f', 24, null, $q$Verificar funcionamento das luzes de freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1831fdfb-a907-4663-ba4e-d246cfdb9353', 1, $q$Luz(es) de freio queimada(s) ou não acendendo ao pisar no pedal.$q$),
  ('1831fdfb-a907-4663-ba4e-d246cfdb9353', 2, $q$Lente vermelha trincada, quebrada, ausente ou suja.$q$),
  ('1831fdfb-a907-4663-ba4e-d246cfdb9353', 3, $q$Interruptor/sensor de freio com defeito ou mau contato.$q$),
  ('1831fdfb-a907-4663-ba4e-d246cfdb9353', 4, $q$Luz de freio acesa continuamente sem acionamento do pedal.$q$),
  ('1831fdfb-a907-4663-ba4e-d246cfdb9353', 5, $q$Fiação ou conector danificado na traseira do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('82687fe2-43f2-406b-9483-608d272433b5', '954f4de4-8490-4857-8a80-22d93cc0f26f', 25, null, $q$Verificar funcionamento do alarme de ré.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('82687fe2-43f2-406b-9483-608d272433b5', 1, $q$Alarme sonoro de ré inoperante ao engatar a marcha à ré.$q$),
  ('82687fe2-43f2-406b-9483-608d272433b5', 2, $q$Som baixo ou abafado, não audível em áreas de abastecimento/obra.$q$),
  ('82687fe2-43f2-406b-9483-608d272433b5', 3, $q$Funcionamento intermitente ou falhando ao acionar a ré.$q$),
  ('82687fe2-43f2-406b-9483-608d272433b5', 4, $q$Dispositivo, fiação ou sensor solto, danificado ou sem proteção.$q$),
  ('82687fe2-43f2-406b-9483-608d272433b5', 5, $q$Alarme disparando continuamente fora da marcha à ré.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7f8ed1e8-23c1-4eef-b568-069053ba5223', '954f4de4-8490-4857-8a80-22d93cc0f26f', 26, null, $q$Verificar a existência e funcionamento do tacógrafo, bem como existência de disco / fita para impressão de dados.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7f8ed1e8-23c1-4eef-b568-069053ba5223', 1, $q$Tacógrafo ausente, inoperante ou travado sem registrar dados.$q$),
  ('7f8ed1e8-23c1-4eef-b568-069053ba5223', 2, $q$Ausência de disco-diagrama ou fita/bobina para impressão de dados.$q$),
  ('7f8ed1e8-23c1-4eef-b568-069053ba5223', 3, $q$Disco ou fita rasgado, mal preenchido ou vencido/sem troca no prazo.$q$),
  ('7f8ed1e8-23c1-4eef-b568-069053ba5223', 4, $q$Lacre do tacógrafo rompido, violado ou ausente.$q$),
  ('7f8ed1e8-23c1-4eef-b568-069053ba5223', 5, $q$Certificado de aferição/verificação metrológica vencido ou indisponível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cf611c9b-cdbb-4b8f-9227-404bc70bbfb2', '954f4de4-8490-4857-8a80-22d93cc0f26f', 27, null, $q$Verificar existência, validade, condições do casco, carga e fixação do extintor de incêndio adequado ao veículo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cf611c9b-cdbb-4b8f-9227-404bc70bbfb2', 1, $q$Extintor ausente ou com classe/capacidade inadequada (ex.: inadequado para líquidos inflamáveis/veículo).$q$),
  ('cf611c9b-cdbb-4b8f-9227-404bc70bbfb2', 2, $q$Validade da carga, inspeção ou manutenção vencida.$q$),
  ('cf611c9b-cdbb-4b8f-9227-404bc70bbfb2', 3, $q$Manómetro na faixa vermelha (sem pressão) ou lacre/pino violado ou ausente.$q$),
  ('cf611c9b-cdbb-4b8f-9227-404bc70bbfb2', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('cf611c9b-cdbb-4b8f-9227-404bc70bbfb2', 5, $q$Suporte solto, quebrado ou impedindo acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bd90649d-e384-47b0-8431-74c12a854270', '954f4de4-8490-4857-8a80-22d93cc0f26f', 28, null, $q$Verificar existências de todos os cintos de segurança, bem como seu perfeito funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bd90649d-e384-47b0-8431-74c12a854270', 1, $q$Ausência de cinto de segurança em assento ocupado ou previsto na cabine.$q$),
  ('bd90649d-e384-47b0-8431-74c12a854270', 2, $q$Fita desfiada, cortada, queimada, suja com óleo/combustível ou torcida.$q$),
  ('bd90649d-e384-47b0-8431-74c12a854270', 3, $q$Fivela ou fecho defeituoso, não travando ou soltando sozinho.$q$),
  ('bd90649d-e384-47b0-8431-74c12a854270', 4, $q$Retrator não recolhe a fita ou trava indevidamente.$q$),
  ('bd90649d-e384-47b0-8431-74c12a854270', 5, $q$Fixação na estrutura da cabine frouxa ou com parafuso danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f96632ce-305b-41b0-ac3b-bad00652d6f7', '954f4de4-8490-4857-8a80-22d93cc0f26f', 29, null, $q$Verificar existência e condições de funcionamento dos espelhos retrovisores interno e externos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f96632ce-305b-41b0-ac3b-bad00652d6f7', 1, $q$Espelho retrovisor quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('f96632ce-305b-41b0-ac3b-bad00652d6f7', 2, $q$Suporte ou braço frouxo, torto ou vibrando excessivamente.$q$),
  ('f96632ce-305b-41b0-ac3b-bad00652d6f7', 3, $q$Regulagem manual ou elétrica inoperante ou perdendo o ajuste.$q$),
  ('f96632ce-305b-41b0-ac3b-bad00652d6f7', 4, $q$Campo de visão prejudicado por sujeira, obstrução ou ajuste incorreto.$q$),
  ('f96632ce-305b-41b0-ac3b-bad00652d6f7', 5, $q$Falta de espelho auxiliar (ponto cego) quando exigido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9339d892-0a54-4d53-b59d-69b4e240e82f', '954f4de4-8490-4857-8a80-22d93cc0f26f', 30, null, $q$Verificar funcionamento dos pedais de embreagem, acelerador e freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9339d892-0a54-4d53-b59d-69b4e240e82f', 1, $q$Pedal de embreagem, acelerador ou freio travado, emperrado, com folga excessiva ou retorno falho.$q$),
  ('9339d892-0a54-4d53-b59d-69b4e240e82f', 2, $q$Borracha/revestimento antiderrapante dos pedais desgastado, solto ou ausente.$q$),
  ('9339d892-0a54-4d53-b59d-69b4e240e82f', 3, $q$Acionamento irregular, trepidando, patinando ou com resposta atrasada/brusca.$q$),
  ('9339d892-0a54-4d53-b59d-69b4e240e82f', 4, $q$Folga ou desgaste em articulações, cabos ou cilindros de acionamento.$q$),
  ('9339d892-0a54-4d53-b59d-69b4e240e82f', 5, $q$Obstrução sob os pedais por tapete, garrafa, ferramenta ou detritos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a1bba41d-0f49-4433-aaf0-56bb027486ac', '954f4de4-8490-4857-8a80-22d93cc0f26f', 31, null, $q$Verificar funcionamento da caixa de marcha (câmbio).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a1bba41d-0f49-4433-aaf0-56bb027486ac', 1, $q$Dificuldade severa ou travamento para engatar/desengatar marchas.$q$),
  ('a1bba41d-0f49-4433-aaf0-56bb027486ac', 2, $q$Marchas escapando sozinhas durante a condução ou esforço.$q$),
  ('a1bba41d-0f49-4433-aaf0-56bb027486ac', 3, $q$Ruídos mecânicos anormais (arranhões, zumbidos fortes, batidas) na caixa de câmbio.$q$),
  ('a1bba41d-0f49-4433-aaf0-56bb027486ac', 4, $q$Vazamento de óleo na carcaça, tampas, retentores ou respiro do câmbio.$q$),
  ('a1bba41d-0f49-4433-aaf0-56bb027486ac', 5, $q$Folga excessiva na alavanca de câmbio ou falha no sistema de engate.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f248f808-335c-4bb6-a378-878f3b449b13', '954f4de4-8490-4857-8a80-22d93cc0f26f', 32, null, $q$Verificar estado geral da carroceria.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f248f808-335c-4bb6-a378-878f3b449b13', 1, $q$Estrutura do chassi, suportes do tanque, plataformas ou carroceria com trincas, empenamentos ou corrosão severa.$q$),
  ('f248f808-335c-4bb6-a378-878f3b449b13', 2, $q$Soldas trincadas ou parafusos/grampos de fixação frouxos ou faltando.$q$),
  ('f248f808-335c-4bb6-a378-878f3b449b13', 3, $q$Saliências metálicas, chapas soltas ou cantos vivos oferecendo risco.$q$),
  ('f248f808-335c-4bb6-a378-878f3b449b13', 4, $q$Acúmulo de resíduos, óleo, combustível ou sujidade generalizada.$q$),
  ('f248f808-335c-4bb6-a378-878f3b449b13', 5, $q$Estruturas de proteção ou guarda-corpos (quando existentes) danificados ou frouxos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e0bf5a06-1b8c-4a61-b4d9-b92c90b11a41', '954f4de4-8490-4857-8a80-22d93cc0f26f', 33, null, $q$Verificar estado da pintura.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e0bf5a06-1b8c-4a61-b4d9-b92c90b11a41', 1, $q$Pintura descascada, empolada, queimada ou com corrosão/ferrugem exposta.$q$),
  ('e0bf5a06-1b8c-4a61-b4d9-b92c90b11a41', 2, $q$Falta de identificação visual, faixas ou marcações obrigatórias pintadas/aplicadas.$q$),
  ('e0bf5a06-1b8c-4a61-b4d9-b92c90b11a41', 3, $q$Manchas severas de óleo, combustível ou produtos químicos degradando o acabamento.$q$),
  ('e0bf5a06-1b8c-4a61-b4d9-b92c90b11a41', 4, $q$Retoques precários ou áreas metálicas sem proteção anticorrosiva.$q$),
  ('e0bf5a06-1b8c-4a61-b4d9-b92c90b11a41', 5, $q$Estado da pintura comprometendo a visibilidade ou a conservação do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c7596ad4-e7d7-4581-b017-6101e2cf25d7', '954f4de4-8490-4857-8a80-22d93cc0f26f', 34, null, $q$Verificar estado geral da limpeza.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c7596ad4-e7d7-4581-b017-6101e2cf25d7', 1, $q$Veículo sujo com excesso de lama, poeira, graxa, óleo ou resíduos de combustível.$q$),
  ('c7596ad4-e7d7-4581-b017-6101e2cf25d7', 2, $q$Cabine desorganizada, suja, com lixo, papéis ou objetos soltos.$q$),
  ('c7596ad4-e7d7-4581-b017-6101e2cf25d7', 3, $q$Presença de material inflamável, estopa suja de óleo ou resíduo perigoso solto no veículo.$q$),
  ('c7596ad4-e7d7-4581-b017-6101e2cf25d7', 4, $q$Falta de limpeza em áreas de acesso, degraus, tampas e válvulas.$q$),
  ('c7596ad4-e7d7-4581-b017-6101e2cf25d7', 5, $q$Condição geral de limpeza inadequada para operação segura.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1927871a-e882-43fe-98fb-03d67dff857e', '954f4de4-8490-4857-8a80-22d93cc0f26f', 35, null, $q$Verificar fixação dos para-choques.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1927871a-e882-43fe-98fb-03d67dff857e', 1, $q$Para-choque dianteiro ou traseiro solto, frouxo, desalinhado ou com parafusos faltando.$q$),
  ('1927871a-e882-43fe-98fb-03d67dff857e', 2, $q$Para-choque traseiro torto, trincado, quebrado ou fora da altura regulamentar.$q$),
  ('1927871a-e882-43fe-98fb-03d67dff857e', 3, $q$Ausência de para-choque dianteiro ou traseiro.$q$),
  ('1927871a-e882-43fe-98fb-03d67dff857e', 4, $q$Pontas cortantes ou deformações por impacto sem reparo.$q$),
  ('1927871a-e882-43fe-98fb-03d67dff857e', 5, $q$Ausência ou avaria das faixas refletivas obrigatórias no para-choque traseiro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('273b9885-0bd1-4cc0-ad44-eee88ccccfa0', '954f4de4-8490-4857-8a80-22d93cc0f26f', 36, null, $q$Verificar fixação dos para-lamas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('273b9885-0bd1-4cc0-ad44-eee88ccccfa0', 1, $q$Para-lama ou lameiro solto, frouxo, trincado, rasgado ou ausente.$q$),
  ('273b9885-0bd1-4cc0-ad44-eee88ccccfa0', 2, $q$Suporte de fixação do para-lama quebrado, corroído ou sem firmeza.$q$),
  ('273b9885-0bd1-4cc0-ad44-eee88ccccfa0', 3, $q$Para-lama encostando no pneu ou sem folga segura para esterçamento/suspensão.$q$),
  ('273b9885-0bd1-4cc0-ad44-eee88ccccfa0', 4, $q$Risco de desprendimento durante o deslocamento em via ou obra.$q$),
  ('273b9885-0bd1-4cc0-ad44-eee88ccccfa0', 5, $q$Falta de contenção adequada de respingos, lama ou projeções das rodas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('55923628-8fb1-4f32-8f3c-9e7b2feae93d', '954f4de4-8490-4857-8a80-22d93cc0f26f', 37, null, $q$Verificar as condições do para-brisa dianteiro e traseiro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('55923628-8fb1-4f32-8f3c-9e7b2feae93d', 1, $q$Para-brisa trincado, estilhaçado, riscado ou com lascas prejudicando a visão.$q$),
  ('55923628-8fb1-4f32-8f3c-9e7b2feae93d', 2, $q$Vidro sujo, embaçado ou com película danificada/fora do padrão.$q$),
  ('55923628-8fb1-4f32-8f3c-9e7b2feae93d', 3, $q$Borracha de vedação ressecada, solta ou permitindo infiltração.$q$),
  ('55923628-8fb1-4f32-8f3c-9e7b2feae93d', 4, $q$(Para traseiro: marcar como NA quando o caminhão tanque não possuir vidro traseiro.)$q$),
  ('55923628-8fb1-4f32-8f3c-9e7b2feae93d', 5, $q$Dano no vidro comprometendo a visibilidade segura do condutor.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c9af727d-0f83-4fb1-924e-ecc184108658', '954f4de4-8490-4857-8a80-22d93cc0f26f', 38, null, $q$Verificar condições de funcionamento dos limpadores e lavadores de para-brisa dianteiro e traseiro.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c9af727d-0f83-4fb1-924e-ecc184108658', 1, $q$Palhetas do limpador dianteiro ressecadas, rasgadas ou deixando faixas sem limpeza.$q$),
  ('c9af727d-0f83-4fb1-924e-ecc184108658', 2, $q$Motor ou braço do limpador inoperante, com folga excessiva ou movimento irregular.$q$),
  ('c9af727d-0f83-4fb1-924e-ecc184108658', 3, $q$Lavador/esguicho de água entupido, desregulado ou sem jato adequado.$q$),
  ('c9af727d-0f83-4fb1-924e-ecc184108658', 4, $q$Botão ou chave de acionamento com mau contato ou quebrado.$q$),
  ('c9af727d-0f83-4fb1-924e-ecc184108658', 5, $q$(Para traseiro: marcar como NA quando não houver limpador/lavador traseiro.)$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('557d7844-4aff-4f61-bdf2-50bb815a1336', '954f4de4-8490-4857-8a80-22d93cc0f26f', 39, null, $q$Verificar condições do reservatório de água do lavador de para-brisa.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('557d7844-4aff-4f61-bdf2-50bb815a1336', 1, $q$Reservatório vazio ou sem água/fluido adequado para limpeza do para-brisa.$q$),
  ('557d7844-4aff-4f61-bdf2-50bb815a1336', 2, $q$Reservatório trincado, furado, solto ou vazando líquido.$q$),
  ('557d7844-4aff-4f61-bdf2-50bb815a1336', 3, $q$Tampa do reservatório ausente, frouxa ou sem vedação.$q$),
  ('557d7844-4aff-4f61-bdf2-50bb815a1336', 4, $q$Mangueira ou bomba do lavador entupida, desconectada ou inoperante.$q$),
  ('557d7844-4aff-4f61-bdf2-50bb815a1336', 5, $q$Sujidade ou contaminação dentro do reservatório entupindo os esguichos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cc3c8add-6dde-4b8c-8996-234f777bf658', '954f4de4-8490-4857-8a80-22d93cc0f26f', 40, null, $q$Verificar existência e fechamento da tampa do tanque de combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cc3c8add-6dde-4b8c-8996-234f777bf658', 1, $q$Tampa do tanque de combustível ausente ou substituída por tampa improvisada/inadequada.$q$),
  ('cc3c8add-6dde-4b8c-8996-234f777bf658', 2, $q$Tampa sem vedação, com borracha danificada ou permitindo vazamento/respingo/vapor.$q$),
  ('cc3c8add-6dde-4b8c-8996-234f777bf658', 3, $q$Fechamento/trava com defeito, não fixando firmemente ou soltando com facilidade.$q$),
  ('cc3c8add-6dde-4b8c-8996-234f777bf658', 4, $q$Ausência de chave/trava de segurança quando exigida para evitar abertura indevida.$q$),
  ('cc3c8add-6dde-4b8c-8996-234f777bf658', 5, $q$Respiro da tampa obstruído ou avariado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('54a9a925-20bd-4ef7-b840-f8206da4032d', '954f4de4-8490-4857-8a80-22d93cc0f26f', 41, null, $q$Verificar condições do escapamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('54a9a925-20bd-4ef7-b840-f8206da4032d', 1, $q$Escapamento furado, trincado, corroído, solto ou com abraçadeiras/suportes danificados.$q$),
  ('54a9a925-20bd-4ef7-b840-f8206da4032d', 2, $q$Vazamento de gases de escape antes da saída final ou direcionamento incorreto.$q$),
  ('54a9a925-20bd-4ef7-b840-f8206da4032d', 3, $q$Ausência ou avaria de corta-chama / proteção térmica quando exigida em operação de abastecimento.$q$),
  ('54a9a925-20bd-4ef7-b840-f8206da4032d', 4, $q$Ruído excessivo ou emissão anormal de fumaça/gases.$q$),
  ('54a9a925-20bd-4ef7-b840-f8206da4032d', 5, $q$Escapamento próximo a fiação, mangueiras, combustível ou áreas inflamáveis sem isolamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e3287121-017d-4b73-987f-bb6b17c3664a', '954f4de4-8490-4857-8a80-22d93cc0f26f', 42, null, $q$Verificar existência de placas de identificação dianteira e traseira.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e3287121-017d-4b73-987f-bb6b17c3664a', 1, $q$Placa dianteira ou traseira ausente.$q$),
  ('e3287121-017d-4b73-987f-bb6b17c3664a', 2, $q$Placa amassada, dobrada, trincada ou com caracteres apagados/ilegíveis.$q$),
  ('e3287121-017d-4b73-987f-bb6b17c3664a', 3, $q$Placa coberta por lama, poeira, óleo ou objeto.$q$),
  ('e3287121-017d-4b73-987f-bb6b17c3664a', 4, $q$Fixação frouxa, irregular ou fora do padrão regulamentar.$q$),
  ('e3287121-017d-4b73-987f-bb6b17c3664a', 5, $q$Placa em desacordo com o registro do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('790c1480-91ef-492b-8206-50fd1b029ecb', '954f4de4-8490-4857-8a80-22d93cc0f26f', 43, null, $q$Verificar existência de iluminação e lacre na placa traseira.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('790c1480-91ef-492b-8206-50fd1b029ecb', 1, $q$Iluminação da placa traseira queimada, apagada ou com mau contato.$q$),
  ('790c1480-91ef-492b-8206-50fd1b029ecb', 2, $q$Lente ou suporte da luz de placa danificado, solto ou com infiltração.$q$),
  ('790c1480-91ef-492b-8206-50fd1b029ecb', 3, $q$Lacre da placa traseira (quando aplicável ao padrão da placa) rompido, violado, ausente ou irregular.$q$),
  ('790c1480-91ef-492b-8206-50fd1b029ecb', 4, $q$Dificuldade de leitura noturna da placa traseira por falta de iluminação.$q$),
  ('790c1480-91ef-492b-8206-50fd1b029ecb', 5, $q$Fiação exposta ou danificada junto à placa traseira.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('021ddd8a-f558-456b-b3f9-cc40a57b186e', '954f4de4-8490-4857-8a80-22d93cc0f26f', 44, null, $q$Verificar a existência de vazamentos de água, óleo e/ou combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('021ddd8a-f558-456b-b3f9-cc40a57b186e', 1, $q$Vazamento visível de óleo lubrificante (motor, câmbio, diferencial ou bomba/sistema de abastecimento).$q$),
  ('021ddd8a-f558-456b-b3f9-cc40a57b186e', 2, $q$Vazamento ou gotejamento de combustível (diesel/gasolina/etc.) no tanque, linhas, bomba, mangote ou bico.$q$),
  ('021ddd8a-f558-456b-b3f9-cc40a57b186e', 3, $q$Vazamento de água/líquido de arrefecimento no radiador, mangueiras ou conexões.$q$),
  ('021ddd8a-f558-456b-b3f9-cc40a57b186e', 4, $q$Manchas recentes de fluidos no solo ou na carroceria.$q$),
  ('021ddd8a-f558-456b-b3f9-cc40a57b186e', 5, $q$Cheiro forte de combustível indicando vazamento ou vedação deficiente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6eddebe4-e1ee-4714-a1ee-8636b568cdaa', '954f4de4-8490-4857-8a80-22d93cc0f26f', 45, null, $q$Verificar se existe dispositivo adequado para aterramento durante abastecimento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6eddebe4-e1ee-4714-a1ee-8636b568cdaa', 1, $q$Ausência de cabo, garra ou sistema de aterramento para equalização/descarga estática durante o abastecimento.$q$),
  ('6eddebe4-e1ee-4714-a1ee-8636b568cdaa', 2, $q$Garra de aterramento oxidada, sem mola/pressão firme, danificada ou sem bom contato elétrico.$q$),
  ('6eddebe4-e1ee-4714-a1ee-8636b568cdaa', 3, $q$Cabo de aterramento partido, emendado de forma irregular, curto ou com isolação danificada.$q$),
  ('6eddebe4-e1ee-4714-a1ee-8636b568cdaa', 4, $q$Ponto de aterramento ou tomada de terra indisponível/inoperante no local ou no veículo.$q$),
  ('6eddebe4-e1ee-4714-a1ee-8636b568cdaa', 5, $q$Continuidade elétrica do sistema de aterramento não verificada ou reprovada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('845194f6-1037-48a9-a843-4a7a0a2317fa', '954f4de4-8490-4857-8a80-22d93cc0f26f', 46, null, $q$Verificar a existência de fitas refletivas nas áreas externas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('845194f6-1037-48a9-a843-4a7a0a2317fa', 1, $q$Ausência de fitas refletivas nas laterais, traseira ou para-choque.$q$),
  ('845194f6-1037-48a9-a843-4a7a0a2317fa', 2, $q$Fitas descoladas, rasgadas, falhadas ou em quantidade inferior ao exigido.$q$),
  ('845194f6-1037-48a9-a843-4a7a0a2317fa', 3, $q$Fitas apagadas, queimadas ou sem reflexão noturna eficiente.$q$),
  ('845194f6-1037-48a9-a843-4a7a0a2317fa', 4, $q$Fitas cobertas por sujeira, lama, óleo ou combustível.$q$),
  ('845194f6-1037-48a9-a843-4a7a0a2317fa', 5, $q$Aplicação fora do padrão regulamentar.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0004ed05-664e-4870-af3e-98d436153a70', '954f4de4-8490-4857-8a80-22d93cc0f26f', 47, null, $q$Verificar a existência e funcionamento da válvula de fechamento rápido na descarga do combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0004ed05-664e-4870-af3e-98d436153a70', 1, $q$Válvula de fechamento rápido (emergência/bloqueio rápido) ausente ou inacessível.$q$),
  ('0004ed05-664e-4870-af3e-98d436153a70', 2, $q$Válvula travada, emperrada, com acionamento duro ou sem fechamento rápido e estanque.$q$),
  ('0004ed05-664e-4870-af3e-98d436153a70', 3, $q$Vazamento ou gotejamento na válvula, haste, gaxeta ou conexões.$q$),
  ('0004ed05-664e-4870-af3e-98d436153a70', 4, $q$Alavanca/comando da válvula quebrado, solto ou sem identificação clara de aberto/fechado.$q$),
  ('0004ed05-664e-4870-af3e-98d436153a70', 5, $q$Falha no teste de fechamento antes da operação de abastecimento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e7a7266c-8085-4bfa-874e-6ac29d1f052a', '954f4de4-8490-4857-8a80-22d93cc0f26f', 48, null, $q$Verificar se o acesso à carroceria é adequado e está em boas condições de uso.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e7a7266c-8085-4bfa-874e-6ac29d1f052a', 1, $q$Escada, estribo ou passarela de acesso ausente, solto, empenado, trincado ou corroído.$q$),
  ('e7a7266c-8085-4bfa-874e-6ac29d1f052a', 2, $q$Degraus ou piso escorregadios, desgastados, faltando ou sem aderência antiderrapante.$q$),
  ('e7a7266c-8085-4bfa-874e-6ac29d1f052a', 3, $q$Falta de corrimão ou guarda-corpo de proteção na área elevada/acesso ao tanque.$q$),
  ('e7a7266c-8085-4bfa-874e-6ac29d1f052a', 4, $q$Acúmulo de óleo, combustível, água ou lama no acesso.$q$),
  ('e7a7266c-8085-4bfa-874e-6ac29d1f052a', 5, $q$Obstrução ou altura irregular tornando a subida/descida insegura.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('00b9e627-bf59-4f4b-a354-81252442f52e', '954f4de4-8490-4857-8a80-22d93cc0f26f', 49, null, $q$Verificar se o tanque de combustível está bem vedado e sem vazamentos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('00b9e627-bf59-4f4b-a354-81252442f52e', 1, $q$Vazamento, umidade ou transpiração de combustível no corpo, soldas, tampas ou conexões do tanque.$q$),
  ('00b9e627-bf59-4f4b-a354-81252442f52e', 2, $q$Tampa de inspeção/boca de visita ou respiro sem vedação adequada ou com borracha danificada.$q$),
  ('00b9e627-bf59-4f4b-a354-81252442f52e', 3, $q$Respiro/válvula de alívio ou pressão/vácuo obstruído, travado ou vazando.$q$),
  ('00b9e627-bf59-4f4b-a354-81252442f52e', 4, $q$Trincas, amassados severos, corrosão ou deformação no tanque.$q$),
  ('00b9e627-bf59-4f4b-a354-81252442f52e', 5, $q$Fixação do tanque nos berços/cintas frouxa, danificada ou com folga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('45e8adbc-04a6-4b21-b70d-8cbdd02f9aa2', '954f4de4-8490-4857-8a80-22d93cc0f26f', 50, null, $q$Verificar se existem materiais para calços de estacionamento e sinalização de área para abastecimento (cones, fitas, placas, etc.).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('45e8adbc-04a6-4b21-b70d-8cbdd02f9aa2', 1, $q$Ausência de calços de roda ou de materiais de sinalização/isolamento (cones, fitas, placas).$q$),
  ('45e8adbc-04a6-4b21-b70d-8cbdd02f9aa2', 2, $q$Calços danificados, desgastados ou de tamanho/resistência inadequados.$q$),
  ('45e8adbc-04a6-4b21-b70d-8cbdd02f9aa2', 3, $q$Cones quebrados, sem faixa refletiva ou em quantidade insuficiente para isolar a área.$q$),
  ('45e8adbc-04a6-4b21-b70d-8cbdd02f9aa2', 4, $q$Fita zebrada ou placas de advertência ("Perigo / Inflamável / Não Fume / Proibido Celular") ausentes ou ilegíveis.$q$),
  ('45e8adbc-04a6-4b21-b70d-8cbdd02f9aa2', 5, $q$Materiais sem condição de uso ou armazenados fora de alcance rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e81663bb-399d-4ada-9073-4ac84bfdfad6', '954f4de4-8490-4857-8a80-22d93cc0f26f', 51, null, $q$Verificar a existência do Kit de Mitigação Ambiental e se está completo (verificar itens com a Equipe de Meio Ambiente).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e81663bb-399d-4ada-9073-4ac84bfdfad6', 1, $q$Kit de mitigação ambiental ausente no caminhão ou na área de abastecimento.$q$),
  ('e81663bb-399d-4ada-9073-4ac84bfdfad6', 2, $q$Falta de itens exigidos (mantas/barreiras absorventes, absorvente granulado, sacos impermeáveis, pá/ferramenta antifaisca, EPIs adequados).$q$),
  ('e81663bb-399d-4ada-9073-4ac84bfdfad6', 3, $q$Itens vencidos, molhados, saturados ou degradados sem eficácia.$q$),
  ('e81663bb-399d-4ada-9073-4ac84bfdfad6', 4, $q$Recipiente do kit danificado, sem identificação ou de difícil acesso.$q$),
  ('e81663bb-399d-4ada-9073-4ac84bfdfad6', 5, $q$Kit incompleto ou não validado conforme orientação da equipe de Meio Ambiente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('462e4aa2-c7c3-4c07-bf77-6667a3b89f26', '954f4de4-8490-4857-8a80-22d93cc0f26f', 52, null, $q$Verificar existência da Ficha de Emergência e FISPQ do produto.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('462e4aa2-c7c3-4c07-bf77-6667a3b89f26', 1, $q$Ficha de Emergência e/ou FDS (FISPQ) do produto ausentes na cabine/veículo.$q$),
  ('462e4aa2-c7c3-4c07-bf77-6667a3b89f26', 2, $q$Documento referente a produto diferente do transportado/abastecido ou versão desatualizada.$q$),
  ('462e4aa2-c7c3-4c07-bf77-6667a3b89f26', 3, $q$Documento rasgado, manchado por óleo/combustível, incompleto ou ilegível.$q$),
  ('462e4aa2-c7c3-4c07-bf77-6667a3b89f26', 4, $q$Localização de difícil acesso ou fora do alcance imediato em caso de emergência.$q$),
  ('462e4aa2-c7c3-4c07-bf77-6667a3b89f26', 5, $q$Ausência de informações essenciais de risco, EPI e resposta a vazamento/incêndio.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0224f00b-dcbe-4258-b843-8d9d3b22dae3', '954f4de4-8490-4857-8a80-22d93cc0f26f', 53, null, $q$Verificar se os EPIs estão adequados aos riscos, quando em atividade.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0224f00b-dcbe-4258-b843-8d9d3b22dae3', 1, $q$Falta de EPI obrigatório para a atividade (ex.: óculos de segurança, luvas resistentes a produtos químicos/combustíveis, calçado de segurança, vestimenta adequada).$q$),
  ('0224f00b-dcbe-4258-b843-8d9d3b22dae3', 2, $q$EPI danificado, rasgado, contaminado, vencido ou sem CA válido.$q$),
  ('0224f00b-dcbe-4258-b843-8d9d3b22dae3', 3, $q$Uso de EPI incompatível com o produto ou risco do abastecimento (ex.: luva ou tecido inadequado).$q$),
  ('0224f00b-dcbe-4258-b843-8d9d3b22dae3', 4, $q$Trabalhador executando atividade sem utilizar os EPIs exigidos.$q$),
  ('0224f00b-dcbe-4258-b843-8d9d3b22dae3', 5, $q$Falta de ajuste ou conservação adequada dos EPIs disponíveis.$q$);

-- FOR.CL.GOU.027 — Equipamento de solda (19 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('f9da6545-ae94-4046-a3fb-be4010a55014', 'FOR.CL.GOU.027', $q$Equipamento de solda$q$, $q$Equipamentos e ferramentas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Equipamentos e ferramentas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('70280944-c7b2-44a9-8672-faee664e3d81', 'f9da6545-ae94-4046-a3fb-be4010a55014', 1, null, $q$Condição geral da carcaça do equipamento (sem amassados ou danos visíveis)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('70280944-c7b2-44a9-8672-faee664e3d81', 1, $q$Carcaça amassada, trincada, furada ou deformada por impacto/queda.$q$),
  ('70280944-c7b2-44a9-8672-faee664e3d81', 2, $q$Painel frontal/traseiro solto, quebrado ou com botões/displays danificados.$q$),
  ('70280944-c7b2-44a9-8672-faee664e3d81', 3, $q$Pontos de corrosão severa ou exposição de componentes internos energizados.$q$),
  ('70280944-c7b2-44a9-8672-faee664e3d81', 4, $q$Alça de transporte ou base/pés de apoio quebrados, soltos ou ausentes.$q$),
  ('70280944-c7b2-44a9-8672-faee664e3d81', 5, $q$Acúmulo excessivo de sujeira, poeira metálica ou umidade no equipamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7daef7e3-6044-4a02-be2d-63db13d1d64a', 'f9da6545-ae94-4046-a3fb-be4010a55014', 2, null, $q$O cabo de alimentação está em bom estado (sem cortes ou emendas)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7daef7e3-6044-4a02-be2d-63db13d1d64a', 1, $q$Capa externa do cabo cortada, rasgada, esmagada ou ressecada com fios internos expostos.$q$),
  ('7daef7e3-6044-4a02-be2d-63db13d1d64a', 2, $q$Presença de emendas irregulares, fita isolante solta ou reparos fora do padrão.$q$),
  ('7daef7e3-6044-4a02-be2d-63db13d1d64a', 3, $q$Prensa-cabo / alívio de tração quebrado ou solto na entrada da máquina.$q$),
  ('7daef7e3-6044-4a02-be2d-63db13d1d64a', 4, $q$Sinais de superaquecimento, derretimento ou queimadura no cabo.$q$),
  ('7daef7e3-6044-4a02-be2d-63db13d1d64a', 5, $q$Bitola/seção do cabo incompatível com a corrente nominal do equipamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0c32f036-029d-416b-9d69-e54e03e532bf', 'f9da6545-ae94-4046-a3fb-be4010a55014', 3, null, $q$Plugue de alimentação e tomada estão em boas condições e aterrados$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0c32f036-029d-416b-9d69-e54e03e532bf', 1, $q$Plugue sem o pino de aterramento (3º pino quebrado/removido) ou tomada sem aterramento funcional.$q$),
  ('0c32f036-029d-416b-9d69-e54e03e532bf', 2, $q$Pinos empenados, frouxos, oxidados, carbonizados ou com sinais de arco elétrico.$q$),
  ('0c32f036-029d-416b-9d69-e54e03e532bf', 3, $q$Carcaça do plugue ou da tomada trincada, quebrada ou com fios expostos.$q$),
  ('0c32f036-029d-416b-9d69-e54e03e532bf', 4, $q$Uso de adaptadores improvisados ("T"/benjamim) ou extensão sem proteção adequada.$q$),
  ('0c32f036-029d-416b-9d69-e54e03e532bf', 5, $q$Aquecimento anormal ou mau contato na conexão entre plugue e tomada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8493406d-e645-47da-b0f5-de56a77c0e16', 'f9da6545-ae94-4046-a3fb-be4010a55014', 4, null, $q$O cabo porta-eletrodo está isolado e sem danos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8493406d-e645-47da-b0f5-de56a77c0e16', 1, $q$Isolação do cabo cortada, rachada, queimada ou deixando o condutor de cobre exposto.$q$),
  ('8493406d-e645-47da-b0f5-de56a77c0e16', 2, $q$Emendas improvisadas com fita isolante ou conectores sem isolamento seguro.$q$),
  ('8493406d-e645-47da-b0f5-de56a77c0e16', 3, $q$Cabo superaquecido, endurecido ou com sinais de derretimento.$q$),
  ('8493406d-e645-47da-b0f5-de56a77c0e16', 4, $q$Bitola insuficiente para a corrente de soldagem utilizada.$q$),
  ('8493406d-e645-47da-b0f5-de56a77c0e16', 5, $q$Cabo estendido em local úmido, sobre bordas cortantes ou sob passagem de veículos/peças pesadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c300b8f0-31fe-4002-b036-058ebb88ba48', 'f9da6545-ae94-4046-a3fb-be4010a55014', 5, null, $q$O porta-eletrodo está com bom isolamento e a garra funciona bem$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c300b8f0-31fe-4002-b036-058ebb88ba48', 1, $q$Capa isolante do porta-eletrodo trincada, quebrada, queimada ou faltando (metal energizado exposto).$q$),
  ('c300b8f0-31fe-4002-b036-058ebb88ba48', 2, $q$Mola ou garra de fixação fraca, empenada ou não segurando o eletrodo com firmeza.$q$),
  ('c300b8f0-31fe-4002-b036-058ebb88ba48', 3, $q$Superaquecimento, oxidação severa ou derretimento no ponto de aperto do eletrodo.$q$),
  ('c300b8f0-31fe-4002-b036-058ebb88ba48', 4, $q$Parafuso/fixação do cabo frouxo no interior do porta-eletrodo.$q$),
  ('c300b8f0-31fe-4002-b036-058ebb88ba48', 5, $q$Manopla escorregadia, suja de óleo/graxa ou danificada comprometendo a pegada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4acea70c-604c-464f-ae40-6dcdffb4e2f6', 'f9da6545-ae94-4046-a3fb-be4010a55014', 6, null, $q$O cabo-terra (cabo-obra) está isolado e sem danos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4acea70c-604c-464f-ae40-6dcdffb4e2f6', 1, $q$Isolação do cabo-terra rasgada, cortada, ressecada ou com fios expostos.$q$),
  ('4acea70c-604c-464f-ae40-6dcdffb4e2f6', 2, $q$Emendas improvisadas ou frouxas aumentando a resistência elétrica.$q$),
  ('4acea70c-604c-464f-ae40-6dcdffb4e2f6', 3, $q$Cabo partido parcialmente ou com aquecimento anormal durante a solda.$q$),
  ('4acea70c-604c-464f-ae40-6dcdffb4e2f6', 4, $q$Cabo solto em contato com superfícies molhadas ou passagem de equipamentos.$q$),
  ('4acea70c-604c-464f-ae40-6dcdffb4e2f6', 5, $q$Comprimento ou bitola inadequada para a operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5f7f01a3-2422-4757-87be-13080b71c8d2', 'f9da6545-ae94-4046-a3fb-be4010a55014', 7, null, $q$A garra-terra está firme e em bom contato com o material a soldar$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5f7f01a3-2422-4757-87be-13080b71c8d2', 1, $q$Garra-terra (alicate de massa) com mola fraca, empenada ou sem pressão de aperto.$q$),
  ('5f7f01a3-2422-4757-87be-13080b71c8d2', 2, $q$Mordentes oxidados, sujos de tinta/graxa/escória ou desgastados gerando mau contato.$q$),
  ('5f7f01a3-2422-4757-87be-13080b71c8d2', 3, $q$Conexão do cabo na garra frouxa, oxidada ou com fios soltos.$q$),
  ('5f7f01a3-2422-4757-87be-13080b71c8d2', 4, $q$Fixação feita de forma improvisada (apenas apoiada ou longe do ponto de solda).$q$),
  ('5f7f01a3-2422-4757-87be-13080b71c8d2', 5, $q$Sinais de centelhamento ou aquecimento excessivo no ponto de fixação da garra-terra.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3f3de38d-e83f-4eed-a32f-98c213babe5b', 'f9da6545-ae94-4046-a3fb-be4010a55014', 8, null, $q$As conexões dos cabos na máquina estão firmes (sem folga ou aquecimento)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3f3de38d-e83f-4eed-a32f-98c213babe5b', 1, $q$Conectores rápidos (engate tipo Dinse) frouxos, girando com folga ou mal travados no painel.$q$),
  ('3f3de38d-e83f-4eed-a32f-98c213babe5b', 2, $q$Sinais de derretimento, escurecimento ou carbonização nos bornes/conectores da máquina.$q$),
  ('3f3de38d-e83f-4eed-a32f-98c213babe5b', 3, $q$Isolação de borracha dos conectores rasgada, ressecada ou ausente.$q$),
  ('3f3de38d-e83f-4eed-a32f-98c213babe5b', 4, $q$Aquecimento excessivo nos terminais logo após o início da soldagem.$q$),
  ('3f3de38d-e83f-4eed-a32f-98c213babe5b', 5, $q$Oxidação ou sujeira metálica no encaixe impedindo bom contato elétrico.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('dce4a49f-6b7d-4e77-b7ff-d95877b4623c', 'f9da6545-ae94-4046-a3fb-be4010a55014', 9, null, $q$O ventilador de refrigeração está funcionando e sem obstruções nas saídas de ar$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('dce4a49f-6b7d-4e77-b7ff-d95877b4623c', 1, $q$Ventilador/cooler inoperante, travado ou girando em velocidade anormalmente baixa.$q$),
  ('dce4a49f-6b7d-4e77-b7ff-d95877b4623c', 2, $q$Grade de entrada ou saída de ar obstruída por poeira, limalha, panos ou objetos.$q$),
  ('dce4a49f-6b7d-4e77-b7ff-d95877b4623c', 3, $q$Equipamento encostado em parede/material impedindo a circulação livre de ar.$q$),
  ('dce4a49f-6b7d-4e77-b7ff-d95877b4623c', 4, $q$Ruído anormal, vibração ou atrito nas pás do ventilador.$q$),
  ('dce4a49f-6b7d-4e77-b7ff-d95877b4623c', 5, $q$Grade de proteção ausente ou quebrada permitindo contato com as pás.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('67278da7-6c80-4f36-b783-26aa16ba1fd3', 'f9da6545-ae94-4046-a3fb-be4010a55014', 10, null, $q$Ambiente de soldagem está livre de materiais inflamáveis/combustíveis$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('67278da7-6c80-4f36-b783-26aa16ba1fd3', 1, $q$Presença de líquidos inflamáveis (tintas, solventes, óleo, combustível), panos/estopas sujos ou lixo combustível próximo ao ponto de solda.$q$),
  ('67278da7-6c80-4f36-b783-26aa16ba1fd3', 2, $q$Materiais combustíveis não protegidos por manta térmica/anteparo antichama quando não podem ser removidos.$q$),
  ('67278da7-6c80-4f36-b783-26aa16ba1fd3', 3, $q$Área não isolada/sinalizada expondo terceiros a faíscas ou respingos de solda.$q$),
  ('67278da7-6c80-4f36-b783-26aa16ba1fd3', 4, $q$Presença de tubulações, cilindros de gases ou equipamentos sensíveis sem proteção contra respingos.$q$),
  ('67278da7-6c80-4f36-b783-26aa16ba1fd3', 5, $q$Acúmulo de cavacos metálicos/pó combustível sob a área de trabalho.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('70f3869e-e4e2-403c-a9d9-d1580317168c', 'f9da6545-ae94-4046-a3fb-be4010a55014', 11, null, $q$O local de soldagem possui ventilação adequada (natural ou exaustão)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('70f3869e-e4e2-403c-a9d9-d1580317168c', 1, $q$Soldagem realizada em local fechado/confinado sem exaustor, insuflador ou ventilação cruzada.$q$),
  ('70f3869e-e4e2-403c-a9d9-d1580317168c', 2, $q$Acúmulo visível de fumos metálicos na zona respiratória do soldador.$q$),
  ('70f3869e-e4e2-403c-a9d9-d1580317168c', 3, $q$Exaustor/ventilador inoperante, posicionado de forma incorreta ou sem vazão suficiente.$q$),
  ('70f3869e-e4e2-403c-a9d9-d1580317168c', 4, $q$Falta de renovação de ar adequada para dissipar gases e calor da operação.$q$),
  ('70f3869e-e4e2-403c-a9d9-d1580317168c', 5, $q$Direcionamento do vento/ventilação jogando a fumaça diretamente para o rosto do operador ou colegas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3adb1b96-6ef7-48b2-a14b-ace121ad5153', 'f9da6545-ae94-4046-a3fb-be4010a55014', 12, null, $q$Há Extintor de Incêndio (ABC) próximo e em dia$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3adb1b96-6ef7-48b2-a14b-ace121ad5153', 1, $q$Extintor ABC ausente ou posicionado longe da área de soldagem/obstruído por materiais.$q$),
  ('3adb1b96-6ef7-48b2-a14b-ace121ad5153', 2, $q$Prazo de validade da carga ou da inspeção/manutenção vencido.$q$),
  ('3adb1b96-6ef7-48b2-a14b-ace121ad5153', 3, $q$Ponteiro do manômetro na faixa vermelha (despressurizado).$q$),
  ('3adb1b96-6ef7-48b2-a14b-ace121ad5153', 4, $q$Lacre ou pino de segurança rompido, violado ou ausente.$q$),
  ('3adb1b96-6ef7-48b2-a14b-ace121ad5153', 5, $q$Mangueira, difusor ou suporte danificados impedindo o uso imediato.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a900f4c1-942d-4574-a649-057269d25d69', 'f9da6545-ae94-4046-a3fb-be4010a55014', 13, null, $q$O operador está utilizando Máscara de Solda adequada (filtro correto)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a900f4c1-942d-4574-a649-057269d25d69', 1, $q$Operador soldando sem máscara de solda ou usando apenas óculos comuns.$q$),
  ('a900f4c1-942d-4574-a649-057269d25d69', 2, $q$Tonalidade da lente/filtro incompatível com o processo/amperagem de soldagem.$q$),
  ('a900f4c1-942d-4574-a649-057269d25d69', 3, $q$Lente de proteção trincada, riscada, muito suja de respingos ou escurecimento automático falhando/sem bateria.$q$),
  ('a900f4c1-942d-4574-a649-057269d25d69', 4, $q$Carneira/fixação da máscara quebrada, frouxa ou impedindo o ajuste firme.$q$),
  ('a900f4c1-942d-4574-a649-057269d25d69', 5, $q$Casco da máscara rachado, permitindo passagem de radiação luminosa/UV.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('77b16fcd-a0e0-403c-bb7a-198da46e73cb', 'f9da6545-ae94-4046-a3fb-be4010a55014', 14, null, $q$O operador está utilizando Luvas de Raspa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('77b16fcd-a0e0-403c-bb7a-198da46e73cb', 1, $q$Operador executando solda sem luvas de raspa (ou usando luva de pano/sintética inadequada).$q$),
  ('77b16fcd-a0e0-403c-bb7a-198da46e73cb', 2, $q$Luvas rasgadas, furadas, descosturadas ou com forro/palma queimados.$q$),
  ('77b16fcd-a0e0-403c-bb7a-198da46e73cb', 3, $q$Luvas molhadas ou encharcadas de óleo/graxa (risco de choque elétrico e queimadura).$q$),
  ('77b16fcd-a0e0-403c-bb7a-198da46e73cb', 4, $q$Tamanho inadequado dificultando a firmeza no porta-eletrodo/ferramenta.$q$),
  ('77b16fcd-a0e0-403c-bb7a-198da46e73cb', 5, $q$Luvas sem CA válido ou visivelmente degradadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a20c9c2c-445d-40b3-9f15-a896887786ad', 'f9da6545-ae94-4046-a3fb-be4010a55014', 15, null, $q$O operador está utilizando Avental de Raspa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a20c9c2c-445d-40b3-9f15-a896887786ad', 1, $q$Operador soldando sem avental de raspa.$q$),
  ('a20c9c2c-445d-40b3-9f15-a896887786ad', 2, $q$Avental rasgado, furado, queimado ou com costuras abertas expondo a roupa/corpo.$q$),
  ('a20c9c2c-445d-40b3-9f15-a896887786ad', 3, $q$Tiras, fivelas ou amarras quebradas, frouxas ou improvisadas.$q$),
  ('a20c9c2c-445d-40b3-9f15-a896887786ad', 4, $q$Avental contaminado com óleo, graxa ou produto inflamável.$q$),
  ('a20c9c2c-445d-40b3-9f15-a896887786ad', 5, $q$Comprimento ou proteção frontal insuficiente para a postura de solda.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c3ca1d8c-7aab-467c-8406-47aa3fe7bc4d', 'f9da6545-ae94-4046-a3fb-be4010a55014', 16, null, $q$O operador está utilizando Óculos de Segurança (sob a máscara e na remoção de escória)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c3ca1d8c-7aab-467c-8406-47aa3fe7bc4d', 1, $q$Operador sem óculos de segurança sob a máscara ou durante o esmerilhamento/remoção de escória.$q$),
  ('c3ca1d8c-7aab-467c-8406-47aa3fe7bc4d', 2, $q$Lentes muito riscadas, trincadas, embaçadas ou sujas prejudicando a visão.$q$),
  ('c3ca1d8c-7aab-467c-8406-47aa3fe7bc4d', 3, $q$Hastes quebradas, frouxas ou sem vedação lateral adequada contra projeção de partículas.$q$),
  ('c3ca1d8c-7aab-467c-8406-47aa3fe7bc4d', 4, $q$Óculos inadequados para impacto ou sem CA válido.$q$),
  ('c3ca1d8c-7aab-467c-8406-47aa3fe7bc4d', 5, $q$Uso do óculos apoiado na testa/capacete em vez dos olhos durante a atividade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('36bb43f5-630c-4fd1-9652-76c66a6f4dd5', 'f9da6545-ae94-4046-a3fb-be4010a55014', 17, null, $q$O operador está utilizando Respirador para fumos metálicos (PFF2 ou superior)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('36bb43f5-630c-4fd1-9652-76c66a6f4dd5', 1, $q$Operador executando soldagem sem respirador adequado (PFF2 ou superior).$q$),
  ('36bb43f5-630c-4fd1-9652-76c66a6f4dd5', 2, $q$Respirador rasgado, amassado, úmido, saturado de sujeira ou com elásticos arrebentados/frouxos.$q$),
  ('36bb43f5-630c-4fd1-9652-76c66a6f4dd5', 3, $q$Uso incorreto (fora do nariz/boca, mal ajustado ou com barba impedindo a vedação facial).$q$),
  ('36bb43f5-630c-4fd1-9652-76c66a6f4dd5', 4, $q$Reutilização além do limite de higiene/saturação ou armazenamento em local sujo.$q$),
  ('36bb43f5-630c-4fd1-9652-76c66a6f4dd5', 5, $q$Falta de clipe nasal funcional para vedação adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ea9d1897-ea80-4228-97d6-bcb414990e44', 'f9da6545-ae94-4046-a3fb-be4010a55014', 18, null, $q$O operador está utilizando Calçado de Segurança e Roupas adequadas (mangas longas, sem sintéticos)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ea9d1897-ea80-4228-97d6-bcb414990e44', 1, $q$Operador usando calçado comum, furado, com solado gasto/descolado ou sem biqueira/isolamento adequado.$q$),
  ('ea9d1897-ea80-4228-97d6-bcb414990e44', 2, $q$Uso de roupas de tecido sintético (risco de derretimento sobre a pele com faíscas) ou bermuda/camiseta de manga curta.$q$),
  ('ea9d1897-ea80-4228-97d6-bcb414990e44', 3, $q$Roupas rasgadas, com bolsos abertos (retenção de fagulhas) ou encharcadas de óleo/combustível.$q$),
  ('ea9d1897-ea80-4228-97d6-bcb414990e44', 4, $q$Falta de perneira ou mangote de raspa quando exigido pelo risco/posição da solda.$q$),
  ('ea9d1897-ea80-4228-97d6-bcb414990e44', 5, $q$Calçado ou vestimenta sem condições mínimas de conservação e segurança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ebb0dfe9-d754-4935-99c0-4de17b22867b', 'f9da6545-ae94-4046-a3fb-be4010a55014', 19, null, $q$O equipamento não apresenta superaquecimento ou ruídos anormais$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ebb0dfe9-d754-4935-99c0-4de17b22867b', 1, $q$Desligamento frequente por atuação da proteção térmica (LED/luz de sobretemperatura acesa).$q$),
  ('ebb0dfe9-d754-4935-99c0-4de17b22867b', 2, $q$Odor de queimado, fumaça ou aquecimento excessivo na carcaça/componentes internos.$q$),
  ('ebb0dfe9-d754-4935-99c0-4de17b22867b', 3, $q$Ruídos elétricos/mecânicos anormais (zumbido forte, estalos, vibração excessiva).$q$),
  ('ebb0dfe9-d754-4935-99c0-4de17b22867b', 4, $q$Oscilação brusca do arco elétrico ou perda de potência durante o uso normal.$q$),
  ('ebb0dfe9-d754-4935-99c0-4de17b22867b', 5, $q$Uso contínuo acima do ciclo de trabalho especificado para a amperagem selecionada.$q$);

-- FOR.CL.GOU.028 — Manipulador telescópico (41 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('317dae89-7a3a-4296-b93a-fae5266c71c0', 'FOR.CL.GOU.028', $q$Manipulador telescópico$q$, $q$Máquinas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Máquinas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c6b21a4e-d271-45e4-9e4f-528021d95665', '317dae89-7a3a-4296-b93a-fae5266c71c0', 1, null, $q$Verificar a limpeza.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c6b21a4e-d271-45e4-9e4f-528021d95665', 1, $q$Excesso de lama, poeira, graxa, óleo ou detritos acumulados na máquina ou cabine.$q$),
  ('c6b21a4e-d271-45e4-9e4f-528021d95665', 2, $q$Cabine desorganizada, suja ou com lixo, ferramentas soltas ou objetos que atrapalhem a operação.$q$),
  ('c6b21a4e-d271-45e4-9e4f-528021d95665', 3, $q$Sujidade em degraus, pisos ou comandos aumentando o risco de escorregamento ou erro operacional.$q$),
  ('c6b21a4e-d271-45e4-9e4f-528021d95665', 4, $q$Acúmulo de resíduos em áreas de refrigeração ou visibilidade.$q$),
  ('c6b21a4e-d271-45e4-9e4f-528021d95665', 5, $q$Falta de limpeza após exposição a ambientes agressivos ou poeirentos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f4a48ffd-ca3a-43df-ada8-1e1d96a161c8', '317dae89-7a3a-4296-b93a-fae5266c71c0', 2, null, $q$Verificar o estado da pintura.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f4a48ffd-ca3a-43df-ada8-1e1d96a161c8', 1, $q$Pintura descascada, empolada ou com corrosão/ferrugem aparente na estrutura.$q$),
  ('f4a48ffd-ca3a-43df-ada8-1e1d96a161c8', 2, $q$Falta de identificação visual, faixas ou marcações obrigatórias no equipamento.$q$),
  ('f4a48ffd-ca3a-43df-ada8-1e1d96a161c8', 3, $q$Manchas severas de óleo, combustível ou agentes químicos degradando o acabamento.$q$),
  ('f4a48ffd-ca3a-43df-ada8-1e1d96a161c8', 4, $q$Retoques precários ou áreas metálicas expostas sem proteção anticorrosiva.$q$),
  ('f4a48ffd-ca3a-43df-ada8-1e1d96a161c8', 5, $q$Estado da pintura comprometendo a conservação ou a visibilidade da máquina.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8368ba48-e858-4c33-bfc7-460839e8b48a', '317dae89-7a3a-4296-b93a-fae5266c71c0', 3, null, $q$Verificar o estado dos vidros.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8368ba48-e858-4c33-bfc7-460839e8b48a', 1, $q$Para-brisa ou vidros da cabine trincados, estilhaçados ou com lascas na área de visão do operador.$q$),
  ('8368ba48-e858-4c33-bfc7-460839e8b48a', 2, $q$Vidros sujos, embaçados, riscados ou com película danificada prejudicando a visibilidade.$q$),
  ('8368ba48-e858-4c33-bfc7-460839e8b48a', 3, $q$Borracha de vedação ressecada, solta ou permitindo infiltração de água, poeira ou ruído.$q$),
  ('8368ba48-e858-4c33-bfc7-460839e8b48a', 4, $q$Ausência de algum vidro previsto na cabine.$q$),
  ('8368ba48-e858-4c33-bfc7-460839e8b48a', 5, $q$Dano no vidro comprometendo a visão segura da carga, da lança ou da área ao redor.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8af9662a-e992-4634-bf3e-612d45d3c20c', '317dae89-7a3a-4296-b93a-fae5266c71c0', 4, null, $q$Verificar o estado e fixação do assento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8af9662a-e992-4634-bf3e-612d45d3c20c', 1, $q$Assento solto, bamba, com fixação frouxa ou parafusos/trilhos danificados.$q$),
  ('8af9662a-e992-4634-bf3e-612d45d3c20c', 2, $q$Trilho ou regulagem de distância/altura/inclinação travados ou inoperantes.$q$),
  ('8af9662a-e992-4634-bf3e-612d45d3c20c', 3, $q$Estofamento rasgado, afundado, encharcado ou com espuma degradada.$q$),
  ('8af9662a-e992-4634-bf3e-612d45d3c20c', 4, $q$Suspensão/amortecimento do assento (quando existente) estourado ou sem eficiência.$q$),
  ('8af9662a-e992-4634-bf3e-612d45d3c20c', 5, $q$Falta de firmeza ou estabilidade do assento durante a condução e operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fb6ca481-b9a6-41ae-b2f7-22fea21595d8', '317dae89-7a3a-4296-b93a-fae5266c71c0', 5, null, $q$Verificar o cinto de segurança.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fb6ca481-b9a6-41ae-b2f7-22fea21595d8', 1, $q$Cinto de segurança ausente na cabine.$q$),
  ('fb6ca481-b9a6-41ae-b2f7-22fea21595d8', 2, $q$Fita desfiada, cortada, queimada, suja de óleo/graxa ou excessivamente torcida.$q$),
  ('fb6ca481-b9a6-41ae-b2f7-22fea21595d8', 3, $q$Fivela ou fecho quebrado, não travando com segurança ou soltando sozinho.$q$),
  ('fb6ca481-b9a6-41ae-b2f7-22fea21595d8', 4, $q$Retrator não recolhendo a fita ou travando sem motivo durante o uso.$q$),
  ('fb6ca481-b9a6-41ae-b2f7-22fea21595d8', 5, $q$Fixação do cinto na estrutura do assento ou cabine frouxa ou avariada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('36369560-a87d-4702-8bfa-eb21315ec159', '317dae89-7a3a-4296-b93a-fae5266c71c0', 6, null, $q$Verificar os trincos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('36369560-a87d-4702-8bfa-eb21315ec159', 1, $q$Trinco de porta ou janela quebrado, empenado, solto ou ausente.$q$),
  ('36369560-a87d-4702-8bfa-eb21315ec159', 2, $q$Mecanismo emperrado, duro ou falhando ao travar/destravar.$q$),
  ('36369560-a87d-4702-8bfa-eb21315ec159', 3, $q$Porta abrindo acidentalmente ou não mantendo o fecho firme durante o deslocamento.$q$),
  ('36369560-a87d-4702-8bfa-eb21315ec159', 4, $q$Falta de segurança no travamento de acesso da cabine.$q$),
  ('36369560-a87d-4702-8bfa-eb21315ec159', 5, $q$Desgaste ou folga excessiva no conjunto do trinco.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('89360b10-b5a0-41c7-ba3e-fa35f36b4c31', '317dae89-7a3a-4296-b93a-fae5266c71c0', 7, null, $q$Verificar os faróis alto e baixo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('89360b10-b5a0-41c7-ba3e-fa35f36b4c31', 1, $q$Lâmpada(s) do farol alto e/ou baixo queimada(s) ou inoperante(s).$q$),
  ('89360b10-b5a0-41c7-ba3e-fa35f36b4c31', 2, $q$Lente trincada, quebrada, opaca ou com infiltração.$q$),
  ('89360b10-b5a0-41c7-ba3e-fa35f36b4c31', 3, $q$Chave seletora com defeito ou mau contato impedindo a troca ou o acendimento.$q$),
  ('89360b10-b5a0-41c7-ba3e-fa35f36b4c31', 4, $q$Foco desregulado ou fiação/conector danificado.$q$),
  ('89360b10-b5a0-41c7-ba3e-fa35f36b4c31', 5, $q$Indicador de farol alto no painel inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0b6a30a1-6fb3-48e5-989e-1187146eb58a', '317dae89-7a3a-4296-b93a-fae5266c71c0', 8, null, $q$Verificar os faroletes.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0b6a30a1-6fb3-48e5-989e-1187146eb58a', 1, $q$Farolete(s) (luz de posição/delimitação) queimado(s) ou inoperante(s).$q$),
  ('0b6a30a1-6fb3-48e5-989e-1187146eb58a', 2, $q$Lente quebrada, trincada, solta, ausente ou com infiltração.$q$),
  ('0b6a30a1-6fb3-48e5-989e-1187146eb58a', 3, $q$Mau contato elétrico, soquete oxidado ou fiação exposta.$q$),
  ('0b6a30a1-6fb3-48e5-989e-1187146eb58a', 4, $q$Iluminação fraca ou cor fora do padrão.$q$),
  ('0b6a30a1-6fb3-48e5-989e-1187146eb58a', 5, $q$Fixação frouxa ou carcaça danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('452f453a-310a-49a2-9afa-e2fd03c1ee9f', '317dae89-7a3a-4296-b93a-fae5266c71c0', 9, null, $q$Verificar as lanternas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('452f453a-310a-49a2-9afa-e2fd03c1ee9f', 1, $q$Lanterna(s) de posição/delimitação queimada(s) ou apagada(s).$q$),
  ('452f453a-310a-49a2-9afa-e2fd03c1ee9f', 2, $q$Lente trincada, quebrada, opaca ou coberta por lama/poeira.$q$),
  ('452f453a-310a-49a2-9afa-e2fd03c1ee9f', 3, $q$Carcaça solta, danificada ou sem proteção contra impactos.$q$),
  ('452f453a-310a-49a2-9afa-e2fd03c1ee9f', 4, $q$Mau contato no conector, fusível queimado ou chicote avariado.$q$),
  ('452f453a-310a-49a2-9afa-e2fd03c1ee9f', 5, $q$Visibilidade prejudicada em condições de baixa luminosidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('17210b54-6e4d-41ef-a275-d3489e3d417c', '317dae89-7a3a-4296-b93a-fae5266c71c0', 10, null, $q$Verificar as luzes de freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('17210b54-6e4d-41ef-a275-d3489e3d417c', 1, $q$Luz(es) de freio queimada(s) ou não acendendo ao acionar o pedal.$q$),
  ('17210b54-6e4d-41ef-a275-d3489e3d417c', 2, $q$Lente trincada, quebrada, ausente ou suja.$q$),
  ('17210b54-6e4d-41ef-a275-d3489e3d417c', 3, $q$Interruptor/sensor de freio com defeito ou mau contato.$q$),
  ('17210b54-6e4d-41ef-a275-d3489e3d417c', 4, $q$Luz de freio permanecendo acesa sem acionamento do pedal.$q$),
  ('17210b54-6e4d-41ef-a275-d3489e3d417c', 5, $q$Fiação ou conector danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('83cf6757-872b-4e55-a8c6-03f75fe29425', '317dae89-7a3a-4296-b93a-fae5266c71c0', 11, null, $q$Verificar as luzes indicadoras de direção (setas).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('83cf6757-872b-4e55-a8c6-03f75fe29425', 1, $q$Seta dianteira, lateral ou traseira queimada ou inoperante em algum lado.$q$),
  ('83cf6757-872b-4e55-a8c6-03f75fe29425', 2, $q$Frequência de piscagem irregular (muito rápida ou travada).$q$),
  ('83cf6757-872b-4e55-a8c6-03f75fe29425', 3, $q$Lente quebrada, ausente ou desbotada.$q$),
  ('83cf6757-872b-4e55-a8c6-03f75fe29425', 4, $q$Alavanca/chave de seta falhando no acionamento ou retorno.$q$),
  ('83cf6757-872b-4e55-a8c6-03f75fe29425', 5, $q$Mau contato no conector ou relé de seta defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aed31a0b-0b69-4fed-8e6d-d34c2febe28c', '317dae89-7a3a-4296-b93a-fae5266c71c0', 12, null, $q$Verificar as luzes de emergência (pisca-pisca).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aed31a0b-0b69-4fed-8e6d-d34c2febe28c', 1, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('aed31a0b-0b69-4fed-8e6d-d34c2febe28c', 2, $q$Apenas parte das luzes ou apenas um lado piscando ao acionar o alerta.$q$),
  ('aed31a0b-0b69-4fed-8e6d-d34c2febe28c', 3, $q$Falha no relé impedindo o funcionamento regular do pisca-alerta.$q$),
  ('aed31a0b-0b69-4fed-8e6d-d34c2febe28c', 4, $q$Indicador visual do botão ou painel não acendendo quando ligado.$q$),
  ('aed31a0b-0b69-4fed-8e6d-d34c2febe28c', 5, $q$Lâmpadas queimadas ou lentes avariadas reduzindo a sinalização de emergência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('96c71266-4731-4bdc-9d76-f4fa75b01540', '317dae89-7a3a-4296-b93a-fae5266c71c0', 13, null, $q$Verificar funcionamento da buzina.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('96c71266-4731-4bdc-9d76-f4fa75b01540', 1, $q$Buzina totalmente inoperante ao ser acionada.$q$),
  ('96c71266-4731-4bdc-9d76-f4fa75b01540', 2, $q$Som baixo, rouco, falhando ou insuficiente para alerta na área de operação.$q$),
  ('96c71266-4731-4bdc-9d76-f4fa75b01540', 3, $q$Botão ou acionamento quebrado, travado ou com mau contato.$q$),
  ('96c71266-4731-4bdc-9d76-f4fa75b01540', 4, $q$Funcionamento intermitente.$q$),
  ('96c71266-4731-4bdc-9d76-f4fa75b01540', 5, $q$Fiação ou circuito de acionamento com defeito.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('558e5052-bff1-4aa2-91ba-62746f019a20', '317dae89-7a3a-4296-b93a-fae5266c71c0', 14, null, $q$Verificar funcionamento das luzes e alarme de ré.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('558e5052-bff1-4aa2-91ba-62746f019a20', 1, $q$Luz de ré e/ou alarme sonoro de ré inoperante(s) ao engatar a marcha à ré.$q$),
  ('558e5052-bff1-4aa2-91ba-62746f019a20', 2, $q$Volume do alarme baixo ou abafado, não audível no ambiente operacional.$q$),
  ('558e5052-bff1-4aa2-91ba-62746f019a20', 3, $q$Funcionamento intermitente ou falhando ao acionar a ré.$q$),
  ('558e5052-bff1-4aa2-91ba-62746f019a20', 4, $q$Lente da luz de ré quebrada/suja ou alto-falante/sensor solto/danificado.$q$),
  ('558e5052-bff1-4aa2-91ba-62746f019a20', 5, $q$Luz ou alarme acionado continuamente fora da marcha à ré.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2725de59-a80e-43bc-9c0f-d52aad9e038d', '317dae89-7a3a-4296-b93a-fae5266c71c0', 15, null, $q$Verificar existência, validade e adequação do extintor de incêndio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2725de59-a80e-43bc-9c0f-d52aad9e038d', 1, $q$Extintor ausente no equipamento ou com tipo/capacidade inadequada.$q$),
  ('2725de59-a80e-43bc-9c0f-d52aad9e038d', 2, $q$Validade da carga, inspeção ou manutenção vencida.$q$),
  ('2725de59-a80e-43bc-9c0f-d52aad9e038d', 3, $q$Manómetro na faixa vermelha (despressurizado) ou lacre/pino de segurança violado/ausente.$q$),
  ('2725de59-a80e-43bc-9c0f-d52aad9e038d', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('2725de59-a80e-43bc-9c0f-d52aad9e038d', 5, $q$Suporte solto, quebrado ou dificultando acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('94bf181a-4069-403f-84d9-5e4410eb11ca', '317dae89-7a3a-4296-b93a-fae5266c71c0', 16, null, $q$Verificar o nível de óleo hidráulico - completar se necessário.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('94bf181a-4069-403f-84d9-5e4410eb11ca', 1, $q$Nível de óleo hidráulico abaixo do mínimo indicado no visor/vareta/reservatório.$q$),
  ('94bf181a-4069-403f-84d9-5e4410eb11ca', 2, $q$Reposição/complementação não realizada quando o nível está baixo.$q$),
  ('94bf181a-4069-403f-84d9-5e4410eb11ca', 3, $q$Óleo com aspecto contaminado, leitoso, escuro ou fora da especificação.$q$),
  ('94bf181a-4069-403f-84d9-5e4410eb11ca', 4, $q$Tampa ou respiro do reservatório hidráulico danificado, frouxo ou obstruído.$q$),
  ('94bf181a-4069-403f-84d9-5e4410eb11ca', 5, $q$Vazamento associado à perda de nível no sistema hidráulico.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2702c319-1916-4754-a33e-0a4c8e9a416f', '317dae89-7a3a-4296-b93a-fae5266c71c0', 17, null, $q$Verificar se o sistema hidráulico, conexões, mangueiras, etc. Se apresenta em boas condições, sem vazamentos e com conexões por dispositivos específicos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2702c319-1916-4754-a33e-0a4c8e9a416f', 1, $q$Vazamento ou escorrimento de óleo hidráulico em mangueiras, conexões, válvulas ou blocos.$q$),
  ('2702c319-1916-4754-a33e-0a4c8e9a416f', 2, $q$Mangueiras ressecadas, rachadas, estufadas, cortadas ou com abrasão/malha exposta.$q$),
  ('2702c319-1916-4754-a33e-0a4c8e9a416f', 3, $q$Conexões com folga, gambiarras/adaptações fora do padrão ou sem dispositivo específico adequado.$q$),
  ('2702c319-1916-4754-a33e-0a4c8e9a416f', 4, $q$Mangueiras sem proteção contra atrito ou calor/partes móveis.$q$),
  ('2702c319-1916-4754-a33e-0a4c8e9a416f', 5, $q$Queda de pressão, lentidão ou ruído anormal no sistema hidráulico.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1b014474-7e6c-4eb6-9bad-2e2aef82e3b6', '317dae89-7a3a-4296-b93a-fae5266c71c0', 18, null, $q$Verificar estado dos cilindros hidráulicos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1b014474-7e6c-4eb6-9bad-2e2aef82e3b6', 1, $q$Vazamento de óleo pelas vedações/gaxetas ou conexões dos cilindros hidráulicos.$q$),
  ('1b014474-7e6c-4eb6-9bad-2e2aef82e3b6', 2, $q$Haste do cilindro riscada, amassada, empenada, oxidada ou com marcas de impacto.$q$),
  ('1b014474-7e6c-4eb6-9bad-2e2aef82e3b6', 3, $q$Corpo/camisa do cilindro amassado, trincado ou com folga nos olhais/pinos de fixação.$q$),
  ('1b014474-7e6c-4eb6-9bad-2e2aef82e3b6', 4, $q$Recuo ou avanço irregular, com trancos ou perda de sustentação da carga.$q$),
  ('1b014474-7e6c-4eb6-9bad-2e2aef82e3b6', 5, $q$Protetor de haste (quando aplicável) danificado ou ausente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('96d5243b-f0a1-4fef-a9c1-a4a26faa2643', '317dae89-7a3a-4296-b93a-fae5266c71c0', 19, null, $q$Verificar o nível de combustível (óleo diesel).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('96d5243b-f0a1-4fef-a9c1-a4a26faa2643', 1, $q$Nível de óleo diesel abaixo do mínimo ou próximo da reserva comprometendo a operação contínua.$q$),
  ('96d5243b-f0a1-4fef-a9c1-a4a26faa2643', 2, $q$Indicador de combustível no painel inoperante ou impreciso.$q$),
  ('96d5243b-f0a1-4fef-a9c1-a4a26faa2643', 3, $q$Tampa do tanque de combustível solta, sem vedação ou danificada.$q$),
  ('96d5243b-f0a1-4fef-a9c1-a4a26faa2643', 4, $q$Vazamento ou odor de diesel próximo ao tanque ou linhas.$q$),
  ('96d5243b-f0a1-4fef-a9c1-a4a26faa2643', 5, $q$Abastecimento feito de forma insegura ou com combustível contaminado/fora do padrão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('55216517-eb38-49bc-b807-e2eef93a6272', '317dae89-7a3a-4296-b93a-fae5266c71c0', 20, null, $q$Verificar o nível do óleo motor.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('55216517-eb38-49bc-b807-e2eef93a6272', 1, $q$Nível de óleo do motor abaixo do mínimo na vareta de medição.$q$),
  ('55216517-eb38-49bc-b807-e2eef93a6272', 2, $q$Óleo muito degradado, contaminado ou com aspecto anormal (ex.: borra excessiva ou contaminação).$q$),
  ('55216517-eb38-49bc-b807-e2eef93a6272', 3, $q$Vareta de medição travada, danificada ou difícil de ler.$q$),
  ('55216517-eb38-49bc-b807-e2eef93a6272', 4, $q$Vazamento de óleo no motor impedindo manter o nível adequado.$q$),
  ('55216517-eb38-49bc-b807-e2eef93a6272', 5, $q$Tampa de abastecimento de óleo frouxa, trincada ou sem vedação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3afe84db-1beb-4028-a619-b1da30a8c1d1', '317dae89-7a3a-4296-b93a-fae5266c71c0', 21, null, $q$Verificar nível do líquido refrigerante (água do radiador).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3afe84db-1beb-4028-a619-b1da30a8c1d1', 1, $q$Nível de água/líquido de arrefecimento abaixo do mínimo no reservatório ou radiador.$q$),
  ('3afe84db-1beb-4028-a619-b1da30a8c1d1', 2, $q$Ausência de aditivo/fluido adequado quando exigido ou líquido sujo/enferrujado/contaminado.$q$),
  ('3afe84db-1beb-4028-a619-b1da30a8c1d1', 3, $q$Tampa do reservatório ou do radiador trincada, frouxa ou com vedação comprometida.$q$),
  ('3afe84db-1beb-4028-a619-b1da30a8c1d1', 4, $q$Vazamento de líquido refrigerante em mangueiras, radiador, bomba d'água ou conexões.$q$),
  ('3afe84db-1beb-4028-a619-b1da30a8c1d1', 5, $q$Risco de superaquecimento do motor por nível baixo ou perda de fluido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d42e7c9b-3bda-4bc7-9db8-bfdd2c747e10', '317dae89-7a3a-4296-b93a-fae5266c71c0', 22, null, $q$Verificar estado e calibragem dos pneus.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d42e7c9b-3bda-4bc7-9db8-bfdd2c747e10', 1, $q$Pneu com desgaste além do limite permitido (banda gasta / TWI atingido).$q$),
  ('d42e7c9b-3bda-4bc7-9db8-bfdd2c747e10', 2, $q$Calibragem incorreta (abaixo ou acima da pressão recomendada para o equipamento/carga).$q$),
  ('d42e7c9b-3bda-4bc7-9db8-bfdd2c747e10', 3, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('d42e7c9b-3bda-4bc7-9db8-bfdd2c747e10', 4, $q$Desgaste irregular acentuado ou dano na carcaça/flanco.$q$),
  ('d42e7c9b-3bda-4bc7-9db8-bfdd2c747e10', 5, $q$Objeto encravado na banda de rodagem ou válvula com vazamento/avaria.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a4935704-56df-444f-80b0-107ad054d826', '317dae89-7a3a-4296-b93a-fae5266c71c0', 23, null, $q$Verificar o estado das porcas de fixação das rodas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a4935704-56df-444f-80b0-107ad054d826', 1, $q$Porcas ou prisioneiros de roda faltando, frouxos ou sem aperto adequado.$q$),
  ('a4935704-56df-444f-80b0-107ad054d826', 2, $q$Rosca espanada, danificada, oxidada severamente ou porcas trincadas/deformadas.$q$),
  ('a4935704-56df-444f-80b0-107ad054d826', 3, $q$Sinais de folga ou desgaste no furo da roda/porca.$q$),
  ('a4935704-56df-444f-80b0-107ad054d826', 4, $q$Falta de indicador de porca solta (quando utilizado) ou desalinhamento na fixação.$q$),
  ('a4935704-56df-444f-80b0-107ad054d826', 5, $q$Risco de soltura da roda durante o deslocamento ou operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2b19168b-c764-4b61-8609-8a1ff1b779cc', '317dae89-7a3a-4296-b93a-fae5266c71c0', 24, null, $q$Verificar estado do freio de serviço (pedal).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2b19168b-c764-4b61-8609-8a1ff1b779cc', 1, $q$Pedal de freio com curso excessivo, "borrachudo", baixo ou sem resposta adequada.$q$),
  ('2b19168b-c764-4b61-8609-8a1ff1b779cc', 2, $q$Eficiência de frenagem reduzida ou máquina puxando para um lado ao frear.$q$),
  ('2b19168b-c764-4b61-8609-8a1ff1b779cc', 3, $q$Vazamento de fluido ou ar no sistema de freio.$q$),
  ('2b19168b-c764-4b61-8609-8a1ff1b779cc', 4, $q$Ruídos metálicos, rangidos ou vibração anormal durante a frenagem.$q$),
  ('2b19168b-c764-4b61-8609-8a1ff1b779cc', 5, $q$Falha no alerta de falha/pressão do sistema de freio no painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a58811fd-5a83-47d9-853d-0b18e0d9da09', '317dae89-7a3a-4296-b93a-fae5266c71c0', 25, null, $q$Verificar funcionamento e estado do manete de direção.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a58811fd-5a83-47d9-853d-0b18e0d9da09', 1, $q$Manete/alavanca de direção (ou volante/joystick de direção, conforme o modelo) com folga excessiva ou travamento.$q$),
  ('a58811fd-5a83-47d9-853d-0b18e0d9da09', 2, $q$Resposta imprecisa, atrasada, dura ou sem retorno adequado.$q$),
  ('a58811fd-5a83-47d9-853d-0b18e0d9da09', 3, $q$Empunhadura/botão quebrado, solto, desgastado ou com mau contato.$q$),
  ('a58811fd-5a83-47d9-853d-0b18e0d9da09', 4, $q$Vazamento hidráulico ou falha no comando de direção.$q$),
  ('a58811fd-5a83-47d9-853d-0b18e0d9da09', 5, $q$Identificação ou função do comando comprometida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b3997e4e-1c96-4fea-8c20-a8d035505e71', '317dae89-7a3a-4296-b93a-fae5266c71c0', 26, null, $q$Verificar funcionamento e estado do manete de sinalização.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b3997e4e-1c96-4fea-8c20-a8d035505e71', 1, $q$Manete/chave de sinalização (setas/luzes) travado, quebrado, frouxo ou com mau contato.$q$),
  ('b3997e4e-1c96-4fea-8c20-a8d035505e71', 2, $q$Falha ao acionar ou desarmar setas, faróis ou luzes de sinalização.$q$),
  ('b3997e4e-1c96-4fea-8c20-a8d035505e71', 3, $q$Retorno automático inoperante ou com folga excessiva.$q$),
  ('b3997e4e-1c96-4fea-8c20-a8d035505e71', 4, $q$Símbolos/identificação apagados ou ilegíveis no manete.$q$),
  ('b3997e4e-1c96-4fea-8c20-a8d035505e71', 5, $q$Funcionamento intermitente durante o teste.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6b7d2a38-77b3-4492-a606-9333176b6ffa', '317dae89-7a3a-4296-b93a-fae5266c71c0', 27, null, $q$Verificar condições dos garfos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6b7d2a38-77b3-4492-a606-9333176b6ffa', 1, $q$Garfos empenados, tortos, desalinhados ou com diferença de altura entre as lâminas.$q$),
  ('6b7d2a38-77b3-4492-a606-9333176b6ffa', 2, $q$Trincas, fissuras, desgaste excessivo no calcanhar/dorso ou redução de espessura além do limite.$q$),
  ('6b7d2a38-77b3-4492-a606-9333176b6ffa', 3, $q$Travas de posicionamento dos garfos ausentes, quebradas ou sem retenção segura.$q$),
  ('6b7d2a38-77b3-4492-a606-9333176b6ffa', 4, $q$Falta de identificação de capacidade legível nos garfos.$q$),
  ('6b7d2a38-77b3-4492-a606-9333176b6ffa', 5, $q$Folga excessiva ou montagem incorreta no carro porta-garfos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('12c07929-ba92-4683-8c3b-987f830ffa57', '317dae89-7a3a-4296-b93a-fae5266c71c0', 28, null, $q$Verificar a existência do Manual de Operação.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('12c07929-ba92-4683-8c3b-987f830ffa57', 1, $q$Manual de operação ausente na cabine ou no local da operação.$q$),
  ('12c07929-ba92-4683-8c3b-987f830ffa57', 2, $q$Manual incompleto, rasgado, ilegível ou correspondente a outro modelo/versão.$q$),
  ('12c07929-ba92-4683-8c3b-987f830ffa57', 3, $q$Localização de difícil acesso ou sem conservação adequada.$q$),
  ('12c07929-ba92-4683-8c3b-987f830ffa57', 4, $q$Falta de consulta ou disponibilidade das instruções de segurança e operação do fabricante.$q$),
  ('12c07929-ba92-4683-8c3b-987f830ffa57', 5, $q$Ausência de orientações de emergência ou limites operacionais no manual.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d99f26b7-2fcd-484d-8751-de696528895b', '317dae89-7a3a-4296-b93a-fae5266c71c0', 29, null, $q$Verificar a existência do Diagrama de Cargas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d99f26b7-2fcd-484d-8751-de696528895b', 1, $q$Diagrama de cargas (gráfico de capacidade x alcance/ângulo/altura) ausente na cabine.$q$),
  ('d99f26b7-2fcd-484d-8751-de696528895b', 2, $q$Diagrama rasgado, manchado, desbotado, coberto ou ilegível.$q$),
  ('d99f26b7-2fcd-484d-8751-de696528895b', 3, $q$Diagrama incompatível com o modelo, lança ou acessórios instalados no manipulador.$q$),
  ('d99f26b7-2fcd-484d-8751-de696528895b', 4, $q$Posicionamento dificultando a leitura rápida pelo operador durante o trabalho.$q$),
  ('d99f26b7-2fcd-484d-8751-de696528895b', 5, $q$Falta de clareza quanto às capacidades máximas nas diferentes posições da lança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c9ac9fe0-3ea9-4fb0-8e39-8c52829c5aab', '317dae89-7a3a-4296-b93a-fae5266c71c0', 30, null, $q$Verificar funcionamento do limpador de pára-brisa.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c9ac9fe0-3ea9-4fb0-8e39-8c52829c5aab', 1, $q$Palhetas do limpador ressecadas, rasgadas, deformadas ou falhando na limpeza do vidro.$q$),
  ('c9ac9fe0-3ea9-4fb0-8e39-8c52829c5aab', 2, $q$Motor ou braço do limpador inoperante, com folga excessiva ou movimento irregular.$q$),
  ('c9ac9fe0-3ea9-4fb0-8e39-8c52829c5aab', 3, $q$Chave/botão de acionamento com mau contato ou defeito.$q$),
  ('c9ac9fe0-3ea9-4fb0-8e39-8c52829c5aab', 4, $q$Velocidades do limpador falhando ou travando durante o uso.$q$),
  ('c9ac9fe0-3ea9-4fb0-8e39-8c52829c5aab', 5, $q$Braço ou palheta desalinhada riscando ou não varrendo a área de visão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('db3b48f0-161b-428e-8bdf-93638a1734d5', '317dae89-7a3a-4296-b93a-fae5266c71c0', 31, null, $q$Verificar funcionamento do medidor de temperatura do óleo.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('db3b48f0-161b-428e-8bdf-93638a1734d5', 1, $q$Medidor/indicador de temperatura do óleo (hidráulico ou transmissão/motor, conforme o painel) inoperante.$q$),
  ('db3b48f0-161b-428e-8bdf-93638a1734d5', 2, $q$Leitura imprecisa, travada ou apresentando indicação de superaquecimento.$q$),
  ('db3b48f0-161b-428e-8bdf-93638a1734d5', 3, $q$Alarme ou luz de advertência de temperatura alta inoperante ou acionada.$q$),
  ('db3b48f0-161b-428e-8bdf-93638a1734d5', 4, $q$Falha no sensor, fiação ou visor/display do instrumento.$q$),
  ('db3b48f0-161b-428e-8bdf-93638a1734d5', 5, $q$Dificuldade de leitura por falha de iluminação ou vidro danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a8489623-2dcf-4f70-9a9d-c059f34d21a0', '317dae89-7a3a-4296-b93a-fae5266c71c0', 32, null, $q$Verificar funcionamento das luzes do painel.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a8489623-2dcf-4f70-9a9d-c059f34d21a0', 1, $q$Iluminação do painel apagada, fraca ou com lâmpadas/LEDs queimados.$q$),
  ('a8489623-2dcf-4f70-9a9d-c059f34d21a0', 2, $q$Luzes de advertência críticas acesas indicando anomalia.$q$),
  ('a8489623-2dcf-4f70-9a9d-c059f34d21a0', 3, $q$Piscagem irregular ou falha no controle de iluminação do painel.$q$),
  ('a8489623-2dcf-4f70-9a9d-c059f34d21a0', 4, $q$Visibilidade noturna ou em baixa luz prejudicada.$q$),
  ('a8489623-2dcf-4f70-9a9d-c059f34d21a0', 5, $q$Mau contato ou fusível queimado no circuito do painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b2f844b3-86e9-4bd5-a0e6-f044817ebf3e', '317dae89-7a3a-4296-b93a-fae5266c71c0', 33, null, $q$Verificar estado dos retrovisores.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b2f844b3-86e9-4bd5-a0e6-f044817ebf3e', 1, $q$Espelho retrovisor quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('b2f844b3-86e9-4bd5-a0e6-f044817ebf3e', 2, $q$Suporte ou haste frouxa, torta, enferrujada ou sem fixação firme.$q$),
  ('b2f844b3-86e9-4bd5-a0e6-f044817ebf3e', 3, $q$Regulagem manual ou elétrica travada ou perdendo o ajuste com a vibração.$q$),
  ('b2f844b3-86e9-4bd5-a0e6-f044817ebf3e', 4, $q$Campo de visão obstruído, sujo ou mal direcionado.$q$),
  ('b2f844b3-86e9-4bd5-a0e6-f044817ebf3e', 5, $q$Falta de retrovisor obrigatório para visibilidade lateral/traseira.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('25bb0546-c5c1-4af1-96ac-4b237c6cd200', '317dae89-7a3a-4296-b93a-fae5266c71c0', 34, null, $q$Verificar se o operador é qualificado e se está identificado.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('25bb0546-c5c1-4af1-96ac-4b237c6cd200', 1, $q$Operador sem qualificação, capacitação ou autorização formal para operar manipulador telescópico.$q$),
  ('25bb0546-c5c1-4af1-96ac-4b237c6cd200', 2, $q$Falta de identificação funcional/crachá ou comprovação de habilitação no local.$q$),
  ('25bb0546-c5c1-4af1-96ac-4b237c6cd200', 3, $q$Capacitação/autorização vencida ou incompatível com o equipamento/atividade.$q$),
  ('25bb0546-c5c1-4af1-96ac-4b237c6cd200', 4, $q$Operação realizada por trabalhador não designado ou sem liberação.$q$),
  ('25bb0546-c5c1-4af1-96ac-4b237c6cd200', 5, $q$Ausência de registro da qualificação do operador.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('56e4bf2b-d700-4625-8038-b58688d4082d', '317dae89-7a3a-4296-b93a-fae5266c71c0', 35, null, $q$Verificar se a carga a ser levantada é compatível com o equipamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('56e4bf2b-d700-4625-8038-b58688d4082d', 1, $q$Peso da carga excedendo a capacidade nominal do manipulador para o alcance/ângulo/altura da operação.$q$),
  ('56e4bf2b-d700-4625-8038-b58688d4082d', 2, $q$Carga mal distribuída, instável, com centro de gravidade fora do padrão ou sem amarração segura.$q$),
  ('56e4bf2b-d700-4625-8038-b58688d4082d', 3, $q$Dimensão ou formato da carga incompatível com os garfos/acessório ou gerando interferência.$q$),
  ('56e4bf2b-d700-4625-8038-b58688d4082d', 4, $q$Peso da carga não verificado ou estimado sem critério seguro.$q$),
  ('56e4bf2b-d700-4625-8038-b58688d4082d', 5, $q$Operação realizada fora da zona segura indicada no diagrama de cargas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5b98741e-df3f-4aec-9989-df15d2634000', '317dae89-7a3a-4296-b93a-fae5266c71c0', 36, null, $q$Verificar se a máquina está nivelada sobre superfície firme.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5b98741e-df3f-4aec-9989-df15d2634000', 1, $q$Manipulador posicionado em terreno inclinado/desnivelado além do limite seguro sem nivelamento adequado.$q$),
  ('5b98741e-df3f-4aec-9989-df15d2634000', 2, $q$Solo fofo, arenoso, encharcado, irregular ou sem resistência para suportar a máquina e a carga.$q$),
  ('5b98741e-df3f-4aec-9989-df15d2634000', 3, $q$Estabilizadores/patolas (quando existentes) mal apoiados, sem calço ou em superfície instável.$q$),
  ('5b98741e-df3f-4aec-9989-df15d2634000', 4, $q$Risco de tombamento ou perda de estabilidade durante a elevação ou deslocamento com carga.$q$),
  ('5b98741e-df3f-4aec-9989-df15d2634000', 5, $q$Falta de verificação do nivelamento ou do indicador de inclinação antes de elevar a carga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('dfb5fd89-8a5a-43cd-9943-176129c4c25c', '317dae89-7a3a-4296-b93a-fae5266c71c0', 37, null, $q$Verificar se existem meios de acesso, com proteção adequada, a todos os locais úteis para as operações de manutenção e verificação do equipamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('dfb5fd89-8a5a-43cd-9943-176129c4c25c', 1, $q$Escadas, degraus, corrimãos ou plataformas de acesso ausentes, danificados, soltos ou escorregadios.$q$),
  ('dfb5fd89-8a5a-43cd-9943-176129c4c25c', 2, $q$Falta de proteção adequada contra queda ou contato em pontos de verificação/manutenção.$q$),
  ('dfb5fd89-8a5a-43cd-9943-176129c4c25c', 3, $q$Acesso obstruído, estreito, instável ou exigindo postura/improvisação insegura.$q$),
  ('dfb5fd89-8a5a-43cd-9943-176129c4c25c', 4, $q$Degraus ou superfícies com óleo, graxa, lama ou sujeira.$q$),
  ('dfb5fd89-8a5a-43cd-9943-176129c4c25c', 5, $q$Impossibilidade de alcançar pontos de inspeção/manutenção com segurança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c181d63f-6e07-4463-a6c7-09cadd433256', '317dae89-7a3a-4296-b93a-fae5266c71c0', 38, null, $q$Verificar se as partes rotativas estão protegidas contra contato acidental.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c181d63f-6e07-4463-a6c7-09cadd433256', 1, $q$Proteção/grade/carenagem de partes rotativas (ventilador, correias, polias, eixos) ausente ou removida.$q$),
  ('c181d63f-6e07-4463-a6c7-09cadd433256', 2, $q$Proteção trincada, empenada, solta ou com abertura permitindo acesso acidental.$q$),
  ('c181d63f-6e07-4463-a6c7-09cadd433256', 3, $q$Fixação da guarda protetora frouxa ou sem travamento seguro.$q$),
  ('c181d63f-6e07-4463-a6c7-09cadd433256', 4, $q$Modificação não autorizada na proteção original.$q$),
  ('c181d63f-6e07-4463-a6c7-09cadd433256', 5, $q$Risco de aprisionamento ou contato com componente em movimento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1e60f4ce-38dd-4acb-b525-6978f4e292e7', '317dae89-7a3a-4296-b93a-fae5266c71c0', 39, null, $q$Verificar o perfeito funcionamento da lança e telescópio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1e60f4ce-38dd-4acb-b525-6978f4e292e7', 1, $q$Extensão/retração do telescópio ou elevação/abaixamento da lança com trancos, lentidão ou travamento.$q$),
  ('1e60f4ce-38dd-4acb-b525-6978f4e292e7', 2, $q$Ruídos anormais, estalos ou folga excessiva nos deslizantes/guias da lança telescópica.$q$),
  ('1e60f4ce-38dd-4acb-b525-6978f4e292e7', 3, $q$Perda de sustentação, deriva ou movimento involuntário da lança.$q$),
  ('1e60f4ce-38dd-4acb-b525-6978f4e292e7', 4, $q$Desgaste excessivo ou ressecamento nas sapatas/guias de deslizamento da lança.$q$),
  ('1e60f4ce-38dd-4acb-b525-6978f4e292e7', 5, $q$Falha nos comandos ou sistemas de segurança da lança/telescópio.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6d2264d9-d1de-4f36-b1dc-28d92de34347', '317dae89-7a3a-4296-b93a-fae5266c71c0', 40, null, $q$Verificar a existência e conservação de placas com indicação do limite de capacidade nominal.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6d2264d9-d1de-4f36-b1dc-28d92de34347', 1, $q$Placa de indicação da capacidade nominal ausente no equipamento.$q$),
  ('6d2264d9-d1de-4f36-b1dc-28d92de34347', 2, $q$Placa danificada, rasgada, desbotada, coberta ou ilegível.$q$),
  ('6d2264d9-d1de-4f36-b1dc-28d92de34347', 3, $q$Informação de capacidade apagada ou divergente da configuração real do manipulador.$q$),
  ('6d2264d9-d1de-4f36-b1dc-28d92de34347', 4, $q$Placa instalada em local escondido ou de difícil visualização.$q$),
  ('6d2264d9-d1de-4f36-b1dc-28d92de34347', 5, $q$Falta de clareza quanto aos limites nominais de carga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6b57719d-be2f-43e4-9fdc-d548a7f26886', '317dae89-7a3a-4296-b93a-fae5266c71c0', 41, null, $q$Verificar se os EPIs estão adequados aos riscos, quando em atividade.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6b57719d-be2f-43e4-9fdc-d548a7f26886', 1, $q$Falta de EPI obrigatório para a atividade (capacete, óculos, protetor auditivo, calçado de segurança, luvas quando aplicável).$q$),
  ('6b57719d-be2f-43e4-9fdc-d548a7f26886', 2, $q$EPI danificado, rasgado, vencido, sujo/contaminado ou sem CA válido.$q$),
  ('6b57719d-be2f-43e4-9fdc-d548a7f26886', 3, $q$Uso de EPI incompatível com o risco da tarefa ou do ambiente.$q$),
  ('6b57719d-be2f-43e4-9fdc-d548a7f26886', 4, $q$Operador ou equipe executando atividade sem utilizar os EPIs exigidos.$q$);

-- FOR.CL.GOU.029 — Pá carregadeira (25 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 'FOR.CL.GOU.029', $q$Pá carregadeira$q$, $q$Máquinas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Máquinas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9fe4ba36-bb54-4fd7-ab5c-e82a3decfc1a', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 1, null, $q$Verificar funcionamento das luzes dianteiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9fe4ba36-bb54-4fd7-ab5c-e82a3decfc1a', 1, $q$Faróis altos ou baixos queimados, apagados ou inoperantes.$q$),
  ('9fe4ba36-bb54-4fd7-ab5c-e82a3decfc1a', 2, $q$Lentes trincadas, quebradas, opacas ou com infiltração de água/humidade.$q$),
  ('9fe4ba36-bb54-4fd7-ab5c-e82a3decfc1a', 3, $q$Foco desregulado ou iluminação insuficiente para a frente de trabalho.$q$),
  ('9fe4ba36-bb54-4fd7-ab5c-e82a3decfc1a', 4, $q$Interruptor, relé ou conector com mau contato ou fiação exposta.$q$),
  ('9fe4ba36-bb54-4fd7-ab5c-e82a3decfc1a', 5, $q$Bloco óptico solto ou com fixação danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2bd10746-1541-44ed-82c6-f069ed560e54', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 2, null, $q$Verificar funcionamento das luzes traseiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2bd10746-1541-44ed-82c6-f069ed560e54', 1, $q$Lanternas traseiras de posição queimadas ou inoperantes.$q$),
  ('2bd10746-1541-44ed-82c6-f069ed560e54', 2, $q$Lentes traseiras quebradas, trincadas ou cobertas por lama/terra/poeira.$q$),
  ('2bd10746-1541-44ed-82c6-f069ed560e54', 3, $q$Carcaça solta, danificada ou sem proteção contra impactos ou projeções.$q$),
  ('2bd10746-1541-44ed-82c6-f069ed560e54', 4, $q$Mau contato elétrico, fusível queimado ou chicote avariado na traseira.$q$),
  ('2bd10746-1541-44ed-82c6-f069ed560e54', 5, $q$Falha de sinalização traseira em condições de baixa luminosidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('20579e28-5805-4f32-be05-a249ce6c1e26', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 3, null, $q$Verificar funcionamento das luzes indicadoras de setas (pisca).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('20579e28-5805-4f32-be05-a249ce6c1e26', 1, $q$Seta dianteira, lateral ou traseira queimada ou inoperante em algum dos lados.$q$),
  ('20579e28-5805-4f32-be05-a249ce6c1e26', 2, $q$Frequência de piscagem irregular (muito rápida ou travada sem piscar).$q$),
  ('20579e28-5805-4f32-be05-a249ce6c1e26', 3, $q$Lente quebrada, ausente ou desbotada.$q$),
  ('20579e28-5805-4f32-be05-a249ce6c1e26', 4, $q$Chave/alavanca de seta falhando no acionamento ou retorno.$q$),
  ('20579e28-5805-4f32-be05-a249ce6c1e26', 5, $q$Mau contato no conector ou relé de pisca defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4ee09406-df74-4bc3-836f-b4c0f1f7ae8f', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 4, null, $q$Verificar funcionamento das luzes de emergência (pisca alerta).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4ee09406-df74-4bc3-836f-b4c0f1f7ae8f', 1, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('4ee09406-df74-4bc3-836f-b4c0f1f7ae8f', 2, $q$Apenas parte das luzes ou apenas um lado piscando ao acionar o alerta.$q$),
  ('4ee09406-df74-4bc3-836f-b4c0f1f7ae8f', 3, $q$Falha no relé impedindo o funcionamento regular do sistema.$q$),
  ('4ee09406-df74-4bc3-836f-b4c0f1f7ae8f', 4, $q$Indicador visual no botão ou painel não acendendo quando ligado.$q$),
  ('4ee09406-df74-4bc3-836f-b4c0f1f7ae8f', 5, $q$Lâmpadas queimadas ou lentes avariadas reduzindo a visibilidade em emergência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8f274a44-0b5f-48ea-b82a-662a05065ff4', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 5, null, $q$Verificar funcionamento das luzes de freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8f274a44-0b5f-48ea-b82a-662a05065ff4', 1, $q$Luz(es) de freio queimada(s) ou não acendendo ao pisar no pedal.$q$),
  ('8f274a44-0b5f-48ea-b82a-662a05065ff4', 2, $q$Lente trincada, quebrada, ausente ou suja.$q$),
  ('8f274a44-0b5f-48ea-b82a-662a05065ff4', 3, $q$Interruptor/sensor de freio com defeito ou mau contato.$q$),
  ('8f274a44-0b5f-48ea-b82a-662a05065ff4', 4, $q$Luz de freio permanecendo acesa sem acionamento do pedal.$q$),
  ('8f274a44-0b5f-48ea-b82a-662a05065ff4', 5, $q$Fiação ou conector danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1b91adf3-e156-4872-8473-c9c7a5e05aee', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 6, null, $q$Verificar funcionamento das luzes de ré.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1b91adf3-e156-4872-8473-c9c7a5e05aee', 1, $q$Luz(es) de ré queimada(s) ou não acendendo ao engatar a marcha à ré.$q$),
  ('1b91adf3-e156-4872-8473-c9c7a5e05aee', 2, $q$Lente quebrada, trincada, solta ou coberta por sujidade/lama.$q$),
  ('1b91adf3-e156-4872-8473-c9c7a5e05aee', 3, $q$Sensor de marcha à ré com defeito ou mau contato.$q$),
  ('1b91adf3-e156-4872-8473-c9c7a5e05aee', 4, $q$Luz de ré acesa continuamente fora da marcha à ré.$q$),
  ('1b91adf3-e156-4872-8473-c9c7a5e05aee', 5, $q$Chicote ou conector elétrico danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aafc7551-e1a3-40ed-b117-b851cfe9b683', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 7, null, $q$Verificar funcionamento do alarme de ré.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aafc7551-e1a3-40ed-b117-b851cfe9b683', 1, $q$Alarme sonoro de ré totalmente inoperante ao engatar a ré.$q$),
  ('aafc7551-e1a3-40ed-b117-b851cfe9b683', 2, $q$Som baixo ou abafado, não audível em ambiente ruidoso de obra.$q$),
  ('aafc7551-e1a3-40ed-b117-b851cfe9b683', 3, $q$Funcionamento intermitente ou falhando ao acionar a marcha à ré.$q$),
  ('aafc7551-e1a3-40ed-b117-b851cfe9b683', 4, $q$Dispositivo, alto-falante, sensor ou fiação soltos, danificados ou sem proteção.$q$),
  ('aafc7551-e1a3-40ed-b117-b851cfe9b683', 5, $q$Alarme disparando continuamente sem a marcha à ré engatada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a3101f9d-29b4-4e8d-a29d-c3c90dd31c53', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 8, null, $q$Verificar regularidade de acendimento das luzes de painel.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a3101f9d-29b4-4e8d-a29d-c3c90dd31c53', 1, $q$Iluminação do painel apagada, fraca ou com lâmpadas/LEDs queimados.$q$),
  ('a3101f9d-29b4-4e8d-a29d-c3c90dd31c53', 2, $q$Luzes de advertência críticas acesas indicando falha (óleo, bateria, temperatura, freio, etc.).$q$),
  ('a3101f9d-29b4-4e8d-a29d-c3c90dd31c53', 3, $q$Piscagem irregular ou falha no regulador de iluminação do painel.$q$),
  ('a3101f9d-29b4-4e8d-a29d-c3c90dd31c53', 4, $q$Visibilidade noturna ou em baixa luz prejudicada.$q$),
  ('a3101f9d-29b4-4e8d-a29d-c3c90dd31c53', 5, $q$Mau contato ou fusível queimado no circuito do painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fec5ff3b-9346-4d0a-9b53-a1ab0094a2f2', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 9, null, $q$Verificar se as alavancas de controle de elevação e movimentação estão em bom estado e em funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fec5ff3b-9346-4d0a-9b53-a1ab0094a2f2', 1, $q$Alavancas ou joysticks de elevação/inclinação/movimentação com folga excessiva, travamento ou retorno falho.$q$),
  ('fec5ff3b-9346-4d0a-9b53-a1ab0094a2f2', 2, $q$Manopla ou botão de comando quebrado, solto, desgastado ou com mau contato.$q$),
  ('fec5ff3b-9346-4d0a-9b53-a1ab0094a2f2', 3, $q$Identificação/simbologia das funções apagada, ausente ou ilegível.$q$),
  ('fec5ff3b-9346-4d0a-9b53-a1ab0094a2f2', 4, $q$Resposta imprecisa, trancos ou falha no acionamento durante o teste.$q$),
  ('fec5ff3b-9346-4d0a-9b53-a1ab0094a2f2', 5, $q$Vazamento hidráulico ou folga severa nas articulações/cabos/válvulas associadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7183ca37-4677-4e79-ae20-1300c38ecb73', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 10, null, $q$Verificar funcionamento da buzina.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7183ca37-4677-4e79-ae20-1300c38ecb73', 1, $q$Buzina totalmente inoperante ao ser acionada.$q$),
  ('7183ca37-4677-4e79-ae20-1300c38ecb73', 2, $q$Som baixo, rouco, falhando ou insuficiente para alerta na área de trabalho.$q$),
  ('7183ca37-4677-4e79-ae20-1300c38ecb73', 3, $q$Botão ou acionamento quebrado, travado ou com mau contato.$q$),
  ('7183ca37-4677-4e79-ae20-1300c38ecb73', 4, $q$Funcionamento intermitente.$q$),
  ('7183ca37-4677-4e79-ae20-1300c38ecb73', 5, $q$Fiação, relé ou buzina a ar com defeito/vazamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2d8d7185-0447-499d-8f6e-a298c4b5df4a', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 11, null, $q$Verificar existência, validade, condições do casco, carga e fixação do extintor de incêndio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2d8d7185-0447-499d-8f6e-a298c4b5df4a', 1, $q$Extintor ausente no equipamento ou com tipo/capacidade inadequada.$q$),
  ('2d8d7185-0447-499d-8f6e-a298c4b5df4a', 2, $q$Prazo de validade da carga, inspeção ou manutenção vencido.$q$),
  ('2d8d7185-0447-499d-8f6e-a298c4b5df4a', 3, $q$Manómetro na faixa vermelha (despressurizado) ou lacre/pino de segurança violado/ausente.$q$),
  ('2d8d7185-0447-499d-8f6e-a298c4b5df4a', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('2d8d7185-0447-499d-8f6e-a298c4b5df4a', 5, $q$Suporte de fixação solto, quebrado ou impedindo acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('61e4833c-8445-4fc5-9c1c-7f319ebd9312', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 12, null, $q$Verificar existência e condições de funcionamento dos espelhos retrovisores interno e externos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('61e4833c-8445-4fc5-9c1c-7f319ebd9312', 1, $q$Espelho retrovisor quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('61e4833c-8445-4fc5-9c1c-7f319ebd9312', 2, $q$Suporte ou braço frouxo, torto ou vibrando excessivamente.$q$),
  ('61e4833c-8445-4fc5-9c1c-7f319ebd9312', 3, $q$Regulagem manual ou elétrica travada, inoperante ou perdendo o ajuste.$q$),
  ('61e4833c-8445-4fc5-9c1c-7f319ebd9312', 4, $q$Campo de visão comprometido por sujidade, obstrução ou ajuste incorreto.$q$),
  ('61e4833c-8445-4fc5-9c1c-7f319ebd9312', 5, $q$Falta de espelho obrigatório para visibilidade lateral/traseira.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('59045d65-da66-4fd3-81c2-9c7f79173cbe', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 13, null, $q$Verificar existências dos cintos de segurança, bem como seu perfeito funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('59045d65-da66-4fd3-81c2-9c7f79173cbe', 1, $q$Ausência de cinto de segurança no assento do operador (ou assento previsto na cabine).$q$),
  ('59045d65-da66-4fd3-81c2-9c7f79173cbe', 2, $q$Fita desfiada, cortada, queimada, suja com óleo/graxa ou torcida.$q$),
  ('59045d65-da66-4fd3-81c2-9c7f79173cbe', 3, $q$Fivela ou fecho quebrado, não travando com segurança ou soltando sozinho.$q$),
  ('59045d65-da66-4fd3-81c2-9c7f79173cbe', 4, $q$Retrator não recolhe a fita ou trava sem motivo durante o uso.$q$),
  ('59045d65-da66-4fd3-81c2-9c7f79173cbe', 5, $q$Fixação do cinto na estrutura do assento ou cabine frouxa ou avariada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0b3694b2-73cf-4e96-a570-f2fd37176e93', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 14, null, $q$Verificar existência e fechamento da tampa do tanque de combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0b3694b2-73cf-4e96-a570-f2fd37176e93', 1, $q$Tampa do tanque de combustível ausente ou substituída por tampa improvisada/inadequada.$q$),
  ('0b3694b2-73cf-4e96-a570-f2fd37176e93', 2, $q$Tampa sem vedação, com borracha danificada ou permitindo vazamento/respingo.$q$),
  ('0b3694b2-73cf-4e96-a570-f2fd37176e93', 3, $q$Fechamento ou trava com defeito, não fixando com firmeza ou soltando facilmente.$q$),
  ('0b3694b2-73cf-4e96-a570-f2fd37176e93', 4, $q$Falta de chave/trava de segurança quando exigida para evitar abertura indevida.$q$),
  ('0b3694b2-73cf-4e96-a570-f2fd37176e93', 5, $q$Respiro da tampa obstruído ou danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ee3ffbfe-5392-476f-8905-3c0b7b034f78', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 15, null, $q$Verificar a existência de vazamentos de água, óleo e/ou combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ee3ffbfe-5392-476f-8905-3c0b7b034f78', 1, $q$Vazamento visível de óleo lubrificante (motor, transmissão, eixo/diferencial ou redutores).$q$),
  ('ee3ffbfe-5392-476f-8905-3c0b7b034f78', 2, $q$Vazamento ou gotejamento de óleo hidráulico em mangueiras, conexões, válvulas ou cilindros.$q$),
  ('ee3ffbfe-5392-476f-8905-3c0b7b034f78', 3, $q$Vazamento de líquido de arrefecimento (água/aditivo) no radiador, mangueiras ou conexões.$q$),
  ('ee3ffbfe-5392-476f-8905-3c0b7b034f78', 4, $q$Vazamento ou cheiro forte de óleo diesel em tanque, filtros, linhas ou bomba injetora.$q$),
  ('ee3ffbfe-5392-476f-8905-3c0b7b034f78', 5, $q$Manchas recentes de fluidos no solo após o estacionamento da máquina.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5fa6e5fe-ccf5-4f5c-b12c-490437122a48', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 16, null, $q$Verificar estado geral da estrutura mecânica (trincas, deformações, etc.).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5fa6e5fe-ccf5-4f5c-b12c-490437122a48', 1, $q$Trincas, fissuras ou fraturas visíveis na estrutura do chassi, torres, articulações ou braços.$q$),
  ('5fa6e5fe-ccf5-4f5c-b12c-490437122a48', 2, $q$Empenamentos, amassados severos ou deformações estruturais.$q$),
  ('5fa6e5fe-ccf5-4f5c-b12c-490437122a48', 3, $q$Soldas trincadas, porosas ou com sinais de fadiga/reparo inadequado.$q$),
  ('5fa6e5fe-ccf5-4f5c-b12c-490437122a48', 4, $q$Corrosão avançada ou desgaste estrutural comprometendo a resistência mecânica.$q$),
  ('5fa6e5fe-ccf5-4f5c-b12c-490437122a48', 5, $q$Parafusos, chapas ou reforços estruturais soltos, danificados ou faltando.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('560866bc-003c-4881-bdcc-85676ed873f2', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 17, null, $q$Verificar condições de uso dos pneus e rodas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('560866bc-003c-4881-bdcc-85676ed873f2', 1, $q$Pneu com desgaste além do limite permitido (banda gasta / TWI atingido).$q$),
  ('560866bc-003c-4881-bdcc-85676ed873f2', 2, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('560866bc-003c-4881-bdcc-85676ed873f2', 3, $q$Desgaste irregular acentuado ou calibragem incorreta.$q$),
  ('560866bc-003c-4881-bdcc-85676ed873f2', 4, $q$Aro/roda trincado, amassado ou com porcas/prisioneiros faltando ou frouxos.$q$),
  ('560866bc-003c-4881-bdcc-85676ed873f2', 5, $q$Objeto encravado na banda de rodagem ou válvula com vazamento/avaria.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('02f1f484-9407-4885-8a6d-f724568f950b', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 18, null, $q$Verificar sistema de fixação da pá.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('02f1f484-9407-4885-8a6d-f724568f950b', 1, $q$Pinos e buchas de fixação da pá com folga excessiva, desgaste acentuado ou sem lubrificação.$q$),
  ('02f1f484-9407-4885-8a6d-f724568f950b', 2, $q$Travas, contrapinos ou parafusos de retenção dos pinos ausentes, empenados ou danificados.$q$),
  ('02f1f484-9407-4885-8a6d-f724568f950b', 3, $q$Trincas ou deformações nas orelhas/alojamentos da pá ou dos braços.$q$),
  ('02f1f484-9407-4885-8a6d-f724568f950b', 4, $q$Engate rápido/acoplamento da pá (quando aplicável) com travamento falho ou folga insegura.$q$),
  ('02f1f484-9407-4885-8a6d-f724568f950b', 5, $q$Ruídos metálicos ou estalos ao movimentar/bascular a pá.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('62193246-4e4d-4b80-9acb-a6ab2d101e8b', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 19, null, $q$Verificar estado geral e de funcionamento dos braços, hastes, cilindros e pinos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('62193246-4e4d-4b80-9acb-a6ab2d101e8b', 1, $q$Braços de elevação/caçamba com trincas, empenamentos, soldas comprometidas ou corrosão severa.$q$),
  ('62193246-4e4d-4b80-9acb-a6ab2d101e8b', 2, $q$Cilindros hidráulicos com vazamento de óleo, haste riscada/amassada/empenada ou perda de sustentação.$q$),
  ('62193246-4e4d-4b80-9acb-a6ab2d101e8b', 3, $q$Pinos e articulações com folga excessiva, desgaste, falta de trava ou ausência de lubrificação.$q$),
  ('62193246-4e4d-4b80-9acb-a6ab2d101e8b', 4, $q$Movimentação lenta, com trancos, ruídos anormais ou desalinhamento.$q$),
  ('62193246-4e4d-4b80-9acb-a6ab2d101e8b', 5, $q$Protetores de hastes ou guias danificados ou ausentes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0ad219f5-3558-4206-8abc-6eb0ac36d50c', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 20, null, $q$Verificar condições gerais de limpeza.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0ad219f5-3558-4206-8abc-6eb0ac36d50c', 1, $q$Excesso de lama, poeira, graxa, óleo ou detritos acumulados na máquina ou cabine.$q$),
  ('0ad219f5-3558-4206-8abc-6eb0ac36d50c', 2, $q$Cabine suja, desorganizada ou com lixo, ferramentas soltas ou objetos que atrapalhem a operação.$q$),
  ('0ad219f5-3558-4206-8abc-6eb0ac36d50c', 3, $q$Sujidade em degraus, pisos ou comandos aumentando o risco de escorregamento.$q$),
  ('0ad219f5-3558-4206-8abc-6eb0ac36d50c', 4, $q$Acúmulo de material em áreas de visibilidade, refrigeração ou articulação.$q$),
  ('0ad219f5-3558-4206-8abc-6eb0ac36d50c', 5, $q$Falta de limpeza após operação em ambiente poeirento, lamacento ou corrosivo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9ffc435c-62bd-432a-aaf6-26dcd2e009b4', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 21, null, $q$Verificar se o acesso à cabine é adequado e está em boas condições de uso.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9ffc435c-62bd-432a-aaf6-26dcd2e009b4', 1, $q$Escada, degraus ou corrimãos ausentes, soltos, empenados, trincados ou com corrosão severa.$q$),
  ('9ffc435c-62bd-432a-aaf6-26dcd2e009b4', 2, $q$Degraus escorregadios, desgastados, faltando ou sem superfície antiderrapante.$q$),
  ('9ffc435c-62bd-432a-aaf6-26dcd2e009b4', 3, $q$Acúmulo de óleo, graxa, lama ou água nos degraus ou corrimãos.$q$),
  ('9ffc435c-62bd-432a-aaf6-26dcd2e009b4', 4, $q$Espaçamento/altura irregular dos degraus ou falta de apoio seguro para subida/descida.$q$),
  ('9ffc435c-62bd-432a-aaf6-26dcd2e009b4', 5, $q$Acesso obstruído ou porta da cabine sem abertura/fechamento seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f43e15de-a0ff-48e2-aea5-23ef9d0248ec', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 22, null, $q$Verificar condições do escapamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f43e15de-a0ff-48e2-aea5-23ef9d0248ec', 1, $q$Escapamento furado, trincado, corroído, solto ou com abraçadeiras/suportes danificados.$q$),
  ('f43e15de-a0ff-48e2-aea5-23ef9d0248ec', 2, $q$Vazamento de gases de escape antes da saída final ou direcionamento inadequado.$q$),
  ('f43e15de-a0ff-48e2-aea5-23ef9d0248ec', 3, $q$Ruído excessivo ou emissão anormal de fumaça/gases.$q$),
  ('f43e15de-a0ff-48e2-aea5-23ef9d0248ec', 4, $q$Protetor térmico ou grade de proteção contra queimadura ausente, solta ou danificada.$q$),
  ('f43e15de-a0ff-48e2-aea5-23ef9d0248ec', 5, $q$Escapamento próximo a fiação, mangueiras ou combustível sem isolamento adequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7809f530-9597-48e6-9c87-80e802052ca6', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 23, null, $q$Verificar funcionamento do sistema de freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7809f530-9597-48e6-9c87-80e802052ca6', 1, $q$Pedal de freio com curso excessivo, "borrachudo", baixo ou sem pressão adequada.$q$),
  ('7809f530-9597-48e6-9c87-80e802052ca6', 2, $q$Eficiência de frenagem reduzida ou máquina puxando para um lado ao frear.$q$),
  ('7809f530-9597-48e6-9c87-80e802052ca6', 3, $q$Vazamento de fluido ou ar no sistema de freio.$q$),
  ('7809f530-9597-48e6-9c87-80e802052ca6', 4, $q$Ruídos metálicos, rangidos, trepidação ou aquecimento anormal durante o teste.$q$),
  ('7809f530-9597-48e6-9c87-80e802052ca6', 5, $q$Falha no indicador/alarme de pressão ou falha do freio no painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0e9df24f-6505-41fa-865d-69d79069be4a', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 24, null, $q$Verificar estado de limpeza (estofamentos), conservação e fixação do banco do operador.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0e9df24f-6505-41fa-865d-69d79069be4a', 1, $q$Estofamento rasgado, manchado, sujo, encharcado ou com espuma degradada.$q$),
  ('0e9df24f-6505-41fa-865d-69d79069be4a', 2, $q$Banco solto, bamba, com fixação frouxa ou trilho/regulagem travada ou defeituosa.$q$),
  ('0e9df24f-6505-41fa-865d-69d79069be4a', 3, $q$Suspensão/amortecimento do banco estourado ou sem eficiência.$q$),
  ('0e9df24f-6505-41fa-865d-69d79069be4a', 4, $q$Presença de óleo, graxa ou poeira impregnada no assento/encosto.$q$),
  ('0e9df24f-6505-41fa-865d-69d79069be4a', 5, $q$Falta de estabilidade ou segurança do banco durante a operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1c114325-7a5a-491e-9309-f5ea31183799', '0a9f754e-f4b8-43e6-bf1e-fa75389773d8', 25, null, $q$Verificar se os EPIs estão adequados aos riscos, quando em atividade.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1c114325-7a5a-491e-9309-f5ea31183799', 1, $q$Falta de EPI obrigatório para a atividade (capacete, óculos de segurança, protetor auditivo, calçado de segurança, luvas quando aplicável).$q$),
  ('1c114325-7a5a-491e-9309-f5ea31183799', 2, $q$EPI danificado, rasgado, vencido, contaminado ou sem CA válido.$q$),
  ('1c114325-7a5a-491e-9309-f5ea31183799', 3, $q$Uso de EPI incompatível com o risco da tarefa ou do ambiente.$q$),
  ('1c114325-7a5a-491e-9309-f5ea31183799', 4, $q$Operador ou equipe executando atividade sem utilizar os EPIs exigidos.$q$);

-- FOR.CL.GOU.030 — Ônibus (32 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('8a1253d9-d679-4e84-a9f0-d7505ff987fa', 'FOR.CL.GOU.030', $q$Ônibus$q$, $q$Veículos$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Veículos$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ca4090c9-8341-42e7-ae6c-cc15fbcf0029', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 1, $q$Documentação e condutor$q$, $q$CRLV / IPVA$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ca4090c9-8341-42e7-ae6c-cc15fbcf0029', 1, $q$CRLV referente ao exercício vigente não emitido ou indisponível no veículo.$q$),
  ('ca4090c9-8341-42e7-ae6c-cc15fbcf0029', 2, $q$IPVA ou licenciamento anual vencido ou pendente.$q$),
  ('ca4090c9-8341-42e7-ae6c-cc15fbcf0029', 3, $q$Restrição administrativa, judicial ou bloqueio impedindo a circulação regular.$q$),
  ('ca4090c9-8341-42e7-ae6c-cc15fbcf0029', 4, $q$Divergência entre os dados do documento e a identificação/características reais do ônibus.$q$),
  ('ca4090c9-8341-42e7-ae6c-cc15fbcf0029', 5, $q$Alteração de característica ou lotação sem a regularização documental exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('eb99a1db-dfb2-4039-a7c6-992d8b577d43', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 2, $q$Documentação e condutor$q$, $q$CNH do motorista (categoria e validade)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('eb99a1db-dfb2-4039-a7c6-992d8b577d43', 1, $q$CNH com prazo de validade vencido.$q$),
  ('eb99a1db-dfb2-4039-a7c6-992d8b577d43', 2, $q$Categoria da CNH incompatível com a condução de ônibus (ex.: categoria D ou E conforme exigência).$q$),
  ('eb99a1db-dfb2-4039-a7c6-992d8b577d43', 3, $q$Motorista sem porte ou apresentação da CNH válida (física ou digital).$q$),
  ('eb99a1db-dfb2-4039-a7c6-992d8b577d43', 4, $q$CNH suspensa, cassada ou com bloqueio administrativo/judicial.$q$),
  ('eb99a1db-dfb2-4039-a7c6-992d8b577d43', 5, $q$Ausência da observação "Exerce Atividade Remunerada (EAR)" ou curso específico quando aplicável.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3e167fbe-714c-4963-bf82-10ba4b6ecf47', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 3, $q$Segurança de passageiros e emergência$q$, $q$Saídas de emergência, sinalização e martelos quebra-vidro$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3e167fbe-714c-4963-bf82-10ba4b6ecf47', 1, $q$Saídas de emergência (janelas/alçapões/portas) ausentes, bloqueadas ou em quantidade insuficiente.$q$),
  ('3e167fbe-714c-4963-bf82-10ba4b6ecf47', 2, $q$Trava ou mecanismo de abertura de emergência emperrado, lacrado indevidamente ou sem identificação.$q$),
  ('3e167fbe-714c-4963-bf82-10ba4b6ecf47', 3, $q$Martelos de emergência (quando aplicável) ausentes, soltos ou sem fixação adequada.$q$),
  ('3e167fbe-714c-4963-bf82-10ba4b6ecf47', 4, $q$Sinalização indicativa de saída de emergência apagada, danificada, coberta ou ilegível.$q$),
  ('3e167fbe-714c-4963-bf82-10ba4b6ecf47', 5, $q$Acesso à saída de emergência obstruído por bagagens, objetos ou irregularidades no corredor.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('954add61-ac95-4a27-b412-f2155bcf59d7', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 4, $q$Segurança de passageiros e emergência$q$, $q$Extintor de incêndio (validade, casco, carga e fixação)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('954add61-ac95-4a27-b412-f2155bcf59d7', 1, $q$Extintor ausente no veículo ou com classe/capacidade inadequada.$q$),
  ('954add61-ac95-4a27-b412-f2155bcf59d7', 2, $q$Prazo de validade da carga, inspeção ou manutenção vencido.$q$),
  ('954add61-ac95-4a27-b412-f2155bcf59d7', 3, $q$Manômetro na faixa vermelha (despressurizado) ou lacre/pino de segurança violado/ausente.$q$),
  ('954add61-ac95-4a27-b412-f2155bcf59d7', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('954add61-ac95-4a27-b412-f2155bcf59d7', 5, $q$Suporte de fixação solto, quebrado ou impedindo acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('00668be3-4876-47ba-b8c7-22320fe8f52d', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 5, $q$Segurança de passageiros e emergência$q$, $q$Cintos de segurança (motorista e passageiros)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('00668be3-4876-47ba-b8c7-22320fe8f52d', 1, $q$Ausência de cinto de segurança no assento do motorista ou nos assentos dos passageiros quando exigido.$q$),
  ('00668be3-4876-47ba-b8c7-22320fe8f52d', 2, $q$Fita desfiada, cortada, queimada, suja ou torcida.$q$),
  ('00668be3-4876-47ba-b8c7-22320fe8f52d', 3, $q$Fivela ou fecho quebrado, não travando adequadamente ou soltando sozinho.$q$),
  ('00668be3-4876-47ba-b8c7-22320fe8f52d', 4, $q$Retrator não recolhe a fita ou trava sem motivo durante o uso.$q$),
  ('00668be3-4876-47ba-b8c7-22320fe8f52d', 5, $q$Fixação do cinto na estrutura do banco/veículo frouxa ou danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b7158f90-7df1-4ed3-a717-2a5747569f9c', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 6, $q$Segurança de passageiros e emergência$q$, $q$Iluminação de emergência interna e sinalização de lotação/rota$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b7158f90-7df1-4ed3-a717-2a5747569f9c', 1, $q$Iluminação de emergência interna inoperante ou com bateria descarregada.$q$),
  ('b7158f90-7df1-4ed3-a717-2a5747569f9c', 2, $q$Luminárias de emergência apagadas, quebradas ou insuficientes para evacuação noturna.$q$),
  ('b7158f90-7df1-4ed3-a717-2a5747569f9c', 3, $q$Sinalização de rota de fuga ou indicação de lotação máxima ausente ou ilegível.$q$),
  ('b7158f90-7df1-4ed3-a717-2a5747569f9c', 4, $q$Corredor ou degraus sem sinalização visual adequada em baixa luminosidade.$q$),
  ('b7158f90-7df1-4ed3-a717-2a5747569f9c', 5, $q$Falha no acionamento automático/manual da iluminação de emergência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('43bd0a3e-346d-490c-ab41-edbe12c27bbc', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 7, $q$Ferramentas e pneus$q$, $q$Chave de roda, macaco e triângulo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('43bd0a3e-346d-490c-ab41-edbe12c27bbc', 1, $q$Ausência de chave de roda, macaco ou triângulo no veículo.$q$),
  ('43bd0a3e-346d-490c-ab41-edbe12c27bbc', 2, $q$Macaco vazando fluido, com rosca/haste danificada ou sem capacidade para o peso do ônibus.$q$),
  ('43bd0a3e-346d-490c-ab41-edbe12c27bbc', 3, $q$Chave de roda ou alavanca espanada, empenada ou incompatível com as porcas das rodas.$q$),
  ('43bd0a3e-346d-490c-ab41-edbe12c27bbc', 4, $q$Triângulo de sinalização quebrado, sem base estável ou com faixa refletiva avariada.$q$),
  ('43bd0a3e-346d-490c-ab41-edbe12c27bbc', 5, $q$Itens mal acondicionados (risco de soltura em frenagens) ou em compartimento travado/inacessível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('72d41975-224c-4d19-993a-25d33861d8e9', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 8, $q$Ferramentas e pneus$q$, $q$Pneus e rodas (inclusive estepe)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('72d41975-224c-4d19-993a-25d33861d8e9', 1, $q$Pneu com desgaste além do limite permitido (TWI atingido ou banda de rodagem gasta).$q$),
  ('72d41975-224c-4d19-993a-25d33861d8e9', 2, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('72d41975-224c-4d19-993a-25d33861d8e9', 3, $q$Falta de porcas/prisioneiros de roda, aperto inadequado ou aro/roda trincado ou empenado.$q$),
  ('72d41975-224c-4d19-993a-25d33861d8e9', 4, $q$Estepe murcho, furado, desgastado ou sem fixação segura no suporte.$q$),
  ('72d41975-224c-4d19-993a-25d33861d8e9', 5, $q$Desgaste irregular acentuado ou calibragem incorreta (especialmente em pneus dianteiros/direcionais).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a2099328-df62-4845-b815-73085390259f', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 9, $q$Carroceria, cabine e acesso$q$, $q$Portas, maçanetas, fechaduras e vedações$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a2099328-df62-4845-b815-73085390259f', 1, $q$Porta (de serviço ou motorista) não fecha ou não trava adequadamente.$q$),
  ('a2099328-df62-4845-b815-73085390259f', 2, $q$Maçaneta interna ou externa quebrada, trincada, frouxa ou ausente.$q$),
  ('a2099328-df62-4845-b815-73085390259f', 3, $q$Sistema pneumático/elétrico/mecânico de abertura e fechamento com lentidão, trancos ou falha.$q$),
  ('a2099328-df62-4845-b815-73085390259f', 4, $q$Dobradiças, roletes ou guias com folga excessiva, desgaste ou desalinhamento.$q$),
  ('a2099328-df62-4845-b815-73085390259f', 5, $q$Borracha de vedação rasgada/ausente ou dispositivo antiesmagamento (quando existente) inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ad6db7b9-5286-4dc2-82ac-3fa6cbe3cd01', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 10, $q$Carroceria, cabine e acesso$q$, $q$Vidros e sistemas de abertura das janelas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ad6db7b9-5286-4dc2-82ac-3fa6cbe3cd01', 1, $q$Para-brisa ou vidros laterais/traseiros trincados, estilhaçados ou com lascas na linha de visão.$q$),
  ('ad6db7b9-5286-4dc2-82ac-3fa6cbe3cd01', 2, $q$Janelas corrediças/basculantes com trilho, trava ou mecanismo de abertura emperrado, quebrado ou sem retenção.$q$),
  ('ad6db7b9-5286-4dc2-82ac-3fa6cbe3cd01', 3, $q$Vidros sujos, embaçados, riscados ou com película danificada/fora do padrão.$q$),
  ('ad6db7b9-5286-4dc2-82ac-3fa6cbe3cd01', 4, $q$Borracha de vedação ressecada, solta ou permitindo infiltração de água/ar.$q$),
  ('ad6db7b9-5286-4dc2-82ac-3fa6cbe3cd01', 5, $q$Janela abrindo sozinha ou sem trava de segurança adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('03e4f9e7-0d2a-45c8-901d-c8fe2f20addc', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 11, $q$Carroceria, cabine e acesso$q$, $q$Bancos (estofamento, conservação e fixação)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('03e4f9e7-0d2a-45c8-901d-c8fe2f20addc', 1, $q$Estofamento rasgado, furado, manchado, sujo, encharcado ou com espuma degradada.$q$),
  ('03e4f9e7-0d2a-45c8-901d-c8fe2f20addc', 2, $q$Banco solto, bambo, com fixação frouxa ou parafusos/suportes danificados.$q$),
  ('03e4f9e7-0d2a-45c8-901d-c8fe2f20addc', 3, $q$Apoio de braço, encosto ou estrutura do banco quebrados, empenados ou com cantos vivos.$q$),
  ('03e4f9e7-0d2a-45c8-901d-c8fe2f20addc', 4, $q$Sujeira, resíduos ou umidade comprometendo o conforto e a higiene dos passageiros.$q$),
  ('03e4f9e7-0d2a-45c8-901d-c8fe2f20addc', 5, $q$Banco do motorista sem regulagem funcional ou sem estabilidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8e714f0e-06bb-4819-a1d4-0ae78ac8b170', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 12, $q$Carroceria, cabine e acesso$q$, $q$Ar-condicionado, ventilação e desembaçador$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8e714f0e-06bb-4819-a1d4-0ae78ac8b170', 1, $q$Sistema de ar-condicionado ou ventilação inoperante ou com refrigeração/fluxo insuficiente.$q$),
  ('8e714f0e-06bb-4819-a1d4-0ae78ac8b170', 2, $q$Desembaçador do para-brisa inoperante, comprometendo a visibilidade em chuva ou neblina.$q$),
  ('8e714f0e-06bb-4819-a1d4-0ae78ac8b170', 3, $q$Botões, comandos ou difusores quebrados, travados ou com mau contato.$q$),
  ('8e714f0e-06bb-4819-a1d4-0ae78ac8b170', 4, $q$Odor forte de mofo, combustível ou poeira ao ligar o sistema.$q$),
  ('8e714f0e-06bb-4819-a1d4-0ae78ac8b170', 5, $q$Vazamento de água/condensado para o interior ou ruído/vibração anormal.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2b136bea-4b74-43a4-9185-6b3d4a648ebf', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 13, $q$Carroceria, cabine e acesso$q$, $q$Carroceria, degraus, corrimãos e pintura$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2b136bea-4b74-43a4-9185-6b3d4a648ebf', 1, $q$Estrutura da carroceria, laterais, teto, assoalho ou bagageiros com trincas, amassados severos ou corrosão.$q$),
  ('2b136bea-4b74-43a4-9185-6b3d4a648ebf', 2, $q$Portas de bagageiro (maleiros) sem trava segura, desalinhadas ou com vedação comprometida.$q$),
  ('2b136bea-4b74-43a4-9185-6b3d4a648ebf', 3, $q$Corrimãos, balaústres ou degraus soltos, trincados, escorregadios ou sem fita antiderrapante.$q$),
  ('2b136bea-4b74-43a4-9185-6b3d4a648ebf', 4, $q$Pintura descascada, empolada, com ferrugem exposta ou falta de faixas/identificação obrigatórias.$q$),
  ('2b136bea-4b74-43a4-9185-6b3d4a648ebf', 5, $q$Plataforma elevatória / acessibilidade (PNE), quando existente, com falha de acionamento ou trava.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('beb5108b-b617-4783-bd83-61237f0baf7c', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 14, $q$Carroceria, cabine e acesso$q$, $q$Para-choques e para-lamas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('beb5108b-b617-4783-bd83-61237f0baf7c', 1, $q$Para-choque dianteiro ou traseiro solto, frouxo, desalinhado, trincado ou ausente.$q$),
  ('beb5108b-b617-4783-bd83-61237f0baf7c', 2, $q$Para-choque com pontas cortantes, deformações por impacto ou sem faixas refletivas obrigatórias.$q$),
  ('beb5108b-b617-4783-bd83-61237f0baf7c', 3, $q$Para-lama ou lameiro solto, frouxo, trincado, rasgado ou ausente.$q$),
  ('beb5108b-b617-4783-bd83-61237f0baf7c', 4, $q$Suporte de fixação do para-lama quebrado, corroído ou sem firmeza.$q$),
  ('beb5108b-b617-4783-bd83-61237f0baf7c', 5, $q$Para-lama encostando no pneu ou sem contenção adequada de água/lama/projeções.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ce56e71b-dc2e-40b7-a496-949717e92c51', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 15, $q$Carroceria, cabine e acesso$q$, $q$Limpeza geral$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ce56e71b-dc2e-40b7-a496-949717e92c51', 1, $q$Veículo sujo por fora (lama, poeira, graxa) ou por dentro (lixo, poeira, manchas).$q$),
  ('ce56e71b-dc2e-40b7-a496-949717e92c51', 2, $q$Piso do salão ou da cabine escorregadio, molhado ou com resíduos que causem queda.$q$),
  ('ce56e71b-dc2e-40b7-a496-949717e92c51', 3, $q$Presença de lixo, embalagens ou objetos soltos nos assentos, corredores ou degraus.$q$),
  ('ce56e71b-dc2e-40b7-a496-949717e92c51', 4, $q$Odor desagradável ou falta de higienização nas áreas de uso dos passageiros.$q$),
  ('ce56e71b-dc2e-40b7-a496-949717e92c51', 5, $q$Falta de limpeza após operação em trecho de terra, chuva ou poeira intensa.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('32652fbb-b361-4ba3-8fbd-603f2503d8a7', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 16, $q$Instrumentos e visibilidade$q$, $q$Painel de instrumentos e iluminação interna$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('32652fbb-b361-4ba3-8fbd-603f2503d8a7', 1, $q$Iluminação do painel apagada, fraca ou com lâmpadas/LEDs queimados.$q$),
  ('32652fbb-b361-4ba3-8fbd-603f2503d8a7', 2, $q$Luzes de advertência críticas acesas indicando falha (óleo, bateria, temperatura, freio, porta aberta).$q$),
  ('32652fbb-b361-4ba3-8fbd-603f2503d8a7', 3, $q$Luminárias internas do salão ou cabine queimadas, apagadas ou com difusor quebrado/solto.$q$),
  ('32652fbb-b361-4ba3-8fbd-603f2503d8a7', 4, $q$Interruptor/seletor com mau contato ou fiação exposta.$q$),
  ('32652fbb-b361-4ba3-8fbd-603f2503d8a7', 5, $q$Iluminação fraca dificultando leitura do painel, circulação, embarque ou desembarque seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5028bca5-5549-4df2-9db3-198198a4c08e', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 17, $q$Instrumentos e visibilidade$q$, $q$Velocímetro e indicador de combustível$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5028bca5-5549-4df2-9db3-198198a4c08e', 1, $q$Velocímetro inoperante, travado, oscilando bruscamente ou com leitura imprecisa.$q$),
  ('5028bca5-5549-4df2-9db3-198198a4c08e', 2, $q$Marcador de combustível inoperante, travado ou com leitura inconsistente.$q$),
  ('5028bca5-5549-4df2-9db3-198198a4c08e', 3, $q$Alerta de reserva inoperante quando o nível está baixo.$q$),
  ('5028bca5-5549-4df2-9db3-198198a4c08e', 4, $q$Vidro/visor trincado, embaçado ou sem iluminação adequada.$q$),
  ('5028bca5-5549-4df2-9db3-198198a4c08e', 5, $q$Falha no sensor de velocidade, boia ou chicote elétrico associado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('63512c13-9ee3-477e-969c-2e0a84afe84b', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 18, $q$Instrumentos e visibilidade$q$, $q$Tacógrafo (disco/fita e aferição)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('63512c13-9ee3-477e-969c-2e0a84afe84b', 1, $q$Tacógrafo ausente, inoperante ou travado sem registrar velocidade/tempo/distância.$q$),
  ('63512c13-9ee3-477e-969c-2e0a84afe84b', 2, $q$Ausência de disco-diagrama ou fita/bobina para impressão de dados.$q$),
  ('63512c13-9ee3-477e-969c-2e0a84afe84b', 3, $q$Disco ou fita rasgado, mal preenchido ou vencido/sem troca no prazo.$q$),
  ('63512c13-9ee3-477e-969c-2e0a84afe84b', 4, $q$Lacre do tacógrafo rompido, violado ou ausente.$q$),
  ('63512c13-9ee3-477e-969c-2e0a84afe84b', 5, $q$Certificado de aferição/verificação metrológica vencido ou indisponível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c6f4aa22-1ddf-4f16-a3fb-6bfacc852338', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 19, $q$Instrumentos e visibilidade$q$, $q$Espelhos retrovisores (interno e externos)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c6f4aa22-1ddf-4f16-a3fb-6bfacc852338', 1, $q$Espelho retrovisor externo ou interno quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('c6f4aa22-1ddf-4f16-a3fb-6bfacc852338', 2, $q$Suporte ou braço frouxo, torto ou vibrando excessivamente.$q$),
  ('c6f4aa22-1ddf-4f16-a3fb-6bfacc852338', 3, $q$Regulagem manual ou elétrica travada, inoperante ou perdendo o ajuste.$q$),
  ('c6f4aa22-1ddf-4f16-a3fb-6bfacc852338', 4, $q$Campo de visão comprometido por sujeira, obstrução ou ajuste incorreto.$q$),
  ('c6f4aa22-1ddf-4f16-a3fb-6bfacc852338', 5, $q$Falta de espelho auxiliar (ponto cego/embarque) quando exigido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d13b2bac-d96e-4e87-a6b5-617d6c1e229f', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 20, $q$Instrumentos e visibilidade$q$, $q$Para-brisa, limpadores e reservatório do lavador$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d13b2bac-d96e-4e87-a6b5-617d6c1e229f', 1, $q$Para-brisa trincado, estilhaçado, riscado ou com vedação ressecada/com infiltração.$q$),
  ('d13b2bac-d96e-4e87-a6b5-617d6c1e229f', 2, $q$Palhetas do limpador ressecadas, rasgadas, deformadas ou falhando na limpeza do vidro.$q$),
  ('d13b2bac-d96e-4e87-a6b5-617d6c1e229f', 3, $q$Motor ou braço do limpador inoperante, com folga ou velocidades falhando.$q$),
  ('d13b2bac-d96e-4e87-a6b5-617d6c1e229f', 4, $q$Esguicho/lavador entupido, desregulado ou bomba inoperante.$q$),
  ('d13b2bac-d96e-4e87-a6b5-617d6c1e229f', 5, $q$Reservatório de água vazio, trincado, vazando ou sem tampa/vedação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aa8cacb9-1102-45b0-8d77-a64495ba0006', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 21, $q$Iluminação e sinalização externa$q$, $q$Faróis (alto e baixo)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aa8cacb9-1102-45b0-8d77-a64495ba0006', 1, $q$Lâmpada(s) do farol alto ou baixo queimada(s) ou inoperante(s).$q$),
  ('aa8cacb9-1102-45b0-8d77-a64495ba0006', 2, $q$Lente trincada, quebrada, opaca ou com infiltração de água.$q$),
  ('aa8cacb9-1102-45b0-8d77-a64495ba0006', 3, $q$Chave seletora (alto/baixo) com defeito ou indicador de farol alto no painel inoperante.$q$),
  ('aa8cacb9-1102-45b0-8d77-a64495ba0006', 4, $q$Foco desregulado (baixo demais ou ofuscando outros condutores).$q$),
  ('aa8cacb9-1102-45b0-8d77-a64495ba0006', 5, $q$Mau contato em interruptor, relé, conector ou bloco óptico frouxo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('048155c3-e3c9-4f88-8e73-046ca66aba10', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 22, $q$Iluminação e sinalização externa$q$, $q$Lanternas (dianteiras e traseiras)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('048155c3-e3c9-4f88-8e73-046ca66aba10', 1, $q$Lanterna dianteira (meia-luz) ou traseira queimada em um ou ambos os lados.$q$),
  ('048155c3-e3c9-4f88-8e73-046ca66aba10', 2, $q$Lente trincada, quebrada, solta, ausente ou coberta por lama/sujeira.$q$),
  ('048155c3-e3c9-4f88-8e73-046ca66aba10', 3, $q$Luzes de delimitação superior (quando existentes) apagadas ou avariadas.$q$),
  ('048155c3-e3c9-4f88-8e73-046ca66aba10', 4, $q$Carcaça solta, fiação exposta, oxidada ou fusível queimado.$q$),
  ('048155c3-e3c9-4f88-8e73-046ca66aba10', 5, $q$Cor da luz fora do padrão regulamentar.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('88be312c-0163-46d1-865e-4c679a9eb858', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 23, $q$Iluminação e sinalização externa$q$, $q$Setas (pisca) e luzes de emergência (pisca-alerta)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('88be312c-0163-46d1-865e-4c679a9eb858', 1, $q$Seta dianteira, lateral ou traseira queimada/inoperante em algum lado.$q$),
  ('88be312c-0163-46d1-865e-4c679a9eb858', 2, $q$Frequência de piscagem irregular (muito rápida ou travada sem piscar).$q$),
  ('88be312c-0163-46d1-865e-4c679a9eb858', 3, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('88be312c-0163-46d1-865e-4c679a9eb858', 4, $q$Apenas parte das luzes pisca ao acionar o alerta ou indicador do painel inoperante.$q$),
  ('88be312c-0163-46d1-865e-4c679a9eb858', 5, $q$Alavanca de seta falhando, lente quebrada/desbotada ou relé defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c650d876-7b22-47b5-8b2c-31e4b6278258', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 24, $q$Iluminação e sinalização externa$q$, $q$Luzes de freio e luzes de ré$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c650d876-7b22-47b5-8b2c-31e4b6278258', 1, $q$Luz(es) de freio queimada(s), acesas continuamente ou não acendendo ao pisar no pedal.$q$),
  ('c650d876-7b22-47b5-8b2c-31e4b6278258', 2, $q$Luz(es) de ré queimada(s) ou não acendendo ao engatar a marcha à ré.$q$),
  ('c650d876-7b22-47b5-8b2c-31e4b6278258', 3, $q$Lente trincada, quebrada, ausente ou coberta por lama/sujeira.$q$),
  ('c650d876-7b22-47b5-8b2c-31e4b6278258', 4, $q$Interruptor/sensor de freio ou de marcha à ré com defeito ou mau contato.$q$),
  ('c650d876-7b22-47b5-8b2c-31e4b6278258', 5, $q$Fiação ou conector danificado na traseira do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('de231d7b-109e-4446-b91f-d87e1be2fc9f', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 25, $q$Iluminação e sinalização externa$q$, $q$Buzina e alarme sonoro de marcha à ré$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('de231d7b-109e-4446-b91f-d87e1be2fc9f', 1, $q$Buzina inoperante, com som baixo/rouco, intermitente ou botão/acionamento quebrado.$q$),
  ('de231d7b-109e-4446-b91f-d87e1be2fc9f', 2, $q$Buzina a ar com vazamento ou pressão insuficiente.$q$),
  ('de231d7b-109e-4446-b91f-d87e1be2fc9f', 3, $q$Alarme sonoro de ré inoperante ao engatar a marcha à ré ou disparando continuamente fora dela.$q$),
  ('de231d7b-109e-4446-b91f-d87e1be2fc9f', 4, $q$Volume do alarme de ré baixo/abafado, não audível em garagens ou áreas de manobra.$q$),
  ('de231d7b-109e-4446-b91f-d87e1be2fc9f', 5, $q$Dispositivo, fiação ou sensor do alarme de ré solto ou danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('96ca4eb5-0657-46a4-a508-2bd5cdcbbcd1', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 26, $q$Iluminação e sinalização externa$q$, $q$Placas de identificação, iluminação e lacre$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('96ca4eb5-0657-46a4-a508-2bd5cdcbbcd1', 1, $q$Placa dianteira ou traseira ausente, amassada, dobrada ou com caracteres ilegíveis.$q$),
  ('96ca4eb5-0657-46a4-a508-2bd5cdcbbcd1', 2, $q$Placa coberta por lama, poeira, sujeira ou fixada de forma irregular.$q$),
  ('96ca4eb5-0657-46a4-a508-2bd5cdcbbcd1', 3, $q$Iluminação da placa traseira queimada, apagada ou com mau contato.$q$),
  ('96ca4eb5-0657-46a4-a508-2bd5cdcbbcd1', 4, $q$Lente/suporte da luz de placa danificado ou fiação exposta.$q$),
  ('96ca4eb5-0657-46a4-a508-2bd5cdcbbcd1', 5, $q$Lacre da placa traseira (quando aplicável ao padrão) rompido, violado ou ausente.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bcbf1eda-5cb1-403d-9163-2c5947d506ea', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 27, $q$Mecânica e vazamentos$q$, $q$Freio de estacionamento (freio de mão)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bcbf1eda-5cb1-403d-9163-2c5947d506ea', 1, $q$Freio de estacionamento inoperante ou sem eficiência para manter o ônibus imóvel.$q$),
  ('bcbf1eda-5cb1-403d-9163-2c5947d506ea', 2, $q$Alavanca ou válvula do freio de mão quebrada, emperrada ou com vazamento de ar.$q$),
  ('bcbf1eda-5cb1-403d-9163-2c5947d506ea', 3, $q$Falha na retenção permitindo deslocamento mesmo com o freio acionado.$q$),
  ('bcbf1eda-5cb1-403d-9163-2c5947d506ea', 4, $q$Luz indicadora no painel não acende ou apresenta falha ao acionar o freio.$q$),
  ('bcbf1eda-5cb1-403d-9163-2c5947d506ea', 5, $q$Veículo estacionado sem o acionamento do freio de mão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('534f13f5-5455-49b4-9759-42158064b15e', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 28, $q$Mecânica e vazamentos$q$, $q$Freio de serviço e pedais (freio, embreagem e acelerador)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('534f13f5-5455-49b4-9759-42158064b15e', 1, $q$Pedal de freio com curso excessivo, "borrachudo", baixo, sem pressão ou veículo puxando para um lado.$q$),
  ('534f13f5-5455-49b4-9759-42158064b15e', 2, $q$Vazamento de ar/fluido, ruídos metálicos, trepidação ou alerta de baixa pressão no painel.$q$),
  ('534f13f5-5455-49b4-9759-42158064b15e', 3, $q$Pedal de embreagem ou acelerador travado, com folga excessiva, retorno falho ou resposta brusca.$q$),
  ('534f13f5-5455-49b4-9759-42158064b15e', 4, $q$Revestimento antiderrapante dos pedais desgastado, solto ou ausente.$q$),
  ('534f13f5-5455-49b4-9759-42158064b15e', 5, $q$Obstrução sob os pedais por tapete, garrafa, objeto ou detritos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b662108f-de72-41ec-92f3-0cc29d0e258a', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 29, $q$Mecânica e vazamentos$q$, $q$Caixa de marcha (câmbio)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b662108f-de72-41ec-92f3-0cc29d0e258a', 1, $q$Dificuldade severa ou travamento para engatar/desengatar marchas.$q$),
  ('b662108f-de72-41ec-92f3-0cc29d0e258a', 2, $q$Marchas escapando sozinhas durante a condução.$q$),
  ('b662108f-de72-41ec-92f3-0cc29d0e258a', 3, $q$Ruídos mecânicos anormais (arranhões, zumbidos fortes, batidas) na caixa de câmbio.$q$),
  ('b662108f-de72-41ec-92f3-0cc29d0e258a', 4, $q$Vazamento de óleo na carcaça, tampas, retentores ou respiro do câmbio.$q$),
  ('b662108f-de72-41ec-92f3-0cc29d0e258a', 5, $q$Folga excessiva na alavanca/seletor ou falha no sistema de engate.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('47995427-20da-458c-9420-4c7ef70a8881', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 30, $q$Mecânica e vazamentos$q$, $q$Tampa do tanque de combustível$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('47995427-20da-458c-9420-4c7ef70a8881', 1, $q$Tampa do tanque ausente ou substituída por tampa improvisada/inadequada.$q$),
  ('47995427-20da-458c-9420-4c7ef70a8881', 2, $q$Tampa sem vedação, com borracha danificada ou permitindo vazamento/respingo/odor.$q$),
  ('47995427-20da-458c-9420-4c7ef70a8881', 3, $q$Fechamento ou trava com defeito, não fixando firmemente ou soltando com facilidade.$q$),
  ('47995427-20da-458c-9420-4c7ef70a8881', 4, $q$Ausência de chave/trava de segurança quando exigida para evitar abertura indevida.$q$),
  ('47995427-20da-458c-9420-4c7ef70a8881', 5, $q$Respiro da tampa obstruído ou danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0e9e8d03-afb7-48d7-ab2e-9a1a5779cdd3', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 31, $q$Mecânica e vazamentos$q$, $q$Escapamento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0e9e8d03-afb7-48d7-ab2e-9a1a5779cdd3', 1, $q$Escapamento furado, trincado, corroído, solto ou com abraçadeiras/suportes danificados.$q$),
  ('0e9e8d03-afb7-48d7-ab2e-9a1a5779cdd3', 2, $q$Vazamento de gases de escape antes da saída final ou direcionamento inadequado (ex.: para área de acesso/passageiros).$q$),
  ('0e9e8d03-afb7-48d7-ab2e-9a1a5779cdd3', 3, $q$Ruído excessivo ou emissão anormal de fumaça/gases.$q$),
  ('0e9e8d03-afb7-48d7-ab2e-9a1a5779cdd3', 4, $q$Protetor térmico ou isolamento ausente, solto ou danificado.$q$),
  ('0e9e8d03-afb7-48d7-ab2e-9a1a5779cdd3', 5, $q$Escapamento próximo a fiação, mangueiras ou combustível sem proteção adequada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8b7e25ac-3a21-4d95-99a9-bf87c8d7ac8c', '8a1253d9-d679-4e84-a9f0-d7505ff987fa', 32, $q$Mecânica e vazamentos$q$, $q$Vazamentos (água, óleo e/ou combustível)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8b7e25ac-3a21-4d95-99a9-bf87c8d7ac8c', 1, $q$Vazamento visível de óleo lubrificante (motor, câmbio, diferencial ou direção hidráulica).$q$),
  ('8b7e25ac-3a21-4d95-99a9-bf87c8d7ac8c', 2, $q$Vazamento ou gotejamento de combustível (diesel) em tanque, linhas, filtros ou bomba.$q$),
  ('8b7e25ac-3a21-4d95-99a9-bf87c8d7ac8c', 3, $q$Vazamento de líquido de arrefecimento (água/aditivo) em radiador, mangueiras ou conexões.$q$),
  ('8b7e25ac-3a21-4d95-99a9-bf87c8d7ac8c', 4, $q$Vazamento de fluido hidráulico/ar no sistema de suspensão, direção ou freios.$q$),
  ('8b7e25ac-3a21-4d95-99a9-bf87c8d7ac8c', 5, $q$Manchas recentes de fluidos no solo após o estacionamento do ônibus.$q$);

-- FOR.CL.GOU.031 — Guindaste (40 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 'FOR.CL.GOU.031', $q$Guindaste$q$, $q$Máquinas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Máquinas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('32142ac3-0e54-4bf3-a5af-98e16c42be58', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 1, null, $q$A tabela de cargas está disponível e acessível ao operador?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('32142ac3-0e54-4bf3-a5af-98e16c42be58', 1, $q$Tabela de cargas ausente na cabine ou no posto de operação do guindaste.$q$),
  ('32142ac3-0e54-4bf3-a5af-98e16c42be58', 2, $q$Tabela rasgada, manchada por óleo/graxa, desbotada ou ilegível.$q$),
  ('32142ac3-0e54-4bf3-a5af-98e16c42be58', 3, $q$Tabela correspondente a outro modelo, configuração de lança, contrapeso ou patolamento.$q$),
  ('32142ac3-0e54-4bf3-a5af-98e16c42be58', 4, $q$Tabela instalada em local de difícil acesso ou sem iluminação/visibilidade adequada.$q$),
  ('32142ac3-0e54-4bf3-a5af-98e16c42be58', 5, $q$Falta de clareza quanto aos limites de carga por raio, ângulo ou extensão da lança.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('641b7fc8-0d71-4854-80a8-602884decf7d', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 2, null, $q$A CNH do operador está com a categoria e validade em dia?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('641b7fc8-0d71-4854-80a8-602884decf7d', 1, $q$CNH com prazo de validade vencido.$q$),
  ('641b7fc8-0d71-4854-80a8-602884decf7d', 2, $q$Categoria da CNH incompatível com a condução do guindaste automotivo/veicular.$q$),
  ('641b7fc8-0d71-4854-80a8-602884decf7d', 3, $q$Operador sem porte ou apresentação da CNH válida (física ou digital).$q$),
  ('641b7fc8-0d71-4854-80a8-602884decf7d', 4, $q$CNH suspensa, cassada ou com bloqueio administrativo/judicial.$q$),
  ('641b7fc8-0d71-4854-80a8-602884decf7d', 5, $q$Ausência da observação "Exerce Atividade Remunerada (EAR)" ou habilitação/capacitação específica exigida.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a29e3478-f2e0-4500-883e-978545ad76af', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 3, null, $q$Foi realizado o registro do horímetro atual para o controle de trocas de óleo e filtros?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a29e3478-f2e0-4500-883e-978545ad76af', 1, $q$Ausência de registo do horímetro atual no início do turno/verificação.$q$),
  ('a29e3478-f2e0-4500-883e-978545ad76af', 2, $q$Horímetro inoperante, travado, ilegível ou com falha no visor.$q$),
  ('a29e3478-f2e0-4500-883e-978545ad76af', 3, $q$Troca de óleo ou filtros vencida ou próxima do limite sem acompanhamento/registo.$q$),
  ('a29e3478-f2e0-4500-883e-978545ad76af', 4, $q$Divergência entre o horímetro anotado e o indicado no equipamento.$q$),
  ('a29e3478-f2e0-4500-883e-978545ad76af', 5, $q$Falta de continuidade no registo para controlo preventivo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8fc1db68-58dd-4f11-b757-e22547227e93', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 4, null, $q$O tacógrafo está instalado, selado e com o disco/fita dentro da validade?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8fc1db68-58dd-4f11-b757-e22547227e93', 1, $q$Tacógrafo ausente, inoperante ou sem registo de dados.$q$),
  ('8fc1db68-58dd-4f11-b757-e22547227e93', 2, $q$Lacre do tacógrafo rompido, violado, frouxo ou ausente.$q$),
  ('8fc1db68-58dd-4f11-b757-e22547227e93', 3, $q$Disco-diagrama ou fita/bobina ausente, rasgada, mal preenchida ou vencida/fora da validade.$q$),
  ('8fc1db68-58dd-4f11-b757-e22547227e93', 4, $q$Certificado de aferição/verificação metrológica vencido ou indisponível.$q$),
  ('8fc1db68-58dd-4f11-b757-e22547227e93', 5, $q$Falha no funcionamento do relógio ou marcador de velocidade/distância do tacógrafo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3db6da60-66dd-48c8-98b3-25aa95ea3c25', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 5, null, $q$O ar-condicionado está operando adequadamente para garantir o conforto e evitar a fadiga térmica do operador?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3db6da60-66dd-48c8-98b3-25aa95ea3c25', 1, $q$Sistema de ar-condicionado totalmente inoperante (não liga ou não ventila).$q$),
  ('3db6da60-66dd-48c8-98b3-25aa95ea3c25', 2, $q$Refrigeração insuficiente ou temperatura interna elevada gerando fadiga térmica ao operador.$q$),
  ('3db6da60-66dd-48c8-98b3-25aa95ea3c25', 3, $q$Comandos, botões, seletor ou difusores quebrados, travados ou com mau contato.$q$),
  ('3db6da60-66dd-48c8-98b3-25aa95ea3c25', 4, $q$Odor forte de mofo, combustível ou poeira ao ligar o sistema.$q$),
  ('3db6da60-66dd-48c8-98b3-25aa95ea3c25', 5, $q$Vazamento de água/condensado na cabine ou ruído/vibração anormal.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f2823492-9564-4ca4-a24c-360b4b90f499', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 6, null, $q$As janelas e o teto solar da cabine de operação estão limpos e totalmente isentos de trincas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f2823492-9564-4ca4-a24c-360b4b90f499', 1, $q$Vidros das janelas ou do teto/visibilidade superior com trincas, fissuras, lascas ou estilhaços.$q$),
  ('f2823492-9564-4ca4-a24c-360b4b90f499', 2, $q$Vidros sujos, embaçados, riscados ou com película danificada prejudicando a visão da carga/lança.$q$),
  ('f2823492-9564-4ca4-a24c-360b4b90f499', 3, $q$Trava ou abertura da janela/teto emperrada, quebrada ou sem retenção segura.$q$),
  ('f2823492-9564-4ca4-a24c-360b4b90f499', 4, $q$Vedação de borracha ressecada, solta ou permitindo infiltração de água/poeira.$q$),
  ('f2823492-9564-4ca4-a24c-360b4b90f499', 5, $q$Ausência de vidro ou proteção prevista na cabine.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('53c124aa-95e3-4593-a6c7-9b211c591f42', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 7, null, $q$Os retrovisores internos e laterais estão isentos de avarias e regulados?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('53c124aa-95e3-4593-a6c7-9b211c591f42', 1, $q$Espelho retrovisor interno ou lateral quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('53c124aa-95e3-4593-a6c7-9b211c591f42', 2, $q$Suporte ou haste frouxa, torta ou vibrando excessivamente.$q$),
  ('53c124aa-95e3-4593-a6c7-9b211c591f42', 3, $q$Regulagem manual ou elétrica travada, inoperante ou perdendo o ajuste.$q$),
  ('53c124aa-95e3-4593-a6c7-9b211c591f42', 4, $q$Campo de visão comprometido por ajuste incorreto, sujeira ou obstrução.$q$),
  ('53c124aa-95e3-4593-a6c7-9b211c591f42', 5, $q$Falta de espelho auxiliar (ponto cego) quando exigido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9c7ee14b-ba97-4815-91fe-36480100ad4d', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 8, null, $q$O funcionamento da luz alta e luz baixa está normal?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9c7ee14b-ba97-4815-91fe-36480100ad4d', 1, $q$Lâmpada(s) da luz alta e/ou baixa queimada(s) ou inoperante(s).$q$),
  ('9c7ee14b-ba97-4815-91fe-36480100ad4d', 2, $q$Lente trincada, quebrada, opaca ou com infiltração de água/humidade.$q$),
  ('9c7ee14b-ba97-4815-91fe-36480100ad4d', 3, $q$Chave seletora com defeito ou indicador de luz alta no painel inoperante.$q$),
  ('9c7ee14b-ba97-4815-91fe-36480100ad4d', 4, $q$Foco desregulado (baixo demais ou ofuscando outros condutores/trabalhadores).$q$),
  ('9c7ee14b-ba97-4815-91fe-36480100ad4d', 5, $q$Mau contato em interruptor, relé, conector ou bloco óptico frouxo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0216f751-8264-420d-ae39-8108faa0d763', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 9, null, $q$As luzes de freio e de ré estão operando corretamente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0216f751-8264-420d-ae39-8108faa0d763', 1, $q$Luz(es) de freio e/ou de ré queimada(s) ou não acendendo no acionamento.$q$),
  ('0216f751-8264-420d-ae39-8108faa0d763', 2, $q$Lente trincada, quebrada, ausente ou coberta por lama/poeira.$q$),
  ('0216f751-8264-420d-ae39-8108faa0d763', 3, $q$Interruptor/sensor de freio ou de marcha à ré com defeito ou mau contato.$q$),
  ('0216f751-8264-420d-ae39-8108faa0d763', 4, $q$Luz de freio acesa continuamente ou luz de ré acesa fora da marcha à ré.$q$),
  ('0216f751-8264-420d-ae39-8108faa0d763', 5, $q$Fiação ou conector danificado na traseira do veículo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c09c28b3-2802-4ac4-aaee-8c5969053173', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 10, null, $q$As sinaleiras dianteiras, traseiras e o pisca-alerta estão funcionando?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c09c28b3-2802-4ac4-aaee-8c5969053173', 1, $q$Sinaleira (seta) dianteira ou traseira queimada ou inoperante em algum lado.$q$),
  ('c09c28b3-2802-4ac4-aaee-8c5969053173', 2, $q$Frequência de piscagem irregular (muito rápida ou travada sem piscar).$q$),
  ('c09c28b3-2802-4ac4-aaee-8c5969053173', 3, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('c09c28b3-2802-4ac4-aaee-8c5969053173', 4, $q$Apenas parte das luzes pisca ao acionar o alerta ou indicador do painel inoperante.$q$),
  ('c09c28b3-2802-4ac4-aaee-8c5969053173', 5, $q$Lente quebrada/desbotada, alavanca falhando ou relé defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4813a456-dbec-4a81-aa9a-320c22d6969c', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 11, null, $q$O alarme de ré e a buzina estão emitindo som claramente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4813a456-dbec-4a81-aa9a-320c22d6969c', 1, $q$Alarme sonoro de ré ou buzina totalmente inoperante.$q$),
  ('4813a456-dbec-4a81-aa9a-320c22d6969c', 2, $q$Som baixo, rouco, abafado ou falhando, não audível no ambiente operacional.$q$),
  ('4813a456-dbec-4a81-aa9a-320c22d6969c', 3, $q$Funcionamento intermitente ou botão/sensor com mau contato/quebrado.$q$),
  ('4813a456-dbec-4a81-aa9a-320c22d6969c', 4, $q$Alarme de ré disparando continuamente fora da marcha à ré.$q$),
  ('4813a456-dbec-4a81-aa9a-320c22d6969c', 5, $q$Buzina a ar sem pressão ou com vazamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('99cf2965-bd8d-4414-95f8-d3dce7d45f94', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 12, null, $q$O teste da luz estroboscópica (Giroflex) de operação foi realizado com sucesso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('99cf2965-bd8d-4414-95f8-d3dce7d45f94', 1, $q$Luz estroboscópica / giroflex inoperante ou com falha no teste pré-operacional.$q$),
  ('99cf2965-bd8d-4414-95f8-d3dce7d45f94', 2, $q$Lâmpada/LED queimado ou piscagem irregular/fraca.$q$),
  ('99cf2965-bd8d-4414-95f8-d3dce7d45f94', 3, $q$Lente trincada, quebrada, opaca, suja ou com infiltração.$q$),
  ('99cf2965-bd8d-4414-95f8-d3dce7d45f94', 4, $q$Fixação frouxa, inclinada ou sem proteção contra impactos/queda.$q$),
  ('99cf2965-bd8d-4414-95f8-d3dce7d45f94', 5, $q$Interruptor ou circuito elétrico com mau contato ou defeito.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1dac02f4-59ec-4cb0-b164-94856f205da2', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 13, null, $q$Estão disponíveis cones, fitas e sinalização suficiente para o isolamento da área de giro?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1dac02f4-59ec-4cb0-b164-94856f205da2', 1, $q$Cones, fitas zebradas ou placas de sinalização ausentes ou em quantidade insuficiente para isolar o raio de giro.$q$),
  ('1dac02f4-59ec-4cb0-b164-94856f205da2', 2, $q$Cones quebrados, sem faixa refletiva, ou fitas rasgadas/apagadas/de baixa visibilidade.$q$),
  ('1dac02f4-59ec-4cb0-b164-94856f205da2', 3, $q$Sinalização posicionada incorretamente (permitindo acesso de pessoas/veículos à zona de risco ou giro da lança).$q$),
  ('1dac02f4-59ec-4cb0-b164-94856f205da2', 4, $q$Falta de bloqueio de acessos secundários ou passagens próximas à área de movimentação.$q$),
  ('1dac02f4-59ec-4cb0-b164-94856f205da2', 5, $q$Material de isolamento armazenado sem condição de uso ou indisponível no local.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6d353837-f912-4b9e-8284-e4a37a1f403c', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 14, null, $q$O anemômetro (medidor de velocidade do vento) está operacional e funcional?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6d353837-f912-4b9e-8284-e4a37a1f403c', 1, $q$Anemômetro ausente ou inoperante quando exigido para a operação.$q$),
  ('6d353837-f912-4b9e-8284-e4a37a1f403c', 2, $q$Visor apagado, trincado, ilegível ou leitura travada/inconsistente.$q$),
  ('6d353837-f912-4b9e-8284-e4a37a1f403c', 3, $q$Sensor/cabo/alimentação com mau contato, avaria ou sem resposta ao vento.$q$),
  ('6d353837-f912-4b9e-8284-e4a37a1f403c', 4, $q$Alarme de limite de vento inoperante ou não configurado corretamente.$q$),
  ('6d353837-f912-4b9e-8284-e4a37a1f403c', 5, $q$Falta de verificação/registo da velocidade do vento antes ou durante o içamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c94f6c52-2273-403c-93aa-443a6e49aa91', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 15, null, $q$Indicador de ângulo e o sensor de inclinação da lança estão calibrados e visíveis no painel?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c94f6c52-2273-403c-93aa-443a6e49aa91', 1, $q$Indicador de ângulo da lança ou sensor de inclinação/nível inoperante ou com leitura imprecisa/descalibrada.$q$),
  ('c94f6c52-2273-403c-93aa-443a6e49aa91', 2, $q$Visor ou indicador no painel apagado, trincado, embaçado ou de difícil visualização.$q$),
  ('c94f6c52-2273-403c-93aa-443a6e49aa91', 3, $q$Calibração vencida, não conferida ou com divergência em relação à posição real da lança/guindaste.$q$),
  ('c94f6c52-2273-403c-93aa-443a6e49aa91', 4, $q$Falha no sensor, cabo ou alarme de limite de ângulo.$q$),
  ('c94f6c52-2273-403c-93aa-443a6e49aa91', 5, $q$Dificuldade de leitura rápida pelo operador durante o içamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('348e6454-b862-4bd8-992e-54a7dd360778', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 16, null, $q$O gancho possui trava de segurança e a mesma está fechando e travando perfeitamente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('348e6454-b862-4bd8-992e-54a7dd360778', 1, $q$Trava de segurança do gancho ausente, quebrada, empenada ou solta.$q$),
  ('348e6454-b862-4bd8-992e-54a7dd360778', 2, $q$Mola enfraquecida, partida ou sem retorno automático eficaz.$q$),
  ('348e6454-b862-4bd8-992e-54a7dd360778', 3, $q$Trava emperrada impedindo o fecho completo e seguro da abertura do gancho.$q$),
  ('348e6454-b862-4bd8-992e-54a7dd360778', 4, $q$Gancho com trincas, desgaste excessivo, abertura alargada ou deformação.$q$),
  ('348e6454-b862-4bd8-992e-54a7dd360778', 5, $q$Folga excessiva ou falha no conjunto de giro/destorcedor do gancho.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b4aff2f8-93e4-4a8f-a2ca-16c7f6ff3394', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 17, null, $q$O sistema hidráulico e o pneumático encontram-se isentos de vazamentos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b4aff2f8-93e4-4a8f-a2ca-16c7f6ff3394', 1, $q$Vazamento ou escorrimento de óleo hidráulico em mangueiras, conexões, cilindros, válvulas ou bomba.$q$),
  ('b4aff2f8-93e4-4a8f-a2ca-16c7f6ff3394', 2, $q$Vazamento de ar comprimido em válvulas, mangueiras, conexões, câmaras ou reservatórios pneumáticos.$q$),
  ('b4aff2f8-93e4-4a8f-a2ca-16c7f6ff3394', 3, $q$Umidade, manchas ou gotejamento visível em componentes hidráulicos ou pneumáticos.$q$),
  ('b4aff2f8-93e4-4a8f-a2ca-16c7f6ff3394', 4, $q$Queda de pressão, perda de força ou ruído anormal associado a vazamento.$q$),
  ('b4aff2f8-93e4-4a8f-a2ca-16c7f6ff3394', 5, $q$Conexões frouxas ou vedações danificadas sem correção.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bb07a780-5b67-4517-9d1b-525e877adf4d', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 18, null, $q$A verificação visual confirma a presença de graxa nos trilhos e extensões da lança telescópica?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bb07a780-5b67-4517-9d1b-525e877adf4d', 1, $q$Ausência de graxa ou ressecamento visível nos trilhos, guias ou seções telescópicas da lança.$q$),
  ('bb07a780-5b67-4517-9d1b-525e877adf4d', 2, $q$Lubrificação desigual, insuficiente ou contaminada por poeira abrasiva/sujidade.$q$),
  ('bb07a780-5b67-4517-9d1b-525e877adf4d', 3, $q$Deslizamento das extensões seco, ruidoso, com trancos ou resistência anormal.$q$),
  ('bb07a780-5b67-4517-9d1b-525e877adf4d', 4, $q$Falta de aplicação de graxa nos pontos previstos do sistema telescópico.$q$),
  ('bb07a780-5b67-4517-9d1b-525e877adf4d', 5, $q$Acúmulo excessivo de sujeira/detritos misturados à graxa gerando abrasão.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aa25565e-0b64-45bb-a513-0bb660be020d', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 19, null, $q$O para-brisa e o limpador de para-brisa estão em bom estado de uso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aa25565e-0b64-45bb-a513-0bb660be020d', 1, $q$Para-brisa trincado, estilhaçado, riscado ou com lascas na área de visão do operador.$q$),
  ('aa25565e-0b64-45bb-a513-0bb660be020d', 2, $q$Palhetas do limpador ressecadas, rasgadas, deformadas ou falhando na limpeza do vidro.$q$),
  ('aa25565e-0b64-45bb-a513-0bb660be020d', 3, $q$Motor ou braço do limpador inoperante, com folga excessiva ou movimento irregular.$q$),
  ('aa25565e-0b64-45bb-a513-0bb660be020d', 4, $q$Lavador/esguicho de água entupido, desregulado ou reservatório vazio/sem fluido.$q$),
  ('aa25565e-0b64-45bb-a513-0bb660be020d', 5, $q$Chave/botão de acionamento com mau contato ou defeito.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6c64b8e4-34ae-4dc0-abbb-c6f2babf060f', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 20, null, $q$Os para-choques dianteiro e traseiro estão em boas condições e fixados?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6c64b8e4-34ae-4dc0-abbb-c6f2babf060f', 1, $q$Para-choque dianteiro ou traseiro solto, frouxo, desalinhado ou com parafusos faltando.$q$),
  ('6c64b8e4-34ae-4dc0-abbb-c6f2babf060f', 2, $q$Para-choque trincado, quebrado, empenado ou fora da altura/padrão regulamentar.$q$),
  ('6c64b8e4-34ae-4dc0-abbb-c6f2babf060f', 3, $q$Ausência do para-choque dianteiro ou traseiro.$q$),
  ('6c64b8e4-34ae-4dc0-abbb-c6f2babf060f', 4, $q$Pontas cortantes ou deformações por impacto sem reparo.$q$),
  ('6c64b8e4-34ae-4dc0-abbb-c6f2babf060f', 5, $q$Ausência ou avaria de faixas refletivas obrigatórias no para-choque traseiro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('01b4e07b-1da1-40b8-9218-b3ee0929c3ef', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 21, null, $q$As placas dianteira e traseira estão com boa legibilidade e lacradas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('01b4e07b-1da1-40b8-9218-b3ee0929c3ef', 1, $q$Placa dianteira ou traseira ausente, amassada, dobrada ou com caracteres apagados/ilegíveis.$q$),
  ('01b4e07b-1da1-40b8-9218-b3ee0929c3ef', 2, $q$Placa coberta por lama, poeira, graxa ou objetos.$q$),
  ('01b4e07b-1da1-40b8-9218-b3ee0929c3ef', 3, $q$Lacre da placa traseira (quando aplicável ao padrão da placa) rompido, violado, ausente ou irregular.$q$),
  ('01b4e07b-1da1-40b8-9218-b3ee0929c3ef', 4, $q$Fixação frouxa ou fora do padrão regulamentar.$q$),
  ('01b4e07b-1da1-40b8-9218-b3ee0929c3ef', 5, $q$Iluminação da placa traseira queimada ou inoperante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('28b473c3-08c6-4bc5-ba95-ae6b9050b032', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 22, null, $q$As fechaduras e travas das portas estão funcionando corretamente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('28b473c3-08c6-4bc5-ba95-ae6b9050b032', 1, $q$Fechadura ou trava da porta com defeito, não travando ou permitindo abertura acidental.$q$),
  ('28b473c3-08c6-4bc5-ba95-ae6b9050b032', 2, $q$Maçaneta ou trinco emperrado, quebrado, frouxo ou com folga excessiva.$q$),
  ('28b473c3-08c6-4bc5-ba95-ae6b9050b032', 3, $q$Chave ou travamento interno/externo falhando.$q$),
  ('28b473c3-08c6-4bc5-ba95-ae6b9050b032', 4, $q$Porta exigindo força excessiva ou desalinhada no batente.$q$),
  ('28b473c3-08c6-4bc5-ba95-ae6b9050b032', 5, $q$Risco de travamento ou dificuldade de saída rápida da cabine.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5d3f6080-0c1e-46b5-8aaa-42da8e7f8455', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 23, null, $q$Os freios de serviço e o freio de mão estão atuando plenamente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5d3f6080-0c1e-46b5-8aaa-42da8e7f8455', 1, $q$Freio de serviço (pedal) com curso excessivo, "borrachudo", baixa pressão, resposta atrasada ou puxando para um lado.$q$),
  ('5d3f6080-0c1e-46b5-8aaa-42da8e7f8455', 2, $q$Freio de estacionamento (freio de mão) inoperante, sem retenção ou permitindo movimento do veículo.$q$),
  ('5d3f6080-0c1e-46b5-8aaa-42da8e7f8455', 3, $q$Vazamento de ar ou fluido no sistema de freios.$q$),
  ('5d3f6080-0c1e-46b5-8aaa-42da8e7f8455', 4, $q$Ruídos metálicos, trepidação severa, superaquecimento ou alerta de falha de freio no painel.$q$),
  ('5d3f6080-0c1e-46b5-8aaa-42da8e7f8455', 5, $q$Veículo estacionado sem o freio de mão devidamente acionado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b0f8635a-66f1-46a3-b80c-a27aa699c0dc', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 24, null, $q$Os pneus e o estepe encontram-se isentos de desgastes e com calibragem adequada?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b0f8635a-66f1-46a3-b80c-a27aa699c0dc', 1, $q$Pneu com desgaste além do limite permitido (TWI atingido ou banda de rodagem gasta).$q$),
  ('b0f8635a-66f1-46a3-b80c-a27aa699c0dc', 2, $q$Calibragem incorreta (abaixo ou acima da pressão recomendada para o veículo/carga).$q$),
  ('b0f8635a-66f1-46a3-b80c-a27aa699c0dc', 3, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('b0f8635a-66f1-46a3-b80c-a27aa699c0dc', 4, $q$Estepe murcho, furado, desgastado ou sem fixação segura no suporte.$q$),
  ('b0f8635a-66f1-46a3-b80c-a27aa699c0dc', 5, $q$Desgaste irregular acentuado ou roda/aro/parafusos com avaria ou folga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5a5467e1-855b-4a33-b683-c90dca59e928', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 25, null, $q$O veículo está equipado com macaco, chave de roda e triângulo?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5a5467e1-855b-4a33-b683-c90dca59e928', 1, $q$Ausência de macaco, chave de roda ou triângulo de sinalização no veículo.$q$),
  ('5a5467e1-855b-4a33-b683-c90dca59e928', 2, $q$Macaco vazando fluido, com rosca/haste danificada ou sem capacidade para o peso do guindaste.$q$),
  ('5a5467e1-855b-4a33-b683-c90dca59e928', 3, $q$Chave de roda ou alavanca espanada, empenada ou incompatível com as porcas das rodas.$q$),
  ('5a5467e1-855b-4a33-b683-c90dca59e928', 4, $q$Triângulo quebrado, sem base estável ou com faixa refletiva avariada.$q$),
  ('5a5467e1-855b-4a33-b683-c90dca59e928', 5, $q$Itens mal acondicionados (risco de soltura em deslocamento) ou em local travado/inacessível.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('61f7006c-2162-493b-8b8d-ebfc23f1df41', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 26, null, $q$O extintor de incêndio está carregado, lacrado e dentro do prazo de validade?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('61f7006c-2162-493b-8b8d-ebfc23f1df41', 1, $q$Extintor ausente ou com classe/capacidade inadequada.$q$),
  ('61f7006c-2162-493b-8b8d-ebfc23f1df41', 2, $q$Prazo de validade da carga, inspeção ou manutenção vencido.$q$),
  ('61f7006c-2162-493b-8b8d-ebfc23f1df41', 3, $q$Manómetro na faixa vermelha (despressurizado) ou lacre/pino de segurança violado/ausente.$q$),
  ('61f7006c-2162-493b-8b8d-ebfc23f1df41', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('61f7006c-2162-493b-8b8d-ebfc23f1df41', 5, $q$Suporte de fixação solto, quebrado ou impedindo acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('eba5b23f-e3db-4c99-a074-8671fa1c2808', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 27, null, $q$O terreno possui capacidade de suporte confirmada para resistir à carga distribuída?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('eba5b23f-e3db-4c99-a074-8671fa1c2808', 1, $q$Solo fofo, arenoso, encharcado, aterro recente, instável ou sem resistência suficiente para a pressão das patolas.$q$),
  ('eba5b23f-e3db-4c99-a074-8671fa1c2808', 2, $q$Ausência de avaliação/confirmação da resistência do solo antes do patolamento e içamento.$q$),
  ('eba5b23f-e3db-4c99-a074-8671fa1c2808', 3, $q$Presença de galerias, tubulações subterrâneas, valas, fossas ou camadas fracas não consideradas.$q$),
  ('eba5b23f-e3db-4c99-a074-8671fa1c2808', 4, $q$Pressão de contato das sapatas/pranchões superior à capacidade do terreno sem distribuição adequada.$q$),
  ('eba5b23f-e3db-4c99-a074-8671fa1c2808', 5, $q$Condição do solo comprometida por chuva ou infiltração.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8a7ec3ea-64fa-4fe4-9ce2-f1eceb582805', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 28, null, $q$Houve algum recalque (afundamento) visível das sapatas após a suspensão da carga?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8a7ec3ea-64fa-4fe4-9ce2-f1eceb582805', 1, $q$Afundamento, recalque ou deslocamento vertical/horizontal visível das sapatas ou pranchões após suspender a carga.$q$),
  ('8a7ec3ea-64fa-4fe4-9ce2-f1eceb582805', 2, $q$Inclinação ou perda de nivelamento do guindaste decorrente de cedência do apoio.$q$),
  ('8a7ec3ea-64fa-4fe4-9ce2-f1eceb582805', 3, $q$Deslizamento ou esmagamento do calço/pranchão sob a sapata.$q$),
  ('8a7ec3ea-64fa-4fe4-9ce2-f1eceb582805', 4, $q$Continuidade do içamento após detecção de recalque sem paralisação e reavaliação.$q$),
  ('8a7ec3ea-64fa-4fe4-9ce2-f1eceb582805', 5, $q$Ausência de verificação visual contínua das sapatas durante a elevação da carga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b460aca0-0b37-4184-8f11-d0f85382e278', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 29, null, $q$O posicionamento das patolas respeita a distância segura de valas ou taludes, considerando a carga pontual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b460aca0-0b37-4184-8f11-d0f85382e278', 1, $q$Patolas posicionadas muito próximas à borda de vala, escavação, talude, muro ou desnível.$q$),
  ('b460aca0-0b37-4184-8f11-d0f85382e278', 2, $q$Distância de segurança insuficiente considerando a carga pontual transmitida ao solo.$q$),
  ('b460aca0-0b37-4184-8f11-d0f85382e278', 3, $q$Risco de deslizamento, ruptura ou desmoronamento do talude/borda da vala sob o esforço da patola.$q$),
  ('b460aca0-0b37-4184-8f11-d0f85382e278', 4, $q$Falta de recuo ou adoção de medida de contenção/engenharia quando próximo a escavações.$q$),
  ('b460aca0-0b37-4184-8f11-d0f85382e278', 5, $q$Posicionamento assimétrico ou fora do padrão recomendado para o plano de içamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('9d912861-f042-46ee-87b4-6cc091fcb3ff', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 30, null, $q$Cabos de Aço: Foi verificado que não há concentração de arames quebrados em um único passo (leigo)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('9d912861-f042-46ee-87b4-6cc091fcb3ff', 1, $q$Concentração de arames partidos/quebrados acima do limite em um único passo do cabo de aço.$q$),
  ('9d912861-f042-46ee-87b4-6cc091fcb3ff', 2, $q$Arames rompidos concentrados na mesma perna ou próximos a terminais/soquetes.$q$),
  ('9d912861-f042-46ee-87b4-6cc091fcb3ff', 3, $q$Farpas ou arames salientes oferecendo risco de corte ou enroscamento.$q$),
  ('9d912861-f042-46ee-87b4-6cc091fcb3ff', 4, $q$Perda de resistência local evidenciada por agrupamento de fios rompidos.$q$),
  ('9d912861-f042-46ee-87b4-6cc091fcb3ff', 5, $q$Falta de verificação ao longo de todo o comprimento útil do cabo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('39cb5aa1-1d9d-4fe9-9926-76d99ef49d57', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 31, null, $q$Cabos de Aço: A inspeção confirmou a ausência de "gaiola de passarinho", alma saltada, dobras (kinks) ou amassamentos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('39cb5aa1-1d9d-4fe9-9926-76d99ef49d57', 1, $q$Formação de "gaiola de passarinho" ou abertura/afastamento das pernas externas.$q$),
  ('39cb5aa1-1d9d-4fe9-9926-76d99ef49d57', 2, $q$Alma do cabo saltada, exposta ou projetada para fora das pernas.$q$),
  ('39cb5aa1-1d9d-4fe9-9926-76d99ef49d57', 3, $q$Dobras acentuadas ("kinks"), cocas ou torções permanentes no cabo.$q$),
  ('39cb5aa1-1d9d-4fe9-9926-76d99ef49d57', 4, $q$Amassamento, achatamento ou redução localizada do diâmetro nominal.$q$),
  ('39cb5aa1-1d9d-4fe9-9926-76d99ef49d57', 5, $q$Distorção estrutural comprometendo o enrolamento no tambor ou passagem nas polias.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('93a5231b-ee77-4012-abab-3f5e0ae5442c', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 32, null, $q$Cintas: As cintas estão isentas de cortes transversais, longitudinais ou desgaste excessivo nas bordas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('93a5231b-ee77-4012-abab-3f5e0ae5442c', 1, $q$Cortes transversais ou longitudinais visíveis no corpo ou nas bordas da cinta.$q$),
  ('93a5231b-ee77-4012-abab-3f5e0ae5442c', 2, $q$Desgaste excessivo por abrasão nas bordas ou faces da cinta.$q$),
  ('93a5231b-ee77-4012-abab-3f5e0ae5442c', 3, $q$Perfurações, rasgos ou desfiamento comprometendo as fibras de carga.$q$),
  ('93a5231b-ee77-4012-abab-3f5e0ae5442c', 4, $q$Uso sem proteção adequada em cantos vivos causando corte ou abrasão.$q$),
  ('93a5231b-ee77-4012-abab-3f5e0ae5442c', 5, $q$Dano localizado reduzindo a capacidade ou segurança da cinta.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ea9d577c-870f-421a-b448-9482f5353ffd', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 33, null, $q$Cintas: As cintas estão livres de áreas endurecidas, derretidas ou com manchas de queimaduras químicas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ea9d577c-870f-421a-b448-9482f5353ffd', 1, $q$Áreas endurecidas, vitrificadas, derretidas ou fundidas por calor/faíscas/atrito.$q$),
  ('ea9d577c-870f-421a-b448-9482f5353ffd', 2, $q$Manchas, descoloração ou degradação compatíveis com queimaduras químicas ou contacto com solventes/ácidos.$q$),
  ('ea9d577c-870f-421a-b448-9482f5353ffd', 3, $q$Alteração de textura ou rigidez indicando dano térmico ou químico nas fibras.$q$),
  ('ea9d577c-870f-421a-b448-9482f5353ffd', 4, $q$Contaminação por produtos químicos sem retirada de uso ou avaliação.$q$),
  ('ea9d577c-870f-421a-b448-9482f5353ffd', 5, $q$Degradação superficial comprometendo a resistência do material sintético.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8e045937-0c5e-4730-847b-fa2539354aa0', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 34, null, $q$Cintas: As costuras de carga foram inspecionadas quanto a fios soltos ou rompidos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8e045937-0c5e-4730-847b-fa2539354aa0', 1, $q$Linhas de costura de carga rompidas, cortadas, soltas ou faltando pontos.$q$),
  ('8e045937-0c5e-4730-847b-fa2539354aa0', 2, $q$Fios puxados ou desfiados comprometendo a retenção das costuras estruturais.$q$),
  ('8e045937-0c5e-4730-847b-fa2539354aa0', 3, $q$Abertura ou separação nas costuras de olhais ou emendas de carga.$q$),
  ('8e045937-0c5e-4730-847b-fa2539354aa0', 4, $q$Costura desgastada por abrasão ou exposição a agentes degradantes.$q$),
  ('8e045937-0c5e-4730-847b-fa2539354aa0', 5, $q$Falta de inspeção visual detalhada nas costuras antes do içamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3d74e6f3-19f9-4c48-8c10-f61d5985bcad', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 35, null, $q$Cintas: A cinta possui etiqueta legível com a Capacidade de Carga (WLL) e fator de segurança?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3d74e6f3-19f9-4c48-8c10-f61d5985bcad', 1, $q$Etiqueta de identificação ausente ou arrancada da cinta.$q$),
  ('3d74e6f3-19f9-4c48-8c10-f61d5985bcad', 2, $q$Capacidade de carga (WLL / CMT) ou fator de segurança apagados, rasgados ou ilegíveis.$q$),
  ('3d74e6f3-19f9-4c48-8c10-f61d5985bcad', 3, $q$Etiqueta coberta por sujeira, graxa, tinta ou danificada por atrito/sol.$q$),
  ('3d74e6f3-19f9-4c48-8c10-f61d5985bcad', 4, $q$Informação incompleta ou divergente do padrão/capacidade real da cinta.$q$),
  ('3d74e6f3-19f9-4c48-8c10-f61d5985bcad', 5, $q$Impossibilidade de confirmar a capacidade nominal antes da movimentação da carga.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('78dd625f-279b-485a-98bc-c56c77f86139', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 36, null, $q$Manilhas: Foi verificado se o corpo da manilha está "aberto" ou torcido?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('78dd625f-279b-485a-98bc-c56c77f86139', 1, $q$Corpo/arco da manilha aberto/alargado entre os olhais por sobrecarga ou esforço lateral.$q$),
  ('78dd625f-279b-485a-98bc-c56c77f86139', 2, $q$Corpo da manilha torcido, empenado ou desalinhado em relação ao plano original.$q$),
  ('78dd625f-279b-485a-98bc-c56c77f86139', 3, $q$Deformação impedindo o encaixe correto do pino ou causando esforço desigual.$q$),
  ('78dd625f-279b-485a-98bc-c56c77f86139', 4, $q$Alteração geométrica visível indicando sobrecarga ou uso inadequado anterior.$q$),
  ('78dd625f-279b-485a-98bc-c56c77f86139', 5, $q$Manilha com formato fora do padrão original do fabricante.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7420d50c-9271-4f01-ad2c-c8a97dc62246', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 37, null, $q$Manilhas: O pino rosqueia manualmente até o fim, sem sinais de desgaste na rosca ou uso de parafusos comuns?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7420d50c-9271-4f01-ad2c-c8a97dc62246', 1, $q$Pino não rosqueia manualmente até o encosto total (trava, emperra ou fica frouxo).$q$),
  ('7420d50c-9271-4f01-ad2c-c8a97dc62246', 2, $q$Fios da rosca espanados, amassados, desgastados, corroídos ou danificados.$q$),
  ('7420d50c-9271-4f01-ad2c-c8a97dc62246', 3, $q$Uso de parafuso comum ou pino improvisado no lugar do pino original da manilha.$q$),
  ('7420d50c-9271-4f01-ad2c-c8a97dc62246', 4, $q$Pino empenado, com redução de diâmetro ou sem contrapino/trava quando exigido.$q$),
  ('7420d50c-9271-4f01-ad2c-c8a97dc62246', 5, $q$Folga excessiva ou dificuldade de travamento seguro do pino.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('11cb4f02-cafe-45b6-84b7-093d4329979b', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 38, null, $q$Estropos: As sapatilhas de proteção estão íntegras e corretamente posicionadas no "olhal" do estropo?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('11cb4f02-cafe-45b6-84b7-093d4329979b', 1, $q$Sapatilha de proteção (sapatilho/guarda-cabo) ausente no olhal do estropo.$q$),
  ('11cb4f02-cafe-45b6-84b7-093d4329979b', 2, $q$Sapatilha trincada, quebrada, amassada, aberta ou com desgaste/corrosão severa.$q$),
  ('11cb4f02-cafe-45b6-84b7-093d4329979b', 3, $q$Sapatilha mal posicionada, solta ou com folga dentro do olhal.$q$),
  ('11cb4f02-cafe-45b6-84b7-093d4329979b', 4, $q$Esmagamento ou deformação excessiva do olhal por falta ou falha da sapatilha.$q$),
  ('11cb4f02-cafe-45b6-84b7-093d4329979b', 5, $q$Avaria na sapatilha comprometendo o raio de curvatura e a proteção do cabo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1885f9c1-aa84-4ead-8a52-3d63106c0f25', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 39, null, $q$O Plano de Rigging está disponível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1885f9c1-aa84-4ead-8a52-3d63106c0f25', 1, $q$Plano de rigging ausente no local da operação quando exigido.$q$),
  ('1885f9c1-aa84-4ead-8a52-3d63106c0f25', 2, $q$Plano incompleto, sem assinatura/aprovação técnica ou não correspondente à operação/equipamento atual.$q$),
  ('1885f9c1-aa84-4ead-8a52-3d63106c0f25', 3, $q$Documento ilegível ou indisponível para consulta do operador, sinaleiro e equipe.$q$),
  ('1885f9c1-aa84-4ead-8a52-3d63106c0f25', 4, $q$Parâmetros do plano (raio, ângulo, peso, patolamento, acessórios) não seguidos na prática.$q$),
  ('1885f9c1-aa84-4ead-8a52-3d63106c0f25', 5, $q$Falta de atualização do plano diante de alteração nas condições da carga ou do local.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('001a9318-e43f-4f81-a37f-9c413244dab4', '688ef13e-0efe-4150-8e4f-8bc2ae5d2494', 40, null, $q$Foi realizada a pré atividade com operador e sinaleiro?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('001a9318-e43f-4f81-a37f-9c413244dab4', 1, $q$Reunião/diálogo pré-atividade não realizado com o operador e o sinaleiro/rigger antes do içamento.$q$),
  ('001a9318-e43f-4f81-a37f-9c413244dab4', 2, $q$Ausência de alinhamento sobre sinais/comunicação, pontos cegos, isolamento, trajetória da carga e interferências.$q$),
  ('001a9318-e43f-4f81-a37f-9c413244dab4', 3, $q$Participante-chave (operador ou sinaleiro) ausente ou não envolvido na preparação prévia.$q$),
  ('001a9318-e43f-4f81-a37f-9c413244dab4', 4, $q$Falta de identificação de riscos específicos ou medidas de controle da tarefa.$q$),
  ('001a9318-e43f-4f81-a37f-9c413244dab4', 5, $q$Início da movimentação sem validação conjunta das condições de segurança.$q$);

-- FOR.CL.GOU.032 — Plataforma elevatória (15 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('890fe9db-97fc-4adf-a115-b792779e0b3e', 'FOR.CL.GOU.032', $q$Plataforma elevatória$q$, $q$Máquinas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Máquinas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('335aec50-0e2c-49b5-9d8a-f0b490dbb712', '890fe9db-97fc-4adf-a115-b792779e0b3e', 1, null, $q$O operador de Plataforma de trabalho aéreo está habilitado e autorizado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('335aec50-0e2c-49b5-9d8a-f0b490dbb712', 1, $q$Operador sem capacitação, certificação ou autorização formal para operar PTA.$q$),
  ('335aec50-0e2c-49b5-9d8a-f0b490dbb712', 2, $q$Habilitação/capacitação vencida ou incompatível com o modelo/categoria da plataforma.$q$),
  ('335aec50-0e2c-49b5-9d8a-f0b490dbb712', 3, $q$Falta de identificação funcional ou comprovação de autorização no local de trabalho.$q$),
  ('335aec50-0e2c-49b5-9d8a-f0b490dbb712', 4, $q$Operação executada por trabalhador não designado ou sem liberação prévia.$q$),
  ('335aec50-0e2c-49b5-9d8a-f0b490dbb712', 5, $q$Ausência de registo de treinamento ou orientação específica para os riscos da atividade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e8d77f5a-6b68-41fd-85d5-06bf0ba0d3a5', '890fe9db-97fc-4adf-a115-b792779e0b3e', 2, null, $q$O operador e qualquer outro profissional que esteja na plataforma de trabalho aéreo estão utilizando todos os EPI´s necessários para atividade?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e8d77f5a-6b68-41fd-85d5-06bf0ba0d3a5', 1, $q$Trabalhador na plataforma sem cinto de segurança tipo paraquedista ou sem o ponto de ancoragem adequado.$q$),
  ('e8d77f5a-6b68-41fd-85d5-06bf0ba0d3a5', 2, $q$Falta de capacete com jugular, óculos de proteção, calçado de segurança ou demais EPIs exigidos para a tarefa.$q$),
  ('e8d77f5a-6b68-41fd-85d5-06bf0ba0d3a5', 3, $q$EPI danificado, rasgado, vencido, sujo/contaminado ou sem certificação/CA válido.$q$),
  ('e8d77f5a-6b68-41fd-85d5-06bf0ba0d3a5', 4, $q$Uso de EPI de forma incorreta ou sem ajuste adequado ao trabalhador.$q$),
  ('e8d77f5a-6b68-41fd-85d5-06bf0ba0d3a5', 5, $q$Presença de ocupante na cesta sem os EPIs obrigatórios antes ou durante a elevação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('03f331e7-a643-4949-a519-178fc7031b1c', '890fe9db-97fc-4adf-a115-b792779e0b3e', 3, null, $q$O equipamento possui identificação de capacidade máxima de carga, afixada em local visível e de fácil visualização pelo operador e demais envolvidos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('03f331e7-a643-4949-a519-178fc7031b1c', 1, $q$Placa ou etiqueta de capacidade máxima de carga ausente na plataforma.$q$),
  ('03f331e7-a643-4949-a519-178fc7031b1c', 2, $q$Identificação apagada, rasgada, desbotada, coberta ou ilegível.$q$),
  ('03f331e7-a643-4949-a519-178fc7031b1c', 3, $q$Informação afixada em local oculto ou de difícil visualização pelo operador e pela equipa.$q$),
  ('03f331e7-a643-4949-a519-178fc7031b1c', 4, $q$Capacidade indicada divergente da especificação do fabricante ou da configuração real da PTA.$q$),
  ('03f331e7-a643-4949-a519-178fc7031b1c', 5, $q$Falta de clareza quanto ao limite de carga total (pessoas, ferramentas e materiais).$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ce12f563-33bd-4580-af58-034b78fddf2e', '890fe9db-97fc-4adf-a115-b792779e0b3e', 4, null, $q$Os controles de operação estão em perfeito estado de funcionamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ce12f563-33bd-4580-af58-034b78fddf2e', 1, $q$Alavancas, joysticks ou botões de comando com folga excessiva, travamento ou retorno falho.$q$),
  ('ce12f563-33bd-4580-af58-034b78fddf2e', 2, $q$Resposta imprecisa, trancos, lentidão ou movimento inesperado durante o teste dos controles.$q$),
  ('ce12f563-33bd-4580-af58-034b78fddf2e', 3, $q$Identificação/simbologia das funções apagada, ausente, trocada ou ilegível.$q$),
  ('ce12f563-33bd-4580-af58-034b78fddf2e', 4, $q$Botão ou chave com mau contato, trincado, solto ou sem proteção contra acionamento acidental.$q$),
  ('ce12f563-33bd-4580-af58-034b78fddf2e', 5, $q$Falha no teste de funcionamento dos comandos antes do início da operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f142565f-4dec-4ba4-ad98-19e454e4698f', '890fe9db-97fc-4adf-a115-b792779e0b3e', 5, null, $q$Dispositivos de segurança do equipamento (guarda corpo, etc.) adequados?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f142565f-4dec-4ba4-ad98-19e454e4698f', 1, $q$Guarda-corpo, barra intermediária, rodapé ou portão/corrente de acesso ausentes, danificados, empenados ou soltos.$q$),
  ('f142565f-4dec-4ba4-ad98-19e454e4698f', 2, $q$Trava do portão/acesso da cesta com defeito, folga excessiva ou não mantendo o fecho seguro.$q$),
  ('f142565f-4dec-4ba4-ad98-19e454e4698f', 3, $q$Pontos de ancoragem da cesta ausentes, trincados, corroídos ou sem identificação/integridade.$q$),
  ('f142565f-4dec-4ba4-ad98-19e454e4698f', 4, $q$Sensor de inclinação, bloqueio de sobrecarga ou sistema antiesmagamento/bloqueio com falha.$q$),
  ('f142565f-4dec-4ba4-ad98-19e454e4698f', 5, $q$Alteração ou remoção não autorizada de dispositivo de segurança original.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('15355daa-126a-4d13-84a4-2ef5fe71b30f', '890fe9db-97fc-4adf-a115-b792779e0b3e', 6, null, $q$Sistemas de ar, hidráulico e de combustível estão em perfeito estado de funcionamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('15355daa-126a-4d13-84a4-2ef5fe71b30f', 1, $q$Vazamento visível de óleo hidráulico, ar comprimido ou combustível em mangueiras, conexões, cilindros ou válvulas.$q$),
  ('15355daa-126a-4d13-84a4-2ef5fe71b30f', 2, $q$Mangueiras ressecadas, rachadas, estufadas, cortadas ou com abrasão/malha exposta.$q$),
  ('15355daa-126a-4d13-84a4-2ef5fe71b30f', 3, $q$Falha de pressão, lentidão, ruído anormal ou perda de força/sustentação nos sistemas.$q$),
  ('15355daa-126a-4d13-84a4-2ef5fe71b30f', 4, $q$Tampa ou respiro de reservatório/tanque danificado, solto ou sem vedação.$q$),
  ('15355daa-126a-4d13-84a4-2ef5fe71b30f', 5, $q$Contaminação ou nível inadequado comprometendo o funcionamento seguro dos sistemas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3c766e5e-9ef1-400a-9f6e-b5f710a0263c', '890fe9db-97fc-4adf-a115-b792779e0b3e', 7, null, $q$Painéis, cabos e chicotes elétricos estão em perfeito estado de funcionamento e devidamente isolados?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3c766e5e-9ef1-400a-9f6e-b5f710a0263c', 1, $q$Cabos ou chicotes elétricos com isolação cortada, ressecada, trincada ou com condutores expostos.$q$),
  ('3c766e5e-9ef1-400a-9f6e-b5f710a0263c', 2, $q$Presença de emendas irregulares, fita isolante solta ou reparos fora do padrão.$q$),
  ('3c766e5e-9ef1-400a-9f6e-b5f710a0263c', 3, $q$Painel de comando com visor/indicadores apagados, trincados, com mau contato ou sem vedação adequada.$q$),
  ('3c766e5e-9ef1-400a-9f6e-b5f710a0263c', 4, $q$Fiação exposta a atrito, partes móveis, calor ou umidade sem proteção/conduíte.$q$),
  ('3c766e5e-9ef1-400a-9f6e-b5f710a0263c', 5, $q$Sinais de aquecimento anormal, oxidação ou falha elétrica no painel/circuitos.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bac050b7-c363-42c2-a1c1-f84437046d1a', '890fe9db-97fc-4adf-a115-b792779e0b3e', 8, null, $q$Os pneus e rodas estão em conformidade? (NÃO apresentam cortes, deformações, sinais de desgaste, etc)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bac050b7-c363-42c2-a1c1-f84437046d1a', 1, $q$Pneu com desgaste excessivo além do limite seguro ou banda de rodagem danificada.$q$),
  ('bac050b7-c363-42c2-a1c1-f84437046d1a', 2, $q$Cortes profundos, rasgos, bolhas, fissuras, deformações ou lonas/arames expostos.$q$),
  ('bac050b7-c363-42c2-a1c1-f84437046d1a', 3, $q$Pneu maciço ou pneumático com falta de calibragem, perda de pressão ou desgaste irregular acentuado.$q$),
  ('bac050b7-c363-42c2-a1c1-f84437046d1a', 4, $q$Aro/roda amassado, trincado, corroído ou com porcas/parafusos de fixação faltando ou frouxos.$q$),
  ('bac050b7-c363-42c2-a1c1-f84437046d1a', 5, $q$Objeto encravado ou avaria comprometendo a estabilidade e a locomoção da PTA.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3f105c5d-022f-40f8-846d-88ca89d4ab14', '890fe9db-97fc-4adf-a115-b792779e0b3e', 9, null, $q$As sinalizações sonoras e visuais do equipamento estão funcionando adequadamente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3f105c5d-022f-40f8-846d-88ca89d4ab14', 1, $q$Alarme sonoro de deslocamento/elevação/inclinação ou sinalizador visual/estroboscópico inoperante.$q$),
  ('3f105c5d-022f-40f8-846d-88ca89d4ab14', 2, $q$Som baixo, rouco, abafado ou intermitente, não audível no ambiente de trabalho.$q$),
  ('3f105c5d-022f-40f8-846d-88ca89d4ab14', 3, $q$Lente da luz de advertência quebrada, trincada, opaca, suja ou com falha no circuito.$q$),
  ('3f105c5d-022f-40f8-846d-88ca89d4ab14', 4, $q$Falha no acionamento automático ou manual das sinalizações durante o teste pré-uso.$q$),
  ('3f105c5d-022f-40f8-846d-88ca89d4ab14', 5, $q$Ausência de sinalização obrigatória prevista para o equipamento ou operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b2aeb8cd-eff6-4f2a-b49b-ab5ed7f7aa05', '890fe9db-97fc-4adf-a115-b792779e0b3e', 10, null, $q$Estabilizadores, eixos expansíveis e estrutura em geral estão em perfeito estado de funcionamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b2aeb8cd-eff6-4f2a-b49b-ab5ed7f7aa05', 1, $q$Estabilizadores/patolas ou eixos expansíveis com travamento falho, folga excessiva, trincas ou vazamento.$q$),
  ('b2aeb8cd-eff6-4f2a-b49b-ab5ed7f7aa05', 2, $q$Estrutura principal, lança, tesoura ou base com trincas, empenamentos, soldas comprometidas ou corrosão severa.$q$),
  ('b2aeb8cd-eff6-4f2a-b49b-ab5ed7f7aa05', 3, $q$Extensão ou recolhimento dos estabilizadores/eixos com travamento, lentidão ou ruído anormal.$q$),
  ('b2aeb8cd-eff6-4f2a-b49b-ab5ed7f7aa05', 4, $q$Sensores ou intertravamentos de estabilizadores/eixos expansíveis inoperantes ou desalinhados.$q$),
  ('b2aeb8cd-eff6-4f2a-b49b-ab5ed7f7aa05', 5, $q$Falta de calço/base adequada quando exigido para estabilização segura.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e9441366-c179-47b6-a792-fc7ead419286', '890fe9db-97fc-4adf-a115-b792779e0b3e', 11, null, $q$Caso seja necessário o equipamento este aterrado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e9441366-c179-47b6-a792-fc7ead419286', 1, $q$Ausência de aterramento quando exigido pela operação, norma ou condição do local.$q$),
  ('e9441366-c179-47b6-a792-fc7ead419286', 2, $q$Cabo, garra, haste ou conexão de aterramento partido, oxidado, solto ou com mau contato.$q$),
  ('e9441366-c179-47b6-a792-fc7ead419286', 3, $q$Continuidade elétrica ou resistência de aterramento não verificada ou fora do padrão.$q$),
  ('e9441366-c179-47b6-a792-fc7ead419286', 4, $q$Ponto de aterramento inacessível, danificado ou sem identificação.$q$),
  ('e9441366-c179-47b6-a792-fc7ead419286', 5, $q$Ligação improvisada sem segurança elétrica.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('20572fd9-7658-430a-a49d-9566c0f961a4', '890fe9db-97fc-4adf-a115-b792779e0b3e', 12, null, $q$Fluídos, óleo, etc., estão dentro dos parâmetros mínimos e os sistemas de conexão estão em perfeito funcionamento? (Não há Vazamentos)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('20572fd9-7658-430a-a49d-9566c0f961a4', 1, $q$Nível de óleo hidráulico, óleo do motor ou líquido de arrefecimento abaixo do mínimo recomendado.$q$),
  ('20572fd9-7658-430a-a49d-9566c0f961a4', 2, $q$Vazamento, pingos ou umidade visível em conexões, niples, mangueiras, bujões ou reservatórios.$q$),
  ('20572fd9-7658-430a-a49d-9566c0f961a4', 3, $q$Fluido contaminado, degradado, turvo ou fora da especificação técnica.$q$),
  ('20572fd9-7658-430a-a49d-9566c0f961a4', 4, $q$Conexões frouxas, espanadas, corroídas ou sem vedação adequada.$q$),
  ('20572fd9-7658-430a-a49d-9566c0f961a4', 5, $q$Falta de reposição ou correção antes do início da operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f698e1da-13ef-4988-8739-b4bbdeeef6f8', '890fe9db-97fc-4adf-a115-b792779e0b3e', 13, null, $q$Ao movimentar o equipamento, o mesmo está em perfeito funcionamento? (Não sofre trepidações ou movimentos anormais).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f698e1da-13ef-4988-8739-b4bbdeeef6f8', 1, $q$Movimentos de elevação, giro, extensão ou deslocamento com trepidações, solavancos, trancos ou vibração anormal.$q$),
  ('f698e1da-13ef-4988-8739-b4bbdeeef6f8', 2, $q$Desvio, deriva ou resposta atrasada/brusca aos comandos de movimentação.$q$),
  ('f698e1da-13ef-4988-8739-b4bbdeeef6f8', 3, $q$Ruídos mecânicos ou hidráulicos anormais durante o deslocamento ou elevação.$q$),
  ('f698e1da-13ef-4988-8739-b4bbdeeef6f8', 4, $q$Instabilidade ou balanço excessivo da plataforma durante a manobra.$q$),
  ('f698e1da-13ef-4988-8739-b4bbdeeef6f8', 5, $q$Falha de suavidade ou precisão comprometendo o posicionamento seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('061db304-439d-4ced-b6ff-d1d5792d08db', '890fe9db-97fc-4adf-a115-b792779e0b3e', 14, null, $q$O sistema de emergência (botoeiras) prevalece sobre qualquer outro comando e está em perfeito estado de funcionamento? (Não apresenta sinais de desgastes).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('061db304-439d-4ced-b6ff-d1d5792d08db', 1, $q$Botão de parada de emergência emperrado, quebrado, sem retenção ou com desgaste/avaria física.$q$),
  ('061db304-439d-4ced-b6ff-d1d5792d08db', 2, $q$Parada de emergência não interrompendo imediatamente os movimentos ou falhando na prevalência sobre os outros comandos.$q$),
  ('061db304-439d-4ced-b6ff-d1d5792d08db', 3, $q$Ausência de identificação visual clara ou acesso obstruído ao dispositivo de emergência.$q$),
  ('061db304-439d-4ced-b6ff-d1d5792d08db', 4, $q$Funcionamento intermitente ou mau contato no circuito da botoeira.$q$),
  ('061db304-439d-4ced-b6ff-d1d5792d08db', 5, $q$Falha na bomba/sistema de descida auxiliar ou emergência quando aplicável.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f9914ed0-b43a-40af-9204-fc0445ad77a1', '890fe9db-97fc-4adf-a115-b792779e0b3e', 15, null, $q$O local de trabalho está adequadamente isolado e sinalizado de modo a evitar o transito e/ou permanência de pessoas não autorizadas no local?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f9914ed0-b43a-40af-9204-fc0445ad77a1', 1, $q$Área ao redor da PTA sem isolamento físico ou sinalização de advertência adequada.$q$),
  ('f9914ed0-b43a-40af-9204-fc0445ad77a1', 2, $q$Cones, fitas zebradas, barreiras ou placas insuficientes, danificadas ou de baixa visibilidade.$q$),
  ('f9914ed0-b43a-40af-9204-fc0445ad77a1', 3, $q$Pessoas não autorizadas ou veículos transitando ou permanecendo dentro da zona de risco/queda.$q$),
  ('f9914ed0-b43a-40af-9204-fc0445ad77a1', 4, $q$Interferências aéreas (redes elétricas, estruturas, galhos), pisos irregulares/inclinados ou valas/buracos não avaliados ou não isolados.$q$),
  ('f9914ed0-b43a-40af-9204-fc0445ad77a1', 5, $q$Falta de controle de acesso ou isolamento incompleto em áreas de passagem.$q$);

-- FOR.CL.GOU.033 — Rolo compactador (26 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, "categoriaId", periodicidade, "exigeEquipamento", instrucoes)
values ('191b182c-48fd-4af0-ae0d-1df17186b3bc', 'FOR.CL.GOU.033', $q$Rolo compactador$q$, $q$Máquinas$q$, (select id from public."CategoriaChecklist" where lower(btrim(nome)) = lower($q$Máquinas$q$)), 'diaria', true, $q$Caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5241b107-0ea5-4eb9-8ea5-907e8b583dea', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 1, null, $q$Verificar funcionamento das luzes dianteiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5241b107-0ea5-4eb9-8ea5-907e8b583dea', 1, $q$Faróis altos ou baixos queimados, apagados ou inoperantes.$q$),
  ('5241b107-0ea5-4eb9-8ea5-907e8b583dea', 2, $q$Lentes trincadas, quebradas, opacas ou com infiltração de água/humidade.$q$),
  ('5241b107-0ea5-4eb9-8ea5-907e8b583dea', 3, $q$Foco desregulado ou iluminação insuficiente para a frente de trabalho.$q$),
  ('5241b107-0ea5-4eb9-8ea5-907e8b583dea', 4, $q$Interruptor, relé ou conector com mau contato ou fiação exposta.$q$),
  ('5241b107-0ea5-4eb9-8ea5-907e8b583dea', 5, $q$Bloco óptico solto ou com fixação danificada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('77c3cb65-943b-4ae7-8cd1-0c80dd009e0c', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 2, null, $q$Verificar funcionamento das luzes traseiras.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('77c3cb65-943b-4ae7-8cd1-0c80dd009e0c', 1, $q$Lanternas traseiras de posição queimadas ou inoperantes.$q$),
  ('77c3cb65-943b-4ae7-8cd1-0c80dd009e0c', 2, $q$Lentes traseiras quebradas, trincadas ou cobertas por lama/terra/poeira.$q$),
  ('77c3cb65-943b-4ae7-8cd1-0c80dd009e0c', 3, $q$Carcaça solta, danificada ou sem proteção contra impactos ou projeções.$q$),
  ('77c3cb65-943b-4ae7-8cd1-0c80dd009e0c', 4, $q$Mau contato elétrico, fusível queimado ou chicote avariado na traseira.$q$),
  ('77c3cb65-943b-4ae7-8cd1-0c80dd009e0c', 5, $q$Falha de sinalização traseira em condições de baixa luminosidade.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('adad2984-cb3a-4ffe-a72c-8a315948825b', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 3, null, $q$Verificar funcionamento das luzes indicadoras de setas (pisca).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('adad2984-cb3a-4ffe-a72c-8a315948825b', 1, $q$Seta dianteira, lateral ou traseira queimada ou inoperante em algum dos lados.$q$),
  ('adad2984-cb3a-4ffe-a72c-8a315948825b', 2, $q$Frequência de piscagem irregular (muito rápida ou travada sem piscar).$q$),
  ('adad2984-cb3a-4ffe-a72c-8a315948825b', 3, $q$Lente quebrada, ausente ou desbotada.$q$),
  ('adad2984-cb3a-4ffe-a72c-8a315948825b', 4, $q$Chave/alavanca de seta falhando no acionamento ou retorno.$q$),
  ('adad2984-cb3a-4ffe-a72c-8a315948825b', 5, $q$Mau contato no conector ou relé de pisca defeituoso.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d9937eff-10d6-4f76-a713-d3671cb2ce06', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 4, null, $q$Verificar funcionamento das luzes de emergência (pisca alerta).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d9937eff-10d6-4f76-a713-d3671cb2ce06', 1, $q$Botão do pisca-alerta inoperante, quebrado ou travado.$q$),
  ('d9937eff-10d6-4f76-a713-d3671cb2ce06', 2, $q$Apenas parte das luzes ou apenas um lado piscando ao acionar o alerta.$q$),
  ('d9937eff-10d6-4f76-a713-d3671cb2ce06', 3, $q$Falha no relé impedindo o funcionamento regular do sistema.$q$),
  ('d9937eff-10d6-4f76-a713-d3671cb2ce06', 4, $q$Indicador visual no botão ou painel não acendendo quando ligado.$q$),
  ('d9937eff-10d6-4f76-a713-d3671cb2ce06', 5, $q$Lâmpadas queimadas ou lentes avariadas reduzindo a visibilidade em emergência.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('29924b6d-e8ed-45b2-929b-56bede465ec7', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 5, null, $q$Verificar funcionamento das luzes de freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('29924b6d-e8ed-45b2-929b-56bede465ec7', 1, $q$Luz(es) de freio queimada(s) ou não acendendo ao pisar no pedal.$q$),
  ('29924b6d-e8ed-45b2-929b-56bede465ec7', 2, $q$Lente trincada, quebrada, ausente ou suja.$q$),
  ('29924b6d-e8ed-45b2-929b-56bede465ec7', 3, $q$Interruptor/sensor de freio com defeito ou mau contato.$q$),
  ('29924b6d-e8ed-45b2-929b-56bede465ec7', 4, $q$Luz de freio permanecendo acesa sem acionamento do pedal.$q$),
  ('29924b6d-e8ed-45b2-929b-56bede465ec7', 5, $q$Fiação ou conector danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2d049eb3-9f0e-49be-a51c-2a6c0ce8d65e', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 6, null, $q$Verificar funcionamento das luzes de ré.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2d049eb3-9f0e-49be-a51c-2a6c0ce8d65e', 1, $q$Luz(es) de ré queimada(s) ou não acendendo ao engatar a marcha à ré.$q$),
  ('2d049eb3-9f0e-49be-a51c-2a6c0ce8d65e', 2, $q$Lente quebrada, trincada, solta ou coberta por sujidade/lama.$q$),
  ('2d049eb3-9f0e-49be-a51c-2a6c0ce8d65e', 3, $q$Sensor de marcha à ré com defeito ou mau contato.$q$),
  ('2d049eb3-9f0e-49be-a51c-2a6c0ce8d65e', 4, $q$Luz de ré acesa continuamente fora da marcha à ré.$q$),
  ('2d049eb3-9f0e-49be-a51c-2a6c0ce8d65e', 5, $q$Chicote ou conector elétrico danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bfe6b926-f224-4d07-9e04-42d812647840', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 7, null, $q$Verificar funcionamento do alarme de ré.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bfe6b926-f224-4d07-9e04-42d812647840', 1, $q$Alarme sonoro de ré totalmente inoperante ao engatar a ré.$q$),
  ('bfe6b926-f224-4d07-9e04-42d812647840', 2, $q$Som baixo ou abafado, não audível em ambiente ruidoso de obra.$q$),
  ('bfe6b926-f224-4d07-9e04-42d812647840', 3, $q$Funcionamento intermitente ou falhando ao acionar a marcha à ré.$q$),
  ('bfe6b926-f224-4d07-9e04-42d812647840', 4, $q$Dispositivo, alto-falante, sensor ou fiação soltos, danificados ou sem proteção.$q$),
  ('bfe6b926-f224-4d07-9e04-42d812647840', 5, $q$Alarme disparando continuamente sem a marcha à ré engatada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('471769a7-8a5d-43dd-b5bd-bdf6341b5f0d', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 8, null, $q$Verificar regularidade de acendimento das luzes de painel.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('471769a7-8a5d-43dd-b5bd-bdf6341b5f0d', 1, $q$Iluminação do painel apagada, fraca ou com lâmpadas/LEDs queimados.$q$),
  ('471769a7-8a5d-43dd-b5bd-bdf6341b5f0d', 2, $q$Luzes de advertência críticas acesas indicando falha (óleo, bateria, temperatura, freio, etc.).$q$),
  ('471769a7-8a5d-43dd-b5bd-bdf6341b5f0d', 3, $q$Piscagem irregular ou falha no regulador de iluminação do painel.$q$),
  ('471769a7-8a5d-43dd-b5bd-bdf6341b5f0d', 4, $q$Visibilidade noturna ou em baixa luz prejudicada.$q$),
  ('471769a7-8a5d-43dd-b5bd-bdf6341b5f0d', 5, $q$Mau contato ou fusível queimado no circuito do painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6514ca06-324d-4e9b-a9bb-5004d37a0640', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 9, null, $q$Verificar se as alavancas de controle de elevação e movimentação estão em bom estado e em funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6514ca06-324d-4e9b-a9bb-5004d37a0640', 1, $q$Alavancas ou comandos de deslocamento/vibração/direção com folga excessiva, travamento ou retorno falho.$q$),
  ('6514ca06-324d-4e9b-a9bb-5004d37a0640', 2, $q$Manopla ou botão de comando quebrado, solto, desgastado ou com mau contato.$q$),
  ('6514ca06-324d-4e9b-a9bb-5004d37a0640', 3, $q$Identificação/simbologia das funções apagada, ausente ou ilegível.$q$),
  ('6514ca06-324d-4e9b-a9bb-5004d37a0640', 4, $q$Resposta imprecisa, trancos ou falha no acionamento durante o teste.$q$),
  ('6514ca06-324d-4e9b-a9bb-5004d37a0640', 5, $q$Vazamento hidráulico ou folga severa nas articulações/cabos/válvulas associadas.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('220dff3f-4cdf-48a6-b02f-444b517f45d1', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 10, null, $q$Verificar funcionamento da buzina.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('220dff3f-4cdf-48a6-b02f-444b517f45d1', 1, $q$Buzina totalmente inoperante ao ser acionada.$q$),
  ('220dff3f-4cdf-48a6-b02f-444b517f45d1', 2, $q$Som baixo, rouco, falhando ou insuficiente para alerta na área de trabalho.$q$),
  ('220dff3f-4cdf-48a6-b02f-444b517f45d1', 3, $q$Botão ou acionamento quebrado, travado ou com mau contato.$q$),
  ('220dff3f-4cdf-48a6-b02f-444b517f45d1', 4, $q$Funcionamento intermitente.$q$),
  ('220dff3f-4cdf-48a6-b02f-444b517f45d1', 5, $q$Fiação, relé ou buzina a ar com defeito/vazamento.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('451048ab-f4c3-4171-9f65-5f7ba8cd3e7f', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 11, null, $q$Verificar existência, validade, condições do casco, carga e fixação do extintor de incêndio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('451048ab-f4c3-4171-9f65-5f7ba8cd3e7f', 1, $q$Extintor ausente no equipamento ou com tipo/capacidade inadequada.$q$),
  ('451048ab-f4c3-4171-9f65-5f7ba8cd3e7f', 2, $q$Prazo de validade da carga, inspeção ou manutenção vencido.$q$),
  ('451048ab-f4c3-4171-9f65-5f7ba8cd3e7f', 3, $q$Manómetro na faixa vermelha (despressurizado) ou lacre/pino de segurança violado/ausente.$q$),
  ('451048ab-f4c3-4171-9f65-5f7ba8cd3e7f', 4, $q$Casco amassado, corroído, mangueira/difusor rachado ou obstruído.$q$),
  ('451048ab-f4c3-4171-9f65-5f7ba8cd3e7f', 5, $q$Suporte de fixação solto, quebrado ou impedindo acesso rápido.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cac7d115-f0cc-4355-b8de-e54653d622e3', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 12, null, $q$Verificar existência e condições de funcionamento dos espelhos retrovisores interno e externos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cac7d115-f0cc-4355-b8de-e54653d622e3', 1, $q$Espelho retrovisor quebrado, trincado, ausente ou com imagem distorcida/embaçada.$q$),
  ('cac7d115-f0cc-4355-b8de-e54653d622e3', 2, $q$Suporte ou braço frouxo, torto ou vibrando excessivamente.$q$),
  ('cac7d115-f0cc-4355-b8de-e54653d622e3', 3, $q$Regulagem manual ou elétrica travada, inoperante ou perdendo o ajuste.$q$),
  ('cac7d115-f0cc-4355-b8de-e54653d622e3', 4, $q$Campo de visão comprometido por sujidade, obstrução ou ajuste incorreto.$q$),
  ('cac7d115-f0cc-4355-b8de-e54653d622e3', 5, $q$Falta de espelho obrigatório para visibilidade lateral/traseira.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('143a7143-ccd8-467e-95ba-46f4ecc2cd3a', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 13, null, $q$Verificar existências dos cintos de segurança, bem como seu perfeito funcionamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('143a7143-ccd8-467e-95ba-46f4ecc2cd3a', 1, $q$Ausência de cinto de segurança no assento do operador (ou posto de operação/ROPS).$q$),
  ('143a7143-ccd8-467e-95ba-46f4ecc2cd3a', 2, $q$Fita desfiada, cortada, queimada, suja com óleo/graxa ou torcida.$q$),
  ('143a7143-ccd8-467e-95ba-46f4ecc2cd3a', 3, $q$Fivela ou fecho quebrado, não travando com segurança ou soltando sozinho.$q$),
  ('143a7143-ccd8-467e-95ba-46f4ecc2cd3a', 4, $q$Retrator não recolhe a fita ou trava sem motivo durante o uso.$q$),
  ('143a7143-ccd8-467e-95ba-46f4ecc2cd3a', 5, $q$Fixação do cinto na estrutura do assento ou cabine/ROPS frouxa ou avariada.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7e6095e8-a1d4-46c8-81fd-289315a17bfc', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 14, null, $q$Verificar existência e fechamento da tampa do tanque de combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7e6095e8-a1d4-46c8-81fd-289315a17bfc', 1, $q$Tampa do tanque de combustível ausente ou substituída por tampa improvisada/inadequada.$q$),
  ('7e6095e8-a1d4-46c8-81fd-289315a17bfc', 2, $q$Tampa sem vedação, com borracha danificada ou permitindo vazamento/respingo.$q$),
  ('7e6095e8-a1d4-46c8-81fd-289315a17bfc', 3, $q$Fechamento ou trava com defeito, não fixando com firmeza ou soltando facilmente.$q$),
  ('7e6095e8-a1d4-46c8-81fd-289315a17bfc', 4, $q$Falta de chave/trava de segurança quando exigida para evitar abertura indevida.$q$),
  ('7e6095e8-a1d4-46c8-81fd-289315a17bfc', 5, $q$Respiro da tampa obstruído ou danificado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('edc8ae38-07c8-4851-ac45-808846c0e808', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 15, null, $q$Verificar a existência de vazamentos de água, óleo e/ou combustível.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('edc8ae38-07c8-4851-ac45-808846c0e808', 1, $q$Vazamento visível de óleo lubrificante (motor, transmissão, eixo/diferencial ou sistema de vibração).$q$),
  ('edc8ae38-07c8-4851-ac45-808846c0e808', 2, $q$Vazamento ou gotejamento de óleo hidráulico em mangueiras, conexões, válvulas ou cilindros.$q$),
  ('edc8ae38-07c8-4851-ac45-808846c0e808', 3, $q$Vazamento de líquido de arrefecimento (água/aditivo) ou água do sistema de aspersão (quando existente).$q$),
  ('edc8ae38-07c8-4851-ac45-808846c0e808', 4, $q$Vazamento ou cheiro forte de óleo diesel em tanque, filtros, linhas ou bomba injetora.$q$),
  ('edc8ae38-07c8-4851-ac45-808846c0e808', 5, $q$Manchas recentes de fluidos no solo após o estacionamento do rolo.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('80cbd63b-d293-4d93-9311-0971e49372c8', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 16, null, $q$Verificar estado geral da estrutura mecânica (trincas, deformações, etc.).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('80cbd63b-d293-4d93-9311-0971e49372c8', 1, $q$Trincas, fissuras ou fraturas visíveis na estrutura do chassi, articulação central ou estrutura ROPS.$q$),
  ('80cbd63b-d293-4d93-9311-0971e49372c8', 2, $q$Empenamentos, amassados severos ou deformações estruturais.$q$),
  ('80cbd63b-d293-4d93-9311-0971e49372c8', 3, $q$Soldas trincadas, porosas ou com sinais de fadiga/reparo inadequado.$q$),
  ('80cbd63b-d293-4d93-9311-0971e49372c8', 4, $q$Corrosão avançada ou desgaste estrutural comprometendo a resistência mecânica.$q$),
  ('80cbd63b-d293-4d93-9311-0971e49372c8', 5, $q$Parafusos, chapas ou reforços estruturais soltos, danificados ou faltando.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('173622e0-d94d-417d-95e4-2f7934865d93', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 17, null, $q$Verificar condições de uso dos pneus e rodas.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('173622e0-d94d-417d-95e4-2f7934865d93', 1, $q$Pneu com desgaste além do limite permitido (banda gasta / TWI atingido).$q$),
  ('173622e0-d94d-417d-95e4-2f7934865d93', 2, $q$Bolhas, cortes profundos, rasgos, deformações ou lonas/arames expostos.$q$),
  ('173622e0-d94d-417d-95e4-2f7934865d93', 3, $q$Desgaste irregular acentuado ou calibragem incorreta.$q$),
  ('173622e0-d94d-417d-95e4-2f7934865d93', 4, $q$Aro/roda trincado, amassado ou com porcas/prisioneiros faltando ou frouxos.$q$),
  ('173622e0-d94d-417d-95e4-2f7934865d93', 5, $q$Objeto encravado na banda de rodagem ou válvula com vazamento/avaria.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fcb2b94f-c194-4c24-b108-e3e3a9548ef2', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 18, null, $q$Verificar sistema de fixação do cilindro/tambor e dos raspadores.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fcb2b94f-c194-4c24-b108-e3e3a9548ef2', 1, $q$Item redigido para pá carregadeira e não aplicável a rolo compactador (exigir ajuste para fixação do cilindro/tambor e raspadores).$q$),
  ('fcb2b94f-c194-4c24-b108-e3e3a9548ef2', 2, $q$Caso avaliado como fixação do cilindro/raspadores: parafusos ou suportes frouxos, desgastados ou faltando.$q$),
  ('fcb2b94f-c194-4c24-b108-e3e3a9548ef2', 3, $q$Raspadores (lâminas de limpeza do cilindro) desgastados, empenados, mal regulados ou encostando/afastados demais.$q$),
  ('fcb2b94f-c194-4c24-b108-e3e3a9548ef2', 4, $q$Trincas ou deformações nos suportes do tambor ou dos raspadores.$q$),
  ('fcb2b94f-c194-4c24-b108-e3e3a9548ef2', 5, $q$Folga ou ruído anormal na estrutura de sustentação do cilindro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4be20b8c-3edb-4992-9cdb-4fac451b3c23', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 19, null, $q$Verificar estado geral e de funcionamento da articulação central, cilindros, buchas e pinos.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4be20b8c-3edb-4992-9cdb-4fac451b3c23', 1, $q$Pinos, buchas e articulação central com folga excessiva, desgaste acentuado, falta de trava ou sem lubrificação.$q$),
  ('4be20b8c-3edb-4992-9cdb-4fac451b3c23', 2, $q$Cilindros hidráulicos (direção/articulação/elevação) com vazamento de óleo, haste riscada/amassada/empenada ou perda de sustentação.$q$),
  ('4be20b8c-3edb-4992-9cdb-4fac451b3c23', 3, $q$Trincas, empenamentos, soldas comprometidas ou corrosão severa nas estruturas articuladas.$q$),
  ('4be20b8c-3edb-4992-9cdb-4fac451b3c23', 4, $q$Movimentação com trancos, folga na direção, ruídos anormais ou desalinhamento.$q$),
  ('4be20b8c-3edb-4992-9cdb-4fac451b3c23', 5, $q$Protetores de hastes ou guias danificados ou ausentes.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7bd4aadb-999a-47f1-abb0-729563206a84', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 20, null, $q$Verificar condições gerais de limpeza.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7bd4aadb-999a-47f1-abb0-729563206a84', 1, $q$Excesso de lama, terra, massa asfáltica, poeira, graxa ou óleo acumulados na máquina ou cabine.$q$),
  ('7bd4aadb-999a-47f1-abb0-729563206a84', 2, $q$Cabine ou posto de operação sujo, desorganizado ou com lixo, ferramentas soltas ou objetos que atrapalhem a operação.$q$),
  ('7bd4aadb-999a-47f1-abb0-729563206a84', 3, $q$Sujidade em degraus, pisos ou comandos aumentando o risco de escorregamento.$q$),
  ('7bd4aadb-999a-47f1-abb0-729563206a84', 4, $q$Acúmulo de material em áreas de visibilidade, refrigeração ou articulação.$q$),
  ('7bd4aadb-999a-47f1-abb0-729563206a84', 5, $q$Falta de limpeza após operação em ambiente poeirento, lamacento ou com asfalto.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a191ef73-cbac-4d6e-94ae-5576552f8fee', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 21, null, $q$Verificar se o acesso à cabine é adequado e está em boas condições de uso.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a191ef73-cbac-4d6e-94ae-5576552f8fee', 1, $q$Escada, degraus ou corrimãos ausentes, soltos, empenados, trincados ou com corrosão severa.$q$),
  ('a191ef73-cbac-4d6e-94ae-5576552f8fee', 2, $q$Degraus escorregadios, desgastados, faltando ou sem superfície antiderrapante.$q$),
  ('a191ef73-cbac-4d6e-94ae-5576552f8fee', 3, $q$Acúmulo de óleo, graxa, lama ou água nos degraus ou corrimãos.$q$),
  ('a191ef73-cbac-4d6e-94ae-5576552f8fee', 4, $q$Espaçamento/altura irregular dos degraus ou falta de apoio seguro para subida/descida.$q$),
  ('a191ef73-cbac-4d6e-94ae-5576552f8fee', 5, $q$Acesso obstruído ou porta/proteção da cabine sem abertura/fechamento seguro.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('f65d2e3e-e153-4013-bfdc-378590277f04', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 22, null, $q$Verificar condições do escapamento.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('f65d2e3e-e153-4013-bfdc-378590277f04', 1, $q$Escapamento furado, trincado, corroído, solto ou com abraçadeiras/suportes danificados.$q$),
  ('f65d2e3e-e153-4013-bfdc-378590277f04', 2, $q$Vazamento de gases de escape antes da saída final ou direcionamento inadequado.$q$),
  ('f65d2e3e-e153-4013-bfdc-378590277f04', 3, $q$Ruído excessivo ou emissão anormal de fumaça/gases.$q$),
  ('f65d2e3e-e153-4013-bfdc-378590277f04', 4, $q$Protetor térmico ou grade de proteção contra queimadura ausente, solta ou danificada.$q$),
  ('f65d2e3e-e153-4013-bfdc-378590277f04', 5, $q$Escapamento próximo a fiação, mangueiras ou combustível sem isolamento adequado.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('57ea2b48-9dab-4027-91f5-188f3c6431ba', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 23, null, $q$Verificar funcionamento do sistema de freio.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('57ea2b48-9dab-4027-91f5-188f3c6431ba', 1, $q$Pedal ou comando de freio com curso excessivo, "borrachudo", baixo ou sem resposta adequada.$q$),
  ('57ea2b48-9dab-4027-91f5-188f3c6431ba', 2, $q$Eficiência de frenagem reduzida ou máquina puxando para um lado ao frear.$q$),
  ('57ea2b48-9dab-4027-91f5-188f3c6431ba', 3, $q$Vazamento de fluido ou ar no sistema de freio.$q$),
  ('57ea2b48-9dab-4027-91f5-188f3c6431ba', 4, $q$Ruídos metálicos, rangidos, trepidação ou aquecimento anormal durante o teste.$q$),
  ('57ea2b48-9dab-4027-91f5-188f3c6431ba', 5, $q$Falha no indicador/alarme de pressão ou falha do freio no painel.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('767c1a41-4dcf-469e-8645-47d42054c0af', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 24, null, $q$Verificar estado de limpeza (estofamentos), conservação e fixação do banco do operador.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('767c1a41-4dcf-469e-8645-47d42054c0af', 1, $q$Estofamento rasgado, manchado, sujo, encharcado ou com espuma degradada.$q$),
  ('767c1a41-4dcf-469e-8645-47d42054c0af', 2, $q$Banco solto, bambo, com fixação frouxa ou trilho/regulagem travada ou defeituosa.$q$),
  ('767c1a41-4dcf-469e-8645-47d42054c0af', 3, $q$Suspensão/amortecimento do banco estourado ou sem eficiência.$q$),
  ('767c1a41-4dcf-469e-8645-47d42054c0af', 4, $q$Presença de óleo, graxa ou poeira impregnada no assento/encosto.$q$),
  ('767c1a41-4dcf-469e-8645-47d42054c0af', 5, $q$Falta de estabilidade ou segurança do banco durante a operação.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('21b80a45-6672-495d-a3a1-dc708863ad00', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 25, null, $q$Verificar se os EPIs estão adequados aos riscos, quando em atividade.$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('21b80a45-6672-495d-a3a1-dc708863ad00', 1, $q$Falta de EPI obrigatório para a atividade (protetor auditivo — essencial devido à vibração e ruído do rolo — capacete, óculos de segurança, calçado de segurança, luvas quando aplicável).$q$),
  ('21b80a45-6672-495d-a3a1-dc708863ad00', 2, $q$EPI danificado, rasgado, vencido, sujo/contaminado ou sem CA válido.$q$),
  ('21b80a45-6672-495d-a3a1-dc708863ad00', 3, $q$Uso de EPI incompatível com o risco da tarefa ou do ambiente.$q$),
  ('21b80a45-6672-495d-a3a1-dc708863ad00', 4, $q$Operador ou equipe executando atividade sem utilizar os EPIs exigidos.$q$),
  ('21b80a45-6672-495d-a3a1-dc708863ad00', 5, $q$Falta de ajuste ou conservação adequada dos EPIs disponíveis.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2427f20e-dc99-4d2d-8221-c3e0d73a6511', '191b182c-48fd-4af0-ae0d-1df17186b3bc', 26, null, $q$Estado do Rolo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2427f20e-dc99-4d2d-8221-c3e0d73a6511', 1, $q$Tambor/cilindro de compactação com amassados, mossas profundas, trincas, desgaste irregular ou corrosão severa.$q$),
  ('2427f20e-dc99-4d2d-8221-c3e0d73a6511', 2, $q$Sistema de vibração inoperante, com trancos, ruídos anormais, perda de frequência/amplitude ou vazamento.$q$),
  ('2427f20e-dc99-4d2d-8221-c3e0d73a6511', 3, $q$Coxins/amortecedores de borracha da suspensão do rolo rasgados, ressecados, trincados ou soltos.$q$),
  ('2427f20e-dc99-4d2d-8221-c3e0d73a6511', 4, $q$Raspadores desgastados, desalinhados ou sem contato adequado na superfície do tambor.$q$),
  ('2427f20e-dc99-4d2d-8221-c3e0d73a6511', 5, $q$Falta de verificação das condições gerais do cilindro antes da operação.$q$);

commit;
