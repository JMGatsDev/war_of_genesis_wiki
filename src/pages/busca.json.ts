// Gera /busca.json no build: o índice compacto que a busca do topo baixa na primeira vez que recebe foco.
import { searchIndex } from '../searchIndex';
import { url } from '../url';

export const GET = () => new Response(JSON.stringify(searchIndex.map((r) => [r.nome, r.secao, url(r.href)])));
