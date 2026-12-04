// Coleções de conteúdo escrito pelo dono (ver src/content/). O schema valida cada build no build:
// nome errado de skill, asa, runa, pet ou conjunto faz o `npm run build` parar com a mensagem do erro.
// Decisão do dono (2026-12-03): build tem só skills (em ordem de prioridade), asa, runa, pet e conjunto de emblemas.
import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';
import skills from './data/skills.json';
import companions from './data/companions.json';
import emblems from './data/emblems.json';
import { pointsAt, skillPoints } from './builds';

export const classes = ['Cavaleiro', 'Patrulheiro', 'Mago'] as const;
export const slots = [
  'Arma', 'Secundária', 'Cabeça', 'Peitoral', 'Luvas', 'Botas', 'Ombreiras', 'Capa',
  'Anel', 'Brinco', 'Colar', 'Bracelete', 'Cinto', 'Broche',
] as const;

const oneOf = (names: string[], what: string) =>
  z.string().refine((v) => names.includes(v), (v) => ({ message: `${what} "${v}" não existe nos dados do jogo` }));

const companion = (tipo: string) => oneOf(companions.filter((c) => c.tipo === tipo).map((c) => c.nome), tipo);

const builds = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/builds' }),
  schema: z
    .object({
      classe: z.enum(classes),
      levelMin: z.number().int().min(1),
      levelMax: z.number().int().optional(), // vazio = sem limite (ex.: 100+)
      exemplo: z.boolean().default(false), // true = build de demonstração, não é recomendação real
      rascunho: z.boolean().default(false), // true = montada pelos dados, ainda não testada no jogo
      foco: z.string().optional(), // ex.: "Chefes", "Farm"; várias builds na mesma faixa precisam de focos diferentes
      resumo: z.string(),
      // em ordem de prioridade; pontos = nível da skill (1 ponto por nível, máx. 10)
      skills: z.array(z.object({ nome: oneOf(skills.map((s) => s.nome), 'Skill'), pontos: z.number().int().min(1).max(10) }).strict()).default([]),
      asa: companion('Asas').optional(),
      runa: companion('Runa').optional(),
      pet: companion('Pet').optional(),
      emblemas: z.array(oneOf(emblems.conjuntos.map((c) => c.nome), 'Conjunto de emblemas')).default([]), // ex.: 4 PvE + 2 Veneno
    })
    .strict() // campo desconhecido (ex.: "personagem") vira erro, em vez de sumir sem aviso
    .superRefine((b, ctx) => {
      const issue = (message: string) => ctx.addIssue({ code: 'custom', message });
      for (const { nome, pontos } of b.skills) {
        const s = skills.find((s) => s.nome === nome && s.classe === b.classe);
        if (!s) { issue(`A skill "${nome}" não é da classe ${b.classe}`); continue; }
        if (pontos > s.niveis) issue(`"${nome}" vai só até o nível ${s.niveis}`);
        if (s.desbloqueio > (b.levelMax ?? 200)) issue(`"${nome}" só libera no level ${s.desbloqueio}`);
        for (const r of s.requisitoNivel) {
          const listed = b.skills.find((x) => x.nome === r.nome);
          if (listed && listed.pontos < r.nivel) issue(`"${nome}" pede "${r.nome}" nível ${r.nivel}, mas a build põe ${listed.pontos}`);
        }
      }
      const { total } = skillPoints(b.classe, b.skills);
      const max = pointsAt(b.levelMax ?? 200);
      if (total > max) issue(`A build gasta ${total} pontos (com pré-requisitos), mas no level ${b.levelMax ?? 200} só há ${max}`);
      if (b.levelMax !== undefined && b.levelMax < b.levelMin) issue('levelMax menor que levelMin');
    }),
});

export const collections = { builds };
