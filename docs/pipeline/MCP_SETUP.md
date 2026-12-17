# Integrações MCP

Verificação em 16/12/2026 no Windows. A configuração global do Codex recebeu as entradas STDIO `blender` e `godot` via `codex mcp add`. A cópia anterior está em `%USERPROFILE%/.codex/config.toml.poke3ds-20261216-201801.bak`. As dependências locais ficam em `%LOCALAPPDATA%/Poke3DS-Tools`.

## Blender

Blender **5.3.1** em `C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`. A extração administrativa inicial do MSI recebeu o código 1618 durante outra instalação do Windows. A instalação encontrada em seguida foi validada pelo executável e por testes de importação. Foi instalado e habilitado o addon fornecido por **MCP for Blender 2.6.7**, protocolo 22, em `%APPDATA%/Blender Foundation/Blender/5.3/scripts/addons/blender_mcp.py`.

O Codex chama `uvx.exe --from mcp-for-blender==2.6.7 mcp-for-blender` com `BLENDER_MCP_SAFE_MODE=1`. O servidor conecta à instância aberta do Blender, localmente, na porta 9876. Se o Blender estiver fechado, abra-o e inicie o servidor MCP no painel lateral, caso ele ainda não esteja ativo.

- Cliente MCP local verificou conexão, lista de ferramentas, leitura de cena e consulta do cubo por nome com material e topologia.
- `execute_blender_code` criou e vinculou um objeto vazio temporário, alterou sua posição X para 2 e removeu-o na mesma operação. A cena de teste do Blender ficou aberta, sem arquivo salvo no projeto.
- Uma nova execução do Codex CLI chamou `blender.get_scene_info` com sucesso. Operações de geração remota, importadores externos do MCP e renderização não foram testadas.

[MCP for Blender](https://github.com/ahujasid/mcp-for-blender)

## Godot

Godot **4.8.stable.official.6b1d9928d**. O servidor **@coding-solo/godot-mcp 0.1.1** roda no Node local instalado em `Poke3DS-Tools`. A variável `GODOT_PATH` aponta para `C:/Users/rafae/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe`. Se o executável for movido, será necessário atualizar essa variável na entrada `godot`.

- Cliente MCP local listou ferramentas, obteve a versão da engine e leu `C:/Poke3DS/project.godot` com `get_project_info`.
- `create_scene` e `add_node` gravaram uma cena de teste em um projeto temporário. A leitura do arquivo confirmou a presença do nó criado. A versão testada não expõe um inspetor de nós da cena aberta no editor. Seus comandos editam arquivos ou executam a Godot por linha de comando.
- Uma nova execução do Codex CLI chamou `godot.get_godot_version` com sucesso. A execução de gameplay e a ligação ao editor já aberto não fizeram parte do teste.

[Godot MCP](https://github.com/Coding-Solo/godot-mcp)

## Uso no Codex

As duas entradas estão habilitadas em `codex mcp get`. Uma sessão já aberta pode precisar recarregar o Codex para descobrir as novas ferramentas. A primeira execução não interativa identificou as ferramentas, mas cancelou as chamadas devido à ausência de aprovação interativa. O teste seguinte usou autorização limitada às duas ferramentas de leitura apenas naquela execução e recebeu respostas dos dois servidores. As preferências globais de aprovação foram preservadas.
