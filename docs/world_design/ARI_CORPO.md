# Proporções do Ari

AriAtleta.glb deriva de Ari.glb, que continua sendo a fonte modular. Para reconstruir após exportar uma atualização do Blender, rode apenas node tools/ari_shape.cjs na raiz. Reimporte o GLB na Godot. Os arquivos compartilham a mesma hierarquia e os mesmos pesos. As animações são convertidas separadamente por tools/ual.gd.

A prévia de [Anime Base Male de H.art](https://sketchfab.com/3d-models/anime-base-male-5d657f5c40e440a797b01950ad809bfd) orientou o contraste entre ombros e cintura e as curvas dos membros. A imagem fornecida de Meliodas orientou a proporção entre cabeça e tronco. Nenhuma geometria externa foi incorporada.

A curva de cada região é aplicada às 92 malhas de acordo com posição e pesos do esqueleto. As variações do corpo preservam os deslocamentos de ajuste. A escala do modelo e da cabeça fica em avatar.gd. O colisor do personagem permanece o mesmo.

Use tools/test_build.gd para comparar com vistas/1540.png, tools/test_looks.gd para revisar os conjuntos e tools/test_profile.gd com -- playtest para ver o resultado na praça.

## Revisão de perfil e caminhada

A cena ativa usa AriPerfil.glb. O arquivo editável está em blender/projects/AriPerfil.blend na cena Ari_Perfil.001. O script ari_perfil.py opera sobre uma cópia completa de Ari.012. Depois da exportação, node tools/ari_perfil.cjs normaliza os nomes para a Godot. O gerador ari_shape.cjs continua destinado à versão anterior.

O ciclo Walk_Loop é gerado por tools/passo.gd durante a execução de tools/ual.gd e fica gravado na biblioteca locomotion.res. Não é preciso gerar chaves em tempo real. O período é de 0,76 s para uma velocidade de 1,65 m/s com Ctrl. A solução de dois segmentos posiciona o joelho entre o quadril e o tornozelo. Os pontos de apoio são estimativas para a bota padrão e não incluem ajuste dinâmico a rampas.

Testes em tools/test_passos.gd e tools/test_ari_world.gd. Comparação em vistas/1561.png e fases do ciclo em vistas/1563.png.

## Corrida e sprint

AriCorrida.blend é a versão com a chave de forma Grip no Corpo. Para reconstruir a partir da cena de perfil, rode blender/projects/ari_grip.py no Blender antes de tools/ari_perfil.cjs. Não reexporte a versão anterior sem Grip.

tools/corrida.gd gera os dois ciclos originais durante a conversão em tools/ual.gd e compartilha a solução de joelho de tools/passo.gd. A corrida usa 0,64 s por ciclo a 3,6 m/s e o sprint usa 0,54 s a 6,6 m/s. A escala horizontal do Ari é 1,04 no eixo de avanço. A rotação do pé conserva a posição longitudinal da ponta durante o apoio. O personagem avança a biblioteca uma vez por passo de física e preserva a fase normalizada nas mudanças de ritmo.

tools/test_run.gd com -- sprint ou -- jog avalia a trajetória nominal. tools/test_stride.gd com -- playtest mede o deslocamento longitudinal por passo de física na cena principal, no apoio do pé esquerdo após estabilizar cada velocidade. O teste usa piso plano, em linha reta, com a bota Horizonte e uma posição estimada da sola. Não mede todas as superfícies, curvas, calçados ou as fases de mistura.
