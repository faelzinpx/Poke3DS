# Verificação final

Data: 16/12/2026.

- Oito categorias criadas, cada uma com as duas subpastas de jogos.
- 38 imagens reais disponíveis localmente: 26 de Origin e 12 de Pokémon.
- 114,4 MiB de imagens; resoluções entre 1920×1080 e 3840×2160.
- Todos os arquivos foram abertos com um decodificador de imagens para verificar dimensões e integridade.
- 38 hashes SHA-256 distintos, conferidos contra o manifesto. A seleção também passou por inspeção visual em pranchas: capturas equivalentes entre Steam e pacote oficial, posters equivalentes aos frames e retratos foram excluídos.
- As 38 tags de imagem do HTML apontam para arquivos locais existentes. CSS incorporado; sem dependências remotas para a galeria. Links de fonte exigem internet.
- A validação do catálogo foi estrutural e dos arquivos vinculados; não foi realizado teste de renderização em navegador nesta execução.
- FONTES_E_CREDITOS.md contém origem individual, URL direta de imagem, vídeo ou ZIP, membro do ZIP quando aplicável, descrição, dimensão e hash.
- Frames extraídos dos vídeos oficiais com FFmpeg, em PNG na resolução nativa, sem recorte. Tempos de busca: 3, 9, 15 ou 27 segundos, conforme o manifesto; precisão limitada aos frames disponíveis no vídeo.
- ANALISE_IDENTIDADE_VISUAL.md distingue observações de cada jogo de propostas para o projeto.
- LEIA-ME.md explica estrutura, consulta e limitações. AGENTS.md na raiz registra o procedimento obrigatório antes da criação ambiental.
- Não foram utilizadas fontes inventadas, imagens de outros jogos, fanarts, vazamentos ou imagens geradas.

## Distribuição principal

Cada arquivo pertence a uma única categoria, embora possa ajudar em temas de outras categorias.

| Categoria | Origin | Pokémon | Total |
|---|---:|---:|---:|
| Montanhas e paredões | 2 | 1 | 3 |
| Terrenos, planaltos e trilhas | 4 | 0 | 4 |
| Florestas e vegetação | 3 | 2 | 5 |
| Água, rios e cachoeiras | 2 | 2 | 4 |
| Costas, praias e oceanos | 1 | 2 | 3 |
| Cavernas, vulcões e ruínas | 5 | 1 | 6 |
| Vilas, arquitetura e estruturas | 4 | 1 | 5 |
| Atmosfera e iluminação | 5 | 3 | 8 |
| **Total** | **26** | **12** | **38** |

## Limitações registradas

Não há cinco imagens em todas as categorias. A subpasta de terrenos de Pokémon está vazia; há evidências parciais de relevo nas capturas de costa e cachoeira, mantidas em suas categorias principais. Vilas e estruturas de Pokémon têm cobertura restrita à torre costeira; a pequena construção na floresta é secundária. A coleta não comprova ausência desses temas em todo material público. Capturas com personagens foram mantidas apenas quando oferecem conteúdo ambiental útil, sem alterações para removê-los.

O diretório foi criado em C:\Poke3DS\REFERENCIAS_VISUAIS, pois este é o projeto existente; C:\Poke 3DS não existia. Não foram criados assets ambientais nesta tarefa.
