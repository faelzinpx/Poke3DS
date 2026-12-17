# Pipeline de assets

1. Consulte o catálogo e anote nomes de arquivo, proporções, cores e decisões de adaptação conforme `AGENTS.md`.
2. Defina função, escala em metros, dimensões, origem, requisitos de licença, distância de câmera e alvo de desempenho.
3. Crie ou adapte uma cópia em `blender/projects`. Preserve os arquivos em `asset_sources`.
4. Confira normais, UV, transparência, materiais, texturas e caminhos relativos. Faça uma revisão de licença por recurso.
5. Conte triângulos, superfícies e materiais. Verifique transformações, pivô, encaixes, colisão prevista e LOD na distância de uso.
6. Exporte GLB ou glTF com seus buffers e texturas para `blender/exports`. Para FBX existente, valide o resultado antes de decidir se é necessário converter.
7. Promova a versão aprovada à pasta temática de `assets/`, importe na Godot 4.8 e confira propriedades e dependências.
8. Compare silhueta, escala, sombra e cor contra o guia e assets vizinhos. Valide no contexto de iluminação e câmera.
9. Meça custo de GPU/CPU, memória, chamadas de desenho e tempo por quadro em hardware representativo.
10. Registre versão, autoria, licença, caminho, referências consultadas, resultados e limitações no inventário.
