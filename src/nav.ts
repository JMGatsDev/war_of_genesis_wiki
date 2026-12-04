// Menu lateral. Seção nova: adicionar aqui no grupo certo (ver skill adicionar-secao).
import equip from './data/equip.json';
import heroes from './data/heroes.json';
import skills from './data/skills.json';
import passives from './data/passives.json';
import items from './data/items.json';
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
}

export const nav: { group: string; items: NavItem[] }[] = [
  {
    group: 'Explorar',
    items: [
      { href: '/', label: 'Início' },
      { href: '/busca', label: 'Busca' },
      {
        href: '/estagios',
        label: 'Estágios e drops',
        count: stages.length,
        description: 'Ouro, EXP, monstros e tudo que pode cair em cada estágio, com as chances.',
      },
      {
        href: '/progressao',
        label: 'Progressão',
        count: progression.levels.length,
        description: 'EXP por level e o que libera cada conteúdo (pets, asas, runas, raid, emblemas...).',
      },
      {
        href: '/conquistas',
        label: 'Conquistas',
        count: achievements.length,
        description: 'Conquistas da Steam e o que cada uma pede.',
      },
    ],
  },
  {
    group: 'Coleção',
    items: [
      {
        href: '/personagens',
        label: 'Personagens',
        count: heroes.length,
        description: 'Atributos base, custo de desbloqueio e efeitos de posse e equipado.',
      },
      {
        href: '/skills',
        label: 'Skills',
        count: skills.length,
        description: 'Skills ativas e passivas de cada classe, com efeito no nível 1 e no máximo.',
      },
      {
        href: '/passivas',
        label: 'Passivas',
        count: passives.length,
        description: 'Árvore de treino: bônus permanentes, requisitos e custo total.',
      },
      {
        href: '/equipamentos',
        label: 'Equipamentos',
        count: equip.length,
        description: 'Armas, armaduras e acessórios com atributos, tier, classe e level.',
      },
      {
        href: '/itens',
        label: 'Itens',
        count: items.length,
        description: 'Moedas, materiais, caixas, joias e ingressos, com descrição e onde conseguir.',
      },
      {
        href: '/companheiros',
        label: 'Asas, runas e pets',
        count: companions.length,
        description: 'Efeito de posse, efeito equipado e valor de desmanche de cada asa, runa e pet.',
      },
      {
        href: '/reliquias',
        label: 'Relíquias',
        count: relics.length,
        description: 'Bônus permanentes do nível 1 ao 100 e o custo total em fragmentos.',
      },
      {
        href: '/machina',
        label: 'Machina',
        count: machina.length,
        description: 'Efeito de posse e skill de cada Machina.',
      },
      {
        href: '/emblemas',
        label: 'Emblemas',
        count: emblems.pecas.length,
        description: 'Bônus de conjunto, atributos de cada peça do +0 ao +16 e faixas das opções aleatórias.',
      },
      {
        href: '/caixas',
        label: 'Caixas e ovos',
        count: boxes.length,
        description: 'O que sai de cada caixa, ovo e cristal, com as chances.',
      },
      {
        href: '/monstros',
        label: 'Monstros',
        count: monsters.length,
        description: 'Ataque, defesa, HP e resistências de cada monstro e chefe, por estágio e dificuldade.',
      },
    ],
  },
  {
    group: 'Ferramentas',
    items: [
      { href: '/builds', label: 'Builds por classe e level' },
      { href: '/calculadoras', label: 'Calculadoras' },
    ],
  },
];
