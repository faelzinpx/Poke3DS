# Análise comparativa da identidade visual

Base: 38 imagens locais identificadas em FONTES_E_CREDITOS.md, consultadas em 16/12/2026. Esta é uma análise dos enquadramentos coletados, não uma descrição exaustiva dos jogos. As propostas para o projeto estão separadas das observações. As imagens de Pokémon provêm de um título em desenvolvimento: screenshots are from a title under development.

## Formas, silhuetas e escala

**Origin — observado:** os patamares do vale em `SDS_Vale_Platos_Caminhos.png` formam degraus largos, com faces claras e superfícies verdes. `SDS_Arcos_Rochosos_Organicos.png` mostra lâminas curvas exageradas que enquadram uma passagem. A árvore de copa rosa e o castelo funcionam como marcos de escala muito superior à vegetação e às construções próximas. Torres, copas e relevos têm contornos reconhecíveis mesmo quando o detalhe interno é reduzido.

**Pokémon — observado:** `Pokemon_Paredoes_Costeiros.png` apresenta paredes compactas com estratos e topos vegetados. Troncos, palmeiras e folhas largas dão identidade tropical às capturas florestais. A torre helicoidal oferece uma silhueta arquitetônica singular em contraste com a costa orgânica. A cachoeira evidencia uma composição de paredão, talude e clareira, com massas contínuas de vegetação.

**Proposta:** construir relevo com massas largas e marcos espaçados; reservar deformações dramáticas para pontos de interesse. Usar personagens ou uma régua de escala do projeto no blockout. As capturas não fornecem medidas métricas: não deduzir alturas exatas de uma perspectiva isolada.

## Materiais e nível de estilização

**Origin — observado:** pedra, madeira, reboco, telha e vegetação são diferenciados por cor, acabamento e recorte. As fachadas em enxaimel, escadarias e canais possuem mais subdivisões e pequenos elementos que as massas de relevo distantes. Ruínas e cavernas acrescentam fragmentos, teias, cristais e materiais emissivos. A fantasia aparece tanto na escala quanto na deformação de árvores, pedras e estruturas.

**Pokémon — observado:** os materiais preservam uma leitura clara: estratos rochosos, folhas largas, areia e água são reconhecíveis sem depender apenas de contornos. Há variação superficial visível nos paredões e na vegetação; não se trata de uma linguagem de faces planas sem textura. A estilização também aparece na simplificação dos volumes, nas cores e na torre de desenho expressivo.

**Proposta:** priorizar volumes legíveis e variação de material controlada. A complexidade arquitetônica de Origin pode orientar pontos habitados, enquanto a leitura de massas e vegetação das capturas de Pokémon pode orientar áreas naturais. Não afirmar, a partir destes PNGs, quais shaders, mapas ou técnicas os jogos usam.

## Paleta e vegetação

**Origin — observado:** verdes claros e amarelos predominam nos campos, com flores rosa e roxo como acentos. A floresta fantástica acrescenta copa rosa e plantas de escala exagerada. O deserto usa areia e pedra ocre com água e palmeiras como contraste. A região de ossadas diferencia-se por cinzas escuros e vermelho; cavernas usam verdes, azuis e violetas localizados.

**Pokémon — observado:** selva e mangue usam verdes variados, desde folhas iluminadas amareladas até sombras profundas. O mar passa de turquesa claro sobre recifes a azuis mais densos; o ambiente submarino combina fundo azul com corais coloridos. Lua, pôr do sol e lava alteram significativamente a paleta aparente. Não tomar essas cores como valores de albedo independentes da iluminação.

**Densidade:** Origin alterna clareiras abertas com vegetação em grupos nas bordas, caminhos e ruínas. Pokémon mostra camadas densas na selva, mangue alagado e clareira aberta diante da cachoeira. Nenhum jogo deve ser resumido por uma única densidade uniforme.

**Proposta:** definir famílias de paleta por região, com uma cor de acento principal e variação de luminosidade. Distribuir árvores e arbustos em grupos de tamanhos diferentes; deixar áreas de respiro para circulação e leitura. Nas áreas tropicais, variar altura, inclinação, folhas largas, palmeiras e vegetação de margem. Evitar espalhar a mesma árvore em uma grade regular.

## Composição e relação entre natureza e construção

**Origin — observado:** o vale conduz do primeiro plano ao marco distante por degraus de relevo, vegetação e caminhos. A praça circular organiza fachadas ao redor da fonte. O canal urbano associa escadas, pontes ou passagens, edifícios e água em diferentes cotas. Na vista aérea do castelo, torres grandes ancoram a cidade próxima ao mar. Ruínas do deserto e oásis aparecem como conjuntos inseridos numa paisagem maior.

**Pokémon — observado:** a torre costeira é um marco vertical em uma ilha contornada por água. Recifes e diferenças de profundidade criam desenho no mar visto de cima. Paredões e vegetação enquadram a cachoeira, enquanto troncos e folhas enquadram a selva. As capturas coletadas não sustentam uma análise ampla de vilas de Pokémon: há uma pequena construção na floresta e uma torre, mas não uma amostra de assentamentos completos.

**Proposta:** combinar caminhos e patamares legíveis com um sistema de marcos naturais e construídos. Cada região deve ter uma silhueta dominante e transições coerentes entre água, solo e vegetação. Criar planta, proporções e ornamentação próprias; não reconstruir o castelo, a torre, a fonte ou o traçado dos mapas das referências.

## Água, iluminação e atmosfera

**Origin — observado:** o canal entre penhascos oferece espuma e reflexos claros; o curso de água vegetado integra pedras e margens; o oásis contrasta com o solo quente. A mina e o acampamento usam pontos quentes em ambientes escuros. O portal e as ruínas subterrâneas usam azul focal. A cena do deserto reduz contraste com a distância por uma atmosfera quente e empoeirada.

**Pokémon — observado:** o mangue possui água verde rasa e reflexo luminoso; recifes permitem ler o fundo através da água. A cachoeira cria uma linha branca vertical no paredão. O pôr do sol produz contraluz quente; a praia noturna conserva uma separação azul entre céu, rocha e areia. A lava ilumina localmente a caverna em laranja. Uma imagem fixa não permite avaliar animação de ondas, vento, física, ciclo de tempo ou estabilidade desses efeitos em gameplay.

**Proposta:** organizar água por profundidade aparente, transparência, cor do fundo e forma das margens. Testar o mesmo asset sob luz diurna neutra antes de avaliar versões ao pôr do sol ou à noite. Usar névoa para reforçar planos de profundidade e luz emissiva para orientar o olhar, preservando leitura das formas principais.

## Combinação coerente para o projeto

| Decisão | Base observada | Aplicação original |
|---|---|---|
| Relevo em grandes massas | Vale e arcos de Origin; paredões de Pokémon | Patamares e escarpas com silhueta própria e zonas transitáveis claras |
| Vegetação por camadas | Clareiras de Origin; selva e mangue de Pokémon | Grupos com alturas, densidades e espécies compatíveis com cada bioma |
| Marcos reconhecíveis | Árvore rosa e castelo; torre costeira | Marcos novos, espaçados e visíveis de rotas principais |
| Transições de água | Canais e oásis; recifes, mangue e cachoeira | Margens desenhadas com pedra, areia e plantas de acordo com o local |
| Assentamentos integrados | Praça e canal urbano de Origin | Implantação e arquitetura próprias, ajustadas ao relevo do projeto |
| Luz por região | Deserto, mina e portal; praia lunar e lava | Paleta e contraste planejados sem encobrir problemas de modelagem |

Evitar somar indiscriminadamente todos os motivos: flores gigantes, ossadas, recifes, deserto e torres pertencem a contextos diferentes. Primeiro definir o bioma e sua lógica de materiais, depois escolher quais características formais combinar. A diferença observada entre os jogos deve permanecer explícita; não há evidência de uma direção artística idêntica.

## Critério de revisão no Blender

Antes de criar qualquer asset ambiental, abrir a categoria correspondente no catálogo e anotar os arquivos usados. Avaliar primeiro silhueta, proporção e relação de escala; em seguida materiais, paleta e distribuição; por último integração com terreno e iluminação. Para cada critério, registrar o que foi observado e como foi adaptado. Revisar o asset se depender de detalhe superficial para compensar uma silhueta inadequada, se não se integrar ao bioma ou se reproduzir um elemento identificável do jogo de referência. Manter a galeria aberta durante a criação e registrar a revisão no documento do asset.

## Limites da conclusão

O acervo não prova técnicas de renderização, desempenho, métricas físicas ou cobertura completa de biomas. Não foram preenchidas lacunas com outros jogos. A pasta de terrenos de Pokémon está vazia; seus paredões, cachoeira e costa em outras categorias fornecem observações parciais de relevo, mas não substituem capturas dedicadas de trilhas e planaltos. Novas referências verificáveis podem ampliar essa cobertura posteriormente.
