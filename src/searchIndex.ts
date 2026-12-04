// Índice da busca geral: um resultado por nome em cada seção. Usado por /busca e pelas sugestões do topo (/busca.json).
// Seção nova: acrescentar aqui.
import equips from './data/equip.json';
import heroes from './data/heroes.json';
import skills from './data/skills.json';
import passives from './data/passives.json';
import { items } from './items';
import companions from './data/companions.json';
import monsters from './data/monsters.json';
import stages from './data/stages.json';
import relics from './data/relics.json';
import machina from './data/machina.json';
import emblems from './data/emblems.json';
import boxes from './data/boxes.json';
import achievements from './data/achievements.json';

const q = (s: string) => encodeURIComponent(s);

export const searchIndex: { nome: string; secao: string; href: string }[] = [
  ...heroes.map((h) => ({ nome: h.nome, secao: 'Personagens', href: `/personagens/${h.id}` })),
  ...skills.map((s) => ({ nome: s.nome, secao: `Skill · ${s.classe}`, href: `/skills?q=${q(s.nome)}` })),
  ...[...new Set(equips.map((e) => e.nome))].map((nome) => ({ nome, secao: 'Equipamentos', href: `/equipamentos?q=${q(nome)}` })),
  ...companions.map((c) => ({ nome: c.nome, secao: c.tipo, href: `/companheiros?q=${q(c.nome)}` })),
  ...[...new Map(monsters.filter((m) => m.tipo !== 'Normal').map((m) => [m.nome, m])).values()].map((m) => ({ nome: m.nome, secao: m.tipo, href: `/monstros?q=${q(m.nome)}` })),
  ...items.map((i) => ({ nome: i.nome, secao: `Item · ${i.categoria}`, href: `/itens?q=${q(i.nome)}` })),
  ...relics.map((r) => ({ nome: r.nome, secao: 'Relíquia', href: `/reliquias?q=${q(r.nome)}` })),
  ...machina.map((m) => ({ nome: m.nome, secao: 'Machina', href: `/machina?q=${q(m.nome)}` })),
  ...emblems.conjuntos.map((c) => ({ nome: c.nome, secao: 'Emblema', href: '/emblemas' })),
  ...emblems.pecas.map((p) => ({ nome: p.nome, secao: 'Emblema', href: `/emblemas?q=${q(p.nome)}` })),
  ...boxes.map((b) => ({ nome: b.nome, secao: 'Caixa', href: `/caixas?q=${q(b.nome)}` })),
  ...passives.map((p) => ({ nome: p.nome, secao: 'Passivas', href: `/passivas?q=${q(p.nome)}` })),
  ...achievements.map((a) => ({ nome: a.nome, secao: 'Conquista', href: `/conquistas?q=${q(a.nome)}` })),
  ...stages.map((s) => ({ nome: `${s.estagio} · ${s.local}`, secao: 'Estágio', href: `/estagios/${s.id}` })),
];
