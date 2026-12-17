# Ari

Instancie res://world/avatar/avatar.tscn. A frente aponta para +Z, os pés calçados ficam em Y = 0 e a altura aproximada é de 1,68 m. O GLB contém as variantes de cabelo sobrepostas. O controlador aplica a escolha ao entrar na cena. Use a cena para visualizar. Para criar outra peça no Blender, duplique a correspondente, mantenha a origem, o modificador Armature e os nomes dos grupos. Preserve a pose de repouso. Exporte a cena ativa com as variantes de cabelo disponíveis para exportação. As cores estão no atributo Tinta. O gerador blender/projects/ari.py reconstrói a versão inicial no Blender 5.3 e substitui os arquivos de entrega, não execute sobre edições manuais sem cópia.

A malha corporal utiliza volumes fechados sobrepostos nas junções, com anéis de quads e tampas poligonais. Não é uma pele contínua soldada. O rig corporal tem até duas influências por vértice. Dedos acompanham a mão e o rosto acompanha a cabeça. Inclui expressões intercambiáveis. Não inclui rig facial, rig individual de dedos ou clipes de animação. Conferir interseções nas axilas, quadril e articulações antes de poses extremas. A roupa comprida verde da referência não foi produzida.

V abre ou fecha o provador no mapa. Use C para cabelo, J para jaqueta e insígnia, P para bolsos, B para botas, T para a pose, Z para aproximar e setas para girar. Os valores podem ser ajustados na instância via cabelo_curto, jaqueta, bolsos e botas, seguidos de aplicar(). O teste tools/avatar_preview.gd verifica a prévia importada. O arquivo inclui 398972 triângulos somando inclusive as alternativas ocultas, com um material compartilhado no GLB.

## Ateliê modular

Os 92 módulos compartilham 22 ossos. O GLB reúne todo o catálogo e a cena avatar.tscn seleciona as peças visíveis. A malha Rosto contém os detalhes permanentes. Olhar0 a Olhar2 combinam com Iris, Iris1 e Iris2. Expressao0 a Expressao4 trocam boca, sobrancelhas e sardas. Corpo recebe a cor da pele no shader. Os dedos são modelados e seguem a mão.

No provador clique nas setas. H troca a cor do cabelo, R troca o conjunto, C o cabelo, F a expressão, O a cor dos olhos e K o tom de pele. Parte de baixo e calçados aceitam escolhas individuais. V retorna ao mapa e conserva as escolhas nesta sessão. O índice -1 em perna ou sapato segue o conjunto. Selecionar outro conjunto restaura essas duas opções. As combinações cruzadas podem exigir ajustes de sobreposição, especialmente entre calças e botas altas.

As capturas looks.png e dupla5.png estão em docs/world_design/vistas. Testes em tools/avatar_preview.gd e tools/looks.gd. O último usa o print de referência local para a comparação.

## Revisão masculina

O provador filtra os cortes por CUT_IDS e preserva os antigos no arquivo. Há 17 cortes, 17 conjuntos e 12 escolhas de pigmento incluindo a cor natural. Atributos Fit, Shoes e Calf ajustam o corpo sob as roupas. As referências de silhueta são Midoriya (heroaca.com), Killua (ntv.co.jp/hunterhunter), Ban (tvsp.7-taizai.net) e Jinwoo (sololeveling-anime.net). Os cortes Bosque, Nevasca, Fagulha e Sombra são interpretações originais.

tools/test_wardrobe.gd testa seleção e continuidade do rig nas 83521 combinações de cabelo, torso, pernas e calçados. blender/projects/test_ari_fit.py compara pares de superfícies quadrangulares em repouso e em flexão, excluindo tampas internas. Não testa todas as poses nem contato pele-tecido. tools/poses.gd e tools/looks.gd geram as grades de revisão. As últimas duas posições repetidas entre as grades são para comparação. Conferir as animações futuras em especial nas articulações.

## Exploração em terceira pessoa

WASD move em relação à câmera. Ctrl anda, Shift corre, Espaço pula. Mouse gira e roda ajusta o zoom. Esc libera o ponteiro, clique esquerdo retoma. V troca roupas, F alterna a câmera livre. Abaixo de 4 m de profundidade o jogador volta ao início. Sem natação.

Universal Animation Library Standard 1.0 por Quaternius, CC0 1.0 Universal, https://store.godotengine.org/asset/quaternius/universal-animation-library/ . Original em asset_sources/originals/UAL_Standard_1.zip. Licença em asset_sources/extracted/UAL. Para gerar locomotion.res execute a Godot com --headless --script tools/ual.gd -- seguido pelo caminho absoluto do AnimationLibrary_Godot_Standard.glb. Sete clipes convertidos para o Ari. Testar com --script tools/test_player.gd -- playtest.
