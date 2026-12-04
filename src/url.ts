// Prefixa o caminho com o base do site (GitHub Pages serve em /war_of_genesis_wiki/). Todo link interno passa por aqui.
export const url = (path: string) => import.meta.env.BASE_URL.replace(/\/$/, '') + path;
