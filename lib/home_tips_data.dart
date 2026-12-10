/// 主界面顶部的随机小贴士（tips）
///
/// 目的：模块越来越多，很多人只用自己的那几个，不知道还有别的功能；
/// 主界面图标旁的标题改成随机 tips，点一下就能直达对应模块。
///
/// [itemId] 对应主菜单二级模块的稳定 id（见 `main.dart` 里 `_MenuSubItem.id`），
/// 找不到对应模块时只会换下一条，不会崩。
library;

class HomeTip {
  /// 主菜单二级模块的稳定 id
  final String itemId;

  /// 显示名（不带书名号，界面渲染时会自动加「」）
  final String titleZh;
  final String titleEn;

  /// 一句话说明
  final String descZh;
  final String descEn;

  const HomeTip({
    required this.itemId,
    required this.titleZh,
    required this.titleEn,
    required this.descZh,
    required this.descEn,
  });

  String title(String locale) => locale == 'zh' ? titleZh : titleEn;
  String desc(String locale) => locale == 'zh' ? descZh : descEn;
}

/// 随机 tips 池（顺序无意义，展示时随机取）
const List<HomeTip> kHomeTips = <HomeTip>[
  HomeTip(
    itemId: 'lifeSim',
    titleZh: '猫生重开',
    titleEn: 'Life Restart',
    descZh: '模拟真实游戏进程与氪金程度，先试试水再决定氪不氪',
    descEn: 'Simulate real progression and spending before you pay',
  ),
  HomeTip(
    itemId: 'garage',
    titleZh: '我的车库',
    titleEn: 'My Garage',
    descZh: '配车存起来随时改，还能改名、一键分享给别人',
    descEn: 'Save builds, rename them, and share with friends',
  ),
  HomeTip(
    itemId: 'build',
    titleZh: '组车工具',
    titleEn: 'Build Tool',
    descZh: '按车身 / 武器 / 车轮 / 配件自由搭配，实时算 HP、ATK 与电力',
    descEn: 'Mix parts freely and see HP, ATK and power in real time',
  ),
  HomeTip(
    itemId: 'champBuild',
    titleZh: '锦标赛组车工具',
    titleEn: 'Championship Builder',
    descZh: '25 档 × 3 种参数组合，锦标赛战车的数值与耗电一次算清',
    descEn: '25 tiers × 3 param combos: championship car stats and drain',
  ),
  HomeTip(
    itemId: 'fragment',
    titleZh: '碎片计算',
    titleEn: 'Fragment Calc',
    descZh: '从当前等级升到目标等级要多少碎片、紫票和代币',
    descEn: 'Pieces, tickets and tokens needed to reach a target level',
  ),
  HomeTip(
    itemId: 'upgradePlan',
    titleZh: '升级计划',
    titleEn: 'Upgrade Plan',
    descZh: '一队部件排队升级，按性价比排出最优顺序与累计消耗',
    descEn: 'Queue parts and get the best upgrade order and totals',
  ),
  HomeTip(
    itemId: 'fusion',
    titleZh: '熔铸计算',
    titleEn: 'Fusion Calculator',
    descZh: '部件值多少、卖多少、融一次花多少，不必再心算',
    descEn: 'Part value, sale price and fusion cost — no mental math',
  ),
  HomeTip(
    itemId: 'gang',
    titleZh: '我的帮派',
    titleEn: 'My Gang',
    descZh: '记录帮派成员与战力，谁在摸鱼一眼看出来',
    descEn: 'Track members and power — spot who is slacking',
  ),
  HomeTip(
    itemId: 'vehicleCheck',
    titleZh: '查车工具',
    titleEn: 'Vehicle Check',
    descZh: '截图 / 分享文本就能解析对手配车，HP、ATK、电力全拆开',
    descEn: 'Parse an opponent build from a screenshot or shared text',
  ),
  HomeTip(
    itemId: 'gangStats',
    titleZh: '帮派统计',
    titleEn: 'Gang Stats',
    descZh: '帮派整体战力、活跃度与分布统计，方便排兵布阵',
    descEn: 'Gang-wide power, activity and distribution stats',
  ),
  HomeTip(
    itemId: 'timeCalc',
    titleZh: '时间计算',
    titleEn: 'Timer',
    descZh: '粘贴截图时间就能推到活动结束，还能顺手记进赛季统计',
    descEn: 'Turn a screenshot timestamp into activity end times',
  ),
  HomeTip(
    itemId: 'seasonStats',
    titleZh: '赛季统计',
    titleEn: 'Season Stats',
    descZh: '城市之王战绩自动算结算系数，赛季结束可归档长期追踪',
    descEn: 'Auto-calc City King scoring and archive by season',
  ),
  HomeTip(
    itemId: 'guide',
    titleZh: '机制指南',
    titleEn: 'Mechanic Guide',
    descZh: '城市之王、锦标赛、融合的公式与表格都收在这里',
    descEn: 'All formulas and tables for City King, championship, fusion',
  ),
  HomeTip(
    itemId: 'calendar',
    titleZh: '活动日历',
    titleEn: 'Activity Calendar',
    descZh: '国际服 / 国服大小活动排期，还标了该排期的可信度',
    descEn: 'Intl / CN activity schedule with a credibility indicator',
  ),
  HomeTip(
    itemId: 'balance',
    titleZh: '历史平衡',
    titleEn: 'Balance History',
    descZh: '每次平衡调整逐条留档，谁被加强谁被削一目了然',
    descEn: 'Every balance change, itemized — buffs and nerfs at a glance',
  ),
  HomeTip(
    itemId: 'maxStats',
    titleZh: '极限数值',
    titleEn: 'Max Stats',
    descZh: '各组合的理论最高 HP+ATK，配车时拿来当参考答案',
    descEn: 'Theoretical max HP+ATK per mode as a reference',
  ),
];
