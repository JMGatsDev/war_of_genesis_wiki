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
