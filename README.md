# War of Genesis Idle Loot — Wiki

**Versão 1.0** · no ar em **https://jmgatsdev.github.io/war_of_genesis_wiki/**

Wiki de fã, não oficial, em português. Os dados vêm do cache do jogo. War of Genesis: Idle Loot, nomes, dados e arte pertencem à Newnormal Soft.

## Telas

| Início | Build por classe e level |
|---|---|
| ![Página inicial](docs/prints/inicio.png) | ![Build do Patrulheiro level 60](docs/prints/build.png) |
| **Equipamentos** | **Personagem** |
| ![Lista de equipamentos com filtros](docs/prints/equipamentos.png) | ![Página de um personagem](docs/prints/personagem.png) |
| **Calculadora de farm** | |
| ![Calculadora de farm](docs/prints/calculadora-farm.png) | |

## O que tem na versão 1.0

- Dados do jogo: personagens, skills, passivas, equipamentos, itens, asas/runas/pets, relíquias, Machina, emblemas, caixas, monstros, estágios e drops, progressão e conquistas.
- Builds por classe e level, validadas contra os dados do jogo.
- Calculadoras de level, farm e pontos de skill.
- Busca geral, ícones do jogo e layout para celular.

## Como rodar

```powershell
dart pub get            # uma vez
npm install             # uma vez
npm run extract         # lê o cache do jogo e gera src/data/*.json
python -I tools/icons.py  # ícones usados → public/icons/ (precisa de: pip install UnityPy)
npm run dev             # abre em http://localhost:4321
```

Quando o jogo atualizar: abra o jogo uma vez (para baixar os dados novos) e rode `npm run extract`.
Os ícones vêm de `atlas_assets_all.bundle` (só leitura). O script salva só os sprites citados em `icone`/`retrato`
dos JSONs e grava a lista em `src/data/icons.json`. Ícone ausente não quebra a página.

Para estudar tabelas novas: `dart run tools/extract.dart --raw` despeja todas em `tools/raw/`.

## Arquitetura

```
cache do jogo (.bin, MessagePack) → tools/extract.dart → src/data/*.json → Astro (src/pages) → site
```

Cache: `%USERPROFILE%\AppData\LocalLow\Newnormal Soft\War of Genesis Idle Loot\*_table.bin`.
Formato: um inteiro (quantidade de linhas) seguido das linhas, cada linha é uma lista posicional sem nomes de coluna.

## Colunas já decifradas

**Locale**: `[0]` chave, `[3]` inglês, `[10]` português.

**Ability**: `[6]` chave de texto (ex.: `AbilityType_Attack_Plus`), `[8]` código usado nas outras tabelas (ex.: `1001`).

**Equip**
| Coluna | Significado |
|---|---|
| 0 | id |
| 2 | tier (1–6) |
| 3 | 1 = equipamento, 2 = acessório |
| 4 | slot (1 Arma, 2 Secundária, 3 Cabeça, 4 Peitoral, 5 Luvas, 6 Botas, 7 Ombreiras, 8 Capa, 9 Anel, 10 Brinco, 11 Colar, 12 Bracelete, 13 Cinto, 14 Broche) |
| 5 | classe (1 Cavaleiro, 2 Patrulheiro, 3 Mago, 5 Todas) |
| 6 | level necessário |
| 7 / 8 | códigos de atributo / valores |
| 20 | nome do ícone |
| 23 | chave do nome (Locale) |
| 10, 11, 13, 14, 16 | ainda não decifradas |

**Hero** (conferida com a wiki de referência)
| Coluna | Significado |
|---|---|
| 0 | id |
| 3 | tier (1–6) |
| 6 | classe (1 Cavaleiro, 2 Patrulheiro, 3 Mago) |
| 7 | level de desbloqueio |
| 8 / 9 | moeda do custo (id na tabela Item, 1000 = Ouro) / quantidade |
| 10–20 | ataque, defesa, HP, vel. ataque, alcance, vel. movimento, precisão, esquiva, crítico, dano crítico, recuperação |
| 21 | alcance de visão |
| 23 / 24 | efeito **equipado**: códigos / valores |
| 26 / 27 | efeito de **posse**: códigos / valores |
| 28 | skill do ataque básico (1000/2000/3000) |
| 31 | ids da tabela SkillTypes (animações, só coreano), **não** são as skills |
| 34 | retrato (sprite) |
| 38 | chave do nome (Locale) |
| 4, 22, 29, 30, 32, 33 | ainda não decifradas |

**Skill** (uma linha por nível; skills de classe = linhas com nome e classe 1–3; 35 por classe)
| Coluna | Significado |
|---|---|
| 0 / 1 | id do nível / id do grupo (a skill) |
| 3 | nível (1–10) |
| 4 | level de desbloqueio |
| 6 | 2 ativa, 3 passiva |
| 7 | classe (1–3; outros valores = skills de asas, runas, pets, monstros) |
| 10 | pré-requisitos (ids de nível de outras skills) |
| 11 / 12 | bônus permanente: código / valor (marcador `{100}`) |
| 17 | recarga em segundos |
| 28 / 31 / 32 | ícone / chave do nome / chave da descrição |

**Pet** (asas, runas e pets; conferida com a referência): `[0]` id, `[2]` tier, `[3]` tipo (1 asas, 2 runa, 3 pet),
`[7]/[8]` bônus de ouro/drop/EXP (marcadores `{200+j}` na descrição), `[9]` skill (efeito equipado, id na Skill),
`[10]/[11]` efeito de posse, `[13]/[14]` desmanche (item/quantidade), `[20]` ícone, `[23]` nome, `[24]` descrição.

**AbilityAction** (valores das descrições): cada nível de skill dispara as ações `id`, `id+1`, `id+2`...
com `[1]` == id; pode faltar `id` (asas/runas/pets começam em `id+1`). Os blocos contam só as ações que existem. Ação k preenche os marcadores a partir de `b = 7*k`:
`{2+b}` = `[21][0]` dano %, `{3+b..}` = `[25]` valores de buff (unidade pelo código em `[23]`),
`{6+b}` = `[3]` janela do efeito (s), `{7+b}` = `[7]` gatilho (≥1000 → chance por milhão), `{8+b}` = `[27]` duração.

**PassiveSkill** (árvore de treino; uma linha por nível): `[1]` grupo, `[2]` nível, `[3]` requisito (grupo + nível),
`[5]/[6]` moeda/custo do nível, `[7]/[8]` atributo/valor acumulado, `[10]` ícone, `[11]` nome.

**Item**: `[0]` id, `[2]` tier, `[3]` categoria (1 moedas e materiais, 3 EXP, 4 caixa, 5 atributo, 6 joia,
7 ornamento, 8 bandana, 9 ingresso), `[9]` preço?, `[10]/[11]` ids ligados (não decifrados), `[15]` ícone,
`[18]` nome, `[19]` descrição, `[20]` onde conseguir (chaves Locale). 11 itens sem nome no jogo ficam de fora.

Atributo em %: nome contém `Per`, `Damage`, `Barrier` ou `Heal`, e não contém `Rate` sem `Per` logo depois
(`DropRatePer` é %, `CriticalRate` não). Chances (acerto, crítico, relâmpago...) somam direto, sem %.

**Monster**: `[0]` id, `[3]` 1 normal / 3 chefe, `[7]` ataque, `[8]` defesa, `[9]` HP (texto), `[14]` precisão, `[15]` esquiva,
`[16]` crítico, `[17]` dano crítico, `[18]/[19]` resistências e extras, `[40]` modelo (id na Resource, `[1]` = nome do modelo),
`[41]` retrato do chefe, `[42]` nome do chefe (Locale). Monstros comuns não têm nome no jogo. Fora dos estágios:
60xxxx Cérbero (chefe mundial), 70xxxx Cavaleiro sombrio Sky (raid), 81–83xxxx senhores elementais (100/100/30 níveis).

**Stage** (400 = 10 dificuldades × 4 áreas × 10 estágios; conferida com a referência): `[0]` id, `[2]` nº do estágio, `[3]` ordem 1–400,
`[4]` dificuldade (1 Normal … 10, chaves `UI_Stage_Title_*`), `[5]` área (`UI_StageTile_Stage_0N`), `[13]` 3 monstros normais,
`[17]` abates para chamar o chefe, `[18]` chefe, `[28]/[29]` ouro/EXP ao limpar, `[30]` intervalo de drop (s),
`[31]/[32]` drops dos comuns: chance por rolagem (por milhão) / grupo da Drop, `[33]/[34]` ouro/EXP do chefe,
`[35]/[36]` drops do chefe, `[37]/[38]/[39]` extras (Barra de ouro, Bolsa de diamantes; não decifrado), `[41]` nome do local.

**Drop** (grupo → pools): `[1]` grupo, `[4]` pool (grupo da DropList), `[9]` peso do pool (soma 1.000.000).

**DropList** (pool → itens): `[1]` pool (prefixo 10/11 equipamento, 20/21 acessório, 30 joia), `[2]` classe (5 = todas),
`[3]` item ou `[6]` equipamento, `[4]/[5]` ou `[7]/[8]` quantidade, `[9]` chance para a própria classe, `[10]` chance geral (por milhão).

**PassiveItem** (relíquias; 24 × 100 níveis): `[1]` grupo, `[2]` tipo (1 equipamento, 2 gema, 3 pet, 4 pena, 5 runa), `[3]` tier,
`[4]` nível, `[7]/[8]` moeda/custo (não se sabe se por nível ou acumulado), `[9]/[10]` atributo/valor acumulado, `[12]` ícone, `[13]` nome, `[14]` descrição.

**Machina** (conferida com a referência): `[0]` id (= id da skill na Skill), `[2]` tier, `[7]` skill, `[8]/[9]` efeito de posse,
`[12]` retrato, `[13]` nome, `[14]` descrição (marcadores resolvidos pela AbilityAction). `[3]`, `[4]`, `[10]`, `[11]` não decifradas.

**UserLevel**: `[1]` level, `[2]` EXP para o próximo, `[3]/[4]` recompensa (pontos de habilidade das 3 classes).

**ContentUnlock**: `[3]` condição (1 level da conta, 3 limpar o estágio de id `[4]`, 4 não decifrada), `[4]` valor, `[10]` nome do conteúdo.

**Emblem** (38.556 linhas = peça × conjunto × variante × nível): `[2]` peça Ⅰ–Ⅵ (define o atributo principal), `[3]` conjunto 1–9,
`[4]` nível 0–16, `[5]` grau 1–7 (Desgastado … Grande), `[7]/[8]` atributo principal, `[9]` variante (não muda atributos),
`[11]` nº de opções liberadas (uma a cada 3 níveis), `[12]` grupo de opções (EmblemOption), `[13]` chance de melhorar (por milhão),
`[14]/[15]` moeda/custo da melhoria, `[21]` nome. Os atributos dependem só de peça, grau e nível.

**EmblemOption**: `[1]` grupo (10100 = grau 1 … 10700 = grau 7), `[2]` atributo, `[3]/[4]` mín/máx, `[5]` passo.

**EmblemSet**: `[2]` peças necessárias, `[3]/[4]` bônus, `[5]` skill do conjunto (Invencibilidade; ação ligada ao grupo da skill), `[7]` nome.

**Gacha** (caixas, ovos, cristais): `Item[10]` → grupo. `[1]` grupo, `[4]` pool (GachaList), `[13]` chance do pool (por milhão).
`[3]`, `[11]`, `[12]` e os grupos que não vêm de itens (lojas) não decifrados.

**GachaList**: `[1]` pool, `[4]` item, `[7]` equipamento, `[10]` asa/runa/pet, `[13]` visual (Skin), `[16]` emblema,
cada um seguido de quantidade mín/máx; `[19]` chance dentro do pool (por milhão).

**Quest**: `[2]` 1 = conquista da Steam, `[12]/[13]` tipo/alvo, `[28]` nome, `[29]` descrição.

## Builds

Cada build é um arquivo em `src/content/builds/` (ex.: `cavaleiro-20-39.md`), validado por `src/content.config.ts`:
se um nome não existir nos dados do jogo, ou não for da classe certa, o `npm run build` para e diz o que está errado.

```yaml
---
classe: Cavaleiro          # Cavaleiro, Patrulheiro ou Mago
levelMin: 20               # começo da faixa (use 1 ou múltiplos de 5)
levelMax: 39               # opcional; sem ele = "20+"
foco: Chefes               # opcional; permite mais de uma build na mesma faixa (ex.: Chefes, Farm)
rascunho: true             # opcional; mostra o selo "rascunho" (ainda não testada)
resumo: Uma frase sobre a build.
skills:                    # em ordem de prioridade; pontos = nível da skill (1 ponto por nível, máx. 10)
  - { nome: Moon Cleave, pontos: 10 }
  - { nome: Barricade, pontos: 5 }
asa: Asas da Investida
runa: Runa do Ataque Forte
pet: Gatinho
emblemas: [Conjunto PvE, Conjunto Crítico]
---
Texto livre em Markdown explicando as escolhas.
```

Decisão do dono: a build tem **só** skills (em ordem, com pontos), asa, runa, pet e conjuntos de emblemas. Campo fora dessa lista dá erro no build.

Pontos: 1 por nível de skill (Skill[14]/[15]); a conta ganha 1 por level a partir do 2. Cada pré-requisito pede um nível exato
de outra skill (Skill[10] aponta para o id do nível). O site soma os pré-requisitos que a build não listou e mostra o total.
O build para se: a skill passar do nível 10, um pré-requisito listado tiver menos pontos que o pedido, ou o total passar
dos pontos do `levelMax`.

Páginas: `/builds` (escolhe classe e level) → `/builds/<classe>/<degrau>` (degraus 1, 5, 10 … 105, porque equipamentos,
skills e personagens liberam em múltiplos de 5). A página mostra a build da faixa e a parte automática (personagens,
skills, conteúdos e melhores equipamentos liberados até aquele level).
