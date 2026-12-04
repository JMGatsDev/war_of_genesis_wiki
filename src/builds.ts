// Ajudantes das páginas de build: slugs de classe e "degraus" de level.
// Equipamentos mudam a cada 5 levels (1, 10, 15 ... 105) e skills/personagens também liberam em múltiplos de 5,
// então uma página por degrau cobre todos os levels: level 37 usa a página do 35.
export const classSlugs = { cavaleiro: 'Cavaleiro', patrulheiro: 'Patrulheiro', mago: 'Mago' } as const;
export type ClassSlug = keyof typeof classSlugs;
export const levelSteps = [1, ...Array.from({ length: 21 }, (_, i) => 5 * (i + 1))]; // 1, 5, 10 ... 105
export const stepFor = (level: number) => levelSteps.filter((s) => s <= level).at(-1) ?? 1;

import skills from './data/skills.json';

/** Pontos de habilidade no level L: 1 por level a partir do 2 (UserLevel[3]/[4]). */
export const pointsAt = (level: number) => Math.max(0, level - 1);

/**
 * Pontos por skill, já somando os pré-requisitos que a build não listou (cada nível custa 1 ponto).
 * Ex.: Boom Shot pede Double Down nv. 6 → Watcher nv. 4 → Rapid Fire nv. 5 → First Strike nv. 1.
 */
export function skillPoints(classe: string, chosen: { nome: string; pontos: number }[]) {
  const need = new Map<string, number>(chosen.map((s) => [s.nome, s.pontos]));
  const extra = new Map<string, number>();
  const visit = (nome: string) => {
    const s = skills.find((x) => x.nome === nome && x.classe === classe);
    for (const r of s?.requisitoNivel ?? []) {
      const have = need.get(r.nome) ?? extra.get(r.nome) ?? 0;
      if (have < r.nivel) {
        if (need.has(r.nome)) continue; // pontos insuficientes numa skill listada: o schema acusa
        extra.set(r.nome, r.nivel);
      }
      visit(r.nome);
    }
  };
  chosen.forEach((s) => visit(s.nome));
  const total = [...need.values(), ...extra.values()].reduce((a, b) => a + b, 0);
  return { extra, total };
}
