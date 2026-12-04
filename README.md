# War of Genesis Idle Loot — Wiki

**Versão 1.1** · no ar em **https://jmgatsdev.github.io/war_of_genesis_wiki/**

Wiki de fã, não oficial, em português. Os dados vêm do cache do jogo. War of Genesis: Idle Loot, nomes, dados e arte pertencem à Newnormal Soft.

## Telas

| Início | Build por classe e level |
|---|---|
| ![Página inicial](docs/prints/inicio.png) | ![Build do Patrulheiro level 60](docs/prints/build.png) |
| **Equipamentos** | **Personagem** |
| ![Lista de equipamentos com filtros](docs/prints/equipamentos.png) | ![Página de um personagem](docs/prints/personagem.png) |
| **Calculadora de farm** | |
| ![Calculadora de farm](docs/prints/calculadora-farm.png) | |

## O que tem na versão 1.1

- Dados do jogo: personagens, skills, passivas, equipamentos, itens, asas/runas/pets, relíquias, Machina, emblemas, caixas, monstros, estágios e drops, progressão e conquistas.
- Builds por classe e level, validadas contra os dados do jogo.
- Calculadoras de level, farm e pontos de skill.
- Busca geral com sugestões, ícones do jogo e layout para celular (menu lateral e tabelas viram cartões).
- Visual novo (1.1): tema escuro com dourado, números no formato brasileiro, página 404 própria.

## Arquitetura

```
cache do jogo (.bin, MessagePack) → tools/extract.dart → src/data/*.json → Astro (src/pages) → site
```

Cache: `%USERPROFILE%\AppData\LocalLow\Newnormal Soft\War of Genesis Idle Loot\*_table.bin`.
Formato: um inteiro (quantidade de linhas) seguido das linhas, cada linha é uma lista posicional sem nomes de coluna.
