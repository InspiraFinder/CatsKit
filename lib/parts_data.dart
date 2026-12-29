/// 完整 Navimoe 数据模型
/// 参考: https://github.com/SAK-20744/Navimoe
library;

// ========== 稀有度 ==========
enum Rarity { r1, r2, r3, r4, r5, r6 }

/// 等级上限：国际服 R6 = 18、其余 20；
/// 国服每个部件额外开放 2 级（R6 = 20、R5 及以下 = 22）。
int maxLevelForRarity(Rarity r, {String server = 'intl'}) =>
    (r == Rarity.r6 ? 18 : 20) + (server == 'cn' ? 2 : 0);

// ========== 分类 ==========
enum PartCategory { body, weapon, wheel, gadget }

// ========== 武器/装置分类 ==========
enum PartClass { none, melee, ranged, autoAim, minion, special }

// ========== 赞助商 ==========
enum Sponsor { none, mecha, naturalis, gluttony, sporty }

// ========== 属性增长模式 (SIP) ==========
enum StatsIncrementPattern { r1, r2, r3, r4, r5, r6, r6Legacy }

/// 根据 SIP 和等级计算最终属性值
///
/// [maxLevel] 不传时按 SIP 推断（R6/R6Legacy = 18，其余 = 20）；
/// 国服部件会传入自己的上限（R6 = 20、其余 = 22），超出仍按上限截断。
///
/// [cn] 为 true 时启用国服新版曲线（只影响最后两级）：
/// - R6：19 / 20 级；其余稀有度：21 / 22 级
/// - 倒数第二级 = 旧版该级数值 × 1.02
/// - 最高级 = （新的倒数第二级 + 旧公式的一级增量）× 1.02
///
/// 注意：新曲线只适用于 **HP / ATK**；随从 HP（[PartData.mHp]）仍用旧曲线，
/// 调用时要传 `cn: false`。
double mapToLevel(
  double base,
  int level,
  StatsIncrementPattern sip, {
  int? maxLevel,
  bool cn = false,
}) {
  if (level <= 1) return base;
  final maxLv =
      maxLevel ??
      (sip == StatsIncrementPattern.r6 || sip == StatsIncrementPattern.r6Legacy
          ? 18
          : 20);
  if (level > maxLv) level = maxLv;

  // 国服：最后两级按「1.02 倍」新曲线
  if (cn && level >= maxLv - 1) {
    final prevOld = _mapToLevelRaw(base, maxLv - 1, sip, maxLv);
    final topOld = _mapToLevelRaw(base, maxLv, sip, maxLv);
    final step = topOld - prevOld; // 旧公式的「19→20」类增量
    final newPrev = (prevOld * 1.02).floorToDouble();
    if (level < maxLv) return newPrev;
    return ((newPrev + step) * 1.02).floorToDouble();
  }
  return _mapToLevelRaw(base, level, sip, maxLv);
}

/// 旧版成长曲线（[mapToLevel] 的基础计算，不做国服 1.02 修正）
double _mapToLevelRaw(
  double base,
  int level,
  StatsIncrementPattern sip,
  int maxLv,
) {
  if (level <= 1) return base;
  if (level > maxLv) level = maxLv;

  double result = base;
  if (sip == StatsIncrementPattern.r6Legacy) {
    // 与 data.js 的 mapToLevelBySip 保持一致：
    //   delta  = floor(base * 0.19163)
    //   delta2 = floor(base / 15)          （固定值）
    // 每级：base += delta; delta += delta2
    int v = base.toInt();
    int delta = (v * 0.19163).floor();
    int delta2 = (v / 15).floor();
    for (int i = 2; i <= level; i++) {
      v += delta;
      delta += delta2;
    }
    return v.toDouble();
  }
  for (int i = 2; i <= level && i <= 16; i++) {
    result = (result * 1.2).floorToDouble();
  }
  if (level >= 17) {
    final fixedDelta = ((result * 0.0875) - 1).floorToDouble();
    result += fixedDelta * (level - 16);
  }
  return result;
}

// ========== 加成 ==========
class BonusData {
  final PartCategory category;
  final int percent;
  const BonusData(this.category, this.percent);
}

// ========== 插槽 ==========
class SlotData {
  final int weapon;
  final int wheel;
  final int gadget;
  const SlotData(this.weapon, this.wheel, this.gadget);
}

// ========== 部件数据 ==========
class PartData {
  final String id;
  final String name;
  final String nameZh;
  final String nameJa;
  final PartCategory category;
  final Rarity rarity;
  final PartClass partClass;
  final Sponsor sponsor;
  final int hp1;
  final int atk1;
  final int mHp1;
  final int power;
  final BonusData? bonus;

  /// 整车 HP 最终加成（百分比，0 = 无）。
  ///
  /// 与 [bonus] 不同：这是整车 HP 汇总完（含分类/赞助/额外加成）后再乘的
  /// 一个独立乘区，例如觉醒部件的「HP+25%」。
  final int finalHpPct;

  final SlotData? slots;
  final StatsIncrementPattern sip;
  final String? imageCn; // 国服专用图片路径；null 时使用 assets/images/<id>.png

  /// 觉醒（Apex）部件的本体 id；非觉醒部件为 null。
  ///
  /// 觉醒部件作为独立部件存在：数值与本体相同，额外带一条分类加成；
  /// 形状数据等仅本体有的信息可沿该字段回退到本体。
  final String? apexOf;

  /// 是否为觉醒部件
  bool get isAwakened => apexOf != null;

  /// 是否为国服部件：国服等级上限比国际服额外多 2 级。
  final bool isCn;

  const PartData({
    required this.id,
    required this.name,
    this.nameZh = '',
    this.nameJa = '',
    required this.category,
    required this.rarity,
    this.partClass = PartClass.none,
    this.sponsor = Sponsor.none,
    this.hp1 = 0,
    this.atk1 = 0,
    this.mHp1 = 0,
    this.power = 0,
    this.bonus,
    this.finalHpPct = 0,
    this.slots,
    this.sip = StatsIncrementPattern.r1,
    this.imageCn,
    this.apexOf,
    this.isCn = false,
  });

  int get maxLevel => maxLevelForRarity(rarity, server: isCn ? 'cn' : 'intl');

  /// 只用于国服表：把同一部件标记为国服（等级上限 +2）
  PartData asCn() => PartData(
    id: id,
    name: name,
    nameZh: nameZh,
    nameJa: nameJa,
    category: category,
    rarity: rarity,
    partClass: partClass,
    sponsor: sponsor,
    hp1: hp1,
    atk1: atk1,
    mHp1: mHp1,
    power: power,
    bonus: bonus,
    finalHpPct: finalHpPct,
    slots: slots,
    sip: sip,
    imageCn: imageCn,
    apexOf: apexOf,
    isCn: true,
  );

  /// 只改基础数值（HP / ATK / 随从 HP）的小副本，其余字段原样保留
  PartData withBaseStats({int? hp1, int? atk1, int? mHp1}) => PartData(
    id: id,
    name: name,
    nameZh: nameZh,
    nameJa: nameJa,
    category: category,
    rarity: rarity,
    partClass: partClass,
    sponsor: sponsor,
    hp1: hp1 ?? this.hp1,
    atk1: atk1 ?? this.atk1,
    mHp1: mHp1 ?? this.mHp1,
    power: power,
    bonus: bonus,
    finalHpPct: finalHpPct,
    slots: slots,
    sip: sip,
    imageCn: imageCn,
    apexOf: apexOf,
    isCn: isCn,
  );

  double hp(int level) => mapToLevel(
    hp1.toDouble(),
    level,
    sip,
    maxLevel: maxLevel,
    cn: isCn,
  );
  double atk(int level) => mapToLevel(
    atk1.toDouble(),
    level,
    sip,
    maxLevel: maxLevel,
    cn: isCn,
  );
  double get hpMax => hp(maxLevel);
  double get atkMax => atk(maxLevel);
  double mHp(int level) {
    final s = sip == StatsIncrementPattern.r6Legacy
        ? StatsIncrementPattern.r6
        : sip;
    // 随从 HP 不参与国服新版曲线（18→19 / 19→20 的新口径只用于 HP / ATK）
    return mapToLevel(
      mHp1.toDouble(),
      level,
      s,
      maxLevel: maxLevel,
      cn: false,
    );
  }

  String get categoryLabel {
    switch (category) {
      case PartCategory.body:
        return '车身';
      case PartCategory.weapon:
        return '武器';
      case PartCategory.wheel:
        return '车轮';
      case PartCategory.gadget:
        return '配件';
    }
  }

  String categoryLabelEn(String? locale) {
    if (locale == 'zh') return categoryLabel;
    switch (category) {
      case PartCategory.body:
        return 'Body';
      case PartCategory.weapon:
        return 'Weapon';
      case PartCategory.wheel:
        return 'Wheel';
      case PartCategory.gadget:
        return 'Gadget';
    }
  }

  String get rarityLabel => rarity.name.toUpperCase();

  String get sponsorLabel {
    switch (sponsor) {
      case Sponsor.none:
        return '';
      case Sponsor.mecha:
        return 'Mecha Corp';
      case Sponsor.naturalis:
        return 'Naturalis Inc';
      case Sponsor.gluttony:
        return 'Gluttony Ltd';
      case Sponsor.sporty:
        return 'Sporty LLC';
    }
  }

  String get classLabel {
    switch (partClass) {
      case PartClass.none:
        return '';
      case PartClass.melee:
        return '近战';
      case PartClass.ranged:
        return '远程';
      case PartClass.autoAim:
        return '自动瞄准';
      case PartClass.minion:
        return '随从';
      case PartClass.special:
        return '特殊';
    }
  }

  String classLabelEn(String? locale) {
    if (locale == 'zh') return classLabel;
    switch (partClass) {
      case PartClass.none:
        return '';
      case PartClass.melee:
        return 'Melee';
      case PartClass.ranged:
        return 'Ranged';
      case PartClass.autoAim:
        return 'Auto-Aim';
      case PartClass.minion:
        return 'Minion';
      case PartClass.special:
        return 'Special';
    }
  }

  String get slotsLabel {
    if (slots == null) return '';
    return '武${slots!.weapon} 轮${slots!.wheel} 配${slots!.gadget}';
  }

  String slotsLabelEn(String? locale) {
    if (slots == null) return '';
    if (locale == 'zh') return slotsLabel;
    return 'W${slots!.weapon} Wh${slots!.wheel} G${slots!.gadget}';
  }

  String get bonusLabel {
    if (bonus == null) return '';
    final cat = bonus!.category == PartCategory.body
        ? '车身'
        : bonus!.category == PartCategory.weapon
        ? '攻击'
        : bonus!.category == PartCategory.wheel
        ? '车轮'
        : '配件';
    return '$cat +${bonus!.percent}%';
  }

  String bonusLabelEn(String? locale) {
    if (bonus == null) return '';
    if (locale == 'zh') return bonusLabel;
    final cat = bonus!.category == PartCategory.body
        ? 'Body'
        : bonus!.category == PartCategory.weapon
        ? 'ATK'
        : bonus!.category == PartCategory.wheel
        ? 'Wheel'
        : 'Gadget';
    return '$cat +${bonus!.percent}%';
  }

  /// 整车 HP 最终加成展示文本，如 `HP+25%`
  String get finalHpLabel => 'HP+$finalHpPct%';

  /// 根据服务器返回部件图片资源路径
  String imagePath(String server) =>
      server == 'cn' && imageCn != null ? imageCn! : 'assets/images/$id.png';
}

// ========== 插槽常量 ==========
const s024 = SlotData(0, 2, 4);
const s121 = SlotData(1, 2, 1);
const s124 = SlotData(1, 2, 4);
const s123 = SlotData(1, 2, 3);
const s131 = SlotData(1, 3, 1);
const s202 = SlotData(2, 0, 2);
const s203 = SlotData(2, 0, 3);
const s221 = SlotData(2, 2, 1);
const s222 = SlotData(2, 2, 2);
const s223 = SlotData(2, 2, 3);
const s232 = SlotData(2, 3, 2);
const s233 = SlotData(2, 3, 3);
const s321 = SlotData(3, 2, 1);
const s331 = SlotData(3, 3, 1);
const s332 = SlotData(3, 3, 2);
const s322 = SlotData(3, 2, 2);
const s421 = SlotData(4, 2, 1);

// ========== 加成常量 ==========
const bBody5 = BonusData(PartCategory.body, 5);
const bBody10 = BonusData(PartCategory.body, 10);
const bBody15 = BonusData(PartCategory.body, 15);
const bBody20 = BonusData(PartCategory.body, 20);
const bWeapon5 = BonusData(PartCategory.weapon, 5);
const bWeapon10 = BonusData(PartCategory.weapon, 10);
const bWeapon15 = BonusData(PartCategory.weapon, 15);
const bWeapon20 = BonusData(PartCategory.weapon, 20);
const bWeapon25 = BonusData(PartCategory.weapon, 25);
const bWeapon50 = BonusData(PartCategory.weapon, 50);
const bWheel10 = BonusData(PartCategory.wheel, 10);
const bWheel15 = BonusData(PartCategory.wheel, 15);
const bWheel20 = BonusData(PartCategory.wheel, 20);
const bWheel25 = BonusData(PartCategory.wheel, 25);
const bWheel50 = BonusData(PartCategory.wheel, 50);
const bGadget10 = BonusData(PartCategory.gadget, 10);
const bGadget20 = BonusData(PartCategory.gadget, 20);
const bGadget25 = BonusData(PartCategory.gadget, 25);

// ========== 数据库 ==========
class PartDatabase {
  static final List<PartData> allParts = _buildAllParts();
  static final List<PartData> cnAllParts = _buildCnParts();
  static Map<PartCategory, List<PartData>>? _byCategory;

  /// 根据服务器返回对应的部件数据库
  static List<PartData> partsForServer(String server) =>
      server == 'cn' ? cnAllParts : allParts;

  static List<PartData> filterByCategory(PartCategory cat) {
    _byCategory ??= _buildIndex();
    return _byCategory![cat]!;
  }

  static Map<PartCategory, List<PartData>> _buildIndex() {
    final result = <PartCategory, List<PartData>>{};
    for (final cat in PartCategory.values) result[cat] = [];
    for (final p in allParts) result[p.category]!.add(p);
    return result;
  }

  static List<PartData> _buildAllParts() => [
    // ========== 车身 Bodies ==========
    // R6
    PartData(
      id: 'tubby_bus',
      name: 'Tubby Bus',
      nameZh: '肥猫巴士',
      nameJa: 'おデブバス',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 32500,
      power: 35,
      bonus: bWheel25,
      slots: s233,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'claw_rider',
      name: 'Claw Rider',
      nameZh: '利爪骑士',
      nameJa: 'クローライダー',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 45312,
      power: 35,
      bonus: bWeapon15,
      slots: s232,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'cool_ducky',
      name: 'Cool Ducky',
      nameZh: '酷酷鸭',
      nameJa: 'クールダック',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 55000,
      power: 35,
      bonus: bGadget10,
      slots: s123,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'iron_maiden',
      name: 'Iron Maiden',
      nameZh: '铁娘子',
      nameJa: 'アイアンメイデン',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 63600,
      power: 40,
      bonus: bWheel15,
      slots: s222,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'popsicle_beast',
      name: 'Popsicle Beast',
      nameZh: '冰棒野兽',
      nameJa: 'アイスキャンデー・ビースト',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 44713,
      power: 45,
      bonus: bWeapon10,
      slots: s421,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'phantom_circus',
      name: 'Phantom Circus',
      nameZh: '幻影马戏团',
      nameJa: 'ファントムサーカス',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 51000,
      power: 40,
      bonus: bGadget20,
      slots: s203,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'ram',
      name: 'R.A.M.',
      nameZh: 'R.A.M.',
      nameJa: 'R.A.M.',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 33000,
      power: 40,
      bonus: bWeapon10,
      slots: s332,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'schrodintech',
      name: 'Schrodintech',
      nameZh: '薛定谔科技',
      nameJa: 'シュレーディンテック',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 40329,
      power: 40,
      bonus: bGadget10,
      slots: s223,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'blossom_star',
      name: 'Blossom Star',
      nameZh: '繁花之星',
      nameJa: 'ブロッサムスター',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 42000,
      power: 35,
      bonus: bWeapon10,
      slots: s322,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'green_dragon',
      name: 'Green Dragon',
      nameZh: '绿龙',
      nameJa: 'グリーンドラゴン',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 50000,
      power: 35,
      bonus: bWeapon10,
      slots: s232,
      sip: StatsIncrementPattern.r6,
    ),
    // R5
    PartData(
      id: 'stingy_bandit',
      name: 'Stingy Bandit',
      nameZh: '尖刺强盗',
      nameJa: 'スティンギーバンディット',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 21240,
      power: 35,
      bonus: bWeapon10,
      slots: s232,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'diamond_pig',
      name: 'Diamond Pig',
      nameZh: '钻石猪',
      nameJa: 'ダイヤモンドピッグ',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 14160,
      power: 30,
      bonus: bWeapon10,
      slots: s322,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'golem',
      name: 'Golem',
      nameZh: '石巨人',
      nameJa: 'ゴーレム',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 18880,
      power: 35,
      bonus: bWeapon10,
      slots: s222,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'metal_beast',
      name: 'Metal Beast',
      nameZh: '金属野兽',
      nameJa: 'メタルビースト',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 18880,
      power: 30,
      bonus: bWheel50,
      slots: s222,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'purr_mobile',
      name: 'Purr-Mobile',
      nameZh: '咕噜战车',
      nameJa: 'ニャーモービル',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 18880,
      power: 35,
      bonus: bWeapon10,
      slots: s222,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: '5_alarm',
      name: '5 ALARM',
      nameZh: '5 ALARM',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 17700,
      power: 25,
      bonus: bWheel50,
      slots: s222,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'bone_shaker',
      name: 'BONE SHAKER',
      nameZh: 'BONE SHAKER',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 16520,
      power: 25,
      bonus: bWeapon10,
      slots: s221,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'shark_bite',
      name: 'SHARK BITE',
      nameZh: 'SHARK BITE',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 16520,
      power: 25,
      bonus: bWeapon10,
      slots: s221,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'tiger_shark',
      name: 'TIGER SHARK',
      nameZh: 'TIGER SHARK',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 17700,
      power: 25,
      bonus: bWheel50,
      slots: s222,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'twin_mill',
      name: 'TWIN MILL',
      nameZh: 'TWIN MILL',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 16520,
      power: 25,
      bonus: bWeapon10,
      slots: s221,
      sip: StatsIncrementPattern.r5,
    ),
    // R4
    PartData(
      id: 'flower_power',
      name: 'Flower Power',
      nameZh: '鲜花力量',
      nameJa: 'フラワーパワー',
      category: PartCategory.body,
      rarity: Rarity.r4,
      hp1: 25960,
      power: 30,
      slots: s421,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'stove',
      name: 'Stove',
      nameZh: '炉子',
      nameJa: 'ストーブ',
      category: PartCategory.body,
      rarity: Rarity.r4,
      hp1: 25960,
      power: 30,
      slots: s202,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'apocatlypse_bus',
      name: 'Apocatlypse Bus',
      nameZh: '猫咪天启巴士',
      nameJa: 'CATの黙示録バス',
      category: PartCategory.body,
      rarity: Rarity.r4,
      hp1: 16520,
      power: 25,
      slots: s222,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'wild_west_coach',
      name: 'Wild West Coach',
      nameZh: '狂野西部马车',
      nameJa: 'ワイルドウエストコーチ',
      category: PartCategory.body,
      rarity: Rarity.r4,
      hp1: 21240,
      power: 30,
      slots: s123,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'ufo',
      name: 'UFO',
      nameZh: '飞碟',
      nameJa: 'UFO',
      category: PartCategory.body,
      rarity: Rarity.r4,
      hp1: 16520,
      power: 30,
      slots: s123,
      sip: StatsIncrementPattern.r4,
    ),
    // R3
    PartData(
      id: 'paws_rover',
      name: 'Paws Rover',
      nameZh: '猫爪火星车',
      nameJa: '肉球探査車',
      category: PartCategory.body,
      rarity: Rarity.r3,
      hp1: 16520,
      power: 30,
      slots: s222,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'lantern',
      name: 'Lantern',
      nameZh: '灯笼',
      nameJa: '灯籠',
      category: PartCategory.body,
      rarity: Rarity.r3,
      hp1: 14160,
      power: 20,
      slots: s131,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'santas_sleigh',
      name: "Santa's Sleigh",
      nameZh: '圣诞老人的雪橇',
      nameJa: 'サンタのソリ',
      category: PartCategory.body,
      rarity: Rarity.r3,
      hp1: 21476,
      power: 25,
      slots: s222,
      sip: StatsIncrementPattern.r3,
    ),
    // R2
    PartData(
      id: 'corsair',
      name: 'Corsair',
      nameZh: '海盗船',
      nameJa: '海賊車',
      category: PartCategory.body,
      rarity: Rarity.r2,
      hp1: 14160,
      power: 20,
      slots: s121,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'fire_hazard',
      name: 'Fire Hazard',
      nameZh: '火焰危机',
      nameJa: 'ファイヤーハザード',
      category: PartCategory.body,
      rarity: Rarity.r2,
      hp1: 11800,
      power: 25,
      slots: s222,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'glacial_menace',
      name: 'Glacial Menace',
      nameZh: '冰川威胁',
      nameJa: 'グレイシャルメナス',
      category: PartCategory.body,
      rarity: Rarity.r2,
      hp1: 14160,
      power: 30,
      slots: s123,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'pig',
      name: 'Pig',
      nameZh: '猪',
      nameJa: 'ブタ',
      category: PartCategory.body,
      rarity: Rarity.r2,
      hp1: 18880,
      power: 15,
      slots: s221,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'land_bathyscaphe',
      name: 'Land Bathyscaphe',
      nameZh: '陆上型深海潜艇',
      nameJa: '陸上潜水艇',
      category: PartCategory.body,
      rarity: Rarity.r2,
      hp1: 15340,
      power: 25,
      slots: s222,
      sip: StatsIncrementPattern.r2,
    ),
    // R1
    PartData(
      id: 'cloud',
      name: 'Cloud',
      nameZh: '云朵',
      nameJa: '雲',
      category: PartCategory.body,
      rarity: Rarity.r1,
      hp1: 16520,
      power: 30,
      slots: s024,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'dozer',
      name: 'Dozer',
      nameZh: '推土机',
      nameJa: 'ドーザー',
      category: PartCategory.body,
      rarity: Rarity.r1,
      hp1: 11800,
      power: 20,
      slots: s121,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'cutter',
      name: 'Cutter',
      nameZh: '切割机',
      nameJa: 'カッター',
      category: PartCategory.body,
      rarity: Rarity.r1,
      hp1: 11800,
      power: 20,
      slots: s121,
      sip: StatsIncrementPattern.r1,
    ),

    // ========== 武器 Weapons ==========
    // R6
    PartData(
      id: 'mad_panda',
      name: 'Mad Panda',
      nameZh: '疯狂熊猫',
      nameJa: 'マッドパンダ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 13000,
      power: -15,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'kitty_orb',
      name: 'Kitty Orb',
      nameZh: '小猫能量球',
      nameJa: 'キティオーブ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 12675,
      mHp1: 35000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bBody20,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'hairball_thrower',
      name: 'Hairball Thrower',
      nameZh: '毛球投掷机',
      nameJa: '毛玉シューター',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 9000,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'mystic_slime',
      name: 'Mystic Slime',
      nameZh: '神秘史莱姆',
      nameJa: '神秘のスライム',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 12740,
      power: -15,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'gumball_gun',
      name: 'Gumball Gun',
      nameZh: '口香糖枪',
      nameJa: 'ガムボール銃',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 10920,
      power: -15,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'eel',
      name: 'Electric Eel',
      nameZh: '电鳗',
      nameJa: 'デンキウナギ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 10000,
      power: -10,
      partClass: PartClass.special,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'acid_alien',
      name: 'Acid Alien',
      nameZh: '强酸外星人',
      nameJa: 'アシッドエイリアン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 9000,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'bats',
      name: 'Bats',
      nameZh: '蝙蝠',
      nameJa: 'コウモリ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 9000,
      mHp1: 11000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'sea_monster',
      name: 'Sea Monster',
      nameZh: '海怪',
      nameJa: 'シーモンスター',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 12600,
      mHp1: 24000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'bento_drone',
      name: 'Bento Drone',
      nameZh: '便当无人机',
      nameJa: 'キャラ弁ドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 9000,
      mHp1: 30000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'blazing_dragon',
      name: 'Blazing Dragon',
      nameZh: '烈焰巨龙',
      nameJa: 'ブレイジングドラゴン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 14742,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'kappa_drone',
      name: 'Kappa Drone',
      nameZh: 'KAPPA无人机',
      nameJa: 'カッパドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 8000,
      mHp1: 11000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'mad_log',
      name: 'Mad Log',
      nameZh: '疯狂原木',
      nameJa: 'マッド丸太',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 10500,
      power: -5,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'space_drill',
      name: 'Space Drill',
      nameZh: '太空钻头',
      nameJa: 'スペースドリル',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 12007,
      power: -10,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'daruma_drone',
      name: 'Daruma Drone',
      nameZh: '达摩无人机',
      nameJa: 'ダルマドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 8250,
      mHp1: 12600,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'plasma_sentry',
      name: 'Plasma Sentry',
      nameZh: '等离子哨兵',
      nameJa: 'プラズマセントリー',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 5400,
      power: -5,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'robot_head',
      name: 'Robot Head',
      nameZh: '机器人头',
      nameJa: 'ロボットヘッド',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 10000,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'sonic_bell',
      name: 'Sonic Bell',
      nameZh: '音铃',
      nameJa: 'ソニックベル',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 9690,
      power: -5,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'spicy_barrage',
      name: 'Spicy Barrage',
      nameZh: '辛辣弹幕',
      nameJa: 'スパイシーバラージ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 9000,
      power: -5,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'water_trident',
      name: 'Water Trident',
      nameZh: '水纹三叉戟',
      nameJa: 'ウォータートライデント',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 10000,
      power: -5,
      partClass: PartClass.melee,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6Legacy,
    ),
    // R5
    PartData(
      id: 'cat_drone',
      name: 'Cat Drone',
      nameZh: '猫咪无人机',
      nameJa: 'CATドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 6000,
      mHp1: 10000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'diamond_carp',
      name: 'Diamond Carp',
      nameZh: '钻石鲤',
      nameJa: 'ダイヤモンドコイ',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 4000,
      power: -15,
      partClass: PartClass.autoAim,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'bbq_gun',
      name: 'BBQ Gun',
      nameZh: 'BBQ枪',
      nameJa: 'BBQガン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 4500,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'basketball_cannon',
      name: 'Basketball Cannon',
      nameZh: '篮球大炮',
      nameJa: 'バスケットボールキャノン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 2800,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bGadget25,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'double_catcus',
      name: 'Double Catcus',
      nameZh: '双头猫咪仙人掌',
      nameJa: 'ダブルネコサボテン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 3500,
      power: -10,
      partClass: PartClass.melee,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'gyro_spirit',
      name: 'Gyro Spirit',
      nameZh: '陀螺精神',
      nameJa: 'ジャイロスピリット',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 5500,
      power: -5,
      partClass: PartClass.ranged,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'horns_of_rage',
      name: 'Horns of Rage',
      nameZh: '愤怒之角',
      nameJa: '怒りのホーン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 5400,
      power: -5,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'cat_mine',
      name: "Cat's Mine",
      nameZh: '猫咪地雷炮',
      nameJa: 'CAT地雷',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 3750,
      power: -10,
      partClass: PartClass.autoAim,
      bonus: bGadget20,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'popcorn_launcher',
      name: 'Popcorn Launcher',
      nameZh: '爆米花发射器',
      nameJa: 'ポップコーンランチャー',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 4500,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'salmon_cannon',
      name: 'Salmon Cannon',
      nameZh: '三文鱼大炮',
      nameJa: 'サーモンキャノン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 3000,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'uncle_sam',
      name: 'Uncle Sam',
      nameZh: '山姆大叔',
      nameJa: 'アングル・サム',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 3000,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'shark_bite_jaws',
      name: 'SHARK BITE JAWS',
      nameZh: 'SHARK BITE下颚',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 4000,
      power: -10,
      partClass: PartClass.melee,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'twin_mill_laser',
      name: 'TWIN MILL LASER',
      nameZh: 'TWIN MILL激光头灯',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 3500,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'bone_shaker_skeleton_scream',
      name: 'BONE SHAKER SKELETON SCREAM',
      nameZh: 'BONE SHAKER幽灵头骨',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 3000,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    // R4
    PartData(
      id: 'meteo_shower',
      name: 'Meteo Shower',
      nameZh: '流星雨',
      nameJa: 'メテオシャワー',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 3500,
      power: -10,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'double_laser',
      name: 'Double Laser',
      nameZh: '双重激光',
      nameJa: 'ダブルレーザー',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 2500,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'root_whip',
      name: 'Root Whip',
      nameZh: '根茎之鞭',
      nameJa: 'ポイズンルート',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 4500,
      power: -10,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'golem_fist',
      name: 'Golem Fist',
      nameZh: '石巨人之拳',
      nameJa: 'ゴーレムフィスト',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 3750,
      power: -10,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'hearth',
      name: 'Hearth',
      nameZh: '壁炉',
      nameJa: 'ハース',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 4500,
      power: -10,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'hidden_claw',
      name: 'Hidden Claw',
      nameZh: '隐秘之爪',
      nameJa: '隠しクロー',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 5000,
      power: -15,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'sunflower',
      name: 'Sunflower',
      nameZh: '向日葵',
      nameJa: 'ヒマワリ',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 3500,
      power: -5,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r4,
    ),
    // R3
    PartData(
      id: 'blazing_mace',
      name: 'Blazing Mace',
      nameZh: '炽烈狼牙棒',
      nameJa: 'ブレイズメイス',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 2500,
      power: -5,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'eye_of_death',
      name: 'Eye of Death',
      nameZh: '死亡之眼',
      nameJa: 'デスアイ',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 4500,
      power: -10,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'flamethrower',
      name: 'Flamethrower',
      nameZh: '火焰喷射器',
      nameJa: '火炎放射器',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 4500,
      power: -10,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'golden_carp',
      name: 'Golden Carp',
      nameZh: '锦鲤',
      nameJa: '金のコイ',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 2000,
      power: -15,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'santas_laser_bell',
      name: "Santa's Laser Bell",
      nameZh: '圣诞老人的激光铃铛',
      nameJa: 'サンタのレーザーベル',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 4950,
      power: -10,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'trombone_cannon',
      name: 'Trombone Cannon',
      nameZh: '长号大炮',
      nameJa: 'トロンボーンキャノン',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 4000,
      power: -15,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r3,
    ),
    // R2
    PartData(
      id: 'spike_strike',
      name: 'Spike Strike',
      nameZh: '突刺',
      nameJa: 'スパイクストライク',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 3500,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'dozer_double_blade',
      name: 'Dozer Double Blade',
      nameZh: '双刃推土机',
      nameJa: 'ドーザーダブルブレード',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 3500,
      power: -10,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'dragon_mortar',
      name: 'Dragon Mortar',
      nameZh: '龙头炮',
      nameJa: 'ドラゴン迫撃砲',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 4570,
      power: -10,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'big_boy',
      name: 'Big Boy',
      nameZh: '大男孩',
      nameJa: 'ビッグボーイ',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 3500,
      power: -10,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'swift_laser',
      name: 'Swift Laser',
      nameZh: '迅捷激光',
      nameJa: 'スピードレーザー',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 2200,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'cutter_rocket',
      name: 'Cutter Rocket',
      nameZh: '火箭切割机',
      nameJa: 'カッターロケット',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 3000,
      power: -10,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'santas_double_rocket',
      name: "Santa's Double Rocket",
      nameZh: '圣诞老人的双火箭',
      nameJa: 'サンタのダブルロケット',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 3325,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    ),
    // R1
    PartData(
      id: 'ice_cream_mace',
      name: 'Ice Cream Mace',
      nameZh: '冰激凌瓦斯',
      nameJa: 'アイスクリームこん棒',
      category: PartCategory.weapon,
      rarity: Rarity.r1,
      atk1: 3500,
      power: -5,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'cutter_chainsaw',
      name: 'Cutter Chainsaw',
      nameZh: '链锯切割机',
      nameJa: 'カッターチェーンソー',
      category: PartCategory.weapon,
      rarity: Rarity.r1,
      atk1: 4000,
      power: -10,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'rotating_mega_drill_g19',
      name: 'Rotating Mega Drill G-19',
      nameZh: '旋转巨型钻头G-19',
      nameJa: '回転メガドリルG-19',
      category: PartCategory.weapon,
      rarity: Rarity.r1,
      atk1: 3500,
      power: -5,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'rotating_hyperboloid_g27',
      name: 'Rotating Hyperboloid G-27',
      nameZh: '旋转双曲面G-27',
      nameJa: '回転ハイバーボロイドG-27',
      category: PartCategory.weapon,
      rarity: Rarity.r1,
      atk1: 2500,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r1,
    ),

    // ========== 车轮 Wheels ==========
    // R6
    PartData(
      id: 'sand_tire',
      name: 'Sand Tire',
      nameZh: '沙地轮',
      nameJa: 'サンドタイヤ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 20060,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6Legacy,
    ),
    PartData(
      id: 'death_scooter',
      name: 'Death Scooter',
      nameZh: '死亡滑板轮',
      nameJa: 'デススクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 9440,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'life_scooter',
      name: 'Life Scooter',
      nameZh: '生命滑板轮',
      nameJa: 'ライフスクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 9440,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'sand_scooter',
      name: 'Sand Scooter',
      nameZh: '沙地滑板轮',
      nameJa: 'サンドスクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 17700,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6Legacy,
    ),
    PartData(
      id: 'flower_hover',
      name: 'Flower Hover',
      nameZh: '鲜花悬浮器',
      nameJa: 'フラワーホバー',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 9440,
      atk1: 1200,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'onion_thruster',
      name: 'Onion Thruster',
      nameZh: '洋葱推进器',
      nameJa: 'オニオンスラスタ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 9440,
      atk1: 1200,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'maki_knob',
      name: 'Maki Knob',
      nameZh: '手卷旋钮轮',
      nameJa: '巻き寿司ノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 8260,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'naruto_knob',
      name: 'Naruto Knob',
      nameZh: '鱼板旋钮轮',
      nameJa: 'ナルトノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 8260,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'nigiri_knob',
      name: 'Nigiri Knob',
      nameZh: '寿司旋钮轮',
      nameJa: '握り寿司ノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 8260,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'shuttle_knob',
      name: 'Shuttle Knob',
      nameZh: '航天飞机旋钮轮',
      nameJa: 'シャトルノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 8260,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'space_knob',
      name: 'Space Knob',
      nameZh: '太空旋钮轮',
      nameJa: 'スペースノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 8260,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'big_pumpkin_wheel',
      name: 'Big Pumpkin Wheel',
      nameZh: '大南瓜车轮',
      nameJa: 'ビッグパンプキンホイール',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 9912,
      atk1: 2100,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'small_pumpkin_wheel',
      name: 'Small Pumpkin Wheel',
      nameZh: '小南瓜车轮',
      nameJa: 'スモールパンプキンホイール',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 9204,
      atk1: 1500,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'coconut_knob',
      name: 'Coconut Knob',
      nameZh: '椰子旋钮轮',
      nameJa: 'ココナットノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 9440,
      bonus: bGadget25,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'seashell_roller',
      name: 'Seashell Roller',
      nameZh: '海贝滚轮',
      nameJa: 'シーシェルローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 18880,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r6,
    ),
    // R5
    PartData(
      id: 'boost_scooter',
      name: 'Boost Scooter',
      nameZh: '加速滑板轮',
      nameJa: 'ブーストスクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 9440,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'diamond_slow_scooter',
      name: 'Diamond Slow Scooter',
      nameZh: '钻石慢速滑板轮',
      nameJa: 'ダイヤモンドスロースクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 6490,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'diamond_slow_roller',
      name: 'Diamond Slow Roller',
      nameZh: '钻石慢速滚轮',
      nameJa: 'ダイヤモンドスローローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 5900,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'bandit_knob',
      name: 'Bandit Knob',
      nameZh: '强盗旋纽轮',
      nameJa: 'バンディットノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 7080,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'boost_knob',
      name: 'Boost Knob',
      nameZh: '加速旋钮轮',
      nameJa: 'ブーストノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 7080,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'rogue_knob',
      name: 'Rogue Knob',
      nameZh: '流氓旋纽轮',
      nameJa: 'ローグノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 7080,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'stingy_knob',
      name: 'Stingy Knob',
      nameZh: '尖刺旋纽轮',
      nameJa: 'スティンギーノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 7080,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'golem_tracks',
      name: 'Golem Tracks',
      nameZh: '石巨人履带',
      nameJa: 'ゴーレム無限軌道',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 7080,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: '5_alarm_bigfoot',
      name: '5 ALARM BIGFOOT',
      nameZh: '5 ALARM大脚轮',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 8968,
      atk1: 1000,
      bonus: bBody5,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'tiger_shark_bigfoot',
      name: 'TIGER SHARK BIGFOOT',
      nameZh: 'TIGER SHARK大脚轮',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 8968,
      atk1: 1500,
      bonus: bWeapon5,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: '5_alarm_tire',
      name: '5 ALARM TIRE',
      nameZh: '5 ALARM轱辘轮',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 8260,
      atk1: 1000,
      bonus: bBody5,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'tiger_shark_tire',
      name: 'TIGER SHARK TIRE',
      nameZh: 'TIGER SHARK轱辘轮',
      category: PartCategory.wheel,
      rarity: Rarity.r5,
      hp1: 8260,
      atk1: 1500,
      bonus: bWeapon5,
      sip: StatsIncrementPattern.r5,
    ),
    // R4
    PartData(
      id: 'train_double_roller',
      name: 'Train Double Roller',
      nameZh: '火车双辊',
      nameJa: 'トレインダブルローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 7080,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'big_tank_tracks',
      name: 'Big Tank Tracks',
      nameZh: '大坦克履带',
      nameJa: 'ビッグタンクローリー',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 7080,
      sip: StatsIncrementPattern.r4,
    ),
    // 国际服旧版 R4 车轮（hp1 已从游戏内存提取；density/shape 见 parts_shape_data.dart）
    PartData(
      id: 'shark_bite_scooter',
      name: 'SHARK BITE SCOOTER',
      nameZh: 'SHARK BITE车轮',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 9345,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'bone_shaker_roller',
      name: 'BONE SHAKER ROLLER',
      nameZh: 'BONE SHAKER辊轴',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 8496,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'shark_bite_roller',
      name: 'SHARK BITE ROLLER',
      nameZh: 'SHARK BITE辊轴',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 8496,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'twin_mill_roller',
      name: 'TWIN MILL ROLLER',
      nameZh: 'TWIN MILL辊轴',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 8496,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'bone_shaker_knob',
      name: 'BONE SHAKER KNOB',
      nameZh: 'BONE SHAKER手柄',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 7646,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'twin_mill_knob',
      name: 'TWIN MILL KNOB',
      nameZh: 'TWIN MILL手柄',
      category: PartCategory.wheel,
      rarity: Rarity.r4,
      hp1: 7646,
      sip: StatsIncrementPattern.r4,
    ),
    // R3
    PartData(
      id: 'dragon_roller',
      name: 'Dragon Roller',
      nameZh: '龙辊',
      nameJa: 'ドラゴンローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r3,
      hp1: 5900,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'dragon_knob',
      name: 'Dragon Knob',
      nameZh: '龙旋钮',
      nameJa: 'ドラゴンノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r3,
      hp1: 5310,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'stiff_roller',
      name: 'Stiff Roller',
      nameZh: '坚硬滚轮',
      nameJa: 'スティッフローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r3,
      hp1: 5192,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'train_guide_knob',
      name: 'Train Guide Knob',
      nameZh: '火车导向旋钮轮',
      nameJa: 'トレインガイドノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r3,
      hp1: 5900,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'tank_tracks',
      name: 'Tank Tracks',
      nameZh: '坦克履带',
      nameJa: 'タンクローリー',
      category: PartCategory.wheel,
      rarity: Rarity.r3,
      hp1: 5900,
      sip: StatsIncrementPattern.r3,
    ),
    // R2
    PartData(
      id: 'santas_sticky_tire',
      name: "Santa's Sticky Tire",
      nameZh: '圣诞老人的粘性轮胎',
      nameJa: 'サンタのスティッキータイヤ',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 8200,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'anti_gravity_scooter_x19',
      name: 'Anti-Gravity Scooter X-19',
      nameZh: '反重力滑板车X-19',
      nameJa: '反重力スクーターX-19',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 5711,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'anti_gravity_scooter_x70',
      name: 'Anti-Gravity Scooter X-70',
      nameZh: '反重力滑板车X-70',
      nameJa: '反重力スクーターX-70',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 5711,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'ice_cream_truck_drive_scooter',
      name: 'Ice Cream Truck Drive Scooter',
      nameZh: '冰上滑行车',
      nameJa: 'アイスドライブスクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 5711,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'anti_gravity_roller',
      name: 'Anti-Gravity Roller',
      nameZh: '反重力滚轮',
      nameJa: '反重力ローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 5192,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'fire_engine_double_roller',
      name: 'Fire Engine Double Roller',
      nameZh: '火焰双辊',
      nameJa: 'ファイヤーダブルローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 5900,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'anti_gravity_knob',
      name: 'Anti-Gravity Knob',
      nameZh: '反重力旋钮轮',
      nameJa: '反重力ノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 4672,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'dozer_drive_knob',
      name: 'Dozer Drive Knob',
      nameZh: '推土机驱动柄',
      nameJa: 'ドーザーシフトノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r2,
      hp1: 4672,
      sip: StatsIncrementPattern.r2,
    ),
    // R1
    PartData(
      id: 'cutter_drive_bigfoot',
      name: 'Cutter Drive Bigfoot',
      nameZh: '大轮切割机',
      nameJa: 'カッタードライブビッグフット',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 7164,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'corsair_drive_tire',
      name: 'Corsair Drive Tire',
      nameZh: '海盗船驱动轮胎',
      nameJa: '海賊ドライブタイヤ',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 5970,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'cutter_tire',
      name: 'Cutter Tire',
      nameZh: '切割机轮胎',
      nameJa: 'カッタータイヤ',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 5970,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'coach_tire',
      name: 'Coach Tire',
      nameZh: '马车轱辘轮',
      nameJa: 'コーチタイヤ',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 5970,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'ice_cream_truck_guide_scooter',
      name: 'Ice Cream Truck Guide Scooter',
      nameZh: '冰上导航滑行车',
      nameJa: 'アイスガイドスクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 5192,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'slow_scooter',
      name: 'Slow Scooter',
      nameZh: '慢速滑板轮',
      nameJa: 'スロースクーター',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 5192,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'corsair_guide_roller',
      name: 'Corsair Guide Roller',
      nameZh: '海盗船导辊',
      nameJa: '海賊ガイドローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 4720,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'fire_engine_guide_roller',
      name: 'Fire Engine Guide Roller',
      nameZh: '火焰导辊',
      nameJa: 'ファイヤーガイドローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 4720,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'slow_roller',
      name: 'Slow Roller',
      nameZh: '慢速滚轮',
      nameJa: 'スローローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 4720,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'santas_sticky_roller',
      name: "Santa's Sticky Roller",
      nameZh: '圣诞老人的粘辊',
      nameJa: 'サンタのスティッキーローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 6844,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'coach_roller',
      name: 'Coach Roller',
      nameZh: '马车滚轮',
      nameJa: '駅馬車ローラー',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 5192,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'dozer_guide_knob',
      name: 'Dozer Guide Knob',
      nameZh: '推土机导柄',
      nameJa: 'ドーザーガイドノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r1,
      hp1: 4248,
      sip: StatsIncrementPattern.r1,
    ),

    // ========== 装置 Gadgets ==========
    // R6
    PartData(
      id: 'slug_snot',
      name: "Slug Snot",
      nameZh: '异形蛋',
      nameJa: 'ナメクジの粘液',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 20072,
      power: 5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'coffee_cup',
      name: 'Coffee Cup',
      nameZh: '咖啡杯',
      nameJa: 'コーヒーカップ',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 16284,
      power: 5,
      partClass: PartClass.special,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'deflecting_shield',
      name: 'Deflecting Shield',
      nameZh: '偏转盾牌',
      nameJa: '偏向シールド',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 16520,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'enrager',
      name: 'Enrager',
      nameZh: '激怒器',
      nameJa: 'エンレイジャー',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 14632,
      power: -10,
      partClass: PartClass.special,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'geyser',
      name: 'Geyser',
      nameZh: '间歇泉',
      nameJa: 'ガイザー',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 18880,
      power: -5,
      partClass: PartClass.autoAim,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6Legacy,
    ),
    PartData(
      id: 'kitty_ghost',
      name: 'Kitty Ghost',
      nameZh: '猫咪鬼魂',
      nameJa: 'キティゴースト',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 19540,
      power: -5,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'healing_drone',
      name: 'Healing Drone',
      nameZh: '治疗无人机',
      nameJa: '回復ドローン',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 16284,
      mHp1: 32000,
      power: -5,
      partClass: PartClass.minion,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'hungry_hook',
      name: 'Hungry Hook',
      nameZh: '饥饿勾索',
      nameJa: 'ハングリーフック',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 14632,
      power: -5,
      partClass: PartClass.ranged,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'paralyzing_potion',
      name: 'Paralyzing Potion',
      nameZh: '麻痹药水',
      nameJa: 'しびれポーション',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 13334,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'squid_cannon',
      name: 'Squid Cannon',
      nameZh: '鱿鱼大炮',
      nameJa: 'イカ大砲',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 20072,
      power: -10,
      partClass: PartClass.autoAim,
      bonus: bWheel10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'swapper',
      name: 'Swapper',
      nameZh: '交换器',
      nameJa: 'スワッパー',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 19116,
      power: -5,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'voodoo_doll',
      name: 'Voodoo Doll',
      nameZh: '巫毒娃娃',
      nameJa: 'ブードゥー人形',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 19116,
      power: -10,
      partClass: PartClass.special,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    ),
    PartData(
      id: 'water_blaster',
      name: 'Water Blaster',
      nameZh: '水爆枪',
      nameJa: 'ウォーターブラスター',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 19470,
      power: -5,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6Legacy,
    ),
    // R5
    PartData(
      id: 'boxing_glove',
      name: 'Boxing Glove',
      nameZh: '拳击手套',
      nameJa: 'ボクシンググローブ',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: -5,
      partClass: PartClass.melee,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'diamond_lotus',
      name: 'Diamond Lotus',
      nameZh: '钻石莲花',
      nameJa: 'ダイヤモンド蓮',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: 5,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'firework',
      name: 'Firework',
      nameZh: '烟花',
      nameJa: '花火',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 9440,
      power: -5,
      partClass: PartClass.autoAim,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'lifestone',
      name: 'Lifestone',
      nameZh: '生命石',
      nameJa: 'ライフストーン',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 9440,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'rune_of_protection',
      name: 'Rune Of Protection',
      nameZh: '保护符文',
      nameJa: '守りのルーン',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 7080,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'scrambler',
      name: 'Scrambler',
      nameZh: '扰频器',
      nameJa: 'スクランブラー',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 7080,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'stop_sign',
      name: 'Stop Sign',
      nameZh: '停止标志',
      nameJa: '停止標識',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: -10,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'bone_shaker_engine',
      name: 'BONE SHAKER ENGINE',
      nameZh: 'BONE SHAKER引擎',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: -5,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'shark_bite_engine',
      name: 'SHARK BITE ENGINE',
      nameZh: 'SHARK BITE引擎',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: -5,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'twin_mill_engine',
      name: 'TWIN MILL ENGINE',
      nameZh: 'TWIN MILL引擎',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: -5,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: 'tiger_shark_engine',
      name: 'TIGER SHARK ENGINE',
      nameZh: 'TIGER SHARK引擎',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 8260,
      power: -10,
      partClass: PartClass.special,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r5,
    ),
    PartData(
      id: '5_alarm_engine',
      name: '5 ALARM ENGINE',
      nameZh: '5 ALARM引擎',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 8260,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody15,
      sip: StatsIncrementPattern.r5,
    ),
    // R4
    PartData(
      id: 'flue',
      name: 'Flue',
      nameZh: '烟道',
      nameJa: 'フルー',
      category: PartCategory.gadget,
      rarity: Rarity.r4,
      hp1: 4720,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'skull_goblet',
      name: 'Skull Goblet',
      nameZh: '骷髅酒杯',
      nameJa: 'スカルゴブレット',
      category: PartCategory.gadget,
      rarity: Rarity.r4,
      hp1: 10207,
      power: -5,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r4,
    ),
    PartData(
      id: 'electric_lasso',
      name: 'Electric Lasso',
      nameZh: '带电套索',
      nameJa: '電気投げ縄',
      category: PartCategory.gadget,
      rarity: Rarity.r4,
      hp1: 4720,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r4,
    ),
    // R3
    PartData(
      id: 'electrified_barbed_wire',
      name: 'Electrified Barbed Wire',
      nameZh: '带电铁丝网',
      nameJa: '電流有刺鉄線',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 4720,
      power: -5,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'energy_shield',
      name: 'Energy Shield',
      nameZh: '能量护盾',
      nameJa: 'エネルギーシルド',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 2360,
      power: -10,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'frost_sprinkler',
      name: 'Frost Sprinkler',
      nameZh: '制冷器',
      nameJa: 'フリーザー',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 4720,
      power: -15,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'lotus',
      name: 'Lotus',
      nameZh: '莲花',
      nameJa: '蓮',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 2360,
      power: 5,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'magic_lamp',
      name: 'Magic Lamp',
      nameZh: '魔法灯',
      nameJa: '魔法のランプ',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 8496,
      power: -5,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'nanobots_station',
      name: 'Nanobots Station',
      nameZh: '纳米机器人站',
      nameJa: 'ナノボットステーション',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 4720,
      power: -5,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r3,
    ),
    PartData(
      id: 'santas_freezing_gift',
      name: "Santa's Freezing Gift",
      nameZh: '圣诞老人的冷冻礼物',
      nameJa: 'サンタのフリージングギフト',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 8496,
      power: -5,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r3,
    ),
    // R2
    PartData(
      id: 'inverse_thruster',
      name: 'Inverse Thruster',
      nameZh: '反向推进器',
      nameJa: '逆スラスタ',
      category: PartCategory.gadget,
      rarity: Rarity.r2,
      hp1: 4720,
      power: 0,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'blasty_nudge',
      name: 'Blasty Nudge',
      nameZh: '爆裂推进器',
      nameJa: 'ブラストプッシュ',
      category: PartCategory.gadget,
      rarity: Rarity.r2,
      hp1: 4720,
      power: 0,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r2,
    ),
    PartData(
      id: 'lucky_horseshoe',
      name: 'Lucky Horseshoe',
      nameZh: '幸运马蹄铁',
      nameJa: '幸運の蹄鉄',
      category: PartCategory.gadget,
      rarity: Rarity.r2,
      hp1: 4720,
      power: -5,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r2,
    ),
    // R1
    PartData(
      id: 'dozer_forklift',
      name: 'Dozer Forklift',
      nameZh: '推土机铲车',
      nameJa: 'ドーザーフォークリフト',
      category: PartCategory.gadget,
      rarity: Rarity.r1,
      hp1: 4720,
      power: 0,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'corsair_harpoon',
      name: 'Corsair Harpoon',
      nameZh: '海盗船鱼叉',
      nameJa: '海賊のハープーン',
      category: PartCategory.gadget,
      rarity: Rarity.r1,
      hp1: 4720,
      power: -5,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r1,
    ),
    PartData(
      id: 'cutter_repulse',
      name: 'Cutter Repulse',
      nameZh: '切割机反推器',
      nameJa: 'カッターリパルサー',
      category: PartCategory.gadget,
      rarity: Rarity.r1,
      hp1: 4720,
      power: -5,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r1,
    ),

    // ===== 觉醒（Apex）部件（仅国际服）=====
    // 觉醒后属性与原部件相同，只额外多一条分类加成；
    // 放在列表末尾，保证车辆码里的部件短索引不变。
    PartData(
      id: 'magic_lamp_apex',
      name: 'Magic Lamp (Apex)',
      nameZh: '魔法灯（觉醒）',
      nameJa: '魔法のランプ（覚醒）',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 8496,
      power: -5,
      partClass: PartClass.special,
      finalHpPct: 25,
      sip: StatsIncrementPattern.r3,
      apexOf: 'magic_lamp',
    ),
    PartData(
      id: 'skull_goblet_apex',
      name: 'Skull Goblet (Apex)',
      nameZh: '骷髅酒杯（觉醒）',
      nameJa: 'スカルゴブレット（覚醒）',
      category: PartCategory.gadget,
      rarity: Rarity.r4,
      hp1: 10207,
      power: -5,
      partClass: PartClass.special,
      finalHpPct: 25,
      sip: StatsIncrementPattern.r4,
      apexOf: 'skull_goblet',
    ),
    PartData(
      id: 'ice_cream_mace_apex',
      name: 'Ice Cream Mace (Apex)',
      nameZh: '冰激凌瓦斯（觉醒）',
      nameJa: 'アイスクリームこん棒（覚醒）',
      category: PartCategory.weapon,
      rarity: Rarity.r1,
      atk1: 3500,
      power: -5,
      partClass: PartClass.melee,
      bonus: bWeapon50,
      sip: StatsIncrementPattern.r1,
      apexOf: 'ice_cream_mace',
    ),
    PartData(
      id: 'dragon_mortar_apex',
      name: 'Dragon Mortar (Apex)',
      nameZh: '龙头炮（觉醒）',
      nameJa: 'ドラゴン迫撃砲（覚醒）',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 4570,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bWeapon50,
      sip: StatsIncrementPattern.r2,
      apexOf: 'dragon_mortar',
    ),
  ];

  /// 国服部件数据库：在国际服基础上覆盖同名部件数据 + 新增国服专属部件
  static List<PartData> _buildCnParts() {
    final parts = _buildAllParts().toList();
    final map = <String, PartData>{for (final p in parts) p.id: p};

    // ========== 国际服有但国服没有的部件（国服不显示） ==========
    for (final id in [
      'claw_rider', // 利爪骑士
      'mad_panda', // 疯狂熊猫
      'kitty_orb', // 小猫能量球
      'mystic_slime', // 神秘史莱姆
      'slug_snot', // 异形蛋
      // 以下为旧版国际服专属 R5 部件（国服无）
      '5_alarm',
      'bone_shaker',
      'shark_bite',
      'tiger_shark',
      'twin_mill',
      'shark_bite_jaws',
      'twin_mill_laser',
      'bone_shaker_skeleton_scream',
      '5_alarm_bigfoot',
      'tiger_shark_bigfoot',
      '5_alarm_tire',
      'tiger_shark_tire',
      'bone_shaker_engine',
      'shark_bite_engine',
      'twin_mill_engine',
      'tiger_shark_engine',
      '5_alarm_engine',
      // 国际服旧版 R4 车轮（国服无）
      'shark_bite_scooter',
      'bone_shaker_roller',
      'shark_bite_roller',
      'twin_mill_roller',
      'bone_shaker_knob',
      'twin_mill_knob',
      // 觉醒（Apex）部件：目前仅国际服开放
      'magic_lamp_apex',
      'skull_goblet_apex',
      'ice_cream_mace_apex',
      'dragon_mortar_apex',
    ]) {
      map.remove(id);
    }

    // ========== 国服数据不同的同名部件（覆盖国际服同名部件） ==========
    // 肥猫巴士：hp38409 电量35 可组装3轮2武2配
    map['tubby_bus'] = const PartData(
      id: 'tubby_bus',
      name: 'Tubby Bus',
      nameZh: '肥猫巴士',
      nameJa: 'おデブバス',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 38409,
      power: 35,
      bonus: bWheel25,
      slots: s232,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/tubby_bus_cn.jpg',
    );
    // 铁娘子：hp48120 电量35 可组装3轮2武2配
    map['iron_maiden'] = const PartData(
      id: 'iron_maiden',
      name: 'Iron Maiden',
      nameZh: '铁娘子',
      nameJa: 'アイアンメイデン',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 48120,
      power: 35,
      bonus: bWheel15,
      slots: s232,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/iron_maiden_cn.jpg',
    );
    // 冰棒野兽：hp42383 电量40 可组装2轮3武2配
    map['popsicle_beast'] = const PartData(
      id: 'popsicle_beast',
      name: 'Popsicle Beast',
      nameZh: '冰棒野兽',
      nameJa: 'アイスキャンデー・ビースト',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 42383,
      power: 40,
      bonus: bWeapon10,
      slots: s322,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/popsicle_beast_cn.jpg',
    );
    // RAM：hp38409 电量40
    map['ram'] = const PartData(
      id: 'ram',
      name: 'R.A.M.',
      nameZh: 'R.A.M.',
      nameJa: 'R.A.M.',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 38409,
      power: 40,
      bonus: bWeapon10,
      slots: s331,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/ram_cn.jpg',
    );
    // 薛定谔科技：hp48120 电量35 可组装2轮2武2配
    map['schrodintech'] = const PartData(
      id: 'schrodintech',
      name: 'Schrodintech',
      nameZh: '薛定谔科技',
      nameJa: 'シュレーディンテック',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 48120,
      power: 35,
      bonus: bGadget10,
      slots: s222,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/schrodintech_cn.jpg',
    );
    // 电鳗：atk10000 耗电10 武器+10%
    map['eel'] = const PartData(
      id: 'eel',
      name: 'Electric Eel',
      nameZh: '电鳗',
      nameJa: 'デンキウナギ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 10000,
      power: -10,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // ===== 2026-11-05 国服版本更新：无人机加强 =====
    // 以下均以官方 11.5 更新后的数值为准（此前部分数值有误，直接覆盖）
    //
    // 猫咪无人机：随从 hp 15000 → 15450
    map['cat_drone'] = const PartData(
      id: 'cat_drone',
      name: 'Cat Drone',
      nameZh: '猫咪无人机',
      nameJa: 'CATドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 6000,
      mHp1: 15450,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r5,
    );
    // 便当无人机：随从 hp 30000 → 31500
    map['bento_drone'] = const PartData(
      id: 'bento_drone',
      name: 'Bento Drone',
      nameZh: '便当无人机',
      nameJa: 'キャラ弁ドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      atk1: 9000,
      mHp1: 31500,
      power: -10,
      partClass: PartClass.minion,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    );
    // 达摩无人机：随从 hp 12600 → 18900，atk 8250 → 9900
    map['daruma_drone'] = const PartData(
      id: 'daruma_drone',
      name: 'Daruma Drone',
      nameZh: '达摩无人机',
      nameJa: 'ダルマドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 9900,
      mHp1: 18900,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // KAPPA无人机：随从 hp 25480 → 30576，atk 8000 → 8800
    map['kappa_drone'] = const PartData(
      id: 'kappa_drone',
      name: 'Kappa Drone',
      nameZh: 'KAPPA无人机',
      nameJa: 'カッパドローン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 8800,
      mHp1: 30576,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // 治疗无人机：随从 hp 32000 → 33600
    map['healing_drone'] = const PartData(
      id: 'healing_drone',
      name: 'Healing Drone',
      nameZh: '治疗无人机',
      nameJa: '回復ドローン',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 16284,
      mHp1: 33600,
      power: -5,
      partClass: PartClass.minion,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    );
    // ===== 2026-11-05 国服新增的两个终极配件 =====
    // 转向器：HP 13334，耗电 5，武器 +15%（机械公司）
    map['steering_redirector'] = const PartData(
      id: 'steering_redirector',
      name: 'Steering Gear',
      nameZh: '转向器',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 13334,
      power: -5,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/steering_redirector_cn.jpg',
    );
    // 时间沙漏：HP 16520，耗电 10，车身 +15%（机械公司）
    map['time_sandglass'] = const PartData(
      id: 'time_sandglass',
      name: 'Time Sandglass',
      nameZh: '时间沙漏',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 16520,
      power: -10,
      bonus: bBody15,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/time_sandglass_cn.jpg',
    );
    // 海怪：耗电10（国际服耗电15，国服仅修改耗电）
    map['sea_monster'] = const PartData(
      id: 'sea_monster',
      name: 'Sea Monster',
      nameZh: '海怪',
      nameJa: 'シーモンスター',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 10500,
      mHp1: 20000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // 寿司旋钮轮：hp9440（国际服 hp8260，国服仅修改 HP）
    map['nigiri_knob'] = const PartData(
      id: 'nigiri_knob',
      name: 'Nigiri Knob',
      nameZh: '寿司旋钮轮',
      nameJa: '握り寿司ノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 9440,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6,
    );
    // 手卷旋钮轮：hp9440（国际服 hp8260）
    map['maki_knob'] = const PartData(
      id: 'maki_knob',
      name: 'Maki Knob',
      nameZh: '手卷旋钮轮',
      nameJa: '巻き寿司ノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 9440,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    );
    // 鱼板旋钮轮：hp9440（国际服 hp8260）
    map['naruto_knob'] = const PartData(
      id: 'naruto_knob',
      name: 'Naruto Knob',
      nameZh: '鱼板旋钮轮',
      nameJa: 'ナルトノブ',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 9440,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // 扰频器：hp9440（国际服 hp7080）
    map['scrambler'] = const PartData(
      id: 'scrambler',
      name: 'Scrambler',
      nameZh: '扰频器',
      nameJa: 'スクランブラー',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 9440,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r5,
    );
    // 咕噜战车：hp21240（国际服 hp18880）
    map['purr_mobile'] = const PartData(
      id: 'purr_mobile',
      name: 'Purr-Mobile',
      nameZh: '咕噜战车',
      nameJa: 'ニャーモービル',
      category: PartCategory.body,
      rarity: Rarity.r5,
      hp1: 21240,
      power: 35,
      bonus: bWeapon10,
      slots: s222,
      sip: StatsIncrementPattern.r5,
    );
    // 流星雨：atk4500（国际服 atk3500）
    map['meteo_shower'] = const PartData(
      id: 'meteo_shower',
      name: 'Meteo Shower',
      nameZh: '流星雨',
      nameJa: 'メテオシャワー',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 4500,
      power: -10,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r4,
    );
    // 魔法灯：R5 武器+10% hp4720
    map['magic_lamp'] = const PartData(
      id: 'magic_lamp',
      name: 'Magic Lamp',
      nameZh: '魔法灯',
      nameJa: '魔法のランプ',
      category: PartCategory.gadget,
      rarity: Rarity.r5,
      hp1: 4720,
      power: -5,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    );
    // 间歇泉：电量0（国际服耗电5）
    map['geyser'] = const PartData(
      id: 'geyser',
      name: 'Geyser',
      nameZh: '间歇泉',
      nameJa: 'ガイザー',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 18880,
      power: 0,
      partClass: PartClass.autoAim,
      bonus: bGadget10,
      sip: StatsIncrementPattern.r6Legacy,
    );
    // 猫咪鬼魂：电量0（国际服耗电5）
    map['kitty_ghost'] = const PartData(
      id: 'kitty_ghost',
      name: 'Kitty Ghost',
      nameZh: '猫咪鬼魂',
      nameJa: 'キティゴースト',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 16284,
      power: 0,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // 制冷器：电量10（国际服耗电15）
    map['frost_sprinkler'] = const PartData(
      id: 'frost_sprinkler',
      name: 'Frost Sprinkler',
      nameZh: '制冷器',
      nameJa: 'フリーザー',
      category: PartCategory.gadget,
      rarity: Rarity.r3,
      hp1: 4720,
      power: -10,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r3,
    );
    // 死亡之眼：atk5625（国际服 atk4500）
    map['eye_of_death'] = const PartData(
      id: 'eye_of_death',
      name: 'Eye of Death',
      nameZh: '死亡之眼',
      nameJa: 'デスアイ',
      category: PartCategory.weapon,
      rarity: Rarity.r3,
      atk1: 5625,
      power: -10,
      partClass: PartClass.autoAim,
      sip: StatsIncrementPattern.r3,
    );
    // 篮球大炮：电量5（国际服耗电10）
    map['basketball_cannon'] = const PartData(
      id: 'basketball_cannon',
      name: 'Basketball Cannon',
      nameZh: '篮球大炮',
      nameJa: 'バスケットボールキャノン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 2800,
      power: -5,
      partClass: PartClass.ranged,
      bonus: bGadget25,
      sip: StatsIncrementPattern.r5,
    );
    // 隐秘之爪：电量10（国际服耗电15）
    map['hidden_claw'] = const PartData(
      id: 'hidden_claw',
      name: 'Hidden Claw',
      nameZh: '隐秘之爪',
      nameJa: '隠しクロー',
      category: PartCategory.weapon,
      rarity: Rarity.r4,
      atk1: 5000,
      power: -10,
      partClass: PartClass.melee,
      sip: StatsIncrementPattern.r4,
    );
    // 根茎之鞭：R5 配件+20% atk5250（国际服 R4 atk4500）
    map['root_whip'] = const PartData(
      id: 'root_whip',
      name: 'Root Whip',
      nameZh: '根茎之鞭',
      nameJa: 'ポイズンルート',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 5250,
      power: -10,
      partClass: PartClass.special,
      bonus: bGadget20,
      sip: StatsIncrementPattern.r5,
    );
    // 繁花之星：hp44350
    map['blossom_star'] = const PartData(
      id: 'blossom_star',
      name: 'Blossom Star',
      nameZh: '繁花之星',
      nameJa: 'ブロッサムスター',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 44350,
      power: 35,
      bonus: bWeapon10,
      slots: s222,
      sip: StatsIncrementPattern.r6,
    );

    // ========== 国际服已调整、国服未调整的部件（固定为国服原值） ==========
    // 注意：国服表由国际服表复制而来，未被覆盖的同名部件会「跟随」国际服的
    // 平衡性调整。以下部件国服并未同步调整，必须在此固定原始数值，
    // 否则国际服的改动会错误地作用到国服。
    // 酷酷鸭：国服 hp52560（国际服 1.8.0 已调整为 55000）
    map['cool_ducky'] = const PartData(
      id: 'cool_ducky',
      name: 'Cool Ducky',
      nameZh: '酷酷鸭',
      nameJa: 'クールダック',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 52560,
      power: 35,
      bonus: bGadget10,
      slots: s123,
      sip: StatsIncrementPattern.r6,
    );
    // 幻影马戏团：国服 hp46088（国际服 1.8.0 已调整为 51000）
    map['phantom_circus'] = const PartData(
      id: 'phantom_circus',
      name: 'Phantom Circus',
      nameZh: '幻影马戏团',
      nameJa: 'ファントムサーカス',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 46088,
      power: 40,
      bonus: bGadget20,
      slots: s203,
      sip: StatsIncrementPattern.r6,
    );
    // 绿龙：国服 hp48392（国际服 1.8.0 已调整为 50000）
    map['green_dragon'] = const PartData(
      id: 'green_dragon',
      name: 'Green Dragon',
      nameZh: '绿龙',
      nameJa: 'グリーンドラゴン',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 48392,
      power: 35,
      bonus: bWeapon10,
      slots: s232,
      sip: StatsIncrementPattern.r6,
    );

    // ========== 国服专属部件 ==========
    // 火凤：hp40164 电量35 自然赞助 配件+20% 可组装2武2轮3配
    map['fire_phoenix'] = const PartData(
      id: 'fire_phoenix',
      name: 'Fire Phoenix',
      nameZh: '火凤',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 40164,
      power: 35,
      bonus: bGadget20,
      slots: s223,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/fire_phoenix.jpg',
    );
    // 赤焰轮：hp18880 自然赞助 车身+20%
    map['red_flame_wheel'] = const PartData(
      id: 'red_flame_wheel',
      name: 'Red Flame Wheel',
      nameZh: '赤焰轮',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 18880,
      bonus: bBody20,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/red_flame_wheel.jpg',
    );
    // 落羽弓：atk10550 耗电15
    map['falling_feather'] = const PartData(
      id: 'falling_feather',
      name: 'Falling Feather',
      nameZh: '落羽弓',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 10550,
      power: -15,
      partClass: PartClass.ranged,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/falling_feather.jpg',
    );
    // 流光轮：hp20072 自然赞助 车轮+20%
    map['flowing_light_wheel'] = const PartData(
      id: 'flowing_light_wheel',
      name: 'Flowing Light Wheel',
      nameZh: '流光轮',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 20072,
      bonus: bWheel20,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/flowing_light_wheel.jpg',
    );
    // 涅槃石：hp20072 耗电10 自然赞助 车身+10%
    map['nirvana_stone'] = const PartData(
      id: 'nirvana_stone',
      name: 'Nirvana Stone',
      nameZh: '涅槃石',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      hp1: 20072,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/nirvana_stone.jpg',
    );
    // 饼干加速轮：hp18880 武器+15%
    map['biscuit_booster_roller'] = const PartData(
      id: 'biscuit_booster_roller',
      name: 'Biscuit Booster Roller',
      nameZh: '饼干加速轮',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 18880,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/biscuit_booster_roller.jpg',
    );
    // 暗影战骑：hp46088 电量40 可组装2轮1武4配 武器+20%
    map['shadow_cavalry'] = const PartData(
      id: 'shadow_cavalry',
      name: 'Shadow Cavalry',
      nameZh: '暗影战骑',
      category: PartCategory.body,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      hp1: 46088,
      power: 40,
      bonus: bWeapon20,
      slots: s124,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/shadow_cavalry.jpg',
    );
    // 喵提灯：hp13334 耗电10 食物赞助 武器+15%
    map['meow_lantern'] = const PartData(
      id: 'meow_lantern',
      name: 'Meow Lantern',
      nameZh: '喵提灯',
      category: PartCategory.gadget,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 13334,
      power: -10,
      partClass: PartClass.special,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/meow_lantern.jpg',
    );
    // 甜甜圈粘性轮：hp18880 配件+20%
    map['donuts_sticky_roller'] = const PartData(
      id: 'donuts_sticky_roller',
      name: "Donuts' Sticky Roller",
      nameZh: '甜甜圈粘性轮',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 18880,
      bonus: bGadget20,
      sip: StatsIncrementPattern.r6,
      imageCn: 'assets/images_cn/donuts_sticky_roller.jpg',
    );
    // 蝙蝠：atk8000（国际服自 2026-10-15 起为 atk9000，国服保持原值）
    map['bats'] = const PartData(
      id: 'bats',
      name: 'Bats',
      nameZh: '蝙蝠',
      nameJa: 'コウモリ',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.naturalis,
      atk1: 8000,
      mHp1: 11000,
      power: -10,
      partClass: PartClass.minion,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    );
    // 等离子哨兵：atk4500（国际服自 2026-10-15 起为 atk5400，国服保持原值）
    map['plasma_sentry'] = const PartData(
      id: 'plasma_sentry',
      name: 'Plasma Sentry',
      nameZh: '等离子哨兵',
      nameJa: 'プラズマセントリー',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 4500,
      power: -5,
      partClass: PartClass.autoAim,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );

    // ===== 2026-10-29 国际服平衡调整（HP / ATK +20%）=====
    // 以下部件国服**未调整**，必须在此固定原值，否则会跟随国际服数据被带跑。
    // 烈焰巨龙：atk12285 耗电10（国际服 atk14742 耗电10）
    map['blazing_dragon'] = const PartData(
      id: 'blazing_dragon',
      name: 'Blazing Dragon',
      nameZh: '烈焰巨龙',
      nameJa: 'ブレイジングドラゴン',
      category: PartCategory.weapon,
      rarity: Rarity.r6,
      sponsor: Sponsor.mecha,
      atk1: 12285,
      power: -10,
      partClass: PartClass.special,
      bonus: bBody10,
      sip: StatsIncrementPattern.r6,
    );
    // 陀螺精神：atk5500 耗电10（国际服 atk5500 耗电5）
    map['gyro_spirit'] = const PartData(
      id: 'gyro_spirit',
      name: 'Gyro Spirit',
      nameZh: '陀螺精神',
      nameJa: 'ジャイロスピリット',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 5500,
      power: -10,
      partClass: PartClass.ranged,
      bonus: bWeapon15,
      sip: StatsIncrementPattern.r5,
    );
    // 愤怒之角：atk4500 耗电10（国际服 atk5400 耗电5）
    map['horns_of_rage'] = const PartData(
      id: 'horns_of_rage',
      name: 'Horns of Rage',
      nameZh: '愤怒之角',
      nameJa: '怒りのホーン',
      category: PartCategory.weapon,
      rarity: Rarity.r5,
      atk1: 4500,
      power: -10,
      partClass: PartClass.special,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r5,
    );
    // 大南瓜车轮：hp8260 atk1750（国际服 hp9912 atk2100）
    map['big_pumpkin_wheel'] = const PartData(
      id: 'big_pumpkin_wheel',
      name: 'Big Pumpkin Wheel',
      nameZh: '大南瓜车轮',
      nameJa: 'ビッグパンプキンホイール',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 8260,
      atk1: 1750,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // 小南瓜车轮：hp7670 atk1250（国际服 hp9204 atk1500）
    map['small_pumpkin_wheel'] = const PartData(
      id: 'small_pumpkin_wheel',
      name: 'Small Pumpkin Wheel',
      nameZh: '小南瓜车轮',
      nameJa: 'スモールパンプキンホイール',
      category: PartCategory.wheel,
      rarity: Rarity.r6,
      sponsor: Sponsor.gluttony,
      hp1: 7670,
      atk1: 1250,
      bonus: bWeapon10,
      sip: StatsIncrementPattern.r6,
    );
    // 骷髅酒杯：hp5900 耗电5
    map['skull_goblet'] = const PartData(
      id: 'skull_goblet',
      name: 'Skull Goblet',
      nameZh: '骷髅酒杯',
      nameJa: 'スカルゴブレット',
      category: PartCategory.gadget,
      rarity: Rarity.r4,
      hp1: 5900,
      power: -5,
      partClass: PartClass.special,
      sip: StatsIncrementPattern.r4,
    );

    // ===== 2026-11-26 / 11-30 国际服平衡调整 =====
    // 以下部件国服**未调整**，必须在此固定原值，否则会跟随国际服数据被带跑。
    // 龙头炮：atk2800 耗电15
    map['dragon_mortar'] = const PartData(
      id: 'dragon_mortar',
      name: 'Dragon Mortar',
      nameZh: '龙头炮',
      nameJa: 'ドラゴン迫撃砲',
      category: PartCategory.weapon,
      rarity: Rarity.r2,
      atk1: 2800,
      power: -15,
      partClass: PartClass.ranged,
      sip: StatsIncrementPattern.r2,
    );

    // 2026-12-24 仅国际服调整，国服保留原有的圣诞部件生命值。
    const cnSantaHp = <String, int>{
      'santas_sticky_roller': 4720,
      'santas_sticky_tire': 6560,
      'santas_freezing_gift': 4720,
      'santas_sleigh': 16520,
    };
    cnSantaHp.forEach((id, hp) {
      map[id] = map[id]!.withBaseStats(hp1: hp);
    });

    // ===== 2026-12 国服平衡：武器 / 有攻击力部件 ATK 约 +30% =====
    // 下面填的是调整后的 1 级基础攻击力（HP 不变），
    // 在已有国服覆盖之后再统一覆盖一遍，避免各处重复复制整段 PartData。
    const cnAtkUplift = <String, int>{
      'blazing_dragon': 15971, // 烈焰巨龙（列表里写作「龙蛋」：12285×1.3）
      'acid_alien': 11700, // 强酸外星人
      'basketball_cannon': 3640, // 篮球大炮
      'bats': 10400, // 蝙蝠（8000×1.3）
      'blazing_mace': 3250, // 炽烈狼牙棒
      'spike_strike': 4550, // 突刺
      'bento_drone': 11700, // 便当无人机
      'diamond_carp': 5200, // 钻石鲤
      'double_catcus': 4550, // 双头猫咪仙人掌
      'dozer_double_blade': 4550, // 双刃推土机
      'dragon_mortar': 3640, // 龙头炮
      'flamethrower': 5850, // 火焰喷射器
      'big_boy': 4550, // 大男孩
      'golem_fist': 4875, // 石巨人之拳
      'gyro_spirit': 7150, // 陀螺精神
      'hearth': 5850, // 壁炉
      'hidden_claw': 6500, // 隐秘之爪
      'ice_cream_mace': 2600, // 冰激凌瓦斯
      'mad_log': 9750, // 疯狂原木
      'horns_of_rage': 5850, // 愤怒之角
      'space_drill': 10400, // 太空钻头
      'daruma_drone': 12870, // 达摩无人机
      'cutter_chainsaw': 5200, // 链锯切割机
      'cutter_rocket': 3900, // 火箭切割机（3000×1.3）
      'santas_double_rocket': 2275, // 圣诞老人的双火箭
      'santas_laser_bell': 3900, // 圣诞老人的激光铃铛
      'sonic_bell': 9750, // 音铃
      'spicy_barrage': 11700, // 辛辣弹幕
      'rotating_mega_drill_g19': 4550, // 旋转巨型钻头 G-19
      'rotating_hyperboloid_g27': 3250, // 旋转双曲面 G-27
      'trombone_cannon': 5200, // 长号大炮（4000×1.3）
      'water_trident': 13000, // 水纹三叉戟（10000×1.3）
      'cat_mine': 4875, // 猫咪地雷炮
      'gumball_gun': 14196, // 口香糖枪
      'robot_head': 13000, // 机器人头
      'sunflower': 4550, // 向日葵
      'popcorn_launcher': 5850, // 爆米花发射器
      'golden_carp': 2600, // 锦鲤
      'kappa_drone': 11441, // KAPPA无人机
      'eye_of_death': 7313, // 死亡之眼
      'big_pumpkin_wheel': 2275, // 大南瓜车轮
      'small_pumpkin_wheel': 1625, // 小南瓜车轮
      'onion_thruster': 1560, // 洋葱推进器
      'flower_hover': 1560, // 鲜花悬浮器
      // 上一轮遗漏 / 待复核的部件（均 ×1.3，流星雨官方值 5849）
      'bbq_gun': 5850, // BBQ枪
      'salmon_cannon': 3900, // 三文鱼大炮
      'double_laser': 3250, // 双重激光
      'uncle_sam': 3900, // 山姆大叔
      'root_whip': 6825, // 根茎之鞭
      'hairball_thrower': 11700, // 毛球投掷机
      'meteo_shower': 5849, // 流星雨
      'sea_monster': 13650, // 海怪（随从 HP 不变）
      'cat_drone': 7800, // 猫咪无人机
      'eel': 13000, // 电鳗
      'plasma_sentry': 5850, // 等离子哨兵
      'falling_feather': 13715, // 落羽弓
      'swift_laser': 2860, // 迅捷激光
    };
    cnAtkUplift.forEach((id, atk) {
      final p = map[id];
      assert(p != null, '国服 ATK 调整表里存在未知部件: $id');
      if (p != null) map[id] = p.withBaseStats(atk1: atk);
    });

    // 国服所有部件等级上限额外 +2（R6 18→20、其余 20→22）
    return [for (final p in map.values) p.asCn()];
  }
}

// ========== 升级费用表 ==========
/// [p] = 碎片 Pieces, [c] = 紫票 Cash, [t] = 代币 Token
/// 索引从 0 开始, [i] = 升到 i 级的总消耗
class UpgradeCostEntry {
  final int pieces;
  final int cash;
  final int token;
  const UpgradeCostEntry(this.pieces, this.cash, this.token);
}

const Map<Rarity, List<UpgradeCostEntry>> upgradeCosts = {
  Rarity.r1: [
    UpgradeCostEntry(0, 0, 0),
    UpgradeCostEntry(1, 0, 0),
    UpgradeCostEntry(2, 10, 0),
    UpgradeCostEntry(3, 50, 0),
    UpgradeCostEntry(4, 100, 0),
    UpgradeCostEntry(5, 150, 0),
    UpgradeCostEntry(6, 200, 0),
    UpgradeCostEntry(7, 300, 0),
    UpgradeCostEntry(8, 400, 0),
    UpgradeCostEntry(9, 600, 0),
    UpgradeCostEntry(14, 800, 0),
    UpgradeCostEntry(19, 2000, 0),
    UpgradeCostEntry(29, 5000, 0),
    UpgradeCostEntry(49, 15000, 0),
    UpgradeCostEntry(59, 20000, 0),
    UpgradeCostEntry(79, 25000, 10),
    UpgradeCostEntry(99, 30000, 12),
    UpgradeCostEntry(119, 35000, 14),
    UpgradeCostEntry(144, 40000, 16),
    UpgradeCostEntry(169, 45000, 18),
    UpgradeCostEntry(194, 50000, 20),
  ],
  Rarity.r2: [
    UpgradeCostEntry(0, 0, 0),
    UpgradeCostEntry(1, 0, 0),
    UpgradeCostEntry(1, 20, 0),
    UpgradeCostEntry(2, 100, 0),
    UpgradeCostEntry(3, 200, 0),
    UpgradeCostEntry(4, 300, 0),
    UpgradeCostEntry(5, 400, 0),
    UpgradeCostEntry(5, 600, 0),
    UpgradeCostEntry(5, 800, 0),
    UpgradeCostEntry(6, 1200, 0),
    UpgradeCostEntry(9, 1600, 0),
    UpgradeCostEntry(14, 4000, 0),
    UpgradeCostEntry(19, 8000, 0),
    UpgradeCostEntry(34, 25000, 0),
    UpgradeCostEntry(49, 32500, 0),
    UpgradeCostEntry(64, 40000, 20),
    UpgradeCostEntry(79, 47500, 24),
    UpgradeCostEntry(94, 55000, 28),
    UpgradeCostEntry(114, 62500, 32),
    UpgradeCostEntry(134, 70000, 36),
    UpgradeCostEntry(154, 77500, 40),
  ],
  Rarity.r3: [
    UpgradeCostEntry(0, 0, 0),
    UpgradeCostEntry(1, 0, 0),
    UpgradeCostEntry(1, 50, 0),
    UpgradeCostEntry(1, 250, 0),
    UpgradeCostEntry(1, 500, 0),
    UpgradeCostEntry(2, 750, 0),
    UpgradeCostEntry(2, 1000, 0),
    UpgradeCostEntry(2, 1500, 0),
    UpgradeCostEntry(2, 2000, 0),
    UpgradeCostEntry(3, 3000, 0),
    UpgradeCostEntry(4, 4000, 0),
    UpgradeCostEntry(5, 7500, 0),
    UpgradeCostEntry(7, 12500, 0),
    UpgradeCostEntry(14, 50000, 0),
    UpgradeCostEntry(24, 75000, 0),
    UpgradeCostEntry(34, 100000, 30),
    UpgradeCostEntry(44, 125000, 36),
    UpgradeCostEntry(54, 150000, 42),
    UpgradeCostEntry(69, 175000, 48),
    UpgradeCostEntry(84, 200000, 54),
    UpgradeCostEntry(99, 225000, 60),
  ],
  Rarity.r4: [
    UpgradeCostEntry(0, 0, 0),
    UpgradeCostEntry(1, 0, 0),
    UpgradeCostEntry(1, 1000, 0),
    UpgradeCostEntry(1, 1500, 0),
    UpgradeCostEntry(1, 2000, 0),
    UpgradeCostEntry(1, 2500, 0),
    UpgradeCostEntry(2, 5000, 0),
    UpgradeCostEntry(2, 7500, 0),
    UpgradeCostEntry(2, 10000, 0),
    UpgradeCostEntry(2, 15000, 0),
    UpgradeCostEntry(3, 20000, 0),
    UpgradeCostEntry(4, 30000, 0),
    UpgradeCostEntry(5, 50000, 0),
    UpgradeCostEntry(11, 100000, 0),
    UpgradeCostEntry(19, 135000, 0),
    UpgradeCostEntry(27, 170000, 40),
    UpgradeCostEntry(35, 205000, 48),
    UpgradeCostEntry(43, 240000, 56),
    UpgradeCostEntry(53, 275000, 64),
    UpgradeCostEntry(63, 310000, 72),
    UpgradeCostEntry(73, 345000, 80),
  ],
  Rarity.r5: [
    UpgradeCostEntry(0, 0, 0),
    UpgradeCostEntry(1, 0, 0),
    UpgradeCostEntry(1, 3000, 0),
    UpgradeCostEntry(1, 4500, 0),
    UpgradeCostEntry(1, 6000, 0),
    UpgradeCostEntry(1, 7500, 0),
    UpgradeCostEntry(2, 15000, 0),
    UpgradeCostEntry(2, 22500, 0),
    UpgradeCostEntry(2, 30000, 0),
    UpgradeCostEntry(2, 45000, 0),
    UpgradeCostEntry(2, 60000, 0),
    UpgradeCostEntry(3, 90000, 0),
    UpgradeCostEntry(3, 150000, 0),
    UpgradeCostEntry(7, 300000, 0),
    UpgradeCostEntry(11, 350000, 0),
    UpgradeCostEntry(13, 400000, 50),
    UpgradeCostEntry(15, 450000, 60),
    UpgradeCostEntry(17, 500000, 70),
    UpgradeCostEntry(22, 550000, 80),
    UpgradeCostEntry(27, 600000, 90),
    UpgradeCostEntry(32, 650000, 100),
  ],
  Rarity.r6: [
    UpgradeCostEntry(0, 0, 0),
    UpgradeCostEntry(1, 0, 0),
    UpgradeCostEntry(2, 8000, 0),
    UpgradeCostEntry(2, 12000, 0),
    UpgradeCostEntry(3, 16000, 0),
    UpgradeCostEntry(3, 25000, 1),
    UpgradeCostEntry(4, 30000, 4),
    UpgradeCostEntry(4, 50000, 8),
    UpgradeCostEntry(5, 75000, 13),
    UpgradeCostEntry(6, 125000, 19),
    UpgradeCostEntry(8, 175000, 26),
    UpgradeCostEntry(10, 250000, 34),
    UpgradeCostEntry(12, 325000, 43),
    UpgradeCostEntry(15, 425000, 53),
    UpgradeCostEntry(20, 525000, 64),
    UpgradeCostEntry(25, 650000, 76),
    UpgradeCostEntry(30, 800000, 89),
    UpgradeCostEntry(35, 900000, 103),
    UpgradeCostEntry(40, 1000000, 118),
  ],
};

/// 国服额外开放的 2 级升级费用（索引 = 目标等级）
///
/// - R6：18→19（索引 19）、19→20（索引 20）
/// - R5 及以下：20→21（索引 21）、21→22（索引 22）
const Map<Rarity, List<UpgradeCostEntry>> upgradeCostsCnExtra =
    <Rarity, List<UpgradeCostEntry>>{
      Rarity.r1: <UpgradeCostEntry>[
        UpgradeCostEntry(224, 60000, 22),
        UpgradeCostEntry(254, 70000, 24),
      ],
      Rarity.r2: <UpgradeCostEntry>[
        UpgradeCostEntry(179, 90000, 44),
        UpgradeCostEntry(204, 102500, 48),
      ],
      Rarity.r3: <UpgradeCostEntry>[
        UpgradeCostEntry(119, 255000, 66),
        UpgradeCostEntry(139, 285000, 72),
      ],
      Rarity.r4: <UpgradeCostEntry>[
        UpgradeCostEntry(88, 390000, 90),
        UpgradeCostEntry(103, 435000, 100),
      ],
      Rarity.r5: <UpgradeCostEntry>[
        UpgradeCostEntry(44, 725000, 115),
        UpgradeCostEntry(59, 800000, 135),
      ],
      Rarity.r6: <UpgradeCostEntry>[
        UpgradeCostEntry(50, 1150000, 134),
        UpgradeCostEntry(62, 1300000, 152),
      ],
    };

/// 国服完整升级费用表（国际服原表 + 额外两级）
final Map<Rarity, List<UpgradeCostEntry>> upgradeCostsCn =
    <Rarity, List<UpgradeCostEntry>>{
      for (final e in upgradeCosts.entries)
        e.key: <UpgradeCostEntry>[...e.value, ...?upgradeCostsCnExtra[e.key]],
    };

/// 按服务器取升级费用表（[cn] = 国服，多出 2 级费用）
List<UpgradeCostEntry> upgradeCostsFor(Rarity r, {required bool cn}) =>
    (cn ? upgradeCostsCn[r] : upgradeCosts[r]) ?? const <UpgradeCostEntry>[];
