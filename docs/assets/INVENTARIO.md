# Inventário de recursos

## Biblioteca disponível

| Conjunto | Quantidade e formato | Uso e estado visual |
|---|---|---|
| Stylized Nature MegaKit Standard | 68 glTF com buffers e texturas PNG. 20 árvores, 2 arbustos, 4 gramíneas, 9 flores e pétalas, 24 rochas, seixos e peças de trilha, 9 plantas e fungos adicionais. | Principal referência de vegetação stylized. Troncos e copas variados, folhagem e superfície de rochas texturizadas. Peças para floresta, clareiras, trilhas e áreas sombrias. |
| Medieval Village MegaKit Standard | 176 glTF, com variantes FBX e OBJ e texturas. | Construções modulares com paredes, coberturas, portas e varandas. Validar encaixe, escala, variedade de materiais e leitura visual junto do kit de natureza. |
| Modular Cliffs e paleta | 1 FBX com 19 malhas na importação de amostra e 1 PNG de paleta. | Paredões modulares low poly com paleta compartilhada. Úteis para estudar encaixes e proporções no bloqueio futuro. O acabamento fica sujeito ao guia de montanhas. |
| Grass & Wind Free Sample | Demo Godot, 1 malha de grama e 2 presets, shader e scripts de vento. | Complemento de cobertura rasteira. A demo foi isolada e o addon pode ser avaliado separadamente. Kit completo pago. |
| Water Shader 3D | 1 shader espacial. | Ondas, espuma e cáusticas. Precisa de material de teste, malha subdividida e configuração dos parâmetros e texturas no renderizador. |
| Stylized Sky | 1 demo Godot com shaders, cenas, recursos e imagens. | Céu e nuvens para estudo. Código MIT e arte CC-BY-NC-SA 4.0. A demo preservada fica fora da importação principal. |
| Snow texture 2 | 2 PNG de conteúdo binário idêntico entre si. | Textura de neve repetível. Ambos os downloads foram preservados. |
| Terrain3D, Asset Placer e Bone Cloth | 3 add-ons. Terrain3D inclui GDExtension e recursos de demonstração, Bone Cloth inclui GDExtension e Asset Placer é um plugin de editor. | Terreno, organização de objetos e deformação por ossos, respectivamente. A validação de operações dos plugins no editor permanece futura. |

As origens, autores e licenças estão no [registro anterior](../ASSETS.md). Existem sete ZIPs de assets com cópias extraídas, além do ZIP de imprensa preservado na pesquisa visual. Os demais originais são o FBX de paredões e três PNGs. Os formatos alternativos estão preservados. Não foram encontrados arquivos `.blend` ou áudio nos conjuntos levantados. O arquivo principal da Godot e as duas demos de terceiros constam no diagnóstico. Capturas e vídeos intermediários ficam em `tools/ref_research`; o catálogo final fica em `REFERENCIAS_VISUAIS`.

## Geometria, dependências e lacunas

- Os 244 glTF de trabalho têm todos os buffers e imagens externas encontrados. Em natureza, a contagem vai de 13 a 10.104 triângulos por arquivo. As três árvores `TwistedTree_5`, `TwistedTree_3` e `TwistedTree_4` são as mais densas da amostra. Em arquitetura, vai de 4 a 6.356, com `Roof_RoundTiles_8x12` no extremo superior.
- As dimensões no JSON são extensões locais das malhas, antes de transformações de nós. Escala em cena, pivôs, colisões, LOD e continuidade de materiais devem ser verificados em uso. Testes no Blender 5.3.1 importaram `TwistedTree_5.gltf`, `Roof_RoundTiles_8x12.gltf` e `cliffs.fbx` com malhas e materiais.
- O FBX procura `SimplePolygon_MultiColorPalette.png`. A cópia de trabalho da paleta com esse nome preserva também os arquivos já armazenados. A geometria desse FBX não entra na contagem de triângulos glTF.
- A maior parte das duplicatas exatas resulta dos originais extraídos, cópias de trabalho e imagens compartilhadas entre kits e formatos. O relatório por hash agrupa os caminhos sem descartá-los. Arquivos parecidos com hashes diferentes continuam disponíveis como variantes.
- Há peças de rocha e trilha, mas faltam kits próprios para montanha natural, terrenos variados, praia, cavernas, vulcão e a maior parte dos demais biomas. Terrain3D é ferramenta de edição, e os exemplos que acompanha não correspondem a uma biblioteca autoral do mundo.

O [inventário por arquivo](INVENTARIO_DADOS.json) inclui contagens por extensão, grupos de duplicatas e métricas glTF. `node tools/inventory.cjs` atualiza os números e verifica os hashes das referências visuais.
