"""Extrai do jogo só os ícones que a wiki usa e salva em public/icons/<nome>.png.

Uso (na raiz do projeto):  python -I tools/icons.py
Precisa de UnityPy (pip install UnityPy). Os arquivos do jogo são só lidos, nunca alterados.
Os nomes vêm dos campos "icone" e "retrato" de src/data/*.json (gere antes com `npm run extract`).
"""
import json
import pathlib
import sys

import UnityPy

ROOT = pathlib.Path(__file__).resolve().parent.parent
BUNDLE = pathlib.Path(
    r"D:\Program Files (x86)\Steam\steamapps\common\War of Genesis Idle Loot"
    r"\Genesis_Data\StreamingAssets\aa\StandaloneWindows64\atlas_assets_all.bundle"
)
OUT = ROOT / "public" / "icons"


def wanted_names() -> set[str]:
    names: set[str] = set()

    def walk(x):
        if isinstance(x, list):
            for v in x:
                walk(v)
        elif isinstance(x, dict):
            for k, v in x.items():
                if k in ("icone", "retrato") and isinstance(v, str):
                    names.add(v)
                else:
                    walk(v)

    for f in (ROOT / "src" / "data").glob("*.json"):
        walk(json.loads(f.read_text(encoding="utf-8")))
    return names


def main() -> int:
    if not BUNDLE.exists():
        print(f"Pacote de ícones não encontrado: {BUNDLE}")
        return 1
    wanted = wanted_names()
    OUT.mkdir(parents=True, exist_ok=True)
    env = UnityPy.load(str(BUNDLE))
    saved = set()
    for obj in env.objects:
        if obj.type.name != "Sprite":
            continue
        sprite = obj.read()
        name = sprite.m_Name
        if name not in wanted or name in saved:
            continue
        sprite.image.save(OUT / f"{name}.png")
        saved.add(name)
    missing = sorted(wanted - saved)
    # Lista para o site saber quais ícones existem (ícone ausente = sem imagem, sem quebrar a página).
    (ROOT / "src" / "data" / "icons.json").write_text(json.dumps(sorted(saved), ensure_ascii=False), encoding="utf-8")
    size = sum(p.stat().st_size for p in OUT.glob("*.png")) / 1e6
    print(f"{len(saved)} ícones salvos em public/icons ({size:.1f} MB). Faltando no jogo: {len(missing)} {missing[:5]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
