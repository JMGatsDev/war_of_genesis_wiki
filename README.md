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
