// Contas das calculadoras (Fase 5). Só usam os dados extraídos: nada de fórmula do código do jogo.
// shortcut: uma "volta" = abatesChefe abates + chefe, rendendo EXP/ouro do estágio + do chefe (rótulos ClearExpReward/BossKillExp
// da referência); cada abate rola os drops sem contar o DropCoolTime de 5 s. Conferir no jogo e ajustar se não bater.

/** "12.5%" ou "12.5% (Cavaleiro)" → 0.125 */
export const pct = (s: string) => parseFloat(s) / 100;

/** Chance de acontecer pelo menos uma vez em n tentativas independentes de chance p. */
export const atLeastOne = (p: number, n: number) => 1 - (1 - p) ** n;

export type PoolItem = { nome: string; chance: string; chanceClasse?: string };
export type Pools = Record<string, { nome: string; itens: PoolItem[] }>;
/** Uma rolagem: lista de [id do pool, chance do pool já multiplicada pela chance da rolagem]. */
export type Roll = [number, number][];

/** Chance do item dentro do pool. A DropList tem uma chance para a própria classe e outra geral. */
export function itemInPool(pools: Pools, poolId: number, item: string, classe: string) {
  let p = 0;
  for (const it of pools[poolId]?.itens ?? []) {
    if (it.nome !== item) continue;
    p += it.chanceClasse?.endsWith(`(${classe})`) ? pct(it.chanceClasse) : pct(it.chance);
  }
  return p;
}

/** Chance de cair o item num abate (pelo menos 1) e quantos caem em média por abate. */
export function perKill(pools: Pools, rolls: Roll[], item: string, classe: string) {
  const each = rolls.map((r) => r.reduce((sum, [id, p]) => sum + p * itemInPool(pools, id, item, classe), 0));
  return { chance: 1 - each.reduce((acc, p) => acc * (1 - p), 1), media: each.reduce((a, b) => a + b, 0) };
}

/** EXP que falta entre (level atual + EXP já feita nele) e o level alvo. */
export const expToLevel = (acumulada: number[], atual: number, expAtual: number, alvo: number) =>
  Math.max(0, acumulada[alvo - 1] - acumulada[atual - 1] - expAtual);
