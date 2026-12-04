// Lê as tabelas MessagePack do cache do jogo e gera JSON para o site.
// Uso: dart run tools/extract.dart
import 'dart:convert';
import 'dart:io';

import 'package:msgpack_dart/msgpack_dart.dart' as msgpack;

final cacheDir = Directory(
    '${Platform.environment['USERPROFILE']}/AppData/LocalLow/Newnormal Soft/War of Genesis Idle Loot');

const ptCol = 10, enCol = 3; // colunas de idioma na tabela Locale

// Significado das colunas, deduzido cruzando os dados (ícones, nomes). Ver tools/README.md.
const classes = {1: 'Cavaleiro', 2: 'Patrulheiro', 3: 'Mago', 5: 'Todas'};
const slots = {
  1: 'Arma', 2: 'Secundária', 3: 'Cabeça', 4: 'Peitoral', 5: 'Luvas', 6: 'Botas', 7: 'Ombreiras',
  8: 'Capa', 9: 'Anel', 10: 'Brinco', 11: 'Colar', 12: 'Bracelete', 13: 'Cinto', 14: 'Broche',
};

/// Formato do arquivo: um inteiro (quantidade de linhas) seguido das linhas, uma após a outra.
List<dynamic> readTable(String name) {
  final f = cacheDir
      .listSync(recursive: true)
      .whereType<File>()
      .firstWhere((f) => f.uri.pathSegments.last == '${name}_table.bin');
  final d = msgpack.Deserializer(f.readAsBytesSync());
  final count = d.decode() as int;
  return [for (var i = 0; i < count; i++) d.decode()];
}

void writeJson(String path, Object data) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(const JsonEncoder.withIndent(' ').convert(data));
}

void main(List<String> args) {
  if (!cacheDir.existsSync()) {
    stderr.writeln('Cache do jogo não encontrado: ${cacheDir.path}\nAbra o jogo uma vez para baixar os dados.');
    exit(1);
  }

  // --raw: despeja todas as tabelas cruas em tools/raw/ para estudar colunas novas.
  if (args.contains('--raw')) {
    for (final f in cacheDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('_table.bin'))) {
      final name = f.uri.pathSegments.last.replaceAll('_table.bin', '');
      writeJson('tools/raw/$name.json', readTable(name));
    }
    print('Tabelas cruas em tools/raw/');
  }

  final locale = {for (final r in readTable('Locale')) r[0] as String: (r[ptCol] ?? r[enCol]) as String?};
  String? t(String? key) => key == null ? null : locale[key];

  // código do atributo (ex.: 1001) -> chave de texto (ex.: AbilityType_Attack_Plus)
  final abilities = {for (final r in readTable('Ability')) r[8]: r[6] as String?};

  // Chances (*Rate: acerto, crítico, relâmpago...) somam direto; multiplicadores e dano são %.
  // Conferido com as fórmulas Final_* e a wiki de referência (ver .claude/docs/dados-do-jogo.md).
  String withUnit(int code, num value) {
    final key = abilities[code] ?? '';
    // Escudo (Barrier) e cura (Heal) são % do HP. "RatePer" (ex.: DropRatePer) é %, "Rate" sozinho não.
    final isPercent = RegExp(r'Per|Damage|Barrier|Heal').hasMatch(key) && !RegExp(r'Rate(?!Per)').hasMatch(key);
    return isPercent ? '${num2(value)}%' : num2(value);
  }

  String stat(int code, num value) {
    final key = abilities[code] ?? '';
    final template = t(key) ?? '$key {0}';
    return template.replaceAll('{0}', withUnit(code, value));
  }

  // Listas paralelas de códigos e valores. Código 0 = vazio (ex.: personagem inicial sem efeito).
  List<String> stats(List codes, List values) =>
      [for (var i = 0; i < codes.length && i < values.length; i++) if (codes[i] != 0) stat(codes[i], values[i])];

  final itemNames = {for (final r in readTable('Item')) r[0]: t(r[18])};

  final equips = [
    for (final r in readTable('Equip'))
      {
        'id': r[0],
        'nome': t(r[23]) ?? r[23],
        'tier': r[2],
        'tipo': r[3] == 2 ? 'Acessório' : 'Equipamento',
        'slot': slots[r[4]] ?? 'Slot ${r[4]}',
        'classe': classes[r[5]] ?? 'Classe ${r[5]}',
        'level': r[6],
        'atributos': stats(r[7], r[8]),
        'icone': r[20],
      }
  ];
  writeJson('src/data/equip.json', equips);
  print('equip.json: ${equips.length} equipamentos');

  // Hero: colunas conferidas com a wiki de referência (Cecily, id 201). Mapa no README.
  final heroes = [
    for (final r in readTable('Hero'))
      {
        'id': r[0],
        'nome': t(r[38]) ?? r[38],
        'classe': classes[r[6]] ?? 'Classe ${r[6]}',
        'tier': r[3],
        'desbloqueio': r[7],
        'custo': r[9] == 0 ? 'Grátis' : '${fmt(r[9])} ${itemNames[r[8]] ?? 'item ${r[8]}'}',
        'ataque': r[10],
        'defesa': r[11],
        'hp': r[12],
        'velAtaque': r[13],
        'alcance': r[14],
        'velMovimento': r[15],
        'precisao': r[16],
        'esquiva': r[17],
        'critico': r[18],
        'danoCritico': r[19],
        'recuperacao': r[20],
        'efeitoPosse': stats(r[26], r[27]), // vale enquanto o personagem estiver desbloqueado
        'efeitoEquipado': stats(r[23], r[24]), // vale só com o personagem ativo
        // r[31] aponta para SkillTypes (animações, só coreano), não para as skills. Skills são por classe.
        'retrato': r[34],
      }
  ];
  writeJson('src/data/heroes.json', heroes);
  print('heroes.json: ${heroes.length} personagens');

  // ---------- Skills de classe ----------
  // Skill: uma linha por nível. [1] grupo, [3] nível, [4] level de desbloqueio, [6] 2 ativa / 3 passiva,
  // [7] classe, [10] pré-requisitos (ids de nível), [11]/[12] bônus permanente, [17] recarga (s),
  // [28] ícone, [31] nome, [32] descrição. Conferido com a referência (classe Cavaleiro).
  final actions = {for (final r in readTable('AbilityAction')) r[0]: r};

  // Descrição com {n} preenchidos. Cada nível de skill dispara ações encadeadas (id, id+1, id+2...)
  // e cada ação ocupa um bloco de 7 marcadores a partir de b = 7*k:
  // {2+b} dano %, {3+b..6+b} valores de buff ({6+b} = janela do efeito quando a[3] != 0),
  // {7+b} gatilho (chance por milhão, ou segundos/vezes), {8+b} duração.
  // {100} = bônus permanente. Marcador sem valor conhecido vira "?".
  // `extra`: marcadores de fora da skill, ex.: {200+} bônus de ouro/drop/EXP das asas, runas e pets.
  String describe(List? skill, String? template, [Map<int, String> extra = const {}]) {
    if (template == null) return '';
    final p = <int, String>{...extra};
    // Ações em sequência a partir do id; pode haver buraco (asas/runas começam em id+1).
    var block = 0;
    for (var k = 0; skill != null && k < 6; k++) {
      final a = actions[skill[0] + k];
      if (a == null || a[1] != skill[0]) continue;
      final b = 7 * block++;
      if ((a[21] as List).isNotEmpty) p[2 + b] = '${num2(a[21][0])}%';
      for (var j = 0; j < (a[25] as List).length && j < 4; j++) p[3 + b + j] = withUnit(a[23][j], a[25][j]);
      if (a[3] != 0) p[6 + b] = num2(a[3]); // janela do efeito em s ("por 20s, ao ativar Relâmpago...")
      // shortcut: gatilho >= 1000 tratado como chance por milhão; confirmar se aparecer valor estranho.
      if (a[7] != 0) p[7 + b] = a[7] >= 1000 ? '${num2(a[7] / 10000)}%' : num2(a[7]);
      if (a[27] != 0) p[8 + b] = num2(a[27]);
    }
    if (skill != null && (skill[12] as List).isNotEmpty) p[100] = withUnit(skill[11][0], skill[12][0]);
    return template.replaceAllMapped(RegExp(r'\{(\d+)\}'), (m) => p[int.parse(m[1]!)] ?? '?');
  }

  final skillTable = readTable('Skill');
  final skillById = {for (final r in skillTable) r[0]: r};
  final skillRows = skillTable.where((r) => r[31] != null && classes.containsKey(r[7]) && r[7] != 5);
  final skillGroups = <int, List<List>>{};
  for (final r in skillRows) {
    skillGroups.putIfAbsent(r[1], () => []).add(r);
  }
  final skillName = {for (final g in skillGroups.values) for (final r in g) r[0]: t(g.first[31])};

  final skills = [
    for (final g in skillGroups.values)
      () {
        g.sort((a, b) => (a[3] as int).compareTo(b[3]));
        final first = g.first, last = g.last;
        return {
          'id': first[1],
          'nome': t(first[31]) ?? first[31],
          'classe': classes[first[7]],
          'tipo': first[6] == 2 ? 'Ativa' : 'Passiva',
          'desbloqueio': first[4],
          'recarga': first[17] == 0 ? '-' : '${first[17]}s',
          'niveis': g.length,
          'requisito': [for (final id in first[10] as List) skillName[id] ?? '$id'],
          // [10] aponta para um nível específico da outra skill (ex.: nível 3); [14]/[15] = 1 ponto de habilidade por nível.
          'requisitoNivel': [
            for (final id in first[10] as List) {'nome': skillName[id] ?? '$id', 'nivel': skillById[id]?[3] ?? 1}
          ],
          'nivel1': describe(first, t(first[32])),
          'nivelMax': describe(last, t(last[32])),
          'icone': first[28],
        };
      }()
  ];
  writeJson('src/data/skills.json', skills);
  final unresolved = skills.where((s) => '${s['nivel1']}'.contains('?')).length;
  print('skills.json: ${skills.length} skills ($unresolved com marcador não resolvido)');

  // ---------- Árvore de passivas (treino) ----------
  // PassiveSkill: uma linha por nível. [1] grupo, [2] nível, [3] requisito (id de nível: grupo + nível),
  // [5]/[6] moeda/custo do nível, [7]/[8] atributo/valor acumulado, [11] nome.
  final passiveRows = readTable('PassiveSkill');
  final passiveGroups = <int, List<List>>{};
  for (final r in passiveRows) {
    passiveGroups.putIfAbsent(r[1], () => []).add(r);
  }
  String reqName(int levelId) {
    final g = passiveGroups[levelId - levelId % 1000];
    return g == null ? '$levelId' : '${t(g.first[11])} nv. ${levelId % 1000}';
  }

  final passives = [
    for (final g in passiveGroups.values)
      {
        'id': g.first[1],
        'nome': t(g.first[11]) ?? g.first[11],
        'nivelMax': g.length,
        'nivel1': stat(g.first[7][0], g.first[8][0]),
        'maximo': stat(g.last[7][0], g.last[8][0]),
        'requisito': [for (final id in g.first[3] as List) reqName(id)],
        'custoTotal': '${fmt(g.fold<num>(0, (s, r) => s + r[6][0]))} ${itemNames[g.first[5][0]] ?? ''}'.trim(),
        'icone': g.first[10],
      }
  ];
  writeJson('src/data/passives.json', passives);
  print('passives.json: ${passives.length} passivas');

  // ---------- Itens ----------
  // Item: [0] id, [2] tier, [3] categoria, [15] ícone, [18] nome, [19] descrição, [20] como conseguir.
  // Categorias 1–6 conferidas com a referência; 7–9 ela não mostra (deduzidas pelos nomes).
  const itemCategories = {
    1: 'Moedas e materiais', 3: 'Item de EXP', 4: 'Caixa', 5: 'Item de atributo', 6: 'Joia',
    7: 'Ornamento', 8: 'Bandana', 9: 'Ingresso',
  };
  String clean(String? s) => (s ?? '').replaceAll(RegExp(r'<[^>]+>'), '').trim(); // tira tags de cor do jogo
  final items = [
    for (final r in readTable('Item'))
      if (t(r[18]) != null) // 11 itens sem nome no jogo (placeholders) ficam de fora
        {
          'id': r[0],
          'nome': t(r[18]),
          'tier': r[2],
          'categoria': itemCategories[r[3]] ?? 'Categoria ${r[3]}',
          'descricao': clean(t(r[19])),
          'comoConseguir': clean(t(r[20])),
          'icone': r[15],
        }
  ];
  writeJson('src/data/items.json', items);
  print('items.json: ${items.length} itens');

  // ---------- Asas, runas e pets (tabela Pet) ----------
  // [0] id, [2] tier, [3] tipo, [7]/[8] bônus de ouro/drop/EXP (marcadores {200+}), [9] skill (efeito equipado),
  // [10]/[11] efeito de posse, [13]/[14] desmanche (item/quantidade), [23] nome, [24] descrição.
  // Conferido com a referência (Asas da Investida 410010, Fortune Wings 420020).
  const companionTypes = {1: 'Asas', 2: 'Runa', 3: 'Pet'};
  final companions = [
    for (final r in readTable('Pet'))
      {
        'id': r[0],
        'nome': t(r[23]) ?? r[23],
        'tipo': companionTypes[r[3]] ?? 'Tipo ${r[3]}',
        'tier': r[2],
        'efeitoPosse': stats(r[10], r[11]),
        'efeitoEquipado': clean(describe(
          (r[9] as List).isEmpty ? null : skillById[r[9][0]],
          t(r[24]),
          {for (var j = 0; j < (r[8] as List).length; j++) 200 + j: withUnit(r[7][j], r[8][j])},
        )),
        'desmanche': '${fmt(r[14])} ${itemNames[r[13]] ?? 'item ${r[13]}'}',
        'icone': r[20],
      }
  ];
  writeJson('src/data/companions.json', companions);
  final cu = companions.where((c) => '${c['efeitoEquipado']}'.contains('?')).length;
  print('companions.json: ${companions.length} asas/runas/pets ($cu com marcador não resolvido)');

  // ---------- Monstros ----------
  // Stage: [0] id, [2] nº do estágio (1–10), [4] dificuldade (1–10), [5] área (1–4),
  // [13] monstros normais, [18] chefe, [41] nome do local. Ordem das dificuldades conferida com a referência.
  const difficultyKeys = ['Normal', 'Hard', 'Nightmare', 'Hell', 'Inferno', 'Chaos', 'Abyss', 'Transcendent', 'Divine', 'Eternal'];
  final difficulties = [for (final k in difficultyKeys) t('UI_Stage_Title_$k') ?? k];
  String areaName(int a) => t('UI_StageTile_Stage_${a.toString().padLeft(2, '0')}') ?? 'Área $a';

  final stageOf = <int, Map<String, dynamic>>{};
  for (final s in readTable('Stage')) {
    final info = {
      'dificuldade': difficulties[s[4] - 1],
      'area': areaName(s[5]),
      'estagio': '${difficulties[s[4] - 1]} ${s[5]}-${s[2]}',
      'local': t(s[41]) ?? '',
      'ordem': s[3], // 1–400, para ordenar
    };
    for (final m in [...s[13], ...s[18]]) {
      stageOf[m] = info;
    }
  }
  final models = {for (final r in readTable('Resource')) r[0]: r[1] as String};
  // "npc_goblin_warrior_001" -> "goblin warrior"
  String modelLabel(String? m) =>
      (m ?? '').replaceFirst(RegExp(r'^n?pc_'), '').replaceAll(RegExp(r'_\d+$|_(male|female|nogender)'), '').replaceAll('_', ' ').replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase());
  // Monstros fora dos estágios, pelo prefixo do id. shortcut: "Senhor elemental" deduzido do nome; confirmar no jogo.
  String contentOf(int id) => switch (id ~/ 10000) { 60 => 'Chefe mundial', 70 => 'Raid', 81 || 82 || 83 => 'Senhor elemental', _ => 'Outro' };

  // Monster: [0] id, [3] 1 normal / 3 chefe, [7] ataque, [8] defesa, [9] HP (texto), [14] precisão, [15] esquiva,
  // [16] crítico, [17] dano crítico, [18]/[19] resistências (códigos/valores), [40] modelo (Resource), [42] nome (só chefes).
  final monsters = [
    for (final r in readTable('Monster'))
      () {
        final st = stageOf[r[0]];
        return {
          'id': r[0],
          'nome': t(r[42]) ?? modelLabel(models[r[40]]),
          'tipo': st == null ? contentOf(r[0]) : (r[3] == 3 ? 'Chefe' : 'Normal'),
          'estagio': st?['estagio'] ?? 'Nível ${r[0] % 1000}',
          'dificuldade': st?['dificuldade'] ?? '-',
          'area': st?['area'] ?? '-',
          'local': st?['local'] ?? '',
          'ordem': st?['ordem'] ?? 1000 + r[0] % 1000,
          'ataque': r[7],
          'defesa': r[8],
          'hp': num.parse('${r[9]}').round(),
          'precisao': r[14],
          'esquiva': r[15],
          'critico': r[16],
          'danoCritico': r[17],
          'resistencias': stats(r[18], r[19]).where((s) => !RegExp(r'[ +-]0%?$').hasMatch(s)).toList(),
        };
      }()
  ]..sort((a, b) => (a['ordem'] as int).compareTo(b['ordem'] as int));
  writeJson('src/data/monsters.json', monsters);
  print('monsters.json: ${monsters.length} monstros');

  // ---------- Estágios e drops ----------
  // Cadeia de drop (conferida com a referência, estágio 11110):
  //   Stage[31]/[32] (normais) e [35]/[36] (chefe): chance por rolagem (por milhão) / grupo da Drop, uma rolagem por par.
  //   Drop: [1] grupo, [4] grupo da DropList (o "pool"), [9] peso do pool (somam 1.000.000).
  //   DropList: [1] grupo, [2] classe (1–3; 5 = todas), [3] item (Item) ou [6] equipamento (Equip),
  //   [4]/[5] ou [7]/[8] quantidade mín/máx, [9] chance para a própria classe, [10] chance geral (por milhão).
  String pct(num perMillion) { final v = double.parse((perMillion / 10000).toStringAsPrecision(4)); return '${v % 1 == 0 ? v.toInt() : v}%'; }
  final equipById = {for (final e in equips) e['id']: e};
  final itemTier = {for (final r in readTable('Item')) r[0]: r[2]};
  // Prefixo do grupo (id ~/ 100000): 10/11 equipamento, 20/21 acessório, 30 joia.
  String poolKind(int g) => switch (g ~/ 100000) { 10 || 11 => 'Equipamento', 20 || 21 => 'Acessório', 30 => 'Joia', _ => 'Outros' };

  final pools = <int, Map<String, dynamic>>{};
  for (final r in readTable('DropList')) {
    final isEquip = r[6] != 0;
    final e = equipById[r[6]];
    final pool = pools.putIfAbsent(r[1], () => {
          'nome': '${poolKind(r[1])} Tier ${isEquip ? (e?['tier']) : itemTier[r[3]]}',
          'itens': <Map<String, dynamic>>[],
        });
    final (lo, hi) = isEquip ? (r[7], r[8]) : (r[4], r[5]);
    (pool['itens'] as List).add({
      'nome': isEquip ? (e?['nome'] ?? 'Equip ${r[6]}') : itemNames[r[3]] ?? 'Item ${r[3]}',
      'qtd': lo == hi ? '$lo' : '$lo–$hi',
      'chance': pct(r[10]),
      if (r[9] != 0) 'chanceClasse': '${pct(r[9])} (${classes[r[2]]})',
    });
  }

  final dropGroups = <int, List>{};
  for (final r in readTable('Drop')) {
    if (r[9] > 0) (dropGroups[r[1]] ??= []).add(r);
  }
  List rolls(List chances, List groups) => [
        for (var i = 0; i < chances.length && i < groups.length; i++)
          {
            'chance': pct(chances[i]),
            'pools': [
              for (final d in dropGroups[groups[i]] ?? [])
                {'id': d[4], 'nome': pools[d[4]]?['nome'] ?? '?', 'chance': pct(d[9]), 'porRolagem': pct(chances[i] * d[9] / 1000000)}
            ],
          }
      ];

  final monsterById = {for (final m in monsters) m['id']: m};
  final stageRows = readTable('Stage')..sort((a, b) => (a[3] as int).compareTo(b[3] as int));
  // Stage: [17] abates para chamar o chefe, [28]/[29] ouro/EXP ao limpar, [33]/[34] ouro/EXP do chefe.
  // shortcut: [37]/[38]/[39] (ex.: Barra de ouro, Bolsa de diamantes) não decifradas; ficam de fora até confirmar.
  final stages = [
    for (final s in stageRows)
      {
        'id': s[0],
        'estagio': '${difficulties[s[4] - 1]} ${s[5]}-${s[2]}',
        'dificuldade': difficulties[s[4] - 1],
        'area': areaName(s[5]),
        'local': t(s[41]) ?? '',
        'chefe': monsterById[s[18][0]]?['nome'] ?? '-',
        'abatesChefe': s[17],
        'ouro': s[28],
        'exp': s[29],
        'ouroChefe': s[33],
        'expChefe': s[34],
        'chanceDrop': [for (final c in s[31]) pct(c)].join(' + '),
        'monstros': [...s[13], ...s[18]],
        'drops': rolls(s[31], s[32]),
        'dropsChefe': rolls(s[35], s[36]),
      }
  ];
  writeJson('src/data/stages.json', stages);
  writeJson('src/data/droppools.json', {for (final e in pools.entries) '${e.key}': e.value});
  print('stages.json: ${stages.length} estágios, droppools.json: ${pools.length} pools');

  // ---------- Relíquias ----------
  // PassiveItem (uma linha por nível, 24 relíquias × 100): [1] grupo, [2] tipo (1 equipamento, 2 gema, 3 pet, 4 pena, 5 runa),
  // [3] tier, [4] nível, [7]/[8] moeda/custo do nível, [9]/[10] atributo/valor acumulado, [12] ícone, [13] nome, [14] descrição.
  const relicKinds = {1: 'Equipamento', 2: 'Gema', 3: 'Essência de pet', 4: 'Pena', 5: 'Runa'};
  final relicGroups = <int, List>{};
  for (final r in readTable('PassiveItem')) {
    (relicGroups[r[1]] ??= []).add(r);
  }
  final relics = [
    for (final g in relicGroups.values)
      () {
        g.sort((a, b) => (a[4] as int).compareTo(b[4] as int));
        final first = g.first, last = g.last;
        return {
          'id': first[1],
          'nome': t(first[13]) ?? first[13],
          'tipo': relicKinds[first[2]] ?? 'Tipo ${first[2]}',
          'tier': first[3],
          'nivelMax': last[4],
          'nivel1': stat(first[9][0], first[10][0]),
          'maximo': stat(last[9][0], last[10][0]),
          // shortcut: não se sabe se [8] é custo do nível ou acumulado; mostra nível 1 → 100 até confirmar no jogo.
          'custo': '${fmt(first[8][0])} → ${fmt(last[8][0])} ${itemNames[first[7][0]] ?? ''}'.trim(),
          'descricao': t(first[14]) ?? '',
          'icone': first[12],
        };
      }()
  ];
  writeJson('src/data/relics.json', relics);
  print('relics.json: ${relics.length} relíquias');

  // ---------- Machina ----------
  // Machina: [0] id (= id da skill), [2] tier, [8]/[9] efeito de posse, [12] retrato, [13] nome, [14] descrição.
  // shortcut: [3], [4], [10], [11] não decifradas (custo? poder?); confirmar com a referência.
  final machina = [
    for (final r in readTable('Machina'))
      {
        'id': r[0],
        'nome': t(r[13]) ?? r[13],
        'tier': r[2],
        'efeitoPosse': stats(r[8], r[9]),
        'skill': clean(describe(skillById[r[7][0]], t(r[14]))),
        'recarga': skillById[r[7][0]]?[17] ?? '-',
        'retrato': r[12],
      }
  ]..sort((a, b) => (b['tier'] as int).compareTo(a['tier'] as int));
  writeJson('src/data/machina.json', machina);
  print('machina.json: ${machina.length} machinas (${machina.where((m) => '${m['skill']}'.contains('?')).length} com "?")');

  // ---------- Progressão ----------
  // UserLevel: [1] level, [2] EXP para o próximo level, [3]/[4] recompensa (pontos de habilidade das 3 classes).
  num acc = 0;
  final levels = [
    for (final r in readTable('UserLevel'))
      {
        'level': r[1],
        'exp': r[2],
        'expAcumulada': (acc += r[2]) - r[2],
        'recompensa': [for (var i = 0; i < r[3].length; i++) '${itemNames[r[3][i]]} ×${r[4][i]}'].join(', '),
      }
  ];
  // ContentUnlock: [3] condição (1 level da conta, 3 limpar o estágio [4]; 4 = não decifrada), [4] valor, [10] nome.
  final stageLabel = {for (final s in stages) s['id']: s['estagio']};
  final unlocks = [
    for (final r in readTable('ContentUnlock'))
      {
        'nome': t(r[10]) ?? r[10],
        'condicao': switch (r[3]) {
          1 => 'Level ${r[4]}',
          3 => 'Limpar ${stageLabel[r[4]] ?? 'estágio ${r[4]}'}',
          _ => 'Condição ${r[3]}: ${r[4]}', // shortcut: tipo 4 (valores 10000/20000/30000) não decifrado
        },
        'ordem': r[3] * 100000 + r[4],
      }
  ]..sort((a, b) => (a['ordem'] as int).compareTo(b['ordem'] as int));
  writeJson('src/data/progression.json', {'levels': levels, 'desbloqueios': unlocks});
  print('progression.json: ${levels.length} levels, ${unlocks.length} desbloqueios');

  // ---------- Emblemas ----------
  // Emblem (uma linha por peça × conjunto × variante × nível): [2] peça (Ⅰ–Ⅵ, define o atributo principal), [3] conjunto (1–9),
  // [4] nível de melhoria (0–16), [5] grau (1–7), [7]/[8] atributo principal, [9] variante (não muda atributos),
  // [11] nº de opções aleatórias liberadas, [12] grupo de opções (EmblemOption, = grau), [13] chance de melhorar (por milhão),
  // [14]/[15] moeda/custo da melhoria, [21] nome. Atributos dependem só de peça, grau e nível (conferido no extrator).
  final emblemRows = readTable('Emblem').where((r) => r[3] == 1 && r[9] == 0).toList();
  final emblemPieces = <String, List>{};
  for (final r in emblemRows) {
    (emblemPieces['${r[2]}-${r[5]}'] ??= []).add(r);
  }
  final pieces = [
    for (final g in emblemPieces.values)
      () {
        g.sort((a, b) => (a[4] as int).compareTo(b[4] as int));
        final first = g.first, last = g.last;
        final gold = g.fold<num>(0, (s, r) => s + r[15]);
        return {
          'nome': t(first[21]) ?? first[21],
          'peca': first[2],
          'grau': first[5],
          'base': stats(first[7], first[8]),
          'maximo': stats(last[7], last[8]),
          'nivelMax': last[4],
          'opcoes': last[11],
          'custo': '${fmt(gold)} ${itemNames[first[14]] ?? ''}'.trim(),
          'chances': '${pct(first[13])} → ${pct(g[g.length - 2][13])}',
        };
      }()
  ]..sort((a, b) => (a['peca'] as int) * 10 + (a['grau'] as int) - (b['peca'] as int) * 10 - (b['grau'] as int));
  // grau → nome do grau, tirado do nome da peça Ⅰ ("Emblema Desgastado da Destruição Ⅰ" → "Desgastado").
  final gradeName = {
    for (final p in pieces.where((p) => p['peca'] == 1))
      p['grau']: '${p['nome']}'.replaceAll(RegExp(r'Emblema ?| ?da Destruição.*'), '').trim()
  };
  final optionTable = <int, Map<String, dynamic>>{};
  for (final r in readTable('EmblemOption')) {
    final grade = (r[1] as int) ~/ 100 % 100; // 10100 → 1
    final row = optionTable.putIfAbsent(r[2], () => {'opcao': stat(r[2], 0).replaceFirst(RegExp(r'[ +-]*0%?$'), '')});
    final unit = stat(r[2], 0).endsWith('%') ? '%' : '';
    row['g$grade'] = '${num2(r[3])}–${num2(r[4])}$unit';
  }
  final sets = [
    for (final r in readTable('EmblemSet'))
      {
        'nome': t(r[7]) ?? r[7],
        'pecas': r[2],
        // A skill do conjunto (890011) tem a ação ligada ao grupo ([1]), não ao id: descreve a partir do grupo.
        'bonus': r[5] != 0
            ? [clean(describe([skillById[r[5]]![1], ...skillById[r[5]]!.skip(1)], t(skillById[r[5]]![32])))]
            : stats(r[3], r[4]),
      }
  ];
  writeJson('src/data/emblems.json', {
    'conjuntos': sets,
    'pecas': pieces,
    'graus': [for (var g = 1; g <= 7; g++) gradeName[g] ?? 'Grau $g'],
    'opcoes': optionTable.values.toList(),
  });
  print('emblems.json: ${sets.length} conjuntos, ${pieces.length} peças, ${optionTable.length} opções');

  // ---------- Caixas e ovos (Gacha) ----------
  // Item[10] → grupo da Gacha. Gacha: [1] grupo, [4] pool (GachaList), [13] peso do pool (por milhão).
  // GachaList: [1] pool, [4] item, [7] equipamento, [10] pet/asa/runa, [13] visual (Skin), [16] emblema,
  // cada um seguido de quantidade mín/máx; [19] chance no pool (por milhão).
  // shortcut: Gacha [3], [11], [12] e os 193 grupos que não vêm de itens (lojas/invocações) não decifrados.
  final petNames = {for (final c in readTable('Pet')) c[0]: t(c[23])};
  final skinNames = {for (final s in readTable('Skin')) s[0]: t(s[20])};
  final emblemNames = {for (final r in readTable('Emblem')) r[0]: t(r[21])};
  final gachaPools = <int, List<Map<String, dynamic>>>{};
  for (final r in readTable('GachaList')) {
    if (r[19] == 0) continue;
    final (String? name, lo, hi) = r[7] != 0
        ? (equipById[r[7]]?['nome'] as String?, r[8], r[9])
        : r[10] != 0
            ? (petNames[r[10]], r[11], r[12])
            : r[13] != 0
                ? (skinNames[r[13]], r[14], r[15])
                : r[16] != 0
                    ? (emblemNames[r[16]], r[17], r[18])
                    : (itemNames[r[4]], r[5], r[6]);
    (gachaPools[r[1]] ??= []).add({'nome': name ?? '?', 'qtd': lo == hi ? '$lo' : '$lo–$hi', 'chance': pct(r[19])});
  }
  final gachaGroups = <int, List>{};
  for (final r in readTable('Gacha')) {
    if (r[13] > 0) (gachaGroups[r[1]] ??= []).add(r);
  }
  final boxes = [
    for (final r in readTable('Item'))
      if (gachaGroups.containsKey(r[10]) && t(r[18]) != null)
        {
          'id': r[0],
          'nome': t(r[18]),
          'tier': r[2],
          'pools': [
            for (final g in gachaGroups[r[10]]!)
              {'chance': pct(g[13]), 'itens': gachaPools[g[4]] ?? []}
          ],
        }
  ];
  writeJson('src/data/boxes.json', boxes);
  print('boxes.json: ${boxes.length} caixas');

  // ---------- Conquistas ----------
  // Quest [2]==1: conquistas da Steam; [28] nome, [29] descrição.
  final achievements = [
    for (final r in readTable('Quest'))
      if (r[2] == 1) {'nome': t(r[28]) ?? r[28], 'descricao': t(r[29]) ?? ''}
  ];
  writeJson('src/data/achievements.json', achievements);
  print('achievements.json: ${achievements.length} conquistas');
}

/// 2.0 -> "2", 2.5 -> "2.5"
String num2(num v) => v % 1 == 0 ? v.toInt().toString() : double.parse(v.toStringAsFixed(4)).toString();

/// 3000000 -> "3.000.000"
String fmt(num n) => n.toInt().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
