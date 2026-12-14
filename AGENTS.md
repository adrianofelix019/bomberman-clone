# AGENTS.md

## Contexto e objetivo

Bomberguy é um jogo 2D de ação inspirado em Bomberman, feito em Godot. O jogador percorre um mapa em grade, coloca bombas para abrir caminho e derrotar inimigos, e pode revelar uma porta secreta para avançar de fase. A estrutura atual contém o núcleo jogável e cenas de inimigos/efeitos; alguns fluxos ainda estão em desenvolvimento.

Ao trabalhar no projeto, preserve a lógica baseada em células do TileMapLayer e prefira estender as cenas e scripts existentes antes de duplicar comportamento.

## Godot e configurações

- Versão observada no editor: **Godot 4.7.2 stable**; o projeto declara compatibilidade com **4.7**.
- Renderizador declarado nas features: **Forward Plus**.
- Projeto: **Bomberguy**.
- Cena principal: `res://scenes/main_game.tscn` (configurada por UID em `project.godot`).
- Janela/viewport: **544 × 480**, stretch em modo `viewport`, aspecto `expand`, escala 2.0.
- Filtro padrão de textura Canvas: nearest/sem suavização (`default_texture_filter=0`), apropriado para pixel art.
- Ação `place_bomb`: tecla física **K**. Movimento usa as ações padrão `ui_left`, `ui_right`, `ui_up`, `ui_down`.
- Camadas 2D nomeadas: World (1), Player (2), Enemy (3), Bomb (4), em renderização e física.
- `project.godot` também declara Jolt como engine de física 3D; o jogo observado é 2D.
- O autoload `_mcp_game_helper` e o plugin Godot AI pertencem ao tooling de desenvolvimento; não os trate como mecânicas do jogo.

## Arquitetura de cenas e scripts

### Cena principal e mapa

- `scenes/main_game.tscn`: raiz `MainGame (Node2D)`, com um `TileMapLayer` filho. O mapa guarda o TileSet e os dados de tiles.
- `scripts/main_game.gd`: configurações exportadas de quantidade/distância dos inimigos, instancia o jogador e inimigos em `_ready`, e escolhe células livres para os spawns.
- `tile_map_layer.gd`: classe `GameMap` para gerar blocos quebráveis, calcular células da explosão e revelar a porta secreta. Usa IDs de fonte do TileSet; confirme-os no TileSet antes de alterar.

### Cenas reutilizáveis

- `scenes/bomber_guy.tscn` + `scripts/bomber_guy.gd`: jogador `CharacterBody2D`, colisão, sprite animado.
- `scenes/bomb.tscn` + `scripts/bomb.gd`: bomba, timer e animação; pertence ao grupo `bombs`.
- `scenes/explosion.tscn` + `scripts/explosion.gd`: área de dano e sprites de explosão; interage com `GameMap`.
- `scenes/enemy.tscn` + `scripts/enemy.gd`: inimigo com movimento aleatório e perseguição periódica.
- `scenes/bloodthirsty.tscn` + `scripts/bloodthirsty.gd`: inimigo que busca caminho até o jogador por busca em largura.
- `scenes/smart_enemy.tscn` + `scripts/smart_enemy.gd`: perseguição por caminho e tentativa de evitar células cobertas pela explosão.
- `scenes/burning_bush.tscn` + `scripts/burning_bush.gd`: efeito temporário ao destruir bloco.
- `scenes/magic-door.tscn` + `scripts/magic_door.gd`: porta que troca para `level_transition.tscn`.
- Também existem `scenes/level_transition.tscn` e scripts correspondentes para porta/fluxo de transição.

O editor estava com `res://scenes/explosion.tscn` aberta durante a inspeção; ela não é a cena principal. A cena do mapa instancia jogador/inimigos em runtime, portanto eles não aparecem como filhos serializados no arquivo `main_game.tscn`.

## Mecânicas já implementadas (observadas no código)

- Movimento do jogador em 4 direções, velocidade 40, colisão com `CharacterBody2D` e animações front/back/side.
- Conversão entre posição global e célula da grade; emissão do sinal `player_moved` quando a célula muda.
- `Esc` pausa e retoma o jogo pelo `PauseController`; o controlador processa entrada mesmo enquanto a árvore está pausada. Uma camada `CanvasLayer` escurece a tela e exibe `PAUSADO` durante a pausa. O botão `Sair do jogo` fecha a aplicação e recebe foco ao pausar, permitindo ativação por clique, Enter ou Espaço.
- Colocação de bomba com K; limite atual de uma bomba ativa no grupo `bombs`.
- A explosão se propaga nas quatro direções até o alcance configurado, para em blocos inquebráveis e destrói blocos quebráveis.
- Cactos decorativos são colocados em cerca de 10% das paredes inquebráveis de padrão alternado, excluindo a primeira/última linha e coluna do retângulo usado real do `TileMapLayer`; a seleção muda a cada execução e não altera colisões.
- Centro e pontas usam as animações não repetidas `center` e `default` do `AnimatedSprite2D`; os segmentos retos usam sprites estáticos.
- Geração de 35 blocos quebráveis em posições embaralhadas, evitando o spawn do jogador e as células imediatamente à esquerda/direita.
- Porta secreta posicionada sob bloco quebrável e revelada quando esse bloco é destruído; usa `closed-door.png` enquanto houver inimigos no grupo `enemies`, e seu corpo sólido bloqueia o jogador. Quando o grupo fica vazio, usa `open-door.png`, remove o bloqueio e libera a entrada para a cena de transição.
- Inimigo básico alterna entre perseguição por 4–6 s e movimento aleatório por 2–4 s; colisão com o jogador chama `die()`.
- Inimigos Bloodthirsty e Smart usam busca em largura para encontrar uma rota; Smart também considera o alcance de bombas ao escolher células seguras.
- A cena principal atualmente instancia inimigos comuns. A chamada para `spawn_smart()` está comentada e `spawn_bloodthirsty()` não é chamada no fluxo observado.

## Convenções de código

- GDScript, API Godot 4, indentação por tabulação.
- Funções e variáveis em `snake_case`; constantes em maiúsculas com `UPPER_SNAKE_CASE`.
- Tipar variáveis/retornos quando isso melhora clareza; usar `@export` para parâmetros ajustáveis pelo Inspector e `@onready` para referências à árvore.
- Cenas e recursos carregados por caminhos `res://`; prefira `preload()` para dependências fixas usadas frequentemente.
- Manter cenas reutilizáveis separadas e instanciá-las com `PackedScene.instantiate()`.
- A lógica de mapa, bombas e IA trabalha com `Vector2i` de células; converta via `TileMapLayer.local_to_map()` / `map_to_local()` e cuide de transformações local/global.
- Nomes de ações e grupos são contratos compartilhados entre cenas/scripts (`place_bomb`, `player`, `bombs`); atualize todos os usos ao renomear.

## Decisões de game design registradas no código

- Movimento e perigos são organizados em grade ortogonal de quatro direções.
- Velocidade atual do jogador: 40; inimigos: 20.
- Mapa declara dimensões de 18 × 16 células; alcance de explosão padrão: 1 célula em cada direção.
- Jogador inicia na célula (1, 1); a geração reserva essa célula e suas vizinhas horizontais para manter espaço de saída.
- A cena principal exporta quantidade/distância mínima para inimigos; os valores serializados na cena devem ser tratados como autoridade quando diferirem dos defaults do script.
- O limite de uma bomba ativa é atualmente uma regra fixa no script do jogador.

## Problemas conhecidos e próximos passos

Itens identificados por inspeção estática; validar em execução antes de alterar:

1. `main_game.tscn` serializa `enemy_amount = 6` e `min_enemy_distance = 5`, enquanto `main_game.gd` define defaults 5 e 4. Esclarecer e documentar o balanceamento desejado.
2. `get_random_free_cell()` repete até encontrar uma célula válida. Se o mapa ficar cheio ou a quantidade/distância de inimigos tornar o espaço insuficiente, o loop pode não terminar; limitar tentativas e tratar falha.
3. Movimento de bomba depende de `bombs_coords` no jogador, mas a bomba obtém referência via caminho fixo `../BomberGuy`; verificar comportamento ao reparentar ou instanciar mais de um jogador.
4. `GameMap.place_secret_door()` percorre limites com `range(MAP_WIDTH)` para linhas e `range(MAP_HEIGHT)` para colunas, enquanto a geração percorre altura/largura em ordem inversa. Confirmar dimensões/eixos para garantir a porta sempre escolher um bloco válido.
5. Verificar que os timers da bomba e da explosão removem as instâncias corretamente ao terminar.
6. Confirmar que transição de fase, vida/game over, retomada de controle após morte e todos os três tipos de inimigo têm comportamento e cenas completos.
7. Não foram executados testes de jogo nesta documentação; validar no editor após mudanças, especialmente explosão nas bordas, colisões, busca de caminho e mapa sem células livres.

## Orientação para futuras conversas

Antes de mudanças estruturais, confira o estado atual das cenas/scripts no editor: esta documentação é uma fotografia do projeto em **2026-12-09** e pode ficar desatualizada. Ao concluir uma mudança arquitetural ou de design, atualize este arquivo para manter as referências concretas.
