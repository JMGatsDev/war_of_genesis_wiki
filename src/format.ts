// Formata números para exibição em pt-BR (1.469 · 7,53%). Só na tela: os JSON seguem com ponto decimal,
// porque src/calc.ts lê esse formato.
const nf = new Intl.NumberFormat('pt-BR', { maximumFractionDigits: 4 });

export function fmt<T>(v: T): T | string {
  if (typeof v === 'number') return nf.format(v);
  if (typeof v !== 'string') return v;
  return v
    // decimal: 1.2 → 1,2. Ponto + 3 dígitos sem "%" já é milhar pt-BR vindo do extrator ("3.000 Ouro"); "1.242%" é decimal.
    .replace(/(\d)\.(?!\d{3}(?![\d%]))(?=\d)/g, '$1,')
    .replace(/(?<![\d,.\-/])\d{4,}(?![\d\-/])/g, (n) => nf.format(Number(n))); // milhar: 1500 → 1.500 (não mexe em "1-1" nem em datas)
}

// autoteste rápido (roda no build, falha alto se a regra quebrar)
const ok = (a: unknown, b: unknown) => { if (a !== b) throw new Error(`fmt: esperado "${b}", veio "${a}"`); };
ok(fmt(1469), '1.469');
ok(fmt('Ataque +1500'), 'Ataque +1.500');
ok(fmt('Dano +0.8%'), 'Dano +0,8%');
ok(fmt('12.5% (Cavaleiro)'), '12,5% (Cavaleiro)');
ok(fmt('Normal 1-1'), 'Normal 1-1');
ok(fmt('1755100'), '1.755.100');
ok(fmt('Precisão 100'), 'Precisão 100');
ok(fmt('3.000 Ouro'), '3.000 Ouro');
ok(fmt('16.018.933.800 Ouro'), '16.018.933.800 Ouro');
ok(fmt('1.242%'), '1,242%');
ok(fmt('+1.2345'), '+1,2345');
