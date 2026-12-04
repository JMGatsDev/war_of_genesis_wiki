// Autoteste das contas das calculadoras. Rodar: node src/calc.check.ts
import assert from 'node:assert/strict';
import { atLeastOne, expToLevel, itemInPool, pct, perKill, type Pools } from './calc.ts';

const close = (a: number, b: number) => assert.ok(Math.abs(a - b) < 1e-9, `${a} != ${b}`);
close(pct('12.5% (Cavaleiro)'), 0.125);
close(atLeastOne(0.5, 2), 0.75);
const pools: Pools = {
  1: { nome: 'T1', itens: [{ nome: 'Espada', chance: '1%', chanceClasse: '12.5% (Cavaleiro)' }, { nome: 'Elmo', chance: '11.5%' }] },
};
close(itemInPool(pools, 1, 'Espada', 'Cavaleiro'), 0.125);
close(itemInPool(pools, 1, 'Espada', 'Mago'), 0.01);
// Estágio Normal 1-1: rolagem de 12%, pool T1 com 90% → 10.8% por rolagem; Elmo 11.5% → 1.242%.
close(perKill(pools, [[[1, 0.108]]], 'Elmo', 'Mago').chance, 0.108 * 0.115);
const two = perKill(pools, [[[1, 0.5]], [[1, 0.5]]], 'Elmo', 'Mago');
close(two.media, 0.115);
close(two.chance, 1 - (1 - 0.0575) ** 2);
assert.equal(expToLevel([0, 252, 830], 1, 100, 3), 730);
console.log('calc ok');
