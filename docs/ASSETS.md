# Recursos e origens

Verificado em 16/12/2026. Todos os dez links foram acessados sem login e sem pagamento.

## Nature MegaKit

Autor Quaternius

Licenca CC0

Origem https://quaternius.itch.io/stylized-nature-megakit

Standard gratuito, 68/116 modelos. Pro e Source pagos. glTF selecionado.

## Asset Placer

Autor Roman Levinzon

Licenca MIT

Origem https://store.godotengine.org/asset/levinzonr/godot-asset-placer/

Baixado e instalado em addons, sem ativacao.

## Bone Cloth

Autor pulppixel

Licenca MIT

Origem https://store.godotengine.org/asset/pulppixel/bone-cloth/

Baixado e instalado em addons, sem ativacao.

## Modular Cliffs

Autor SimplePolygon

Licenca Licenca propria, credito obrigatorio, proibida redistribuicao dos arquivos

Origem https://simplepolygon.itch.io/modular-cliffs

FBX e paleta PNG. Autor descreve como low poly, requer revisao visual. Credito: 3D Assets made by SimplePolygon.

## Terrain3D

Autor TokisanGames / Cory Petkovsek, Roope Palmroos e colaboradores

Licenca MIT

Origem https://godotengine.org/asset-library/asset/5572

v1.1.0 stable, requer Godot 4.5+. Instalado sem ativacao.

## Grass Wind Sample

Autor REEBOO Labs

Licenca Licenca propria, uso comercial permitido, redistribuicao de fontes proibida

Origem https://reeboolabs.itch.io/godot-grass-wind-free-sample

Amostra gratuita v1.0.1. Kit completo pago. Demo preservada, sem integrar gameplay.

## Water shader

Autor Lesus

Licenca CC0 (codigo publicado na pagina)

Origem https://godotshaders.com/shader/water-shader-3d-godot-4-3/

Original em assets/agua/water_shader. Adaptado em world/kanto/ondas.gdshader com ondas de Gerstner na escala do mapa. Normais e espuma geradas por FastNoiseLite, causticas procedurais em lugar da sequencia externa ausente. Testado na Godot 4.8 Forward+.

## Stylized Sky

Autor Gotibo / GDQuest

Licenca Codigo MIT, arte CC-BY-NC-SA 4.0

Origem https://godotshaders.com/shader/stylized-sky/

Repositorio indicado pela propria pagina, preservado integralmente. Arte restringe uso comercial.

## Medieval Village

Autor Quaternius

Licenca CC0

Origem https://quaternius.com/packs/medievalvillagemegakit.html

Standard gratuito obtido no itch.io indicado pelo autor. Pro e Source pagos.

## Snow texture 2

Autor snowman

Licenca CC0

Origem https://opengameart.org/content/snow-texture-2

Dois PNG baixados.

## Organizacao e verificacao

Originais em asset_sources/originals, ZIPs extraidos em asset_sources/extracted, paginas de origem em asset_sources/pages. O arquivo .gdignore impede importar esse arquivo historico na Godot. Downloads com tamanho e SHA-256 em downloads.json.

Pastas de biomas ainda sem recursos especificos permanecem vazias. Vegetacao compartilhada em assets/vegetacao, sem atribuir biomas por suposicao. Mantida a estrutura interna dos pacotes para preservar dependencias.

Projeto preparado para Godot 4.5+ e Forward+. Nenhum executavel Godot foi encontrado no PATH. Importacao, shaders e compatibilidade visual ainda nao foram validados no editor. Nenhuma mecanica implementada. Scripts e cenas de demonstracao dos autores foram preservados.


## Revisão da preparação em Godot 4.8

O executável Godot 4.8 em Downloads foi localizado após o levantamento inicial. A importação em modo headless terminou sem erros após reimportar o FBX com a paleta no caminho esperado. A Godot reconhece e ignora a demo aninhada da grama, emitindo um aviso de projeto separado. A aparência e o desempenho dos shaders em renderização ainda precisam ser avaliados. Consulte o [inventário atualizado](assets/INVENTARIO.md).

