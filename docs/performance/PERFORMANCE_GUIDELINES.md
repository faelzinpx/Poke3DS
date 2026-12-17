# Desempenho

Use a Godot 4.8 com Forward+ como ponto de partida. A compatibilidade com outros renderizadores precisa de avaliação própria para água, vegetação e Terrain3D. Defina a máquina modesta de referência, resolução e meta de tempo de quadro antes de estabelecer limites por cena.

- Meça triângulos, materiais e custo de sombras em objetos próximos, médios e distantes. Use os dados do inventário como triagem. Ajuste LOD com atenção a copas, paredes verticais e platôs.
- Agrupe repetições de vegetação em MultiMeshes regionais para controlar a visibilidade. Ajuste densidade, distância e sombras por faixa. Compare o custo de sobreposição das folhas transparentes.
- Planeje segmentos de terreno e distâncias de visibilidade de acordo com a exploração. Teste oclusão onde grandes paredes bloqueiam volumes relevantes. Em campos abertos, compare o custo de manter occluders.
- Reutilize materiais entre variantes. Use mipmaps e teste compressão, resolução e memória das texturas. Confirme que texturas de cor e normal usam configurações adequadas.
- Controle iluminação dinâmica, sombras distantes, neblina e shaders de tela em testes separados. O shader de água usa texturas da tela e de profundidade. Meça em enquadramentos com muita água e geometria atrás dela.
- Compare situações de pior caso no perfilador Godot e registre as medições. Faça alterações em cópias de produção para preservar os originais.

[Otimização 3D na Godot 4.8](https://docs.godotengine.org/en/4.8/tutorials/performance/optimizing_3d_performance.html) · [LOD de malha](https://docs.godotengine.org/en/4.8/tutorials/3d/mesh_lod.html)
