# Arquitetura do projeto

A raiz real é `C:\Poke3DS`. O caminho com espaço citado no briefing estava ausente. `project.godot` fica na raiz e define o limite de `res://`.

| Local | Responsabilidade |
|---|---|
| `assets/` | Recursos de trabalho por finalidade e bioma. As pastas já existentes de água, vegetação, montanhas, construções e demais biomas mantêm seus caminhos. Materiais e texturas de terceiros ficam junto do modelo quando o pacote depende de caminhos relativos. |
| `addons/` | Asset Placer, Bone Cloth e Terrain3D. A ativação editorial é uma decisão de integração futura. GDExtensions podem carregar independentemente da ativação editorial. |
| `asset_sources/` | Downloads preservados, cópias extraídas, páginas e metadados de procedência. |
| `blender/` | `projects` para fontes editáveis, `scenes` para testes de composição, `materials` para bibliotecas Blender e `exports` para revisão de entregas antes da promoção a `assets/`. |
| `docs/` | Inventários, direção visual, projeto, mundo, desempenho e pipeline. |
| `REFERENCIAS_VISUAIS/` | Galeria offline, análise e créditos. |
| `tools/` | Scripts de preparação e material intermediário da pesquisa. |

A Godot ignora arquivos de trabalho externos por marcadores `.gdignore`. As cópias autônomas das demos de grama e céu também ficam fora da importação do projeto principal. A cópia de trabalho de Medieval Village mantém glTF como formato 3D importável, com FBX e OBJ preservados localmente. Os modelos da natureza mantêm o agrupamento glTF/buffers/texturas do fornecedor.

Fluxo de promoção: fonte preservada → edição no Blender → exportação revisada → pasta temática em `assets/` → conferência na Godot e registro de procedência. Use caminhos relativos e mantenha metadados `.uid` e `.import` junto dos recursos quando gerados pelo editor.
