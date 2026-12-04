// Menu lateral. Seção nova: adicionar aqui no grupo certo (ver skill adicionar-secao).
import equip from './data/equip.json';
import heroes from './data/heroes.json';
import skills from './data/skills.json';
import passives from './data/passives.json';
import { items } from './items';
import companions from './data/companions.json';
import monsters from './data/monsters.json';
import stages from './data/stages.json';
import relics from './data/relics.json';
import machina from './data/machina.json';
import progression from './data/progression.json';
import emblems from './data/emblems.json';
import boxes from './data/boxes.json';
import achievements from './data/achievements.json';

export interface NavItem {
  href: string;
  label: string;
  /** nº de registros, mostrado na home */
  count?: number;
  description?: string;
  /** ícone do jogo (public/icons) */
  icon?: string;
  /** ou um desenho de `glyphs` (para seções sem ícone no jogo) */
  glyph?: keyof typeof glyphs;
}

/** Ícones simples de traço (viewBox 24), feitos para a wiki. */
export const glyphs = {
  home: 'M3 11l9-8 9 8M5 10v10h14V10',
  search: 'M10 4a6 6 0 1 0 0 12a6 6 0 1 0 0-12M15 15l6 6',
  map: 'M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3zM9 3v15M15 6v15',
  skull: 'M12 3a8 8 0 0 0-8 8c0 3 2 5 4 6v3h8v-3c2-1 4-3 4-6a8 8 0 0 0-8-8M9 11h.01M15 11h.01',
  chart: 'M4 20h16M6 16l4-5 4 3 5-7',
  trophy: 'M8 4h8v5a4 4 0 0 1-8 0zM8 6H4v2a3 3 0 0 0 4 3M16 6h4v2a3 3 0 0 1-4 3M12 13v4M8 21h8M10 17h4v4h-4z',
  swords: 'M14.5 17.5L3 6V3h3l11.5 11.5M13 19l6-6M16 16l4 4M19 21l2-2',
  calc: 'M6 3h12v18H6zM9 7h6M9 12h.01M12 12h.01M15 12h.01M9 16h.01M12 16h.01M15 16h.01',
};

export const nav: { group: string; items: NavItem[] }[] = [
  {
    group: 'Explorar',
    items: [
      { href: '/', label: 'Início', glyph: 'home' },
      { href: '/busca', label: 'Busca', glyph: 'search' },
      {
        href: '/estagios',
        label: 'Estágios e drops',
        glyph: 'map',
        count: stages.length,
        description: 'Ouro, EXP, monstros e tudo que pode cair em cada estágio, com as chances.',
      },
      {
        href: '/monstros',
        label: 'Monstros',
        glyph: 'skull',
        count: monsters.length,
        description: 'Ataque, defesa, HP e resistências de cada monstro e chefe, por estágio e dificuldade.',
      },
      {
        href: '/progressao',
        label: 'Progressão',
        glyph: 'chart',
        count: progression.levels.length,
        description: 'EXP por level e o que libera cada conteúdo (pets, asas, runas, raid, emblemas...).',
      },
      {
        href: '/conquistas',
        label: 'Conquistas',
        glyph: 'trophy',
        count: achievements.length,
        description: 'Conquistas da Steam e o que cada uma pede.',
      },
    ],
  },
  {
    group: 'Personagens',
    items: [
      {
        href: '/personagens',
        label: 'Personagens',
        icon: heroes[0].retrato,
        count: heroes.length,
        description: 'Atributos base, custo de desbloqueio e efeitos de posse e equipado.',
      },
      {
        href: '/skills',
        label: 'Skills',
        icon: skills[0].icone,
        count: skills.length,
        description: 'Skills ativas e passivas de cada classe, com efeito no nível 1 e no máximo.',
      },
      {
        href: '/passivas',
        label: 'Passivas',
        icon: passives[0].icone,
        count: passives.length,
        description: 'Árvore de treino: bônus permanentes, requisitos e custo total.',
      },
      {
        href: '/machina',
        label: 'Machina',
        icon: machina[0].retrato,
        count: machina.length,
        description: 'Efeito de posse e skill de cada Machina.',
      },
    ],
  },
  {
    group: 'Equipamento',
    items: [
      {
        href: '/equipamentos',
        label: 'Equipamentos',
        icon: equip[0].icone,
        count: equip.length,
        description: 'Armas, armaduras e acessórios com atributos, tier, classe e level.',
      },
      {
        href: '/companheiros',
        label: 'Asas, runas e pets',
        icon: companions[0].icone,
        count: companions.length,
        description: 'Efeito de posse, efeito equipado e valor de desmanche de cada asa, runa e pet.',
      },
      {
        href: '/emblemas',
        label: 'Emblemas',
        icon: 'Icon_EmblemBox',
        count: emblems.pecas.length,
        description: 'Bônus de conjunto, atributos de cada peça do +0 ao +16 e faixas das opções aleatórias.',
      },
      {
        href: '/reliquias',
        label: 'Relíquias',
        icon: relics[0].icone,
        count: relics.length,
        description: 'Bônus permanentes do nível 1 ao 100 e o custo total em fragmentos.',
      },
    ],
  },
  {
    group: 'Itens',
    items: [
      {
        href: '/itens',
        label: 'Itens',
        icon: items[0].icone,
        count: items.length,
        description: 'Moedas, materiais, caixas, joias e ingressos, com descrição e onde conseguir.',
      },
      {
        href: '/caixas',
        label: 'Caixas e ovos',
        icon: 'Icon_PetBox_00',
        count: boxes.length,
        description: 'O que sai de cada caixa, ovo e cristal, com as chances.',
      },
    ],
  },
  {
    group: 'Ferramentas',
    items: [
      { href: '/builds', label: 'Builds por classe e level', glyph: 'swords' },
      { href: '/calculadoras', label: 'Calculadoras', glyph: 'calc' },
    ],
  },
];
