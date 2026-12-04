// Itens que aparecem no site. shortcut: ornamentos, bandanas e ingressos parecem conteúdo não lançado; tirar daqui se aparecerem no jogo.
import all from './data/items.json';
const hidden = ['Ornamento', 'Bandana', 'Ingresso'];
export const items = all.filter((i) => !hidden.includes(i.categoria));
