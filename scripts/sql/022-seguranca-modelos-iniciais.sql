-- Modelos iniciais do módulo Segurança, a partir do "Formulário CHECK LIST.docx":
-- itens e motivos de não conformidade padronizados de cada checklist. Depois de
-- aplicado, tudo se edita em Segurança → Modelos. Rodar depois do 021.
begin;

-- FOR.CL.GOU.001 — Caminhão Munck (27 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, periodicidade, instrucoes)
values ('a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 'FOR.CL.GOU.001', $q$Caminhão Munck$q$, $q$Veículos$q$, 'diaria', $q$caso algum item seja marcado como Não Conforme (NC), a execução da atividade deve aguardar a avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('195d2623-70c8-402b-a855-09087d22a377', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 1, null, $q$Luz alta/Luz baixa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('195d2623-70c8-402b-a855-09087d22a377', 1, $q$Fiação danificada/rompida$q$),
  ('195d2623-70c8-402b-a855-09087d22a377', 2, $q$Curto-circuito$q$),
  ('195d2623-70c8-402b-a855-09087d22a377', 3, $q$Lâmpada queimada$q$),
  ('195d2623-70c8-402b-a855-09087d22a377', 4, $q$Fusível ou relé com defeito$q$),
  ('195d2623-70c8-402b-a855-09087d22a377', 5, $q$Chave de seta/comando inoperante$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8bf9c91e-a9c4-4c68-a723-68384b4cfa26', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 2, null, $q$Luz de freio/Luz de ré$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8bf9c91e-a9c4-4c68-a723-68384b4cfa26', 1, $q$Lâmpada queimada$q$),
  ('8bf9c91e-a9c4-4c68-a723-68384b4cfa26', 2, $q$Interruptor de freio ou sensor de ré com falha$q$),
  ('8bf9c91e-a9c4-4c68-a723-68384b4cfa26', 3, $q$Mau contato no soquete/conector$q$),
  ('8bf9c91e-a9c4-4c68-a723-68384b4cfa26', 4, $q$Fiação ressecada ou rompida$q$),
  ('8bf9c91e-a9c4-4c68-a723-68384b4cfa26', 5, $q$Lente trincada/infiltração de umidade$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('72a7f384-4680-4198-8700-7919133e43f3', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 3, null, $q$Alarme de ré/Buzina$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('72a7f384-4680-4198-8700-7919133e43f3', 1, $q$Módulo ou sirene do alarme de ré queimada$q$),
  ('72a7f384-4680-4198-8700-7919133e43f3', 2, $q$Buzina sem acionamento ou som abafado$q$),
  ('72a7f384-4680-4198-8700-7919133e43f3', 3, $q$Botão/acionador no volante com defeito$q$),
  ('72a7f384-4680-4198-8700-7919133e43f3', 4, $q$Fiação ou fusível interrompido$q$),
  ('72a7f384-4680-4198-8700-7919133e43f3', 5, $q$Oxidação em terminais/aterramento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2bff078e-8239-4107-b768-0cc142b16adf', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 4, null, $q$Sinaleira dianteira/Traseira/Pisca alerta$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2bff078e-8239-4107-b768-0cc142b16adf', 1, $q$Lâmpada ou LED queimado$q$),
  ('2bff078e-8239-4107-b768-0cc142b16adf', 2, $q$Relé de pisca com defeito$q$),
  ('2bff078e-8239-4107-b768-0cc142b16adf', 3, $q$Botão do pisca-alerta travado/inoperante$q$),
  ('2bff078e-8239-4107-b768-0cc142b16adf', 4, $q$Lente quebrada ou opaca$q$),
  ('2bff078e-8239-4107-b768-0cc142b16adf', 5, $q$Chicote elétrico com mau contato/curto$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ac20e173-c840-44e7-9587-13bb34da0f09', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 5, null, $q$Retrovisor interno e laterais$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ac20e173-c840-44e7-9587-13bb34da0f09', 1, $q$Espelho trincado ou estilhaçado$q$),
  ('ac20e173-c840-44e7-9587-13bb34da0f09', 2, $q$Carcaça quebrada ou solta$q$),
  ('ac20e173-c840-44e7-9587-13bb34da0f09', 3, $q$Perda de regulagem/articulação frouxa$q$),
  ('ac20e173-c840-44e7-9587-13bb34da0f09', 4, $q$Ponto cego agravado por suporte desalinhado$q$),
  ('ac20e173-c840-44e7-9587-13bb34da0f09', 5, $q$Espelho retrovisor interno ausente ou solto$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6f7e8b9c-a80d-476f-a215-a4ceb449fbb3', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 6, null, $q$Parabrisa/Limpador de parabrisa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6f7e8b9c-a80d-476f-a215-a4ceb449fbb3', 1, $q$Palheta ressecada, rasgada ou sem aderência$q$),
  ('6f7e8b9c-a80d-476f-a215-a4ceb449fbb3', 2, $q$Motor do limpador inoperante ou lento$q$),
  ('6f7e8b9c-a80d-476f-a215-a4ceb449fbb3', 3, $q$Braço ou articulação do limpador com folga/solta$q$),
  ('6f7e8b9c-a80d-476f-a215-a4ceb449fbb3', 4, $q$Trinca ou dano no vidro prejudicando a visibilidade$q$),
  ('6f7e8b9c-a80d-476f-a215-a4ceb449fbb3', 5, $q$Reservatório/esguicho de água entupido ou sem fluido$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('acd674a9-e9ee-4757-b3c7-d117b0923e01', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 7, null, $q$Parachoque dianteiro/Traseiro$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('acd674a9-e9ee-4757-b3c7-d117b0923e01', 1, $q$Amassamento ou deformação estrutural$q$),
  ('acd674a9-e9ee-4757-b3c7-d117b0923e01', 2, $q$Trinca ou quebra no material$q$),
  ('acd674a9-e9ee-4757-b3c7-d117b0923e01', 3, $q$Fixação/suporte frouxo ou oxidado$q$),
  ('acd674a9-e9ee-4757-b3c7-d117b0923e01', 4, $q$Quinas cortantes ou saliências perigosas$q$),
  ('acd674a9-e9ee-4757-b3c7-d117b0923e01', 5, $q$Ausência de faixa refletiva/sinalização regulamentar$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c87132b1-ff55-4821-b9ef-f577d6032c7d', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 8, null, $q$Placa dianteira e traseira$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c87132b1-ff55-4821-b9ef-f577d6032c7d', 1, $q$Placa amassada ou ilegível$q$),
  ('c87132b1-ff55-4821-b9ef-f577d6032c7d', 2, $q$Pintura desgastada/descascada$q$),
  ('c87132b1-ff55-4821-b9ef-f577d6032c7d', 3, $q$Fixação frouxa ou lacre/parafuso danificado$q$),
  ('c87132b1-ff55-4821-b9ef-f577d6032c7d', 4, $q$Ausência de iluminação traseira da placa$q$),
  ('c87132b1-ff55-4821-b9ef-f577d6032c7d', 5, $q$Obstrução por barro, carga ou acessório$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('43f04682-a0eb-4527-bdac-df979fcb48ef', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 9, null, $q$Fechadura/Trava de porta$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('43f04682-a0eb-4527-bdac-df979fcb48ef', 1, $q$Fechadura não trava ou não abre adequadamente$q$),
  ('43f04682-a0eb-4527-bdac-df979fcb48ef', 2, $q$Maçaneta interna ou externa quebrada/solta$q$),
  ('43f04682-a0eb-4527-bdac-df979fcb48ef', 3, $q$Borracha de vedação rasgada gerando entrada de água/poeira$q$),
  ('43f04682-a0eb-4527-bdac-df979fcb48ef', 4, $q$Dobradiça com folga ou porta desalinhada$q$),
  ('43f04682-a0eb-4527-bdac-df979fcb48ef', 5, $q$Trava elétrica/manual emperrada$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b4467634-bdf8-428a-a5ff-5afd8de006ea', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 10, null, $q$Freio/Freio de mão$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b4467634-bdf8-428a-a5ff-5afd8de006ea', 1, $q$Perda de pressão pneumática/hidráulica ou vazamento de ar/fluido$q$),
  ('b4467634-bdf8-428a-a5ff-5afd8de006ea', 2, $q$Pastilhas, lonas ou discos desgastados$q$),
  ('b4467634-bdf8-428a-a5ff-5afd8de006ea', 3, $q$Freio de estacionamento (freio de mão) sem retenção ou curso excessivo$q$),
  ('b4467634-bdf8-428a-a5ff-5afd8de006ea', 4, $q$Mangueira ou tubulação de freio ressecada/atritada$q$),
  ('b4467634-bdf8-428a-a5ff-5afd8de006ea', 5, $q$Ruído, trepidação ou puxada do veículo para um lado na frenagem$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c8027656-09fe-4f91-b393-a2fb9dca3ba5', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 11, null, $q$Estado dos pneus e estepe$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c8027656-09fe-4f91-b393-a2fb9dca3ba5', 1, $q$Desgaste acentuado da banda de rodagem (próximo ou abaixo do TWI)$q$),
  ('c8027656-09fe-4f91-b393-a2fb9dca3ba5', 2, $q$Corte lateral, bolha ou perfuração$q$),
  ('c8027656-09fe-4f91-b393-a2fb9dca3ba5', 3, $q$Calibragem incorreta (baixa ou excessiva)$q$),
  ('c8027656-09fe-4f91-b393-a2fb9dca3ba5', 4, $q$Estepe murcho, danificado ou sem condições de uso$q$),
  ('c8027656-09fe-4f91-b393-a2fb9dca3ba5', 5, $q$Ressecamento/fissuras na borracha ou roda/aro amassado$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('73984dea-7ec4-418b-a895-8eeaf40cc6f9', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 12, null, $q$Macaco/Chave de roda/Triângulo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('73984dea-7ec4-418b-a895-8eeaf40cc6f9', 1, $q$Macaco com vazamento de óleo, rosca espanada ou sem capacidade adequada$q$),
  ('73984dea-7ec4-418b-a895-8eeaf40cc6f9', 2, $q$Chave de roda espanada, torta ou incompatível com as porcas$q$),
  ('73984dea-7ec4-418b-a895-8eeaf40cc6f9', 3, $q$Triângulo de sinalização ausente, quebrado ou sem base firme$q$),
  ('73984dea-7ec4-418b-a895-8eeaf40cc6f9', 4, $q$Item faltando no conjunto obrigatório$q$),
  ('73984dea-7ec4-418b-a895-8eeaf40cc6f9', 5, $q$Suporte/acomodação solta gerando risco de projeção na cabine$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8f6ca808-92f4-44c5-86c2-57da008035d3', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 13, null, $q$Cano de escapamento/Silencioso$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8f6ca808-92f4-44c5-86c2-57da008035d3', 1, $q$Furo, trinca ou corrosão com escapamento de gases$q$),
  ('8f6ca808-92f4-44c5-86c2-57da008035d3', 2, $q$Silencioso/abafador danificado ou com ruído excessivo$q$),
  ('8f6ca808-92f4-44c5-86c2-57da008035d3', 3, $q$Abraçadeira ou suporte de fixação solto/quebrado$q$),
  ('8f6ca808-92f4-44c5-86c2-57da008035d3', 4, $q$Descarga direcionada inadequadamente ou próximo a material inflamável$q$),
  ('8f6ca808-92f4-44c5-86c2-57da008035d3', 5, $q$Fuligem excessiva indicando queima irregular$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3cf95cce-01da-4528-b3e8-9205eed84100', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 14, $q$Conjunto Munck, operação e segurança$q$, $q$Coluna/Braço/Torre$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3cf95cce-01da-4528-b3e8-9205eed84100', 1, $q$Trinca, empenamento ou corrosão estrutural$q$),
  ('3cf95cce-01da-4528-b3e8-9205eed84100', 2, $q$Folga excessiva em pinos, buchas ou articulações$q$),
  ('3cf95cce-01da-4528-b3e8-9205eed84100', 3, $q$Desgaste ou falha nos patins/guias da lança telescópica$q$),
  ('3cf95cce-01da-4528-b3e8-9205eed84100', 4, $q$Vazamento de óleo ou oxidação na região da torre/giro$q$),
  ('3cf95cce-01da-4528-b3e8-9205eed84100', 5, $q$Pintura/identificação de capacidade ilegível ou ausente$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('a81b8d8a-b823-4748-8afb-69c997f84612', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 15, $q$Conjunto Munck, operação e segurança$q$, $q$Alavancas/Sistema mecânico de comando$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('a81b8d8a-b823-4748-8afb-69c997f84612', 1, $q$Alavanca emperrada, dura ou com retorno lento$q$),
  ('a81b8d8a-b823-4748-8afb-69c997f84612', 2, $q$Folga excessiva ou pino/trava solta no varão/articulação$q$),
  ('a81b8d8a-b823-4748-8afb-69c997f84612', 3, $q$Vazamento no comando hidráulico/válvulas$q$),
  ('a81b8d8a-b823-4748-8afb-69c997f84612', 4, $q$Etiqueta/adesivo indicativo dos movimentos ilegível ou ausente$q$),
  ('a81b8d8a-b823-4748-8afb-69c997f84612', 5, $q$Retorno automático para neutro falhando$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b9a72f30-0e27-45f2-8b56-94d2cc1ba2a3', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 16, $q$Conjunto Munck, operação e segurança$q$, $q$Patolas/Sapatas/Estropos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b9a72f30-0e27-45f2-8b56-94d2cc1ba2a3', 1, $q$Patola deslizando/retraindo ou cilindro hidráulico com vazamento$q$),
  ('b9a72f30-0e27-45f2-8b56-94d2cc1ba2a3', 2, $q$Pino de travamento da patola ausente, torto ou gasto$q$),
  ('b9a72f30-0e27-45f2-8b56-94d2cc1ba2a3', 3, $q$Sapata/base de apoio trincada, deformada ou sem aderência$q$),
  ('b9a72f30-0e27-45f2-8b56-94d2cc1ba2a3', 4, $q$Estropo/calço de patolamento danificado, subdimensionado ou ausente$q$),
  ('b9a72f30-0e27-45f2-8b56-94d2cc1ba2a3', 5, $q$Trava mecânica/hidráulica de recolhimento com falha$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d10ca342-d1ca-427f-81a0-03b2b7121fb9', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 17, $q$Conjunto Munck, operação e segurança$q$, $q$Gancho/Moitão/Trava$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d10ca342-d1ca-427f-81a0-03b2b7121fb9', 1, $q$Trava de segurança (lingueta) do gancho ausente, empenada ou sem mola$q$),
  ('d10ca342-d1ca-427f-81a0-03b2b7121fb9', 2, $q$Abertura da garganta do gancho acima do limite ou trinca/desgaste$q$),
  ('d10ca342-d1ca-427f-81a0-03b2b7121fb9', 3, $q$Roldana do moitão travada, trincada ou com desgaste excessivo$q$),
  ('d10ca342-d1ca-427f-81a0-03b2b7121fb9', 4, $q$Giro do destorcedor/gancho emperrado$q$),
  ('d10ca342-d1ca-427f-81a0-03b2b7121fb9', 5, $q$Placa de capacidade (CMT/WLL) ilegível ou ausente$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c1a18fee-5594-4414-9d2d-0938bb74ca8d', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 18, $q$Conjunto Munck, operação e segurança$q$, $q$Cintas/Cabos/Cordas/Eslingas/Manilhas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c1a18fee-5594-4414-9d2d-0938bb74ca8d', 1, $q$Cinta com corte, desfiamento, costura rompida ou etiqueta de capacidade ilegível$q$),
  ('c1a18fee-5594-4414-9d2d-0938bb74ca8d', 2, $q$Cabo de aço com pernas rompidas, amassamento (kink), corrosão ou alma exposta$q$),
  ('c1a18fee-5594-4414-9d2d-0938bb74ca8d', 3, $q$Corda de guia/amarração puída, encharcada ou sem resistência adequada$q$),
  ('c1a18fee-5594-4414-9d2d-0938bb74ca8d', 4, $q$Manilha deformada, trincada, com pino sem trava ou sem marcação de carga$q$),
  ('c1a18fee-5594-4414-9d2d-0938bb74ca8d', 5, $q$Uso de acessório sem certificação ou incompatível com a carga$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('79b695a6-1a5f-43c2-a522-05accee14cce', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 19, $q$Conjunto Munck, operação e segurança$q$, $q$Piso operador$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('79b695a6-1a5f-43c2-a522-05accee14cce', 1, $q$Piso escorregadio por óleo, graxa, lama ou água$q$),
  ('79b695a6-1a5f-43c2-a522-05accee14cce', 2, $q$Chapa/grade antiderrapante desgastada, solta ou ausente$q$),
  ('79b695a6-1a5f-43c2-a522-05accee14cce', 3, $q$Guarda-corpo/corrimão ou degrau de acesso danificado/frouxo$q$),
  ('79b695a6-1a5f-43c2-a522-05accee14cce', 4, $q$Trinca ou deformação na plataforma de operação$q$),
  ('79b695a6-1a5f-43c2-a522-05accee14cce', 5, $q$Acúmulo de ferramentas/materiais soltos no piso$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3ae0c30c-a8eb-4543-a8cc-d21386f127a1', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 20, $q$Conjunto Munck, operação e segurança$q$, $q$Cesto/Controle do cesto$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3ae0c30c-a8eb-4543-a8cc-d21386f127a1', 1, $q$Cesto aéreo/de carga com trinca, deformação ou guarda-corpo/porta com falha$q$),
  ('3ae0c30c-a8eb-4543-a8cc-d21386f127a1', 2, $q$Comandos/controles no cesto com mau contato, travamento ou sem resposta$q$),
  ('3ae0c30c-a8eb-4543-a8cc-d21386f127a1', 3, $q$Botão de emergência inoperante ou sem identificação clara$q$),
  ('3ae0c30c-a8eb-4543-a8cc-d21386f127a1', 4, $q$Nivelamento/travamento do cesto irregular ou com vazamento$q$),
  ('3ae0c30c-a8eb-4543-a8cc-d21386f127a1', 5, $q$Ausência de documentação/inspeção aplicável ou capacidade nominal ilegível$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('457ef816-2cc5-4873-96ee-d21d7c242dfc', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 21, $q$Conjunto Munck, operação e segurança$q$, $q$Mangueiras /Conexões$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('457ef816-2cc5-4873-96ee-d21d7c242dfc', 1, $q$Vazamento de óleo hidráulico em mangueira ou conexão$q$),
  ('457ef816-2cc5-4873-96ee-d21d7c242dfc', 2, $q$Mangueira ressecada, rachada, estufada ou com malha de aço exposta$q$),
  ('457ef816-2cc5-4873-96ee-d21d7c242dfc', 3, $q$Atrito/abrasão da mangueira contra partes metálicas por falta de proteção$q$),
  ('457ef816-2cc5-4873-96ee-d21d7c242dfc', 4, $q$Conexão/engate frouxo, espanado ou com anel de vedação danificado$q$),
  ('457ef816-2cc5-4873-96ee-d21d7c242dfc', 5, $q$Roteamento incorreto com dobra fechada (estrangulamento)$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c1207b7b-1aad-49b9-b83c-b223239b917d', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 22, $q$Conjunto Munck, operação e segurança$q$, $q$Ar condicionado$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c1207b7b-1aad-49b9-b83c-b223239b917d', 1, $q$Não refrigera ou ventilação fraca/inoperante$q$),
  ('c1207b7b-1aad-49b9-b83c-b223239b917d', 2, $q$Vazamento de gás ou água na cabine$q$),
  ('c1207b7b-1aad-49b9-b83c-b223239b917d', 3, $q$Ruído anormal ou vibração no compressor/ventilador$q$),
  ('c1207b7b-1aad-49b9-b83c-b223239b917d', 4, $q$Filtro/saída de ar obstruída ou com odor forte$q$),
  ('c1207b7b-1aad-49b9-b83c-b223239b917d', 5, $q$Comando/chave seletora com defeito$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b4092354-07d6-4e1f-9e19-425aa653e3ff', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 23, $q$Conjunto Munck, operação e segurança$q$, $q$Cinto de segurança$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b4092354-07d6-4e1f-9e19-425aa653e3ff', 1, $q$Cinta desfiada, cortada, queimada ou manchada por óleo/produtos químicos$q$),
  ('b4092354-07d6-4e1f-9e19-425aa653e3ff', 2, $q$Fivela/engate travando mal, soltando ou com oxidação$q$),
  ('b4092354-07d6-4e1f-9e19-425aa653e3ff', 3, $q$Retrator sem recolhimento ou travamento inadequado$q$),
  ('b4092354-07d6-4e1f-9e19-425aa653e3ff', 4, $q$Ponto de ancoragem frouxo, corroído ou danificado$q$),
  ('b4092354-07d6-4e1f-9e19-425aa653e3ff', 5, $q$Etiqueta de identificação/conformidade ilegível ou ausente$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('479c33cd-1aeb-4fc4-8de2-bd4a9d617084', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 24, $q$Conjunto Munck, operação e segurança$q$, $q$Identificação/Adesivo da Gouveia$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('479c33cd-1aeb-4fc4-8de2-bd4a9d617084', 1, $q$Adesivo/identificação da Gouveia descolado, rasgado ou ausente$q$),
  ('479c33cd-1aeb-4fc4-8de2-bd4a9d617084', 2, $q$Desbotamento ou sujeira impedindo a leitura$q$),
  ('479c33cd-1aeb-4fc4-8de2-bd4a9d617084', 3, $q$Numeração/identificação do equipamento divergente ou apagada$q$),
  ('479c33cd-1aeb-4fc4-8de2-bd4a9d617084', 4, $q$Adesivo aplicado sobre superfície danificada/solta$q$),
  ('479c33cd-1aeb-4fc4-8de2-bd4a9d617084', 5, $q$Sinalização institucional incompleta em relação ao padrão da empresa$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6702e9de-cf5b-4a61-ae89-8de0a63dd5cc', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 25, $q$Conjunto Munck, operação e segurança$q$, $q$Extintor$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6702e9de-cf5b-4a61-ae89-8de0a63dd5cc', 1, $q$Manômetro fora da faixa verde (despressurizado)$q$),
  ('6702e9de-cf5b-4a61-ae89-8de0a63dd5cc', 2, $q$Lacre violado ou pino de segurança ausente/danificado$q$),
  ('6702e9de-cf5b-4a61-ae89-8de0a63dd5cc', 3, $q$Validade da carga ou teste hidrostático vencido$q$),
  ('6702e9de-cf5b-4a61-ae89-8de0a63dd5cc', 4, $q$Mangueira/difusor ressecado, trincado ou obstruído$q$),
  ('6702e9de-cf5b-4a61-ae89-8de0a63dd5cc', 5, $q$Suporte solto, mal posicionado ou extintor de tipo inadequado para o risco$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('990d48bd-f84c-451d-90ce-5d2ad3979986', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 26, $q$Conjunto Munck, operação e segurança$q$, $q$Tacógrafo$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('990d48bd-f84c-451d-90ce-5d2ad3979986', 1, $q$Disco-diagrama ou bobina ausente, rasgada ou preenchida incorretamente$q$),
  ('990d48bd-f84c-451d-90ce-5d2ad3979986', 2, $q$Ponteiro/registro sem traçado ou falha no mecanismo de gravação$q$),
  ('990d48bd-f84c-451d-90ce-5d2ad3979986', 3, $q$Lacre rompido ou violado$q$),
  ('990d48bd-f84c-451d-90ce-5d2ad3979986', 4, $q$Data/hora desajustada ou erro de aferição/calibração$q$),
  ('990d48bd-f84c-451d-90ce-5d2ad3979986', 5, $q$Visor/painel do tacógrafo apagado ou com falha elétrica$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('74e7de62-9ed4-4fb2-b67b-3a344235750e', 'a1ef6583-8b85-42d3-800d-c6e94f84fd1f', 27, $q$Conjunto Munck, operação e segurança$q$, $q$Cones/Fitas/Sinalização$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('74e7de62-9ed4-4fb2-b67b-3a344235750e', 1, $q$Quantidade insuficiente para isolar a área de operação/patolamento$q$),
  ('74e7de62-9ed4-4fb2-b67b-3a344235750e', 2, $q$Cones quebrados, sem faixa refletiva ou muito desbotados$q$),
  ('74e7de62-9ed4-4fb2-b67b-3a344235750e', 3, $q$Fita zebrada/demarcadora rasgada, acabando ou sem suporte de fixação$q$),
  ('74e7de62-9ed4-4fb2-b67b-3a344235750e', 4, $q$Placas de advertência ("Perigo / Cargas suspensas / Operação de guindaste") ausentes ou ilegíveis$q$),
  ('74e7de62-9ed4-4fb2-b67b-3a344235750e', 5, $q$Sinalização armazenada de forma solta ou danificada no veículo$q$);

-- FOR.CL.GOU.004 — Cinto de segurança e talabarte (21 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, periodicidade, instrucoes)
values ('fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 'FOR.CL.GOU.004', $q$Cinto de segurança e talabarte$q$, $q$EPI e trabalho em altura$q$, 'diaria', $q$caso qualquer item seja marcado como Não Conforme (NC), a atividade não deve ser executada até a avaliação do setor de Saúde e Segurança do Trabalho da obra, e itens não inspecionados devem ter o motivo registrado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b2d6eee6-a56d-41fa-8070-b4317ed2deb9', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 1, $q$Cinto de Segurança$q$, $q$Há cortes, furos, desfiamento ou rupturas nas fitas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b2d6eee6-a56d-41fa-8070-b4317ed2deb9', 1, $q$Corte superficial ou profundo causado por aresta cortante$q$),
  ('b2d6eee6-a56d-41fa-8070-b4317ed2deb9', 2, $q$Furo por perfuração mecânica ou fagulha$q$),
  ('b2d6eee6-a56d-41fa-8070-b4317ed2deb9', 3, $q$Desfiamento nas bordas por atrito contínuo$q$),
  ('b2d6eee6-a56d-41fa-8070-b4317ed2deb9', 4, $q$Ruptura parcial de fibras internas/externas da fita$q$),
  ('b2d6eee6-a56d-41fa-8070-b4317ed2deb9', 5, $q$Esgarçamento por tração excessiva ou impacto anterior$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('585ad384-11be-46bc-a984-6ab6dcab4528', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 2, $q$Cinto de Segurança$q$, $q$Partes queimadas nas fitas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('585ad384-11be-46bc-a984-6ab6dcab4528', 1, $q$Marca de respingo de solda ou esmerilhadeira$q$),
  ('585ad384-11be-46bc-a984-6ab6dcab4528', 2, $q$Derretimento superficial das fibras sintéticas por calor$q$),
  ('585ad384-11be-46bc-a984-6ab6dcab4528', 3, $q$Endurecimento/rigidez localizada por exposição térmica$q$),
  ('585ad384-11be-46bc-a984-6ab6dcab4528', 4, $q$Chamuscamento por contato com superfície quente$q$),
  ('585ad384-11be-46bc-a984-6ab6dcab4528', 5, $q$Alteração de cor e textura indicativa de superaquecimento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cce2c94b-704e-46a7-b251-97e740d27fb2', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 3, $q$Cinto de Segurança$q$, $q$Há suspeita de contaminação por produtos químicos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cce2c94b-704e-46a7-b251-97e740d27fb2', 1, $q$Manchas de solvente, tinta, verniz ou desmoldante$q$),
  ('cce2c94b-704e-46a7-b251-97e740d27fb2', 2, $q$Impregnação por óleo hidráulico, graxa ou combustível$q$),
  ('cce2c94b-704e-46a7-b251-97e740d27fb2', 3, $q$Contato com ácidos, álcalis ou produtos de limpeza agressivos$q$),
  ('cce2c94b-704e-46a7-b251-97e740d27fb2', 4, $q$Rigidez, esfarelamento ou perda de elasticidade da fibra por agente químico$q$),
  ('cce2c94b-704e-46a7-b251-97e740d27fb2', 5, $q$Odor químico forte persistente no tecido$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('164cf26f-ad75-44b4-976e-34d44c68cb11', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 4, $q$Cinto de Segurança$q$, $q$Há ressecamento nos componentes de plástico$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('164cf26f-ad75-44b4-976e-34d44c68cb11', 1, $q$Passadores de fita rachados ou quebradiços$q$),
  ('164cf26f-ad75-44b4-976e-34d44c68cb11', 2, $q$Protetores plásticos de costura trincados$q$),
  ('164cf26f-ad75-44b4-976e-34d44c68cb11', 3, $q$Desbotamento severo e rigidez por exposição solar (UV)$q$),
  ('164cf26f-ad75-44b4-976e-34d44c68cb11', 4, $q$Deformação ou quebra de guias/reguladores plásticos$q$),
  ('164cf26f-ad75-44b4-976e-34d44c68cb11', 5, $q$Perda de flexibilidade gerando lascas ou pontas cortantes$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('34155144-73da-4d3a-9a6a-8027413728a0', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 5, $q$Cinto de Segurança$q$, $q$Os pontos de costura apresentam descostura$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('34155144-73da-4d3a-9a6a-8027413728a0', 1, $q$Fios da costura de segurança rompidos ou soltos$q$),
  ('34155144-73da-4d3a-9a6a-8027413728a0', 2, $q$Desfiamento localizado nos pontos de travamento (mosca/travete)$q$),
  ('34155144-73da-4d3a-9a6a-8027413728a0', 3, $q$Costura puída por abrasão constante$q$),
  ('34155144-73da-4d3a-9a6a-8027413728a0', 4, $q$Abertura ou folga entre as camadas de fita costuradas$q$),
  ('34155144-73da-4d3a-9a6a-8027413728a0', 5, $q$Alteração na cor/integridade da linha de contraste da costura$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('8bd6091d-1534-40f8-9aa2-54e1bba084f8', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 6, $q$Cinto de Segurança$q$, $q$Os componentes metálicos apresentam oxidação$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('8bd6091d-1534-40f8-9aa2-54e1bba084f8', 1, $q$Pontos superficiais de ferrugem em argolas D ou fivelas$q$),
  ('8bd6091d-1534-40f8-9aa2-54e1bba084f8', 2, $q$Oxidação avançada comprometendo a espessura do metal$q$),
  ('8bd6091d-1534-40f8-9aa2-54e1bba084f8', 3, $q$Acúmulo de ferrugem nas articulações/molas dos engates$q$),
  ('8bd6091d-1534-40f8-9aa2-54e1bba084f8', 4, $q$Perda do tratamento anticorrosivo (galvanização/zincagem)$q$),
  ('8bd6091d-1534-40f8-9aa2-54e1bba084f8', 5, $q$Transferência de ferrugem para as fitas têxteis adjacentes$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3ad2368d-2169-42fd-a75f-482f16e9dde9', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 7, $q$Cinto de Segurança$q$, $q$Os componentes metálicos apresentam amassamento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3ad2368d-2169-42fd-a75f-482f16e9dde9', 1, $q$Argola dorsal ou lateral ovalizada/deformada por impacto$q$),
  ('3ad2368d-2169-42fd-a75f-482f16e9dde9', 2, $q$Fivela de ajuste empenada impedindo o deslizamento da fita$q$),
  ('3ad2368d-2169-42fd-a75f-482f16e9dde9', 3, $q$Amassamento por queda do equipamento em superfície rígida$q$),
  ('3ad2368d-2169-42fd-a75f-482f16e9dde9', 4, $q$Deformação causada por esmagamento ou armazenamento inadequado$q$),
  ('3ad2368d-2169-42fd-a75f-482f16e9dde9', 5, $q$Alteração geométrica na estrutura do conector/engate$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1f9d16fb-0056-483e-b228-7aaf48fb5270', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 8, $q$Cinto de Segurança$q$, $q$Os componentes metálicos estão danificados$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1f9d16fb-0056-483e-b228-7aaf48fb5270', 1, $q$Trinca, fissura ou rachadura visível no corpo metálico$q$),
  ('1f9d16fb-0056-483e-b228-7aaf48fb5270', 2, $q$Rebarbas, ranhuras profundas ou quinas vivas que cortam a fita$q$),
  ('1f9d16fb-0056-483e-b228-7aaf48fb5270', 3, $q$Desgaste acentuado por atrito metal-metal na área de contato$q$),
  ('1f9d16fb-0056-483e-b228-7aaf48fb5270', 4, $q$Pino ou rebite de fixação solto, torto ou ausente$q$),
  ('1f9d16fb-0056-483e-b228-7aaf48fb5270', 5, $q$Falha estrutural que comprometa a resistência nominal da peça$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bc1bd104-5526-4325-9732-21473110ce6a', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 9, $q$Cinto de Segurança$q$, $q$Corrosão excessiva no metal$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bc1bd104-5526-4325-9732-21473110ce6a', 1, $q$Corrosão alveolar (pitting/furinhos profundos) na superfície metálica$q$),
  ('bc1bd104-5526-4325-9732-21473110ce6a', 2, $q$Descamação de camadas de óxido/ferrugem no componente$q$),
  ('bc1bd104-5526-4325-9732-21473110ce6a', 3, $q$Redução visível da seção transversal da argola ou fivela$q$),
  ('bc1bd104-5526-4325-9732-21473110ce6a', 4, $q$Travamento completo de partes móveis por corrosão severa$q$),
  ('bc1bd104-5526-4325-9732-21473110ce6a', 5, $q$Fragilização do metal causada por exposição prolongada a maresia/ambiente agressivo$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('4b4ee926-2e57-486b-840e-5bc5a2137054', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 10, $q$Cinto de Segurança$q$, $q$Fechos e as travas funcionam suavemente$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('4b4ee926-2e57-486b-840e-5bc5a2137054', 1, $q$Fivela de engate rápido emperrando ou exigindo força excessiva$q$),
  ('4b4ee926-2e57-486b-840e-5bc5a2137054', 2, $q$Trava de segurança não retorna automaticamente à posição fechada$q$),
  ('4b4ee926-2e57-486b-840e-5bc5a2137054', 3, $q$Acúmulo de sujeira, cimento ou graxa bloqueando o mecanismo interno$q$),
  ('4b4ee926-2e57-486b-840e-5bc5a2137054', 4, $q$Mola interna da trava fraca, quebrada ou sem pressão$q$),
  ('4b4ee926-2e57-486b-840e-5bc5a2137054', 5, $q$Engate fechando parcialmente sem travamento completo (falso travamento)$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bdfac7c4-351e-4b43-9512-3cea5da36ddc', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 11, $q$Cinto de Segurança$q$, $q$Marcações presentes e totalmente legíveis nos metais$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bdfac7c4-351e-4b43-9512-3cea5da36ddc', 1, $q$Gravação da carga de ruptura (kN) apagada por desgaste$q$),
  ('bdfac7c4-351e-4b43-9512-3cea5da36ddc', 2, $q$Marcação da norma técnica (ex.: NBR 15836) ilegível$q$),
  ('bdfac7c4-351e-4b43-9512-3cea5da36ddc', 3, $q$Identificação do fabricante ou lote raspada/corroída$q$),
  ('bdfac7c4-351e-4b43-9512-3cea5da36ddc', 4, $q$Gravação coberta por tinta, massa ou incrustação de obra$q$),
  ('bdfac7c4-351e-4b43-9512-3cea5da36ddc', 5, $q$Ausência de marcação obrigatória de rastreabilidade na ferragem$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('397084ce-91ce-430e-a242-83a342315416', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 12, $q$Talabarte e Absorvedor de Energia$q$, $q$Ferragens do talabarte danificadas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('397084ce-91ce-430e-a242-83a342315416', 1, $q$Corpo do mosquetão/conector trincado, torto ou amassado$q$),
  ('397084ce-91ce-430e-a242-83a342315416', 2, $q$Corrosão ou oxidação severa na estrutura metálica$q$),
  ('397084ce-91ce-430e-a242-83a342315416', 3, $q$Desgaste profundo no olhal ou na área de apoio do gancho$q$),
  ('397084ce-91ce-430e-a242-83a342315416', 4, $q$Pino de articulação folgado, empenado ou desgastado$q$),
  ('397084ce-91ce-430e-a242-83a342315416', 5, $q$Presença de rebarbas ou danos causados por impacto contra estruturas$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('28f18a19-6c92-4fd5-b4d4-65a5b1763717', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 13, $q$Talabarte e Absorvedor de Energia$q$, $q$Ganchos de Conexão abre e fecha suavemente$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('28f18a19-6c92-4fd5-b4d4-65a5b1763717', 1, $q$Gatilho ou trava dupla emperrada por sujeira, areia ou cimento$q$),
  ('28f18a19-6c92-4fd5-b4d4-65a5b1763717', 2, $q$Mola de retorno sem força deixando o gatilho entreaberto$q$),
  ('28f18a19-6c92-4fd5-b4d4-65a5b1763717', 3, $q$Desalinhamento entre o gatilho e a ponta do gancho impedindo o fechamento total$q$),
  ('28f18a19-6c92-4fd5-b4d4-65a5b1763717', 4, $q$Trava de segurança travada na posição aberta$q$),
  ('28f18a19-6c92-4fd5-b4d4-65a5b1763717', 5, $q$Necessidade de esforço anormal ou ruído metálico de atrito ao acionar$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5af81fed-4444-473e-aaf4-2b38c16ea7a3', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 14, $q$Talabarte e Absorvedor de Energia$q$, $q$Tecido e costura sem cortes, furos, desfiamentos, puxadas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5af81fed-4444-473e-aaf4-2b38c16ea7a3', 1, $q$Fios puxados ou esgarçados na fita tubular/elástica do talabarte$q$),
  ('5af81fed-4444-473e-aaf4-2b38c16ea7a3', 2, $q$Corte lateral causado por contato com quina viva sem proteção$q$),
  ('5af81fed-4444-473e-aaf4-2b38c16ea7a3', 3, $q$Furo por fagulha de solda/corte térmico$q$),
  ('5af81fed-4444-473e-aaf4-2b38c16ea7a3', 4, $q$Costura estrutural do olhal rompida ou desfiando$q$),
  ('5af81fed-4444-473e-aaf4-2b38c16ea7a3', 5, $q$Perda da elasticidade interna (no caso de talabarte elástico) com tecido frouxo$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('cb858040-dce5-4ba6-93c8-d8380d71a63c', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 15, $q$Talabarte e Absorvedor de Energia$q$, $q$Tecido isento de sujeira e nós$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('cb858040-dce5-4ba6-93c8-d8380d71a63c', 1, $q$Nó dado no talabarte para encurtar o comprimento (reduzindo a resistência)$q$),
  ('cb858040-dce5-4ba6-93c8-d8380d71a63c', 2, $q$Impregnação pesada de argamassa, cimento seco ou lama endurecida$q$),
  ('cb858040-dce5-4ba6-93c8-d8380d71a63c', 3, $q$Acúmulo de graxa, óleo ou resíduo betuminoso nas fibras$q$),
  ('cb858040-dce5-4ba6-93c8-d8380d71a63c', 4, $q$Torção permanente da fita dificultando a inspeção visual$q$),
  ('cb858040-dce5-4ba6-93c8-d8380d71a63c', 5, $q$Sujeira incrustada causando abrasão interna entre as fibras$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d51044a5-9bd5-4ba2-85e1-f2b73d2d911d', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 16, $q$Talabarte e Absorvedor de Energia$q$, $q$Existência de danos por produtos químicos ou calor$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d51044a5-9bd5-4ba2-85e1-f2b73d2d911d', 1, $q$Manchas de descoloração causadas por solventes, ácidos ou produtos químicos$q$),
  ('d51044a5-9bd5-4ba2-85e1-f2b73d2d911d', 2, $q$Derretimento ou vitrificação superficial das fibras por calor intenso$q$),
  ('d51044a5-9bd5-4ba2-85e1-f2b73d2d911d', 3, $q$Textura rígida e quebradiça indicativa de ataque químico ou térmico$q$),
  ('d51044a5-9bd5-4ba2-85e1-f2b73d2d911d', 4, $q$Queimadura localizada por contato com escapamento, lâmpada quente ou solda$q$),
  ('d51044a5-9bd5-4ba2-85e1-f2b73d2d911d', 5, $q$Desprendimento ou deterioração da capa protetora por reação química$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('98d6ba4b-b459-4f54-9034-c58d50556a59', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 17, $q$Talabarte e Absorvedor de Energia$q$, $q$Danos por raios ultravioletas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('98d6ba4b-b459-4f54-9034-c58d50556a59', 1, $q$Desbotamento acentuado da cor original das fitas/cordas$q$),
  ('98d6ba4b-b459-4f54-9034-c58d50556a59', 2, $q$Aspecto esbranquiçado, opaco e ressecado na superfície do tecido$q$),
  ('98d6ba4b-b459-4f54-9034-c58d50556a59', 3, $q$Soltura de microfibras ("pelugem" quebradiça) ao passar a mão$q$),
  ('98d6ba4b-b459-4f54-9034-c58d50556a59', 4, $q$Perda de flexibilidade da fita devido à exposição solar prolongada$q$),
  ('98d6ba4b-b459-4f54-9034-c58d50556a59', 5, $q$Degradação simultânea das etiquetas e das costuras expostas ao sol$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d0f66226-80df-4c35-9320-7e5bd15366de', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 18, $q$Talabarte e Absorvedor de Energia$q$, $q$Alargamento do Absorvedor de Energia$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d0f66226-80df-4c35-9320-7e5bd15366de', 1, $q$Alongamento visível indicando que o absorvedor já sofreu impacto/queda$q$),
  ('d0f66226-80df-4c35-9320-7e5bd15366de', 2, $q$Rompimento parcial das fitas internas de rasgamento controlado$q$),
  ('d0f66226-80df-4c35-9320-7e5bd15366de', 3, $q$Deformação permanente ou estufamento irregular do pacote do absorvedor$q$),
  ('d0f66226-80df-4c35-9320-7e5bd15366de', 4, $q$Indicador visual de queda acionado/exposto$q$),
  ('d0f66226-80df-4c35-9320-7e5bd15366de', 5, $q$Costura de retenção do absorvedor rompida ou cedendo$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d910b01f-ed23-4802-a72b-7a2eb0b26202', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 19, $q$Talabarte e Absorvedor de Energia$q$, $q$Cobertura do absorvedor de energia está presa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d910b01f-ed23-4802-a72b-7a2eb0b26202', 1, $q$Capa protetora termoencolhível ou de tecido rasgada/aberta$q$),
  ('d910b01f-ed23-4802-a72b-7a2eb0b26202', 2, $q$Velcro ou zíper de fechamento da capa solto ou danificado$q$),
  ('d910b01f-ed23-4802-a72b-7a2eb0b26202', 3, $q$Absorvedor interno exposto à umidade, poeira e raios UV$q$),
  ('d910b01f-ed23-4802-a72b-7a2eb0b26202', 4, $q$Extremidade da cobertura descolada ou deslizando fora de posição$q$),
  ('d910b01f-ed23-4802-a72b-7a2eb0b26202', 5, $q$Ausência total da capa de proteção do absorvedor$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ae21c9a2-0527-4cdd-9d9a-1d615947f039', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 20, $q$Talabarte e Absorvedor de Energia$q$, $q$Cordas sintéticas em bom estado$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ae21c9a2-0527-4cdd-9d9a-1d615947f039', 1, $q$Capa externa (bainha) da corda rompida expondo a alma interna$q$),
  ('ae21c9a2-0527-4cdd-9d9a-1d615947f039', 2, $q$Pontos de abrasão intensa, pelugem excessiva ou afinamento do diâmetro$q$),
  ('ae21c9a2-0527-4cdd-9d9a-1d615947f039', 3, $q$Nós, dobras rígidas ou esmagamento localizado na corda$q$),
  ('ae21c9a2-0527-4cdd-9d9a-1d615947f039', 4, $q$Rigidez anormal ou derretimento por atrito/calor$q$),
  ('ae21c9a2-0527-4cdd-9d9a-1d615947f039', 5, $q$Emenda ou costura terminal (olhal) desfazendo ou com protetor danificado$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('755a079a-4a06-4e9d-9ca5-c111c375e622', 'fbbc76f6-dcd6-457a-a6f2-eaa330483d80', 21, $q$Talabarte e Absorvedor de Energia$q$, $q$Etiquetas presentes e legíveis$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('755a079a-4a06-4e9d-9ca5-c111c375e622', 1, $q$Etiqueta do fabricante ausente ou arrancada$q$),
  ('755a079a-4a06-4e9d-9ca5-c111c375e622', 2, $q$Número do C.A. (Certificado de Aprovação) apagado ou ilegível$q$),
  ('755a079a-4a06-4e9d-9ca5-c111c375e622', 3, $q$Data de fabricação e número de lote/série indisponíveis para rastreabilidade$q$),
  ('755a079a-4a06-4e9d-9ca5-c111c375e622', 4, $q$Informações de carga máxima, comprimento e restrições de uso desbotadas$q$),
  ('755a079a-4a06-4e9d-9ca5-c111c375e622', 5, $q$Etiqueta solta ou danificada impossibilitando validar a vida útil do EPI$q$);

-- FOR.CL.GOU.013 — Retroescavadeira (27 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, periodicidade, instrucoes)
values ('ef681543-6722-41d6-92ef-87b2b0e43009', 'FOR.CL.GOU.013', $q$Retroescavadeira$q$, $q$Máquinas$q$, 'diaria', $q$caso algum item seja marcado como Não Conforme (NC), a execução da atividade não deve avançar até à avaliação do setor de Saúde e Segurança do Trabalho da obra, e qualquer item não inspecionado deve ter o motivo registado nas observações.$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0c4352be-8af7-4b17-8130-d226dfddac3d', 'ef681543-6722-41d6-92ef-87b2b0e43009', 1, $q$Cabine, comandos e segurança$q$, $q$Estado de conservação e cabine$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0c4352be-8af7-4b17-8130-d226dfddac3d', 1, $q$Sujidade excessiva, óleo ou detritos no piso/comandos$q$),
  ('0c4352be-8af7-4b17-8130-d226dfddac3d', 2, $q$Degraus, corrimãos ou piso antiderrapante danificados/escorregadios$q$),
  ('0c4352be-8af7-4b17-8130-d226dfddac3d', 3, $q$Trinca ou deformação estrutural na cabine$q$),
  ('0c4352be-8af7-4b17-8130-d226dfddac3d', 4, $q$Vedação comprometida com entrada de poeira, chuva ou ruído$q$),
  ('0c4352be-8af7-4b17-8130-d226dfddac3d', 5, $q$Objetos soltos ou falta de limpeza/organização interna$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e49d5656-c45b-4850-990c-34b81f47d74b', 'ef681543-6722-41d6-92ef-87b2b0e43009', 2, $q$Cabine, comandos e segurança$q$, $q$Alavanca e pedais de comando$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e49d5656-c45b-4850-990c-34b81f47d74b', 1, $q$Folga excessiva ou comando emperrado/duro$q$),
  ('e49d5656-c45b-4850-990c-34b81f47d74b', 2, $q$Retorno ao ponto neutro lento ou falhando$q$),
  ('e49d5656-c45b-4850-990c-34b81f47d74b', 3, $q$Desgaste ou falha na borracha antiderrapante dos pedais$q$),
  ('e49d5656-c45b-4850-990c-34b81f47d74b', 4, $q$Fuga de óleo ou falha no acionamento hidráulico/mecânico$q$),
  ('e49d5656-c45b-4850-990c-34b81f47d74b', 5, $q$Identificação/símbolos dos comandos apagados ou ilegíveis$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('666668b1-8449-4963-9d19-97e731d2000a', 'ef681543-6722-41d6-92ef-87b2b0e43009', 3, $q$Cabine, comandos e segurança$q$, $q$Buzina$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('666668b1-8449-4963-9d19-97e731d2000a', 1, $q$Som inexistente, fraco ou distorcido$q$),
  ('666668b1-8449-4963-9d19-97e731d2000a', 2, $q$Botão de acionamento com mau contato ou travado$q$),
  ('666668b1-8449-4963-9d19-97e731d2000a', 3, $q$Fusível queimado ou relé com defeito$q$),
  ('666668b1-8449-4963-9d19-97e731d2000a', 4, $q$Fiação interrompida, ressecada ou em curto$q$),
  ('666668b1-8449-4963-9d19-97e731d2000a', 5, $q$Oxidação nos terminais ou falha de aterramento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d3380f6d-e771-467a-be3f-6554fa9fbb49', 'ef681543-6722-41d6-92ef-87b2b0e43009', 4, $q$Cabine, comandos e segurança$q$, $q$Cinto de segurança e assento$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d3380f6d-e771-467a-be3f-6554fa9fbb49', 1, $q$Fita do cinto cortada, desfiada, queimada ou suja de óleo$q$),
  ('d3380f6d-e771-467a-be3f-6554fa9fbb49', 2, $q$Fivela/fecho travando mal ou sem retorno adequado$q$),
  ('d3380f6d-e771-467a-be3f-6554fa9fbb49', 3, $q$Fixação/ancoragem do cinto frouxa ou corroída$q$),
  ('d3380f6d-e771-467a-be3f-6554fa9fbb49', 4, $q$Assento com rasgo, amortecimento vencido ou regulagem avariada$q$),
  ('d3380f6d-e771-467a-be3f-6554fa9fbb49', 5, $q$Trilho/trava do assento com folga excessiva ou sem retenção$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d916872f-70b6-49d5-8cad-476cb938d058', 'ef681543-6722-41d6-92ef-87b2b0e43009', 5, $q$Cabine, comandos e segurança$q$, $q$Embreagem$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d916872f-70b6-49d5-8cad-476cb938d058', 1, $q$Pedal pesado, com curso irregular ou sem pressão$q$),
  ('d916872f-70b6-49d5-8cad-476cb938d058', 2, $q$Patinação da embreagem com perda de força de tração$q$),
  ('d916872f-70b6-49d5-8cad-476cb938d058', 3, $q$Trepidação, ruído metálico ou estalo ao acionar$q$),
  ('d916872f-70b6-49d5-8cad-476cb938d058', 4, $q$Dificuldade ou impedimento para engatar as marchas$q$),
  ('d916872f-70b6-49d5-8cad-476cb938d058', 5, $q$Fuga de fluido ou falha no atuador/cabo de acionamento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bce6d37d-8053-4a82-ad10-9ba39fa14c95', 'ef681543-6722-41d6-92ef-87b2b0e43009', 6, $q$Cabine, comandos e segurança$q$, $q$Extintor de incêndio$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bce6d37d-8053-4a82-ad10-9ba39fa14c95', 1, $q$Manómetro fora da faixa verde (sem pressão ou sobrepressurizado)$q$),
  ('bce6d37d-8053-4a82-ad10-9ba39fa14c95', 2, $q$Lacre rompido ou pino de segurança ausente/danificado$q$),
  ('bce6d37d-8053-4a82-ad10-9ba39fa14c95', 3, $q$Prazo de validade da carga ou teste hidrostático vencido$q$),
  ('bce6d37d-8053-4a82-ad10-9ba39fa14c95', 4, $q$Mangueira ou difusor ressecado, rachado ou obstruído$q$),
  ('bce6d37d-8053-4a82-ad10-9ba39fa14c95', 5, $q$Suporte solto, mal fixado ou extintor inadequado ao tipo de risco$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b3b4231c-74e8-4ded-8a83-016bef7d4a41', 'ef681543-6722-41d6-92ef-87b2b0e43009', 7, $q$Cabine, comandos e segurança$q$, $q$Freio de mão$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b3b4231c-74e8-4ded-8a83-016bef7d4a41', 1, $q$Ausência de retenção do equipamento em rampa$q$),
  ('b3b4231c-74e8-4ded-8a83-016bef7d4a41', 2, $q$Curso excessivo ou alavanca/botão travado$q$),
  ('b3b4231c-74e8-4ded-8a83-016bef7d4a41', 3, $q$Cabo, tirante ou atuador com folga, desgaste ou fuga$q$),
  ('b3b4231c-74e8-4ded-8a83-016bef7d4a41', 4, $q$Luz indicadora no painel falhando ou sem acionamento$q$),
  ('b3b4231c-74e8-4ded-8a83-016bef7d4a41', 5, $q$Ajuste desregulado exigindo esforço anormal$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7be16e13-3632-463b-a660-e6cd5d3f24b1', 'ef681543-6722-41d6-92ef-87b2b0e43009', 8, $q$Cabine, comandos e segurança$q$, $q$Instrumentos do painel$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7be16e13-3632-463b-a660-e6cd5d3f24b1', 1, $q$Mostrador ou indicador inoperante/apagado$q$),
  ('7be16e13-3632-463b-a660-e6cd5d3f24b1', 2, $q$Leitura incorreta de temperatura, pressão, combustível ou horímetro$q$),
  ('7be16e13-3632-463b-a660-e6cd5d3f24b1', 3, $q$Luz de advertência acesa ou sem teste inicial ao ligar a ignição$q$),
  ('7be16e13-3632-463b-a660-e6cd5d3f24b1', 4, $q$Retroiluminação com falha dificultando a leitura noturna$q$),
  ('7be16e13-3632-463b-a660-e6cd5d3f24b1', 5, $q$Vidro/lente do painel trincado, embaçado ou solto$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('106724c4-c933-4e48-ad54-5847224a40af', 'ef681543-6722-41d6-92ef-87b2b0e43009', 9, $q$Cabine, comandos e segurança$q$, $q$Para-brisas e janelas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('106724c4-c933-4e48-ad54-5847224a40af', 1, $q$Trinca, lasca ou fissura prejudicando o campo de visão$q$),
  ('106724c4-c933-4e48-ad54-5847224a40af', 2, $q$Vidro riscado, embaçado ou com película/adesivo obstrutivo$q$),
  ('106724c4-c933-4e48-ad54-5847224a40af', 3, $q$Janela lateral/traseira emperrada ou sem trava de abertura$q$),
  ('106724c4-c933-4e48-ad54-5847224a40af', 4, $q$Borracha de vedação ressecada, solta ou com infiltração$q$),
  ('106724c4-c933-4e48-ad54-5847224a40af', 5, $q$Vidro ausente ou quebrado$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c10f5ea4-751e-4779-ac45-d79af250e804', 'ef681543-6722-41d6-92ef-87b2b0e43009', 10, $q$Cabine, comandos e segurança$q$, $q$Limpador e esguicho do para-brisa$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c10f5ea4-751e-4779-ac45-d79af250e804', 1, $q$Palheta ressecada, rasgada ou sem contacto uniforme no vidro$q$),
  ('c10f5ea4-751e-4779-ac45-d79af250e804', 2, $q$Motor do limpador inoperante, lento ou com ruído anormal$q$),
  ('c10f5ea4-751e-4779-ac45-d79af250e804', 3, $q$Braço/articulação com folga ou solto$q$),
  ('c10f5ea4-751e-4779-ac45-d79af250e804', 4, $q$Esguicho entupido ou desregulado fora do vidro$q$),
  ('c10f5ea4-751e-4779-ac45-d79af250e804', 5, $q$Reservatório vazio, trincado ou com fuga na mangueira$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('e955ac13-8680-4072-a263-e036a76e3f33', 'ef681543-6722-41d6-92ef-87b2b0e43009', 11, $q$Cabine, comandos e segurança$q$, $q$Alarme sono de ré$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('e955ac13-8680-4072-a263-e036a76e3f33', 1, $q$Alarme sonoro de ré sem emitir sinal ao engatar a marcha-atrás$q$),
  ('e955ac13-8680-4072-a263-e036a76e3f33', 2, $q$Som baixo ou abafado por sujidade/obstrução$q$),
  ('e955ac13-8680-4072-a263-e036a76e3f33', 3, $q$Sensor/interruptor da marcha-atrás com defeito$q$),
  ('e955ac13-8680-4072-a263-e036a76e3f33', 4, $q$Fiação rompida, solta ou com mau contacto$q$),
  ('e955ac13-8680-4072-a263-e036a76e3f33', 5, $q$Módulo ou sirene queimada/oxidada$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6b369db1-ec9a-4da0-bce2-4f776af5cc0d', 'ef681543-6722-41d6-92ef-87b2b0e43009', 12, $q$Cabine, comandos e segurança$q$, $q$Alerta pisca visual$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6b369db1-ec9a-4da0-bce2-4f776af5cc0d', 1, $q$Luz/giroflex/pisca de alerta sem acender ou intermitência irregular$q$),
  ('6b369db1-ec9a-4da0-bce2-4f776af5cc0d', 2, $q$Lente quebrada, trincada ou severamente desbotada$q$),
  ('6b369db1-ec9a-4da0-bce2-4f776af5cc0d', 3, $q$Interruptor/botão de acionamento travado ou inoperante$q$),
  ('6b369db1-ec9a-4da0-bce2-4f776af5cc0d', 4, $q$Fusível, relé ou lâmpada/LED queimado$q$),
  ('6b369db1-ec9a-4da0-bce2-4f776af5cc0d', 5, $q$Chicote ou conexão exposta com fuga de corrente$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('16b35cde-9bb8-4fc4-970d-9dd4b7ea1aba', 'ef681543-6722-41d6-92ef-87b2b0e43009', 13, $q$Estrutura, escavação e sistemas principais$q$, $q$Articulações e pinos$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('16b35cde-9bb8-4fc4-970d-9dd4b7ea1aba', 1, $q$Folga excessiva entre pinos e buchas$q$),
  ('16b35cde-9bb8-4fc4-970d-9dd4b7ea1aba', 2, $q$Pino sem trava/contrapino, empenado ou desgastado$q$),
  ('16b35cde-9bb8-4fc4-970d-9dd4b7ea1aba', 3, $q$Engraxadeira entupida, ausente ou falta de lubrificação$q$),
  ('16b35cde-9bb8-4fc4-970d-9dd4b7ea1aba', 4, $q$Trinca ou ovalização no alojamento/olhal da articulação$q$),
  ('16b35cde-9bb8-4fc4-970d-9dd4b7ea1aba', 5, $q$Ruído metálico ou travamento durante o movimento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('efbc3aa8-6428-4d6e-a04d-5b6536d10928', 'ef681543-6722-41d6-92ef-87b2b0e43009', 14, $q$Estrutura, escavação e sistemas principais$q$, $q$Trava do giro$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('efbc3aa8-6428-4d6e-a04d-5b6536d10928', 1, $q$Pino ou mecanismo de trava do giro emperrado/torto$q$),
  ('efbc3aa8-6428-4d6e-a04d-5b6536d10928', 2, $q$Folga excessiva permitindo giro indesejado durante deslocamento$q$),
  ('efbc3aa8-6428-4d6e-a04d-5b6536d10928', 3, $q$Ausência de trava ou corrente/pino de segurança faltando$q$),
  ('efbc3aa8-6428-4d6e-a04d-5b6536d10928', 4, $q$Corrosão ou sujidade impedindo o engate completo$q$),
  ('efbc3aa8-6428-4d6e-a04d-5b6536d10928', 5, $q$Desgaste acentuado no ponto de bloqueio$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('426d78ea-1f2d-47eb-9377-2aebe2f6034a', 'ef681543-6722-41d6-92ef-87b2b0e43009', 15, $q$Estrutura, escavação e sistemas principais$q$, $q$Concha$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('426d78ea-1f2d-47eb-9377-2aebe2f6034a', 1, $q$Lâmina/dentes desgastados, trincados, soltos ou ausentes$q$),
  ('426d78ea-1f2d-47eb-9377-2aebe2f6034a', 2, $q$Fissura, empenamento ou desgaste na estrutura/laterais da concha$q$),
  ('426d78ea-1f2d-47eb-9377-2aebe2f6034a', 3, $q$Pinos e buchas de fixação com folga ou desgaste excessivo$q$),
  ('426d78ea-1f2d-47eb-9377-2aebe2f6034a', 4, $q$Fuga de óleo ou falha no cilindro/ligação da concha$q$),
  ('426d78ea-1f2d-47eb-9377-2aebe2f6034a', 5, $q$Acúmulo de material aderido ou corrosão severa$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('2bffa81c-01f7-493b-9d37-9de9bcf6dad0', 'ef681543-6722-41d6-92ef-87b2b0e43009', 16, $q$Estrutura, escavação e sistemas principais$q$, $q$Espelhos retrovisores$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('2bffa81c-01f7-493b-9d37-9de9bcf6dad0', 1, $q$Espelho trincado, estilhaçado ou com imagem distorcida$q$),
  ('2bffa81c-01f7-493b-9d37-9de9bcf6dad0', 2, $q$Suporte ou carcaça solta, empenada ou partida$q$),
  ('2bffa81c-01f7-493b-9d37-9de9bcf6dad0', 3, $q$Perda de regulagem ou vibração excessiva em movimento$q$),
  ('2bffa81c-01f7-493b-9d37-9de9bcf6dad0', 4, $q$Pontos cegos não cobertos por desalinhamento$q$),
  ('2bffa81c-01f7-493b-9d37-9de9bcf6dad0', 5, $q$Espelho ausente ou incompleto$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5c0723d6-7c7d-423e-8368-58d1bb01134b', 'ef681543-6722-41d6-92ef-87b2b0e43009', 17, $q$Estrutura, escavação e sistemas principais$q$, $q$Lança da concha$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5c0723d6-7c7d-423e-8368-58d1bb01134b', 1, $q$Trinca, empenamento ou corrosão em soldas/chapas da lança$q$),
  ('5c0723d6-7c7d-423e-8368-58d1bb01134b', 2, $q$Folga nos pinos/buchas da lança ou braço de penetração$q$),
  ('5c0723d6-7c7d-423e-8368-58d1bb01134b', 3, $q$Fuga de óleo hidráulico nos cilindros ou tubulações da lança$q$),
  ('5c0723d6-7c7d-423e-8368-58d1bb01134b', 4, $q$Desgaste ou falha nos patins/guias e estabilizadores associados$q$),
  ('5c0723d6-7c7d-423e-8368-58d1bb01134b', 5, $q$Desalinhamento ou movimento irregular durante a operação$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('32dfe5c8-e3d0-4857-b7f2-3cd622139ff2', 'ef681543-6722-41d6-92ef-87b2b0e43009', 18, $q$Estrutura, escavação e sistemas principais$q$, $q$Faróis e lanternas$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('32dfe5c8-e3d0-4857-b7f2-3cd622139ff2', 1, $q$Farol baixo/alto ou lanterna queimada$q$),
  ('32dfe5c8-e3d0-4857-b7f2-3cd622139ff2', 2, $q$Lente partida, trincada ou opaca comprometendo o facho$q$),
  ('32dfe5c8-e3d0-4857-b7f2-3cd622139ff2', 3, $q$Desalinhamento do facho luminoso$q$),
  ('32dfe5c8-e3d0-4857-b7f2-3cd622139ff2', 4, $q$Mau contacto em soquete, relé, fusível ou chave de luz$q$),
  ('32dfe5c8-e3d0-4857-b7f2-3cd622139ff2', 5, $q$Entrada de água ou oxidação no conjunto ótico$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('92cd0f02-91f0-428d-b6c9-3ff1c9611b2a', 'ef681543-6722-41d6-92ef-87b2b0e43009', 19, $q$Estrutura, escavação e sistemas principais$q$, $q$Farol da cabine$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('92cd0f02-91f0-428d-b6c9-3ff1c9611b2a', 1, $q$Lâmpada ou LED de trabalho queimado/intermitente$q$),
  ('92cd0f02-91f0-428d-b6c9-3ff1c9611b2a', 2, $q$Suporte frouxo ou facho mal direcionado para a área de trabalho$q$),
  ('92cd0f02-91f0-428d-b6c9-3ff1c9611b2a', 3, $q$Lente danificada, suja ou com infiltração$q$),
  ('92cd0f02-91f0-428d-b6c9-3ff1c9611b2a', 4, $q$Interruptor na cabine com defeito$q$),
  ('92cd0f02-91f0-428d-b6c9-3ff1c9611b2a', 5, $q$Chicote elétrico exposto, danificado ou sem aterramento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('826bc5ca-7754-4d7b-9aeb-b4508e2343fb', 'ef681543-6722-41d6-92ef-87b2b0e43009', 20, $q$Estrutura, escavação e sistemas principais$q$, $q$Nível do fluido de freio$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('826bc5ca-7754-4d7b-9aeb-b4508e2343fb', 1, $q$Nível do fluido abaixo do mínimo no reservatório$q$),
  ('826bc5ca-7754-4d7b-9aeb-b4508e2343fb', 2, $q$Fluido escuro, contaminado ou fora da especificação$q$),
  ('826bc5ca-7754-4d7b-9aeb-b4508e2343fb', 3, $q$Tampa do reservatório sem vedação, trincada ou ausente$q$),
  ('826bc5ca-7754-4d7b-9aeb-b4508e2343fb', 4, $q$Fuga externa no reservatório, cilindros ou linhas de freio$q$),
  ('826bc5ca-7754-4d7b-9aeb-b4508e2343fb', 5, $q$Sensor/aviso de nível baixo falhando$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('50fdc332-b08c-4271-a073-6f75659394be', 'ef681543-6722-41d6-92ef-87b2b0e43009', 21, $q$Estrutura, escavação e sistemas principais$q$, $q$Condição das esteiras (caso aplicável)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('50fdc332-b08c-4271-a073-6f75659394be', 1, $q$Tensão incorreta da esteira (muito frouxa ou excessivamente esticada)$q$),
  ('50fdc332-b08c-4271-a073-6f75659394be', 2, $q$Desgaste severo nas sapatas, elos, buchas, pinos ou roletes$q$),
  ('50fdc332-b08c-4271-a073-6f75659394be', 3, $q$Fuga de graxa/óleo no tensor ou comando final$q$),
  ('50fdc332-b08c-4271-a073-6f75659394be', 4, $q$Dente da roda motriz gasto ou esteira desalinhada/descarrilando$q$),
  ('50fdc332-b08c-4271-a073-6f75659394be', 5, $q$Trinca ou dano estrutural no chassi rodante$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('321d2ddc-6b60-4f48-a12d-12b8c389bd52', 'ef681543-6722-41d6-92ef-87b2b0e43009', 22, $q$Estrutura, escavação e sistemas principais$q$, $q$Sistema de direção$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('321d2ddc-6b60-4f48-a12d-12b8c389bd52', 1, $q$Folga excessiva no volante ou resposta atrasada$q$),
  ('321d2ddc-6b60-4f48-a12d-12b8c389bd52', 2, $q$Direção pesada, dura ou com trancos/vibrações$q$),
  ('321d2ddc-6b60-4f48-a12d-12b8c389bd52', 3, $q$Fuga de fluido hidráulico na caixa/cilindro ou mangueiras$q$),
  ('321d2ddc-6b60-4f48-a12d-12b8c389bd52', 4, $q$Ruído anormal da bomba de direção ao esterçar$q$),
  ('321d2ddc-6b60-4f48-a12d-12b8c389bd52', 5, $q$Desalinhamento ou desgaste irregular nos componentes da direção$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('06c1e275-7469-4967-9350-f548f3d8bf2a', 'ef681543-6722-41d6-92ef-87b2b0e43009', 23, $q$Estrutura, escavação e sistemas principais$q$, $q$Sistema de freio$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('06c1e275-7469-4967-9350-f548f3d8bf2a', 1, $q$Pedal de freio borrachudo, afundando ou sem pressão$q$),
  ('06c1e275-7469-4967-9350-f548f3d8bf2a', 2, $q$Perda de eficiência/longa distância de frenagem$q$),
  ('06c1e275-7469-4967-9350-f548f3d8bf2a', 3, $q$Puxada do equipamento para um lado ao travar$q$),
  ('06c1e275-7469-4967-9350-f548f3d8bf2a', 4, $q$Pastilhas, lonas ou discos desgastados/contaminados por óleo$q$),
  ('06c1e275-7469-4967-9350-f548f3d8bf2a', 5, $q$Fuga de ar/fluido ou superaquecimento do sistema$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('58aaa4ff-f8cb-48ee-b643-e692500ddac1', 'ef681543-6722-41d6-92ef-87b2b0e43009', 24, $q$Estrutura, escavação e sistemas principais$q$, $q$Sistema de motor$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('58aaa4ff-f8cb-48ee-b643-e692500ddac1', 1, $q$Dificuldade na partida ou falhas/engasgos no funcionamento$q$),
  ('58aaa4ff-f8cb-48ee-b643-e692500ddac1', 2, $q$Nível de óleo lubrificante ou líquido de arrefecimento baixo/contaminado$q$),
  ('58aaa4ff-f8cb-48ee-b643-e692500ddac1', 3, $q$Fuga de óleo, combustível, água ou arrefecimento$q$),
  ('58aaa4ff-f8cb-48ee-b643-e692500ddac1', 4, $q$Fumaça excessiva (preta, azulada ou branca) ou superaquecimento$q$),
  ('58aaa4ff-f8cb-48ee-b643-e692500ddac1', 5, $q$Ruído anormal, vibração excessiva ou correia desgastada/frouxa$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('aa2467b2-054e-410a-8685-8ed81eb9e944', 'ef681543-6722-41d6-92ef-87b2b0e43009', 25, $q$Estrutura, escavação e sistemas principais$q$, $q$Sistema de ventilação$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('aa2467b2-054e-410a-8685-8ed81eb9e944', 1, $q$Ventilador/ar forçado inoperante ou com fluxo fraco$q$),
  ('aa2467b2-054e-410a-8685-8ed81eb9e944', 2, $q$Climatização/ar-condicionado sem arrefecer adequadamente$q$),
  ('aa2467b2-054e-410a-8685-8ed81eb9e944', 3, $q$Filtro de cabine saturado ou odor desagradável$q$),
  ('aa2467b2-054e-410a-8685-8ed81eb9e944', 4, $q$Ruído ou vibração no motor do ventilador/compressor$q$),
  ('aa2467b2-054e-410a-8685-8ed81eb9e944', 5, $q$Comandos/difusores quebrados ou com fuga de água/gás$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bbb297ee-7ece-482f-a6e8-81ef899440a4', 'ef681543-6722-41d6-92ef-87b2b0e43009', 26, $q$Estrutura, escavação e sistemas principais$q$, $q$Sistema elétrico (bateria, fiação, partida)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bbb297ee-7ece-482f-a6e8-81ef899440a4', 1, $q$Bateria descarregada, sem carga ou com vida útil esgotada$q$),
  ('bbb297ee-7ece-482f-a6e8-81ef899440a4', 2, $q$Bornes/terminais oxidados, sulfatados ou mal apertados$q$),
  ('bbb297ee-7ece-482f-a6e8-81ef899440a4', 3, $q$Fiação ressecada, descascada, solta ou em curto-circuito$q$),
  ('bbb297ee-7ece-482f-a6e8-81ef899440a4', 4, $q$Motor de partida com clique sem girar, lento ou inoperante$q$),
  ('bbb297ee-7ece-482f-a6e8-81ef899440a4', 5, $q$Alternador sem carregar ou fusíveis/relés queimados$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('c50e2bee-8a68-4226-93f7-f9a723baf8ec', 'ef681543-6722-41d6-92ef-87b2b0e43009', 27, $q$Estrutura, escavação e sistemas principais$q$, $q$Sistema Hidráulico (Mangueiras e conexões)$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('c50e2bee-8a68-4226-93f7-f9a723baf8ec', 1, $q$Fuga visível de óleo hidráulico em mangueiras, conexões ou cilindros$q$),
  ('c50e2bee-8a68-4226-93f7-f9a723baf8ec', 2, $q$Mangueira ressecada, gretada, estufada ou com malha exposta$q$),
  ('c50e2bee-8a68-4226-93f7-f9a723baf8ec', 3, $q$Abrasão/atrito da mangueira contra partes metálicas por falta de proteção$q$),
  ('c50e2bee-8a68-4226-93f7-f9a723baf8ec', 4, $q$Conexão/engate frouxo, espanado ou com vedação danificada$q$),
  ('c50e2bee-8a68-4226-93f7-f9a723baf8ec', 5, $q$Dobra fechada, estrangulamento ou roteamento incorreto$q$);

-- FOR.CL.GOU.015 — Caminhão Sky (cesto aéreo) (32 itens)
insert into public."ModeloChecklist" (id, codigo, titulo, categoria, periodicidade, instrucoes)
values ('d587a4b0-9591-41b8-9b5f-98d72098d20d', 'FOR.CL.GOU.015', $q$Caminhão Sky (cesto aéreo)$q$, $q$Veículos$q$, 'diaria', null);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('316382e9-fe3d-4f70-ac80-9f8bf68e18ce', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 1, $q$Parte A — Operação/Manutenção$q$, $q$O veículo se encontra limpo e lubrificado?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('316382e9-fe3d-4f70-ac80-9f8bf68e18ce', 1, $q$Acumulação de sujidade, lama, poeira ou detritos na viatura$q$),
  ('316382e9-fe3d-4f70-ac80-9f8bf68e18ce', 2, $q$Respingos de óleo ou graxa sem limpeza adequada$q$),
  ('316382e9-fe3d-4f70-ac80-9f8bf68e18ce', 3, $q$Pontos de lubrificação secos ou sem lubrificante$q$),
  ('316382e9-fe3d-4f70-ac80-9f8bf68e18ce', 4, $q$Excesso de graxa atraindo poeira e abrasivos$q$),
  ('316382e9-fe3d-4f70-ac80-9f8bf68e18ce', 5, $q$Falta de higienização na cabine ou área de trabalho$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('556889c8-7c09-49e7-9647-704a516a10f7', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 2, $q$Parte A — Operação/Manutenção$q$, $q$O equipamento cesto aéreo isolado está lubrificado, limpo seco e coberto?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('556889c8-7c09-49e7-9647-704a516a10f7', 1, $q$Humidade, condensação ou água acumulada no cesto/lança isolada$q$),
  ('556889c8-7c09-49e7-9647-704a516a10f7', 2, $q$Sujidade, fuligem ou contaminantes superficiais comprometendo o isolamento$q$),
  ('556889c8-7c09-49e7-9647-704a516a10f7', 3, $q$Falta de lubrificação nas articulações/mecanismos do cesto$q$),
  ('556889c8-7c09-49e7-9647-704a516a10f7', 4, $q$Ausência ou má colocação da capa de proteção/cobertura$q$),
  ('556889c8-7c09-49e7-9647-704a516a10f7', 5, $q$Presença de óleos ou resíduos condutores na superfície isolante$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('ce4dfb16-7c6d-4c73-89b2-71d708864925', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 3, $q$Parte A — Operação/Manutenção$q$, $q$Os armários da carroceria estão limpos e com equipamentos e ferramentas inseridos em seus devidos lugares?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('ce4dfb16-7c6d-4c73-89b2-71d708864925', 1, $q$Ferramentas ou materiais soltos, desorganizados ou fora do local designado$q$),
  ('ce4dfb16-7c6d-4c73-89b2-71d708864925', 2, $q$Sujidade, óleo ou detritos no interior dos compartimentos$q$),
  ('ce4dfb16-7c6d-4c73-89b2-71d708864925', 3, $q$Portas, trincos ou vedações dos armários com avaria ou folga$q$),
  ('ce4dfb16-7c6d-4c73-89b2-71d708864925', 4, $q$Risco de queda ou batida de peças durante o deslocamento$q$),
  ('ce4dfb16-7c6d-4c73-89b2-71d708864925', 5, $q$Falta de separação adequada entre ferramentas e equipamentos isolados$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('94588e3d-f501-445b-bcbc-fa72daafcf6a', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 4, $q$Parte A — Operação/Manutenção$q$, $q$Depois de encerrada a tarefa, as luvas, mangas e outros acessórios individuais foram lavados? (Guardar seco).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('94588e3d-f501-445b-bcbc-fa72daafcf6a', 1, $q$Luvas ou mangas isolantes guardadas húmidas ou molhadas$q$),
  ('94588e3d-f501-445b-bcbc-fa72daafcf6a', 2, $q$Ausência de lavagem após o uso com sabão neutro/procedimento indicado$q$),
  ('94588e3d-f501-445b-bcbc-fa72daafcf6a', 3, $q$Resíduos de suor, poeira ou sujidade acumulados no interior/exterior$q$),
  ('94588e3d-f501-445b-bcbc-fa72daafcf6a', 4, $q$Armazenamento em local abafado, quente ou exposto ao sol$q$),
  ('94588e3d-f501-445b-bcbc-fa72daafcf6a', 5, $q$Mistura com materiais cortantes ou químicos no guarda-volumes$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b6f17ceb-9c10-45b0-b652-0401cb4d74f2', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 5, $q$Parte A — Operação/Manutenção$q$, $q$Foi observado o odómetro para executar a manutenção do motor e outros componentes?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b6f17ceb-9c10-45b0-b652-0401cb4d74f2', 1, $q$Quilometragem/leitura do odómetro não verificada antes da saída$q$),
  ('b6f17ceb-9c10-45b0-b652-0401cb4d74f2', 2, $q$Prazo ou quilometragem de revisão preventiva ultrapassado$q$),
  ('b6f17ceb-9c10-45b0-b652-0401cb4d74f2', 3, $q$Registo da leitura ausente ou divergente no controlo da frota$q$),
  ('b6f17ceb-9c10-45b0-b652-0401cb4d74f2', 4, $q$Odómetro avariado, apagado ou com leitura imprecisa$q$),
  ('b6f17ceb-9c10-45b0-b652-0401cb4d74f2', 5, $q$Manutenção do motor ou chassi adiada sem autorização técnica$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3cd32728-4917-4fd7-ac13-d2be05c985f6', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 6, $q$Parte A — Operação/Manutenção$q$, $q$Foi realizado no equipamento inspeções e testes antes de subir na caçamba/ utilizando o comando inferior?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3cd32728-4917-4fd7-ac13-d2be05c985f6', 1, $q$Teste pré-operacional no comando inferior não executado$q$),
  ('3cd32728-4917-4fd7-ac13-d2be05c985f6', 2, $q$Falha ou resposta irregular nos movimentos ao testar pelo comando inferior$q$),
  ('3cd32728-4917-4fd7-ac13-d2be05c985f6', 3, $q$Inspeção visual prévia omitida antes da elevação do cesto$q$),
  ('3cd32728-4917-4fd7-ac13-d2be05c985f6', 4, $q$Paragem de emergência ou intertravamentos não testados previamente$q$),
  ('3cd32728-4917-4fd7-ac13-d2be05c985f6', 5, $q$Anomalia detetada no teste mas ignorada antes da subida$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('975c0217-1d42-4518-9d98-d777d6433770', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 7, $q$Parte A — Operação/Manutenção$q$, $q$O equipamento está sendo operado em solo firme, utilizando calço nas sapatas para evitar afundamento do solo?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('975c0217-1d42-4518-9d98-d777d6433770', 1, $q$Patolamento em solo fofo, arenoso, instável ou com desnível acentuado$q$),
  ('975c0217-1d42-4518-9d98-d777d6433770', 2, $q$Ausência de calços/bases de apoio sob as sapatas$q$),
  ('975c0217-1d42-4518-9d98-d777d6433770', 3, $q$Calço rachado, subdimensionado ou mal posicionado$q$),
  ('975c0217-1d42-4518-9d98-d777d6433770', 4, $q$Princípio de afundamento ou inclinação excessiva do chassi$q$),
  ('975c0217-1d42-4518-9d98-d777d6433770', 5, $q$Proximidade de valas, taludes ou escavações sem contenção$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b999c9b6-b7a9-485c-aa8e-7aaa910d180c', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 8, $q$Parte A — Operação/Manutenção$q$, $q$Em atividades com área em declive, a lança está sendo estendida pelo lado mais alto?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b999c9b6-b7a9-485c-aa8e-7aaa910d180c', 1, $q$Extensão da lança efetuada para o lado de maior declive/pendente$q$),
  ('b999c9b6-b7a9-485c-aa8e-7aaa910d180c', 2, $q$Avaliação da inclinação do terreno não realizada antes do posicionamento$q$),
  ('b999c9b6-b7a9-485c-aa8e-7aaa910d180c', 3, $q$Momento de tombamento elevado pela configuração da lança em declive$q$),
  ('b999c9b6-b7a9-485c-aa8e-7aaa910d180c', 4, $q$Estabilizadores insuficientemente nivelados para a inclinação encontrada$q$),
  ('b999c9b6-b7a9-485c-aa8e-7aaa910d180c', 5, $q$Desvio do procedimento operacional em terreno inclinado$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('d2f544fd-9b54-40eb-9493-c691201afec6', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 9, $q$Parte A — Operação/Manutenção$q$, $q$Está sendo respeitada a capacidade de carga das caçambas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('d2f544fd-9b54-40eb-9493-c691201afec6', 1, $q$Excesso de peso de pessoas, ferramentas ou materiais no cesto$q$),
  ('d2f544fd-9b54-40eb-9493-c691201afec6', 2, $q$Distribuição desigual da carga comprometendo o equilíbrio do cesto$q$),
  ('d2f544fd-9b54-40eb-9493-c691201afec6', 3, $q$Placa de capacidade nominal ausente, ilegível ou desrespeitada$q$),
  ('d2f544fd-9b54-40eb-9493-c691201afec6', 4, $q$Suspensão de cargas ou ferramentas fora da capacidade prevista$q$),
  ('d2f544fd-9b54-40eb-9493-c691201afec6', 5, $q$Sobrecarga contínua gerando esforço anormal na estrutura/lança$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('1c56b512-30af-4973-be9b-c7b4c53acc50', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 10, $q$Parte A — Operação/Manutenção$q$, $q$Mensalmente está sendo realizado o reaperto dos estabilizadores, base, torre de giro e articulações?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('1c56b512-30af-4973-be9b-c7b4c53acc50', 1, $q$Reaperto mensal vencido ou sem registo de execução$q$),
  ('1c56b512-30af-4973-be9b-c7b4c53acc50', 2, $q$Parafusos ou porcas com torque abaixo do especificado$q$),
  ('1c56b512-30af-4973-be9b-c7b4c53acc50', 3, $q$Marca de testemunho/pintura desalinhada indicando afrouxamento$q$),
  ('1c56b512-30af-4973-be9b-c7b4c53acc50', 4, $q$Desgaste na rosca ou porca espanada/oxidada$q$),
  ('1c56b512-30af-4973-be9b-c7b4c53acc50', 5, $q$Folga percetível na base, torre ou apoios dos estabilizadores$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('637ea4e3-d2a5-461c-a04f-4f01a99f0c8c', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 11, $q$Parte A — Operação/Manutenção$q$, $q$Está sendo realizado o engraxamento conforme informado no manual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('637ea4e3-d2a5-461c-a04f-4f01a99f0c8c', 1, $q$Pontos de lubrificação não engraxados na periodicidade do manual$q$),
  ('637ea4e3-d2a5-461c-a04f-4f01a99f0c8c', 2, $q$Tipo ou viscosidade de graxa incorreta em relação ao manual$q$),
  ('637ea4e3-d2a5-461c-a04f-4f01a99f0c8c', 3, $q$Engraxadeira entupida, danificada ou ausente$q$),
  ('637ea4e3-d2a5-461c-a04f-4f01a99f0c8c', 4, $q$Articulações ou pinos operando a seco/com atrito elevado$q$),
  ('637ea4e3-d2a5-461c-a04f-4f01a99f0c8c', 5, $q$Falta de registo do engraxamento no plano de manutenção$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('7d67b4cd-fed9-480e-b19e-1c6411a762b5', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 12, $q$Parte A — Operação/Manutenção$q$, $q$Está sendo realizado a limpeza da lança isolada conforme informado no manual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('7d67b4cd-fed9-480e-b19e-1c6411a762b5', 1, $q$Limpeza da lança isolada não realizada conforme o manual do fabricante$q$),
  ('7d67b4cd-fed9-480e-b19e-1c6411a762b5', 2, $q$Uso de produto químico ou solvente impróprio que agride o isolamento$q$),
  ('7d67b4cd-fed9-480e-b19e-1c6411a762b5', 3, $q$Resíduos de poeira, salinidade ou poluição na superfície isolante$q$),
  ('7d67b4cd-fed9-480e-b19e-1c6411a762b5', 4, $q$Superfície riscada ou abrasada durante a limpeza$q$),
  ('7d67b4cd-fed9-480e-b19e-1c6411a762b5', 5, $q$Secagem incompleta antes do uso ou ensaio$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6cd3efa7-5b0e-4ecb-88b7-11ef9ef8bfe4', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 13, $q$Parte A — Operação/Manutenção$q$, $q$Após o término dos serviços e durante a locomoção está sendo inserida as capas de proteção da lança e das caçambas?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6cd3efa7-5b0e-4ecb-88b7-11ef9ef8bfe4', 1, $q$Capas de proteção não colocadas após o encerramento do serviço$q$),
  ('6cd3efa7-5b0e-4ecb-88b7-11ef9ef8bfe4', 2, $q$Deslocamento do veículo com capas soltas, mal presas ou caindo$q$),
  ('6cd3efa7-5b0e-4ecb-88b7-11ef9ef8bfe4', 3, $q$Capa rasgada, danificada ou sem condições de proteger$q$),
  ('6cd3efa7-5b0e-4ecb-88b7-11ef9ef8bfe4', 4, $q$Caçamba ou lança exposta a sujidade/impactos durante o trajeto$q$),
  ('6cd3efa7-5b0e-4ecb-88b7-11ef9ef8bfe4', 5, $q$Esquecimento recorrente da proteção no fim do turno$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('b1de14c2-c5da-4d7f-bbf0-88797a6a0d70', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 14, $q$Parte A — Operação/Manutenção$q$, $q$No ato de subida na caçamba está sendo inserido o talabarte fixado no olhal no braço superior e só retirando após os braços da lança estarem apoiados no suporte de descanso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('b1de14c2-c5da-4d7f-bbf0-88797a6a0d70', 1, $q$Trabalhador sem talabarte conectado ao ponto de ancoragem durante o acesso ao cesto$q$),
  ('b1de14c2-c5da-4d7f-bbf0-88797a6a0d70', 2, $q$Talabarte fixado em ponto inadequado ou fora do olhal especificado$q$),
  ('b1de14c2-c5da-4d7f-bbf0-88797a6a0d70', 3, $q$Desconexão prematura do talabarte antes do pouso total no descanso$q$),
  ('b1de14c2-c5da-4d7f-bbf0-88797a6a0d70', 4, $q$Olhal de ancoragem com desgaste, trinca ou sem identificação$q$),
  ('b1de14c2-c5da-4d7f-bbf0-88797a6a0d70', 5, $q$Não conformidade com o procedimento de proteção contra quedas$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5aeb72c3-9e3b-4f2c-8bff-986ef79c5e51', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 15, $q$Parte A — Operação/Manutenção$q$, $q$O nível de óleo deve está no mínimo no centro do visor?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5aeb72c3-9e3b-4f2c-8bff-986ef79c5e51', 1, $q$Nível de óleo abaixo do centro do visor/abaixo do mínimo$q$),
  ('5aeb72c3-9e3b-4f2c-8bff-986ef79c5e51', 2, $q$Visor sujo, opaco, trincado ou sem visibilidade do nível$q$),
  ('5aeb72c3-9e3b-4f2c-8bff-986ef79c5e51', 3, $q$Nível excessivamente acima do máximo recomendado$q$),
  ('5aeb72c3-9e3b-4f2c-8bff-986ef79c5e51', 4, $q$Óleo escurecido, leitoso ou com sinais de contaminação$q$),
  ('5aeb72c3-9e3b-4f2c-8bff-986ef79c5e51', 5, $q$Verificação do nível omitida antes da partida/operação$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('43a392a9-1642-425b-bbe9-3e617dbede4a', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 16, $q$Parte A — Operação/Manutenção$q$, $q$Os óleos estão sendo trocados a cada 1400 (12 horas)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('43a392a9-1642-425b-bbe9-3e617dbede4a', 1, $q$Intervalo de troca de óleo fora do especificado no item/manual$q$),
  ('43a392a9-1642-425b-bbe9-3e617dbede4a', 2, $q$Ausência de registo da última troca de óleo$q$),
  ('43a392a9-1642-425b-bbe9-3e617dbede4a', 3, $q$Óleo degradado, com viscosidade alterada ou odor de queima$q$),
  ('43a392a9-1642-425b-bbe9-3e617dbede4a', 4, $q$Especificação do óleo divergente da recomendada$q$),
  ('43a392a9-1642-425b-bbe9-3e617dbede4a', 5, $q$Atraso na substituição comprometendo a lubrificação$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('5c9093b3-c217-4506-b687-5a629e0e95e8', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 17, $q$Parte A — Operação/Manutenção$q$, $q$O filtro do óleo (troca ou limpeza) e filtro de ar está sendo realizado a cada 800 horas (08 meses)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('5c9093b3-c217-4506-b687-5a629e0e95e8', 1, $q$Troca ou limpeza do filtro de óleo fora do prazo de 800 horas / 8 meses$q$),
  ('5c9093b3-c217-4506-b687-5a629e0e95e8', 2, $q$Filtro de ar saturado, sujo ou fora do intervalo previsto$q$),
  ('5c9093b3-c217-4506-b687-5a629e0e95e8', 3, $q$Vedação do filtro mal assentada ou com fuga$q$),
  ('5c9093b3-c217-4506-b687-5a629e0e95e8', 4, $q$Elemento filtrante amassado, rasgado ou de especificação incorreta$q$),
  ('5c9093b3-c217-4506-b687-5a629e0e95e8', 5, $q$Falta de registo da manutenção dos filtros$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('6b9207e3-7ed1-4d38-bdf5-0e68f8cd3db2', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 18, $q$Parte A — Operação/Manutenção$q$, $q$Foram realizadas inspeções visuais procurando encontrar trincas, corrosões, desgastes excessivos, parafusos deformados, pinos, eixos, porcas, dispositivos de bloqueio e coberturas deformadas, desgastadas ou perdidos?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('6b9207e3-7ed1-4d38-bdf5-0e68f8cd3db2', 1, $q$Trinca, fissura ou corrosão detetada em componentes estruturais$q$),
  ('6b9207e3-7ed1-4d38-bdf5-0e68f8cd3db2', 2, $q$Parafuso, pino, eixo ou porca deformado, gasto ou frouxo$q$),
  ('6b9207e3-7ed1-4d38-bdf5-0e68f8cd3db2', 3, $q$Dispositivo de bloqueio/trava ausente, torto ou inoperante$q$),
  ('6b9207e3-7ed1-4d38-bdf5-0e68f8cd3db2', 4, $q$Cobertura/carenagem deformada, partida ou perdida$q$),
  ('6b9207e3-7ed1-4d38-bdf5-0e68f8cd3db2', 5, $q$Inspeção visual não realizada ou incompleta$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('086a67b8-c644-426f-858e-7d8a57712edb', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 19, $q$Parte A — Operação/Manutenção$q$, $q$As mangueiras e conexões hidráulicas foram inspecionadas (a cada 04 meses)?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('086a67b8-c644-426f-858e-7d8a57712edb', 1, $q$Inspeção quadrimestral de mangueiras e conexões não realizada ou vencida$q$),
  ('086a67b8-c644-426f-858e-7d8a57712edb', 2, $q$Mangueira ressecada, gretada, estufada ou com malha exposta$q$),
  ('086a67b8-c644-426f-858e-7d8a57712edb', 3, $q$Fuga de óleo hidráulico em mangueira, terminal ou conexão$q$),
  ('086a67b8-c644-426f-858e-7d8a57712edb', 4, $q$Atrito/abrasão por falta de proteção ou fixação deficiente$q$),
  ('086a67b8-c644-426f-858e-7d8a57712edb', 5, $q$Falta de registo da inspeção periódica$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('0c70ab50-6acc-48f3-bb03-67cf5b6e8167', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 20, $q$Parte A — Operação/Manutenção$q$, $q$Os torques recomendados para conexões estão sendo seguidas para manter uma perfeita vedação entre os terminais prensados das mangueiras?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('0c70ab50-6acc-48f3-bb03-67cf5b6e8167', 1, $q$Torque aplicado abaixo ou acima do recomendado no manual$q$),
  ('0c70ab50-6acc-48f3-bb03-67cf5b6e8167', 2, $q$Exsudação ou gotejamento de óleo nos terminais prensados$q$),
  ('0c70ab50-6acc-48f3-bb03-67cf5b6e8167', 3, $q$Conexão espanada, trincada ou com anel de vedação danificado$q$),
  ('0c70ab50-6acc-48f3-bb03-67cf5b6e8167', 4, $q$Uso de torquímetro sem calibração ou aperto apenas "no olhómetro"$q$),
  ('0c70ab50-6acc-48f3-bb03-67cf5b6e8167', 5, $q$Torção excessiva da mangueira durante o aperto da conexão$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('14bc724d-bcec-4473-bfec-75ad8b7e0cc6', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 21, $q$Parte A — Operação/Manutenção$q$, $q$Está sendo verificada a pressão do sistema hidráulico (até 180 bar a cada 12 meses).$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('14bc724d-bcec-4473-bfec-75ad8b7e0cc6', 1, $q$Verificação anual da pressão hidráulica não realizada ou fora do prazo$q$),
  ('14bc724d-bcec-4473-bfec-75ad8b7e0cc6', 2, $q$Pressão acima do limite máximo (ex.: &gt; 180 bar) ou abaixo do nominal$q$),
  ('14bc724d-bcec-4473-bfec-75ad8b7e0cc6', 3, $q$Válvula de alívio desregulada ou com resposta lenta$q$),
  ('14bc724d-bcec-4473-bfec-75ad8b7e0cc6', 4, $q$Manómetro de teste sem calibração ou com falha de leitura$q$),
  ('14bc724d-bcec-4473-bfec-75ad8b7e0cc6', 5, $q$Ausência de registo/laudo da medição de pressão$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('87e78836-e2a6-462f-a88d-8f8d3e9bc705', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 22, $q$Parte A — Operação/Manutenção$q$, $q$Os pontos de articulações e pinos estão sendo lubrificados e apresentam ruídos nas operações?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('87e78836-e2a6-462f-a88d-8f8d3e9bc705', 1, $q$Ruídos anormais, estalos ou rangidos nas articulações durante o movimento$q$),
  ('87e78836-e2a6-462f-a88d-8f8d3e9bc705', 2, $q$Articulação ou pino sem lubrificação adequada$q$),
  ('87e78836-e2a6-462f-a88d-8f8d3e9bc705', 3, $q$Folga excessiva ou desgaste irregular no pino/bucha$q$),
  ('87e78836-e2a6-462f-a88d-8f8d3e9bc705', 4, $q$Travamento ou resistência anormal na articulação$q$),
  ('87e78836-e2a6-462f-a88d-8f8d3e9bc705', 5, $q$Falta de limpeza prévia antes da lubrificação$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('25c24cc2-7612-4cfb-aa66-8e8f48db36ee', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 23, $q$Parte A — Operação/Manutenção$q$, $q$O rolamento de giro está sendo lubrificado ao menos 2 vezes por semana?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('25c24cc2-7612-4cfb-aa66-8e8f48db36ee', 1, $q$Lubrificação do rolamento de giro abaixo da frequência mínima (menos de 2x/semana)$q$),
  ('25c24cc2-7612-4cfb-aa66-8e8f48db36ee', 2, $q$Ruído, raspagem ou travamento durante o giro da torre$q$),
  ('25c24cc2-7612-4cfb-aa66-8e8f48db36ee', 3, $q$Vedação do rolamento de giro danificada ou com expulsão de graxa$q$),
  ('25c24cc2-7612-4cfb-aa66-8e8f48db36ee', 4, $q$Falta de giro completo durante a lubrificação para distribuir a graxa$q$),
  ('25c24cc2-7612-4cfb-aa66-8e8f48db36ee', 5, $q$Ausência de registo das lubrificações semanais$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('3c42a347-cf71-4f15-a626-cbc9ef8232d2', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 24, $q$Parte A — Operação/Manutenção$q$, $q$O nível de óleo do redutor está sendo completado a cada dois meses quando está abaixo do nível?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('3c42a347-cf71-4f15-a626-cbc9ef8232d2', 1, $q$Nível de óleo do redutor abaixo do adequado sem reposição$q$),
  ('3c42a347-cf71-4f15-a626-cbc9ef8232d2', 2, $q$Verificação/reposição bimestral não realizada ou sem registo$q$),
  ('3c42a347-cf71-4f15-a626-cbc9ef8232d2', 3, $q$Fuga de óleo no redutor ou respiro entupido$q$),
  ('3c42a347-cf71-4f15-a626-cbc9ef8232d2', 4, $q$Óleo do redutor contaminado, espumado ou com limalha$q$),
  ('3c42a347-cf71-4f15-a626-cbc9ef8232d2', 5, $q$Bujão de nível/abastecimento danificado ou emperrado$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bc18927d-7eac-42f8-b8ab-2abb3a66a4b9', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 25, $q$Parte A — Operação/Manutenção$q$, $q$Foi realizada inspeção visual nos itens solda dos quinzenalmente?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bc18927d-7eac-42f8-b8ab-2abb3a66a4b9', 1, $q$Inspeção quinzenal de soldas não executada ou fora do prazo$q$),
  ('bc18927d-7eac-42f8-b8ab-2abb3a66a4b9', 2, $q$Fissura, trinca ou descontinuidade em cordão de solda$q$),
  ('bc18927d-7eac-42f8-b8ab-2abb3a66a4b9', 3, $q$Corrosão localizada ou porosidade acentuada na junta soldada$q$),
  ('bc18927d-7eac-42f8-b8ab-2abb3a66a4b9', 4, $q$Deformação estrutural próxima a regiões soldadas$q$),
  ('bc18927d-7eac-42f8-b8ab-2abb3a66a4b9', 5, $q$Falta de registo da inspeção quinzenal$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('93a52f78-db2e-415f-8da7-c318be73427a', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 26, $q$Parte A — Operação/Manutenção$q$, $q$Foram realizadas inspeções do torque de aperto de parafusos e porcas mensalmente de acordo com tabela do manual?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('93a52f78-db2e-415f-8da7-c318be73427a', 1, $q$Verificação mensal de torque não realizada ou sem registo$q$),
  ('93a52f78-db2e-415f-8da7-c318be73427a', 2, $q$Parafusos ou porcas com torque fora da tabela do manual$q$),
  ('93a52f78-db2e-415f-8da7-c318be73427a', 3, $q$Ausência de porca autotravante/contrapino ou marca de verificação$q$),
  ('93a52f78-db2e-415f-8da7-c318be73427a', 4, $q$Parafuso alongado, trincado ou com rosca danificada$q$),
  ('93a52f78-db2e-415f-8da7-c318be73427a', 5, $q$Divergência de aperto em uniões críticas da torre/estrutura$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fd23bf6f-4ca3-429c-b207-3c6d4af9992f', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 27, $q$Parte A — Operação/Manutenção$q$, $q$A verificação da isolação elétrica por meio de ensaios elétricos está sendo realizada a cada 1000 horas ou 12 meses?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fd23bf6f-4ca3-429c-b207-3c6d4af9992f', 1, $q$Ensaio de isolação elétrica vencido (ultrapassou 1000 horas ou 12 meses)$q$),
  ('fd23bf6f-4ca3-429c-b207-3c6d4af9992f', 2, $q$Reprovação ou fuga de corrente acima do aceitável no ensaio dielétrico$q$),
  ('fd23bf6f-4ca3-429c-b207-3c6d4af9992f', 3, $q$Certificado/laudo do ensaio elétrico ausente ou ilegível$q$),
  ('fd23bf6f-4ca3-429c-b207-3c6d4af9992f', 4, $q$Dano superficial na lança isolante detetado após o ensaio$q$),
  ('fd23bf6f-4ca3-429c-b207-3c6d4af9992f', 5, $q$Equipamento utilizado em linha energizada sem ensaio válido$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('24479676-a094-4ced-aa6f-2f2e145f115d', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 28, $q$Parte A — Operação/Manutenção$q$, $q$Todas as atividades de manutenção estão sendo registradas no livro individual do equipamento?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('24479676-a094-4ced-aa6f-2f2e145f115d', 1, $q$Manutenções preventivas ou corretivas não registadas no livro individual$q$),
  ('24479676-a094-4ced-aa6f-2f2e145f115d', 2, $q$Livro individual do equipamento ausente, incompleto ou ilegível$q$),
  ('24479676-a094-4ced-aa6f-2f2e145f115d', 3, $q$Datas, horímetros/odómetros ou peças substituídas omitidos$q$),
  ('24479676-a094-4ced-aa6f-2f2e145f115d', 4, $q$Falta de assinatura do responsável técnico ou mecânico$q$),
  ('24479676-a094-4ced-aa6f-2f2e145f115d', 5, $q$Histórico desatualizado impedindo o rastreio do equipamento$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('fe4c7f5b-8a1a-4934-a309-877210bd689d', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 29, $q$Parte A — Operação/Manutenção$q$, $q$No caso de chuvas, gerando umidade na lança, em atividades em linhas energizadas a atividade é paralisada?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('fe4c7f5b-8a1a-4934-a309-877210bd689d', 1, $q$Atividade em linha energizada mantida sob chuva ou com humidade na lança$q$),
  ('fe4c7f5b-8a1a-4934-a309-877210bd689d', 2, $q$Avaliação de condições climáticas/humidade não efetuada antes da tarefa$q$),
  ('fe4c7f5b-8a1a-4934-a309-877210bd689d', 3, $q$Ausência de paralisação imediata quando surge chuva/garoa$q$),
  ('fe4c7f5b-8a1a-4934-a309-877210bd689d', 4, $q$Secagem ou verificação de isolamento ignorada após chuva$q$),
  ('fe4c7f5b-8a1a-4934-a309-877210bd689d', 5, $q$Descumprimento do procedimento de segurança em condições adversas$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('bbf9dbe5-d018-4df4-b836-0b57fe42e0ba', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 30, $q$Parte A — Operação/Manutenção$q$, $q$A lança está protegida contra intempéries?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('bbf9dbe5-d018-4df4-b836-0b57fe42e0ba', 1, $q$Lança exposta sem proteção a sol forte, chuva ou maresia quando fora de uso$q$),
  ('bbf9dbe5-d018-4df4-b836-0b57fe42e0ba', 2, $q$Proteção contra intempéries rasgada, solta ou mal fixada$q$),
  ('bbf9dbe5-d018-4df4-b836-0b57fe42e0ba', 3, $q$Acúmulo de água ou detritos nas áreas expostas da lança$q$),
  ('bbf9dbe5-d018-4df4-b836-0b57fe42e0ba', 4, $q$Degradação superficial por exposição contínua às intempéries$q$),
  ('bbf9dbe5-d018-4df4-b836-0b57fe42e0ba', 5, $q$Ausência de cobertura de resguardo em armazenamento externo$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('37aab4b1-2d83-4061-af85-cdd7bc795b2d', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 31, $q$Parte A — Operação/Manutenção$q$, $q$Possui ponto de aterramento com os equipamentos necessários?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('37aab4b1-2d83-4061-af85-cdd7bc795b2d', 1, $q$Ponto de aterramento inexistente, inacessível ou mal identificado no veículo/obra$q$),
  ('37aab4b1-2d83-4061-af85-cdd7bc795b2d', 2, $q$Cabos, grampos, hastes ou acessórios de aterramento ausentes ou incompletos$q$),
  ('37aab4b1-2d83-4061-af85-cdd7bc795b2d', 3, $q$Grampo/alicate de aterramento com mola fraca, oxidação ou mau contacto$q$),
  ('37aab4b1-2d83-4061-af85-cdd7bc795b2d', 4, $q$Cabo de aterramento partido, desencapado ou com emenda inadequada$q$),
  ('37aab4b1-2d83-4061-af85-cdd7bc795b2d', 5, $q$Aterramento não efetivado antes do início da operação$q$);
insert into public."ModeloChecklistItem" (id, "modeloId", ordem, secao, texto) values ('52eebf38-fd93-4860-92de-8808d99f2cf4', 'd587a4b0-9591-41b8-9b5f-98d72098d20d', 32, $q$Parte A — Operação/Manutenção$q$, $q$O para-brisa e o limpador estão em bom estado de uso?$q$);
insert into public."MotivoNaoConformidade" ("itemId", ordem, texto) values
  ('52eebf38-fd93-4860-92de-8808d99f2cf4', 1, $q$Trinca, lasca ou fissura no para-brisa prejudicando a visibilidade$q$),
  ('52eebf38-fd93-4860-92de-8808d99f2cf4', 2, $q$Palheta do limpador ressecada, rasgada ou falhando na limpeza$q$),
  ('52eebf38-fd93-4860-92de-8808d99f2cf4', 3, $q$Motor ou braço do limpador inoperante, lento ou com folga$q$),
  ('52eebf38-fd93-4860-92de-8808d99f2cf4', 4, $q$Esguicho de água entupido, sem fluido ou fora de regulagem$q$),
  ('52eebf38-fd93-4860-92de-8808d99f2cf4', 5, $q$Vidro embaçado, riscado ou com obstrução visual$q$);

commit;
