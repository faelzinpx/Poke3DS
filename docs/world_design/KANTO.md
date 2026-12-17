# Kanto • região ampliada

Abra world/kanto/main_world.tscn e execute com F5. A cena usa uma câmera livre de inspeção. Segure o botão direito para olhar, use WASD para deslocar, E para subir, Q para descer e Shift para acelerar. As teclas 1 a 8 selecionam ilha, praça, cratera, pântano, baía, caverna, escarpas e bosque. A tecla 9 abre a vista do tabuleiro e a tecla 0 mostra o perfil da ponte.

## Referências e decisões

A imagem enviada define a implantação. A malha tem 4.000 × 3.000 m incluindo mar, com amostras a cada 5 m, 48 setores de 500 m e origem próxima ao centro da ilha. A escala é uma adaptação para exploração visual. A praça fica em (0, 710) no plano XZ e a cratera em (-30, -885). Os nomes abaixo correspondem ao [catálogo](../../REFERENCIAS_VISUAIS/CATALOGO_VISUAL.html).

| Fase | Observação e adaptação | Revisão |
|---|---|---|
| 1 • Implantação | SDS_Vale_Platos_Caminhos.png e mapa enviado. O vale se abre em camadas com rotas secundárias. Modelei o litoral assimétrico, a baía recuada e o anel urbano no sul. | A prévia de alturas revelou recorte reto no mar. Suavizei o limite e separei ilhotas. [Planta](vistas/layout.png) |
| 2 • Relevo | Pokemon_Paredoes_Costeiros.png e SDS_Arcos_Rochosos_Organicos.png. Topos verdes sobre paredes recortadas, grandes volumes e diferença de altura entre planos. Pokemon_Caverna_Lava.png informa o contraste quente na rocha escura. | Mesas com bordas deformadas, material estratificado e cratera rebaixada. Ajustei o cume e o ângulo da câmera. Nordeste com passagem para platô (A), crista com trilhas específicas (B), barreira oeste cenográfica (C). A malha de altura limita saliências e túneis. |
| 3 • Vegetação | Pokemon_Selva_Estratificada.png, Pokemon_Mangue_Margem_Alagada.png e SDS_Clareira_Flores_Coloridas.jpg. Copas sobrepostas e alternância de sombra e clareiras. | Variei oito modelos de árvores do Nature MegaKit. Reduzi as retorcidas e afastei pedras das trilhas. Folhas vermelhas do kit marcam o pântano. O bosque ainda tem menos estratos que a selva do catálogo. |
| 4 • Litoral | Pokemon_Recifes_Vista_Aerea.png e SDS_Canal_Entre_Penhascos.png. Fundo turquesa nas águas rasas e bordas claras. | O shader próprio utiliza profundidade derivada do terreno. A espuma diminui no pântano. Corrigi as ligações entre terra, pontes e ruína. A água é estilizada, opaca e animada. Cachoeiras e recifes submersos detalhados ficam em aberto. |
| 5 • Construções | SDS_Praca_Fonte_Central.png, SDS_Vila_Telhados_Jardins.png e SDS_Ruinas_Deserto_Detalhe.jpg. Ritmo de telhados, vegetação em volta da praça, alvenaria fraturada. | As peças medievais avulsas exigiam uma composição específica para fachadas coloridas. Criei no Blender uma casa modular de dois andares, com beirais, janelas e chaminé. Combinei as peças na exportação vila.glb. Corrigi materiais brancos criando instâncias de malha com cores por superfície. A praça recebeu canteiros e luminárias. Usina, centro de atendimento, arco em ruínas e entrada de caverna precisam de mais trabalho de detalhe. |
| 6 • Luz | Pokemon_Contraluz_Dourado.png e SDS_Deserto_Nevoa_Quente.png. Contraste quente, sombras frias e perda de contraste à distância. | Sol inclinado, ambiente azul, névoa leve e luz localizada nos cristais. A luz do dia é fixa. |
| 7 • Custo | A primeira versão detalhada usava 19.462 instâncias e perdeu fluidez no bosque. | Agrupei por modelo e setor com MultiMesh, limitei alcance de sombras e substituí elipsoides distantes por projeções renderizadas das árvores reais. Persistem mudanças de detalhe visíveis e cintilação na folhagem. |

## Edição e validação

A cena principal instancia region.scn, gerada por bake.gd. Os setores e grupos podem ser inspecionados nessa cena. Para refazer a base execute `node tools/kanto.cjs`, depois rode a Godot 4.8 com `--script world/kanto/bake.gd` na raiz, em modo gráfico. O gerador sobrescreve region.scn. Em modo headless, as transformações das instâncias se perderam no teste. O script impostors.gd produz as imagens distantes a partir dos glTF e só precisa ser executado caso eles mudem. Para repetir as capturas use `--resolution 960x540 -- capture`.

Os modelos originais permanecem em assets/vegetacao/nature/glTF. A prioridade foi manter as texturas do kit e usar as malhas de folhas, arbustos, flores, seixos maiores e grama em lotes. Modular Cliffs foi descartado da composição por seu acabamento. O céu e a água usam recursos próprios. Os setores são carregados juntos. Há colisão no terreno, passarelas, volumes das casas e em parte das estruturas. A câmera atravessa geometria. Ainda falta percorrer a malha com uma cápsula, validar inclinações e resolver interseções menores, colisões de rochas, troncos e acessos. A caverna é uma entrada cenográfica. A arquitetura ainda repete fachadas e o terreno precisa de acabamento nas escarpas e transições.


## Ampliação e revisão ambiental

A área de 12 km² inclui cerca de 6,20 km² de terra acima da água, estimados pela malha. A escala é uma escolha de projeto. A amostragem de 5 m mantém o número de vértices e o custo das colisões do terreno. O relevo fino depende dos materiais. Os objetos e a cidade mantêm a escala local. As trilhas têm mais espaço e as copas ocupam uma fração menor da vista aérea.

- SDS_Vale_Platos_Caminhos.png orientou o contraste entre patamares rochosos e encostas suaves. O gerador protege escarpas, suaviza o solo, limita a diferença de altura entre amostras vizinhas e contorna a encosta junto à caverna. A praça fica nivelada.
- Pokemon_Selva_Estratificada.png orientou a variação de altura e os estratos baixos. O espaçamento mínimo observado entre troncos na distribuição automática foi de 7,40 m. A vegetação rasteira reforça as bordas. Reservas circulares aproximam o espaço ocupado por plantas e pedras. As copas podem se tocar.
- SDS_Mina_Pontes_Madeira.png e SDS_Canal_Urbano_Passarelas.png mostram passagens com estrutura de madeira, alvenaria e pontos de luz. O módulo original da Enseada foi modelado via Blender MCP com vãos de 12 m, pilares de pedra, treliças, arcos, guarda-corpos verde-petróleo, faixas douradas e lanternas. O piso foi dividido em 32 tábuas por vão. [Fonte Blender](../../blender/projects/enseada.py) e [modelo](../../world/kanto/enseada.glb).
- A primeira vista de travessia mostrou solo atravessando o piso. A revisão rebaixou o terreno sob os vãos e recuou as extremidades junto às curvas. A verificação em 201 seções transversais por travessia, com amostras a cada 25 cm de largura, encontrou o terreno abaixo dos quatro tabuleiros. [Vista de passagem](vistas/8.png) e [perfil](vistas/9.png).

A medição com node tools/check_grade.cjs e o arquivo anterior como segundo argumento compara os mesmos 4.420 pontos baixos junto ao eixo das trilhas, entre 1 e 23 m de altitude nas duas versões. O percentil 95 caiu de 34,2° para 6,7°. O máximo atual nessa amostra é de 16,6°. Ainda há desníveis abruptos perto de escarpas, margens e fora das rotas. Esta verificação geométrica não certifica navegação a pé em toda a região.

## Desempenho

Godot 4.8 estável, Vulkan Forward+, Radeon RX 550, 960 × 540, seis quadros de aquecimento e vinte cronometrados por câmera fixa. Foram agrupadas 50.298 instâncias de vegetação e pedras, incluindo 12.456 árvores de distribuição automática. Os modelos detalhados cedem lugar às projeções das copas por lote a 48 m. A vista aérea chega a 4.993 chamadas de desenho. Falta medir a travessia prolongada e resoluções maiores.

| Vista | FPS |
|---|---:|
| [Ilha](vistas/0.png) | 59,6 |
| [Praça](vistas/1.png) | 63,8 |
| [Cratera](vistas/2.png) | 59,8 |
| [Pântano](vistas/3.png) | 59,8 |
| [Arquipélago](vistas/4.png) | 65,0 |
| [Caverna](vistas/5.png) | 42,3 |
| [Escarpas](vistas/6.png) | 62,8 |
| [Trilha](vistas/7.png) | 60,0 |
| [Travessia](vistas/8.png) | 60,9 |
| [Arcos](vistas/9.png) | 62,1 |

## Trilhas e cobertura do solo

Na revisão de 16/12, consultei SDS_Estrada_Entrada_Cidade.jpg, SDS_Trilha_Vila_Montanhas.jpg, SDS_Clareira_Flores_Coloridas.jpg e Pokemon_Selva_Estratificada.png. Adotei terra quente, centro aberto, cobertura verde baixa e flores como pontos de cor. A passagem da copa para o solo mantém as espécies do MegaKit. Reduzi o tamanho da vegetação rasteira existente e reutilizei três variantes de Pebble_Round em grupos irregulares. A segunda passagem suavizou a cor da grama e acrescentou curvas às trilhas rurais.

O [script Blender](../../blender/projects/trilhas.py) cria cerca, placa e tufo de relva. A madeira chanfrada e os detalhes verde-petróleo e dourados retomam a ponte. As placas são decorativas. O gerador posicionou 470 peças entre placas e trechos de cerca. A cobertura móvel usa 30.625 tufos em um MultiMesh, com vento, interpolação das alturas do solo e redução gradual até 49 metros. O shader do solo gera textura procedural com marcas de passagem. A máscara deriva de routes.json, gerado por tools/kanto.cjs.

Na medição mais recente em 960 × 540 as dez vistas variaram entre 41 e 66 FPS. A trilha chegou a 64 FPS na câmera fixa. A tabela acima corresponde à versão anterior. A tecla 8 abre a [vista revisada](vistas/7.png).

## Flora e distância de desenho — 16/12/2026

Consultei o catálogo e a análise de identidade em REFERENCIAS_VISUAIS. Em SDS_Clareira_Flores_Coloridas.jpg, flores baixas em pequenos grupos dão cor ao verde contínuo. Em SDS_Trilha_Vila_Montanhas.jpg, a faixa clara do caminho continua legível entre massas de copa de diferentes alturas. Em Pokemon_Selva_Estratificada.png, folhas largas no primeiro plano formam uma camada abaixo dos troncos altos. Mantive as bordas permeáveis, os verdes amarelados ao sol e pequenas manchas rosa e amarelo.

Blender MCP, receita em blender/projects/flora.py. Derivações do Stylized Nature MegaKit de Quaternius (CC0). Vale amplia a ramificação baixa da CommonTree_2, Brisa abre lateralmente a CommonTree_3 e Serra alonga a silhueta cônica da Pine_2. Preservadas casca e folhas recortadas. Leque sobrepõe frondes em alturas diferentes, Roseta abre folhas junto ao solo, Aurora e Sol variam ângulos e alturas das hastes. Os originais continuam intactos.

Revisão em [pares sob a mesma luz](vistas/comparacao.png), original à esquerda de cada variante, enquadramento ajustado por modelo. Conferi a primeira árvore antes de continuar. A copa assimétrica manteve a textura e a proporção dos ramos. Conferi a escala no [caminho](vistas/passagem.png). As flores ficam abaixo das copas e deixam o centro livre.

A relva densa diminui entre 34 e 49 m, com outra camada entre 18 e 135 m. A troca por lote de árvores usa o centro dos limites entre 72 e 88 m. Três vistas ortográficas fixas cruzadas preservam a orientação de cada árvore, com perda de profundidade em ângulos oblíquos. Gerar atlas com impostors.gd, importar e executar bake.gd com GPU. Para repetir o teste de movimento, executar test_trilha.gd. RX 550, Forward+, 960 × 540, dez amostras de 20 quadros entre 59 e 65 FPS e percurso de 180 quadros a 59,8 FPS.

## Serras de calcário e colinas do interior

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md, categoria 02_Terrenos_Planaltos_Trilhas. SDS_Vale_Platos_Caminhos.png orientou a alternância entre prados largos e degraus de rocha clara com árvores pequenas em relação à escarpa. SDS_Trilha_Rocha_Fraturada.png orientou as quebras assimétricas das lajes. Mantive os tons escuros no vulcão.

Os três anexos codex-clipboard-ad51f7c2-c4f8-437c-916c-edf3836251de.png, codex-clipboard-f66be1c3-0676-45db-b5cb-eecfff7e8fac.png e codex-clipboard-a1e0c82c-890f-4b80-b91e-623bf422aff7.png orientaram respectivamente os caminhos em curva, as fendas com sombra azulada e os topos verdes com grupos de flores. As alturas são escolhas do projeto.

Modelei Laje0 a Laje4 no Blender MCP com blender/projects/serra.py. Na revisão, as primeiras bases pareciam suspensas e lisas. Ampliei a porção enterrada, inclinei as fraturas e misturei normais das faces com as suavizadas. Removi faixas periódicas do material. A vegetação da rampa agora reduz gradualmente com a inclinação. As lajes têm colisão convexa aproximada. O gramado com folhas cresce no terreno, enquanto as pedras têm cobertura verde no material.

Para gerar, executar node tools/kanto.cjs, importar os GLB e executar world/kanto/bake.gd com GPU. Conferir com node tools/check_serras.cjs e world/kanto/test_serra.gd. São 18 trajetos com ganho de 18 a 92 m e inclinação central máxima amostrada de 26°. As 11916 consultas verticais no centro e a 1 m de cada lado atingiram o solo. O teste não simula um personagem. As trilhas são locais e nem todas começam na estrada principal.

[F1 Colina central](vistas/10.png) · [F2 Serra oeste](vistas/11.png) · [F3 Subida](vistas/12.png)

## Revisão das escarpas contínuas

Consultei novamente CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md, categoria 02_Terrenos_Planaltos_Trilhas. Em SDS_Vale_Platos_Caminhos.png e no primeiro anexo da seção anterior, as bancadas de pedra clara se estendem por várias copas. Em SDS_Trilha_Rocha_Fraturada.png, planos quebrados marcam o contorno. Os anexos 2 e 3 orientaram as juntas oblíquas, bases largas em sombra azul e transições de rocha para capim nos ressaltos.

No Blender MCP, blender/projects/estratos.py gera Estrato0 a Estrato11 com frentes de 5 a 10 divisões. Em bake.gd, 895 faixas de 26 a 59 m seguem as cotas locais, com pontas enterradas e colisão triangular. Preservados os arquivos Laje originais. O terreno e a rocha compartilham o material de calcário em coordenadas mundiais.

Na primeira comparação a base da pedra ainda estreitava e as faces pareciam redondas. Na segunda modelagem ampliei o pé, introduzi novas quebras de inclinação e revi o contraste das juntas. A [comparação](vistas/revisao_serra.png) usa os mesmos enquadramentos da colina e da serra oeste. Ainda há trechos lisos entre formações. Em test_serra.gd as 11916 consultas atingiram o solo. A última amostra de 20 quadros por vista em 960 × 540 mediu 62,4, 63,0 e 60,8 FPS em F1, F2 e F3. A medição anterior de F3 ficou em 48,7 FPS.

## Paredões integrados à malha

O anexo codex-clipboard-be2890c9-2e04-4e1c-b890-1aee7aa314df.png mostra o defeito anterior. As faces avançavam sobre o terreno com uma cobertura verde por peça. Comparei os testes com os quatro anexos seguintes e revisei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md, categoria 02_Terrenos_Planaltos_Trilhas, SDS_Vale_Platos_Caminhos.png e SDS_Trilha_Rocha_Fraturada.png.

- codex-clipboard-cbf88374-1dfa-42af-8968-0f349f940c1e.png orientou a escala das bancadas, largas o bastante para árvores e caminhos sobre o terreno.
- codex-clipboard-1232264c-66d2-46e5-b2f1-b4728d9371e7.png orientou os perfis altos e assimétricos de calcário claro.
- codex-clipboard-f44f38cd-9fe7-43c6-b54e-6577afc5ddb3.png orientou as rampas verdes que conectam os níveis e as fraturas inclinadas.
- codex-clipboard-b7b98bae-47a2-4c51-a398-76a36569e657.png orientou os planos de rocha com sombra azul, fendas irregulares e vegetação concentrada no chão dos platôs.

As 895 faixas anteriores foram retiradas da cena. Os originais GLB permanecem disponíveis. A malha contínua passa de 5 para 1,25 m em 68169 células. O relevo refinado também alimenta a colisão, a posição da vegetação e o shader da relva. A câmera F4 mostra o encontro da borda com o topo e F5 mostra a base.

1. [Malha inicial](vistas/parede_1_11.png) eliminou as tampas, mas deixou a pedra lisa.
2. [Teste de fraturas](vistas/parede_2_13.png) expôs linhas horizontais longas.
3. [Cristas variáveis](vistas/parede_3_13.png) introduziram quebras na altura e na largura das faces.
4. [Planos e sombras](vistas/parede_4_11.png) deram volume à pedra. Ainda havia pequenas ilhas verdes.
5. [Amostragem por eixo](vistas/parede_5_13.png) ainda falhou nas dobras diagonais.
6. [Revisão final](vistas/parede_comparativo.png) considera as alturas mínima e máxima em oito direções. A estrutura continua sendo um mapa de alturas, com uma única superfície por posição horizontal. Saliências suspensas e grutas não são geradas por esse método.

Para reproduzir, executar node tools/kanto.cjs, que chama tools/serras.cjs e tools/paredoes.cjs. Manter relevo.bin e malha.bin junto de terrain.bin. Executar world/kanto/bake.gd na Godot com GPU. Validar com node tools/check_serras.cjs e world/kanto/test_serra.gd.

## Expansão da costa e caldeira — 17/12/2026

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md e as imagens de orientação codex-clipboard-c25c4775-0406-45fd-8712-f2fea1a5f226.png e codex-clipboard-78d2f16f-aff8-494d-938d-02fcc4d44c07.png. Em Pokemon_Paredoes_Costeiros.png observei o verde sobre as margens rochosas. Mantive a costa da cidade baixa e voltada para o mar. SDS_Deserto_Nevoa_Quente.png e SDS_Oasis_Ruinas_Deserto.png orientaram as grandes superfícies de areia dourada com sombras quentes e formações em grupos. Pokemon_Caverna_Lava.png orientou o contraste alaranjado da lava com a rocha escura. A escala e a silhueta do cone são próprias.

Ampliei a terra firme dentro dos limites oceânicos. A contagem de amostras acima do mar na grade de 5 m passou de 6,197 para 6,636 km². Em X zero, o litoral da cidade avançou de Z 1065 a 1265 e a costa norte de -1225 a -1450. A cratera mudou de (-30,-885) para (-30,-1085). O centro urbano permanece a 8 m.

Na primeira captura o basalto se confundia com a base e a lava se aproximava da estrada. A revisão destacou nervuras de basalto, reforçou dunas, recuou o braço sudoeste e suavizou a passagem do mar raso ao profundo. tools/caldera.cjs produz magma.bin via node tools/kanto.cjs. A lava é um efeito visual animado. node tools/check_caldera.cjs mede os dois eixos de estrada e a ausência de lava em faixas de 9 m de cada lado. Os eixos têm 594 e 450 m e máximos amostrados de 5 e 2,8 graus.

[F6 Caldeira](vistas/15.png) · [F7 Costa da cidade](vistas/16.png) · [F8 Dunas](vistas/17.png) · [F9 Basalto](vistas/18.png)

## Deserto atrás do vulcão — 17/12/2026

O anexo codex-clipboard-abff9be1-52bd-4dbb-81d0-dfaafdacc2d1.png define a direção da expansão, com a cratera ao fundo. Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. SDS_Deserto_Nevoa_Quente.png orientou as massas de areia dourada e sombras quentes. SDS_Oasis_Ruinas_Deserto.png orientou o contraste do lago com as formações de arenito. Usei uma península original com dunas mais baixas que as mesas e transição para cinzas ao sul.

Na [primeira versão](vistas/dunas_1_20.png) as cristas pareciam degraus rochosos. Suavizei a altura da areia e separei seu material do arenito. [F10 panorâmica](vistas/19.png) e [F11 lago](vistas/20.png). A malha avança até Z -2500 com água além do litoral. Na linha central a costa passou de -1450 para -2110 m. A contagem na grade de 5 m indica ganho de 0,92 km².

node tools/kanto.cjs chama tools/dunas.cjs e gera dunas.bin. Gerar region.scn com bake.gd em modo gráfico. node tools/check_dunas.cjs verifica passagem terrestre pelo flanco em amostras de 5 m. O teste não simula personagem.

## Rota das Pegadas — 17/12/2026

Consultei o catálogo e a análise de identidade em REFERENCIAS_VISUAIS antes da modelagem. Em SDS_Vila_Telhados_Jardins.png, os telhados recortados e vigas escuras contrastam com reboco claro. Apliquei essa separação no moinho de cerca de 19 m, com beirais sobrepostos e pás de lona. Em Pokemon_Torre_Integrada_A_Costa.png, a torre vertical organiza a vista ampla do mar. Para esse papel criei um farol de faixas vermelhas com galeria metálica. SDS_Oasis_Ruinas_Deserto.png orientou o uso de pilares junto ao lago, e SDS_Ruina_Luz_Violeta.png sugeriu cristais luminosos como detalhe. O astrolábio tem aros cruzados em azul e ouro e um núcleo turquesa. A copa rosa em vários níveis de SDS_Arvore_Marco_Copa_Rosa.png orientou o marco da colina.

Arquivos-fonte em blender/projects/marcos.py, executado com Blender MCP. Os 14 GLB em world/kanto incluem as peças móveis e os detalhes separados. Pomar e Florada adaptam CommonTree_1, CommonTree_2 e CommonTree_4 do Stylized Nature MegaKit de Quaternius, CC0. Os demais modelos foram construídos para o projeto. A pegada de três dedos identifica pontos de observação de criaturas. A composição é ambiental, sem inventário, coleta ou interação com os ovos.

Atalhos Shift com números da fileira superior. [1 Moinho](vistas/21.png), [2 Portal](vistas/22.png), [3 Farol](vistas/23.png), [4 Astrolábio](vistas/24.png), [5 Florada](vistas/25.png), [6 Ninho](vistas/26.png) e [7 Posto de campo](vistas/27.png).

Revisão na Godot. Afastada a vegetação da vista do moinho, reajustado o enquadramento da torre e corrigido o eixo local das velas. Os geodos variam em tamanho. O acesso ao astrolábio recebeu degraus. As clareiras respeitam os limites da máscara de grama. Em world/kanto/test_marcos.gd, 30 raios cruzaram os portais sem bloqueio. As pás completaram uma volta simulada em 360 passos com eixo estável. O conjunto tem 61 instâncias visuais e 36 corpos estáticos. Para renovar as capturas executar a cena principal com os parâmetros de usuário capture marcos.

## Centro Pegadas — 17/12/2026

Consultei o catálogo, ANALISE_IDENTIDADE_VISUAL.md e SDS_Vila_Telhados_Jardins.png para a hierarquia de beirais e recortes de fachada. A prévia de [Lets Go! Pokecenter de pbrady5](https://sketchfab.com/3d-models/lets-go-pokecenter-3aa8179745194791a166cfe594dcf896) orientou o volume baixo, o telhado vermelho curvo e a entrada azul. Não importei a malha nem as texturas dessa referência. Criei no Blender MCP o emblema de pegada, o exterior, as portas e o interior original com atendimento, observação e espera. Fonte em blender/projects/centro.py.

A clínica substitui o cilindro provisório na posição (0, 8, 680). A cena usa Centro.glb, Recepcao.glb e FolhaPorta.glb. A abertura responde à câmera de exploração. test_centro.gd verificou 12 raios livres na entrada e na saída e 12 bloqueados a cada fechamento. Reposicionei a sinalização e ampliei o campo de visão no interior para 68 graus. Capturas com Shift + [8](vistas/28.png), [9](vistas/29.png) e [0](vistas/30.png). As estações são cenográficas.

## Centro Pokémon — revisão visual

A referência fornecida codex-clipboard-d730ca16-3779-499d-a4d2-81f00ffadb34.png mostra uma esfera vermelha e branca com faixa escura e botão circular na praça de Kanto. A adaptação em blender/projects/centro.py usa o mesmo motivo em relevo na fachada, na parede e no balcão, em seis esferas nos suportes e em um disco no piso. Mantive a hierarquia de materiais da revisão anterior e consultei novamente o catálogo, a análise e SDS_Vila_Telhados_Jardins.png. A cena agora usa o nó CentroPokemon e o letreiro CENTRO POKÉMON. A seção anterior descreve a primeira versão.

Conferi [fachada](vistas/28.png), [recepção](vistas/29.png), [espera](vistas/30.png) e [piso](vistas/31.png). F12 enquadra o piso. Teste de passagem sem bloqueios nos dois ciclos de abertura e 12 raios interceptados a cada fechamento. A recuperação das criaturas continua sem implementação.

## Centro Pokémon — interior revisado

Consultei CATALOGO_VISUAL.html, ANALISE_IDENTIDADE_VISUAL.md e SDS_Vila_Telhados_Jardins.png. A referência exterior orientou o contraste entre madeira, superfícies claras e molduras escuras. A disposição interna foi criada para o projeto. Mantive a escala das seis Pokébolas e o emblema adaptado do mapa enviado. O forro claro, as ripas, as faixas de luz e os painéis marcam três áreas sem fechar o corredor.

Revisão no Blender MCP em blender/projects/centro.py. A mesa foi recuada 36 cm e o dispensador virou para o corredor. No teste final de world/kanto/test_centro.gd os 54 raios de circulação ficaram livres, assim como os 12 raios em cada abertura das portas. Os quatro monitores usam monitor.gdshader com traçado ilustrativo. Não há cura ou compra. [Comparação](vistas/centro_comparacao.png), [espera](vistas/32.png) e [cuidados](vistas/33.png).

## Praça e quadra dos treinadores

Consultei REFERENCIAS_VISUAIS/CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. Em SDS_Praca_Fonte_Central.png, anéis claros em degraus cercam um monumento alto com espaço para circulação. Em SDS_Trilha_Vila_Montanhas.jpg, a madeira escura emoldura cores quentes e vegetação baixa junto à trilha. Adaptei a esfera vermelha e branca do mapa enviado (codex-clipboard-d730ca16-3779-499d-a4d2-81f00ffadb34.png) ao pedestal com detalhes dourados, água turquesa e doze arcos. O raio de 9 m deixa uma volta livre antes dos bancos de madeira a 17 m. A quadra de 17 × 25 m tem linhas claras sobre verde, cantos arredondados e a mesma esfera nos quatro cantos. Os portais e as bandeiras mantêm a silhueta existente.

Modelagem no Blender MCP em blender/projects/rota_pokemon.py. Integração em world/kanto/rota_pokemon.gd e bake.gd. Revisão das vistas Alt + 3 a 6 na Godot. A câmera inicial foi deslocada para separar a fonte do emblema do Centro. A quadra conserva o piso livre e os bancos ficam fora das linhas. test_praca.gd confirmou duas superfícies com shader e 77 raios livres. test_marcos.gd confirmou 30 raios livres nos portais. Os elementos são cenográficos.

[Praça](vistas/34.png) · [Quadra](vistas/35.png) · [Portal](vistas/36.png) · [Fonte](vistas/37.png)

## Bairro e laboratório de pesquisa

Consultei REFERENCIAS_VISUAIS/CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. Em SDS_Vila_Telhados_Jardins.png observei empenas altas, beirais marcados, paredes claras, jardins e volumes escalonados. Em SDS_Praca_Fonte_Central.png observei os tons de pedra, a circulação circular e as bordas contrastantes. A análise local indica que faltam exemplos de vilas de Winds and Waves. Usei as páginas de [Pallet](https://bulbapedia.bulbagarden.net/wiki/Pallet_Town), [Viridian](https://bulbapedia.bulbagarden.net/wiki/Viridian_City) e [laboratório](https://bulbapedia.bulbagarden.net/wiki/Professor_Oak%27s_Laboratory) como referências textuais de Kanto, incluindo a mesa com três Pokébolas. O símbolo deriva do mapa enviado codex-clipboard-d730ca16-3779-499d-a4d2-81f00ffadb34.png.

O Blender MCP gerou seis fachadas originais com larguras entre 7,7 e 8,87 m, um ou dois pavimentos e coberturas coloridas. As doze casas têm exteriores. Dois lotes deram lugar a uma estação de pesquisa com cúpula, bancada aberta e alas fechadas. Receita em blender/projects/bairro.py, implantação em world/kanto/bairro.gd, pisos em land.gdshader. O arquivo vila.glb permanece preservado.

Na revisão em Godot, corrigi os enquadramentos para deixar a cúpula e as entradas visíveis, alinhei a pintura das travessias e suavizei a passagem para a terra das rotas. Os testes da praça e do Centro não indicaram obstrução nas passagens abertas. [Laboratório](vistas/38.png), [casas](vistas/39.png), [cidade](vistas/40.png), [bancada](vistas/41.png), [sobrado](vistas/42.png).

## Céu e mar em tempo de execução

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. Pokemon_Torre_Integrada_A_Costa.png mostra verde turquesa junto à ilha, azul profundo e recifes visíveis. SDS_Curso_Agua_Ruinas_Vegetadas.png apresenta céu azul com nuvens claras em camadas, com a vegetação em primeiro plano. A adaptação mantém a silhueta das margens, usa ondas mais baixas na costa e transição de profundidade pelo relevo. O céu diurno usa nuvens em meia resolução e reflexos simplificados.

A cena main_world.tscn aplica clima.gd ao iniciar, inclusive após gerar region.scn novamente. ondas.gdshader deriva do shader de Lesus. ceu_dia.gdshader e dia.tres derivam do pacote Stylized Sky de Gotibo / GDQuest. Fontes, créditos e licenças em ../ASSETS.md. A fonte da praça preserva o material próprio.

Na revisão da ponte e do arquipélago, o plano distante foi rebaixado para eliminar manchas sob as ondas. Testes em 1152 × 648 com Alt + F1 a Alt + F4. [Ponte](vistas/43.png), [arquipélago](vistas/44.png), [moinho](vistas/45.png), [farol](vistas/46.png).

## Desempenho do céu e do arquipélago

Revisei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md com Pokemon_Torre_Integrada_A_Costa.png e SDS_Curso_Agua_Ruinas_Vegetadas.png. Priorizei recifes turquesa distinguíveis do mar profundo, transparência perto da areia e nuvens claras em camadas. A silhueta das ilhas e os materiais de perto orientaram a revisão.

O gerador bake.gd inclui índices de detalhe em lod_setores.gd com base no relevo e na profundidade do mar. O material próximo mantém as ondas, a espuma, o fundo real e as cáusticas. Entre 85 e 135 m ele passa para uma aproximação do fundo. Fora desse alcance os setores podem deixar de consultar a imagem e a profundidade da câmera. As nuvens continuam animadas com as mesmas amostras verticais, agora com uma passagem a um quarto da resolução linear e reaproveitamento de uma amostra de sombra. Os contornos ficam mais suaves. A revisão eliminou uma fresta no horizonte e descartou uma redução que ocultava um trecho da ponte.

Para repetir na raiz, execute Godot com `--resolution 1280x720 --disable-vsync -- perfil repetir`. Cada vista aguarda 40 quadros e mede os 60 seguintes. O parâmetro opcional `isolar` testa sem céu, sem mar e sem ambos. As vistas 44, 0 e 43 correspondem ao arquipélago, mapa e ponte.

[Ilhas antes](vistas/144.png) e [depois](vistas/244.png) · [Mapa antes](vistas/100.png) e [depois](vistas/200.png) · [Ponte antes](vistas/143.png) e [depois](vistas/243.png)
Na RX 550 em 1280 × 720, uma medição inicial e mediana de três finais em FPS. Ilhas 29,6 → 54,3. Mapa 27,8 → 75,4. Ponte 41,3 → 47,7.

## Segunda revisão de desempenho da ponte e das ilhas

Consultei CATALOGO_VISUAL.html, ANALISE_IDENTIDADE_VISUAL.md, Pokemon_Torre_Integrada_A_Costa.png e SDS_Curso_Agua_Ruinas_Vegetadas.png. Comparei os arcos, os pilares, as sombras, a espuma, a transição turquesa nos recifes e as nuvens claras. O [comparador de capturas](comparar_mar.html) usa 243, 244 e 200 para a versão anterior e 343, 344 e 300 para a atual. O tempo das animações varia entre capturas.

O padrão do projeto passou para Vulkan Forward Mobile na RX 550. É possível testar a alternativa com o argumento de execução --rendering-method forward_plus. As quatro divisões de sombra originais foram mantidas. O céu usa um relógio global para mover as nuvens sem recalcular o gradiente fixo dos reflexos. Opacidade e iluminação ocupam dois canais de cor da passagem intermediária para evitar blocos claros no céu. As vistas complementares incluíram praça, recepção, trilha, vulcão e outro ângulo da ponte. A recepção ficou em 48,5 FPS no teste complementar.

Para reproduzir, execute Godot com `--resolution 1280x720 --disable-vsync -- perfil repetir movimento`. Medianas de três séries de 60 quadros após 40 de aquecimento. Ponte 47,7 → 91,2 FPS, ilhas 54,3 → 102,9 e mapa 75,4 → 143,2. Nos percursos de 240 quadros, a ponte teve 92,5 FPS com percentil 95 de 11,47 ms e máximo de 12,39 ms. O arquipélago teve 100,2 FPS com percentil 95 de 10,73 ms e máximo de 11,65 ms. Estes resultados valem para as vistas e trajetos testados.

## Otimização geral e comparação das 47 vistas

Revisei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. SDS_Praca_Fonte_Central.png orienta a leitura dos anéis de pedra em escala urbana. SDS_Trilha_Vila_Montanhas.jpg e SDS_Vila_Telhados_Jardins.png mostram caminhos livres, copas densas, paredes claras e jardins junto às casas. Na comparação foram preservados o contorno das copas, a densidade da grama, a escala das fachadas e os materiais da recepção. Não houve criação de modelos. As sombras têm duas divisões e atlas de 2048, com pequenas diferenças de nitidez.

O Centro usa a camada 2 para restringir o desenho quando as paredes e a porta escondem o exterior. test_visibilidade.gd verifica a porta aberta nos dois sentidos da câmera, o fechamento e a saída. O teste dos corredores registrou 54 raios sem bloqueio. O shader de grama evita amostras fora do campo de visão e a casca opaca no pomar e nas árvores floridas dispensa teste de transparência. A versão com lotes menores de grama e a iluminação por vértice nas folhas não melhoraram os resultados e foram descartadas.

[Comparador de desempenho e capturas](comparar_mundo.html). Em 1280 × 720, medição inicial e final com 23 quadros de aquecimento e 36 medidos por vista, GPU RX 550. Comando final na raiz do projeto com os argumentos `--resolution 1280x720 --disable-vsync -- perfil geral`. Índices 500 a 546 registram a referência inicial e 600 a 646 a versão final. As médias iguais ou superiores a 60 FPS passaram de 39 para 46 das 47 vistas. A vista 26 no pomar ficou em 54,4 FPS. Os testes em vistas fixas não garantem mínimos durante a exploração.

## Pomar

Consultei REFERENCIAS_VISUAIS/CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. Em SDS_Trilha_Vila_Montanhas.jpg, a relva clara acompanha o caminho sem tapar a leitura do chão. Em SDS_Arvore_Marco_Copa_Rosa.png, a silhueta das copas domina a leitura à distância. Preservei as dimensões dos troncos, a distribuição de frutos e a paleta verde com acentos quentes do pomar local.

O gerador tools/pomar.cjs mede a cobertura visível da folhagem de Pomar.glb em 48 projeções, mantendo 1.052 dos 2.022 cartões. Gerar com node tools/pomar.cjs na raiz e importar na Godot. PomarCopa.glb compartilha os materiais do original por meio de clima.gd. Os detalhes entre folhas mudam ligeiramente. A grama usa dois modelos de grade e oito orientações, com margem para o vento e retorno à grade inteira fora do pomar. O piso plano pula cálculos de outros biomas. test_pomar.gd inspeciona 16 ângulos e verifica o retorno das duas grades ao sair. Não vi falhas nas laterais das capturas.

[Comparador do pomar](comparar_pomar.html). RX 550, 1280 × 720, sem VSync, argumentos `-- perfil pomar repetir movimento`. A vista 26 passou de 55,1 FPS na primeira medição para 64,5 FPS de mediana em três medições. No trajeto de 240 quadros, média de 58,9 para 69,7 FPS e percentil 95 de 18,825 para 16,334 ms. O maior tempo de quadro da última execução foi 16,551 ms. O giro e os testes fixos não cobrem todas as trajetórias.


## Deserto atrás da caldeira

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. Em Água, SDS_Oasis_Ruinas_Deserto.png mostra uma depressão azul-esverdeada pequena em relação à extensão de areia e afloramentos ocres de topo largo. Em Atmosfera, SDS_Deserto_Nevoa_Quente.png mostra planos quentes com contraste menor ao fundo. Em Arquitetura, Pokemon_Torre_Integrada_A_Costa.png mostra uma costa recortada e água em tons de turquesa até azul profundo. Aproveitei somente a relação entre margem e profundidade dessa última referência.

A extensão original usa cristas de areia irregulares, grupos assimétricos de arenito e corredores baixos. A primeira versão deixou duas enseadas entre o vulcão e as dunas (vistas/deserto_etapa1.png). A segunda estendeu os flancos com transição por altitude. O horizonte acompanha o novo limite de Z em -3000 m.

Na grade de 5 m a costa central passou de -2110 para -2825 m e a área seca ganhou aproximadamente 3,85 km². O maior salto de profundidade entre as linhas -301 e -300 caiu de 13,30 para 0,55 m. Os centros da cratera e do oásis conservaram as alturas originais. Executar node tools/check_dunas.cjs para conferir o corredor terrestre e a ausência de mar no retângulo central do enquadramento. Alt+F5, Alt+F6 e Alt+F7 mostram a vista aérea, a costa e o arenito.
Revisão das vistas 47–49 na Godot. As duas enseadas internas deram lugar a dunas, com mar ainda visível nas extremidades superiores da vista 47. O panorama mostra a costa contínua sem a linha reta anterior. O oásis permanece o contraste frio entre morros de arenito e areia clara.

## Revisão das árvores criadas no Blender

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md, com foco em vegetação e silhueta. Em SDS_Arvore_Marco_Copa_Rosa.png, o tronco escuro se abre em vários ramos curvos sob massas rosadas arredondadas. A escala maior destaca o marco entre árvores verdes menores. Mantive o contraste, a hierarquia de escala da Florada e as texturas do Stylized Nature MegaKit já usado no projeto.

A deformação quadrática do Pomar e da Florada esticava as extremidades da copa. A curvatura agora termina antes das primeiras folhas. Os cachos partem do centro de faces da folhagem, com espaçamento mínimo por ramo. O PomarCopa foi recalculado com a mesma seleção de 52% dos planos de folhagem. Nas variantes Vale, Brisa e Serra, a inclinação se estabiliza na altura das folhas. Foram recalculados os três atlas de distância.

Reprodução no Blender em segundo plano com blender/projects/arvores.py e blender/projects/flora.py -- --trees. Em seguida executar node tools/pomar.cjs, importar na Godot, executar world/kanto/impostors.gd -- trees e reimportar antes de executar world/kanto/bake.gd.

Em vistas/arvores.png, da esquerda para a direita, Florada, Pomar, Vale, Brisa e Serra. As três vistas de tools/revisar_arvores.gd mostram copas compactas e o perfil cônico preservado no pinheiro, sem os alongamentos dos prints.
A revisão de tools/conferir_pomar.gd na cena principal gerou vistas/arvores_mapa.png. Nas seis Floradas e nove frutíferas não observei as copas esticadas. Os nove conjuntos de frutos coincidiram em posição, escala e rotação com suas árvores.

## Névoa de distância

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md, categoria 08_Atmosfera_Iluminacao. SDS_Ruina_Profundidade_Azul.png separa as silhuetas em tons frios e SDS_Deserto_Nevoa_Quente.png reduz o contraste em profundidade. O print c9f78adc do usuário orientou a escala panorâmica, o azul claro no horizonte e a manutenção do contraste nas superfícies próximas. Usei névoa por profundidade no ambiente externo, com o tom da base do céu. A primeira versão apagava ilhas em excesso. A revisão ampliou a profundidade útil e preservou as silhuetas da costa. Marcos além do alcance, como o vulcão visto das ilhas, deixam de aparecer.

Em altura baixa a névoa começa em 42 m e atinge a cor de fundo em 1070 m. O plano de corte fica 55 m adiante. Acima de 65 m o alcance cresce para manter a navegação aérea. Limiar de LOD de 1,65 pixels. Comparação com --resolution 1280x720 --disable-vsync -- perfil nevoa original e depois -- perfil nevoa final. Capturas 7xx e 8xx em vistas. RX 550, 40 quadros de aquecimento e 60 de amostra por câmera. FPS antes e depois na sequência das vistas 44,43,26,13,34,25,0,48 foram 92,2/120, 92,5/96,5, 55,9/59,5, 59,5/66,1, 76,2/84,9, 63,3/69,8, 138,5/133,6 e 146,6/143,9. Medições curtas sujeitas a variação.

## Silhuetas através da névoa

Referências consultadas em CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md, relevo e atmosfera. SDS_Vale_Platos_Caminhos.png mantém o marco alto acima dos planos rochosos e das copas. SDS_Ruina_Profundidade_Azul.png diferencia planos por contraste frio. O print c9f78adc orientou a transição para o ciano no horizonte. Preservei a caldeira e as proporções do próprio mapa em uma grade de 25 m, com variação suave conforme a inclinação e sem texturas, iluminação ou sombras adicionais.

Na primeira revisão, as bases pareciam suspensas. Estendi a transição inferior para 18–80 m e retirei faces traseiras. Conferi as vistas 1044, 1043, 1013 e 1025. A silhueta segue a direção da câmera sem estender o corte do mundo. A camada desaparece nas vistas aéreas com alcance acima de 5700 m. Teste com --resolution 1280x720 --disable-vsync -- perfil nevoa serras. Frente à medição anterior, 120 para 119,5 FPS nas ilhas e 96,5 para 97,4 na ponte. Uma chamada adicional em ambas. A opção sem_serras desativa a camada para comparação.

## Limpeza das trilhas e dunas

Consultei CATALOGO_VISUAL.html e ANALISE_IDENTIDADE_VISUAL.md. Em SDS_Oasis_Ruinas_Deserto.png, a areia ocre ocupa superfícies largas entre volumes maiores. Em SDS_Trilha_Rocha_Fraturada.png, as massas escuras delimitam a passagem e deixam o centro legível. Mantive os perfis estruturais, materiais e escala das formações e reduzi a repetição das pedras pequenas por posição. Preservei as 13 peças do arco da caverna.

tools/test_limpeza.gd registrou 12450 pedras e pedrinhas antes e 2724 depois, incluindo o arco. Monte Rocha passou de 4145 para 361. Removidos 23 objetos e 23 colisões. Conferi as vistas 1224 a 1227 e 1250 contra as anteriores 1124 a 1127 e 1150. O oásis ficou livre de plataforma e cristais, a grama voltou ao pomar e ao local da barraca e as dunas ficaram expostas.

## Escala do Ari, bancos e Centro

Referências consultadas no catálogo e na análise de identidade, categoria 07_Vilas_Arquitetura_Estruturas/Seven_Deadly_Sins_Origin
- SDS_Praca_Fonte_Central.png mostra uma fonte vertical dominante, anéis baixos de pedra clara, madeiras quentes e circulação livre em torno do centro. Mantivemos a hierarquia da praça com bancos horizontais discretos e três tons de madeira fosca, sem emblema.
- SDS_Vila_Telhados_Jardins.png mostra telhados inclinados coloridos, fachadas claras, vigas escuras e vegetação entre os volumes. Preservamos a silhueta arredondada e as cores próprias da clínica. A porta dupla passou a ter 2,60 m de altura para um avatar de cerca de 1,7 m.

Revisão na cena principal em vistas/1511.png a 1515.png. Os 11 bancos medem 1,91 m de largura, o assento chega a 46 cm e o encosto fica abaixo dos ombros. A geometria de colisão compartilhada segue as tábuas. O Centro usa 65% da escala anterior, incluindo portas e recepção. O balcão fica abaixo do peito e a travessia foi testada nos dois sentidos em tools/test_scale.gd. Os GLB de origem estão preservados.

Comparação do retarget em vistas/1509.png e 1510.png. O Ari mantém o esqueleto modular. A conversão em tools/ual.gd remove a torção da pose T, conserva a orientação de repouso do punho em relação ao antebraço e reduz a abertura das pernas na espera. tools/test_pose.gd registra frente, perfil, caminhada e corrida.

## Revisão do Centro com fachada original

Esta revisão substitui a escala global de 65% descrita acima. Mantivemos o volume original, as portas, a cobertura vermelha, a sinalização externa e o piso. A leitura de praça em SDS_Praca_Fonte_Central.png e SDS_Vila_Telhados_Jardins.png, categoria 07_Vilas_Arquitetura_Estruturas, orientou a preservação da silhueta dominante acima dos móveis baixos. As referências mostram fachadas claras, coberturas coloridas e madeira escura. Para o interior usamos as proporções do Ari e o modelo existente do projeto, pois essas vistas externas não documentam uma clínica.

O Blender gerou SalaAri.glb com blender/projects/sala_ari.py. Balcão a 69%, macas a 70%, bancos a 71%, mesa a 72% e máquina a 68%, com pivôs locais e base na cota do piso. O teto, o fundo e as prateleiras de parede continuam na escala arquitetônica. Revisão em vistas/1530.png e 1532.png confirmou alinhamento dos monitores, espaço lateral e balcão abaixo do peito. As colisões de mobiliário, piso e cobertura usam caixas aproximadas. A distância de desenho cai para 24 m apenas quando a câmera interna não vê a saída aberta.

Teste tools/test_lobby.gd a 1280 × 720, RX 550, cena principal. Na entrada, a versão anterior registrou 23,7 FPS e quadro máximo de 393,4 ms. Só com as novas colisões e o novo modelo ainda houve quadro de 187,8 ms. Sem mudar a máscara de câmera e com alcance curto foram 60,6 FPS e 21,9 ms de máximo. A medição é local e inclui a passagem da porta para a recepção.

## Fonte das Marés

Catálogo e análise de identidade, 07_Vilas_Arquitetura_Estruturas/Seven_Deadly_Sins_Origin/SDS_Praca_Fonte_Central.png. A praça de Origin tem anéis concêntricos, pedra cinza clara, incrustações radiais e uma figura alada que concentra a altura. O espelho de água reflete luz quente. Para a praça do Ari, manter a escala horizontal, a borda baixa e o contraste entre pedra clara e fundo escuro. Usar uma flor de pedra com pétalas curvas, filetes de bronze, mosaico azul e quedas de água em vez da escultura da referência.

Revisão na Godot em vistas/1610.png a 1613.png. A praça mantém os anéis baixos em torno da silhueta vertical. A segunda passagem pelo Blender MCP eliminou superfícies duplicadas e suavizou o mosaico. A escala preserva a circulação entre os bancos, com borda de 77 cm. O modelo editável está em blender/projects/FonteMares.blend, cena Fonte das Mares Final. A montagem em mobiliario.gd substitui o modelo antigo ao carregar a praça. A água usa dois espelhos transparentes, oito quedas externas e oito jatos centrais animados por shader, com espuma e 256 gotas instanciadas em até 40 m. Não há simulação de fluidos.

## Laboratório de Campo

Catálogo e análise consultados em 07_Vilas_Arquitetura_Estruturas/Seven_Deadly_Sins_Origin. SDS_Vila_Telhados_Jardins.png mostra telhados inclinados coloridos, volumes claros escalonados, vigas escuras e canteiros. SDS_Praca_Fonte_Central.png mostra o ritmo das fachadas ao redor do marco central. A proposta preserva os tons azul petróleo, coral e marfim da cidade, com alas de duas alturas e uma cúpula central. A referência funcional de Kanto é https://bulbapedia.bulbagarden.net/wiki/Oak%27s_Lab para telas, biblioteca e pesquisa. A planta e o arranjo dos equipamentos são próprios. As referências de Winds and Waves não documentam esse tipo de edifício.

Revisão do Instituto na cena principal. O salão ocupa 18 × 12 m, com diferença de 4,20 m entre os pisos. A altura das bancadas é de 89,5 cm a partir do piso e os assentos chegam a cerca de 50 cm. Os 24 degraus têm 17,5 cm de altura e 27,5 cm de profundidade, com colisão contínua em rampa. A subida fica à direita de quem entra. As imagens 1620, 1633 e 1634 em vistas mostram a fachada e as áreas de trabalho. A referência de telhados e jardins orientou o recorte dos dois frontões e as jardineiras. A cúpula identifica o laboratório no horizonte. Após a primeira inspeção, os arbustos e as árvores foram afastados das paredes, o enquadramento próximo foi ampliado e os pisos ganharam detalhes em cerâmica e madeira.

O Blender MCP gerou blender/projects/Instituto.blend e world/kanto/Instituto.glb com o script blender/projects/instituto.py. A cena ativa instala o modelo em world/kanto/instituto.gd por meio de mobiliario.gd. O modelo anterior continua arquivado. Teste de circulação em tools/test_lab.gd com -- playtest, da praça ao atlas e de volta. As telas são efeitos visuais e os móveis são cenográficos.
Monte Rocha — Removidas as 27 peças e quatro colisões da usina cinza de três chaminés na cena e no gerador. Catálogo de arquitetura e análise consultados, incluindo SDS_Vila_Telhados_Jardins.png. Sem construção substituta. Vista 1640 confirma a areia ocre e o relevo originais. Seis sondagens encontraram apenas o solo.

## Serra da Alvorada

Catálogo e análise de identidade consultados antes da expansão. Em 01_Montanhas_Paredoes, Pokemon_Paredoes_Costeiros.png mostra estratos compactos e coroas irregulares. Em 02_Terrenos_Planaltos_Trilhas, SDS_Vale_Platos_Caminhos.png alterna taludes e terraços largos e SDS_Trilha_Rocha_Fraturada.png reserva uma faixa desimpedida entre rochas. Em 03_Florestas_Vegetacao, SDS_Clareira_Vegetacao_Fantastica.png mostra vegetação concentrada nas margens, com luz no centro. A extensão usará uma crista dominante, contrafortes assimétricos, trilha contínua em curva e clareiras entre coníferas do kit existente. A neve azulada, a linha de gelo e o lago são interpretações originais, sem atribuição de um bioma nevado às capturas.
Revisão na cena principal (vistas 1650, 1655, 1656, 1734, 1896 e 1994). A silhueta escalonada mantém a leitura dos paredões e a trilha fica livre entre os pinheiros. Corrigida a transição da profundidade na costa e suavizada a regularidade da subida. O teste tools/test_subida.gd percorreu 1,97 km desde (-207, 1251) até a altitude de 542,57 m sem saltos. Para gerar novamente, executar node tools/alvorada.cjs e depois a Godot com --script tools/bake_alvorada.gd em modo gráfico.
