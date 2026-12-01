/// 历史平衡数据：历次平衡性调整记录（程序内数据源）。
///
/// 与 `balance_notes/` 目录中的记录保持一致；
/// 该目录不参与 Flutter 打包（仅 `assets/` 下声明的目录会打包），
/// 因此这里内置一份结构化数据供「历史平衡」界面展示。
library;

/// 单项改动
class BalanceChange {
  /// 部件中文名
  final String partName;

  /// 字段：'hp' | 'atk' | 'power' | 'slots' | 'note'
  final String field;

  /// 旧值（展示用文本）
  final String oldValue;

  /// 新值（展示用文本）
  final String newValue;

  /// 变化幅度展示文本（如 '+10.7%'、'配件 +1'），无则 null。
  ///
  /// 注意：`power`（电力）字段这里填写的百分比**不用于界面展示**，
  /// 界面会按 [oldValue]/[newValue] 自动换算为绝对差值（如 `+5`），
  /// 保留该字段仅作调整记录之用。
  final String? percent;

  /// 幅度是否为增加（决定颜色：绿=增、红=减）。
  ///
  /// 同理，`power` 字段的颜色由新旧值自动判定。
  final bool percentUp;

  const BalanceChange({
    required this.partName,
    required this.field,
    required this.oldValue,
    required this.newValue,
    this.percent,
    this.percentUp = true,
  });
}

/// 一次平衡性调整（某日期的一批改动）
class BalancePatch {
  /// 日期 'YYYY-MM-DD'
  final String date;

  /// 服务器：'intl' | 'cn'
  final String server;

  /// 备注（中文）
  final String? noteZh;

  /// 备注（英文）
  final String? noteEn;

  /// 改动列表
  final List<BalanceChange> changes;

  const BalancePatch({
    required this.date,
    this.server = 'intl',
    this.noteZh,
    this.noteEn,
    required this.changes,
  });
}

/// 同一天内的第几次调整（1 起，按时间先后）
///
/// [kBalanceHistory] 是「最新在前」，所以同一天里**靠后**的条目序号更小：
/// 最后一个同日期条目 = 1st、倒数第二个 = 2nd，依次类推。
int balanceOrdinalOf(int index) {
  final date = kBalanceHistory[index].date;
  var later = 0;
  for (var j = index + 1; j < kBalanceHistory.length; j++) {
    if (kBalanceHistory[j].date == date) later++;
  }
  return later + 1;
}

/// 序号后缀：1 → '1st'、2 → '2nd'、3 → '3rd'、其余 'Nth'
String balanceOrdinalSuffix(int ordinal) {
  final mod100 = ordinal % 100;
  if (mod100 >= 11 && mod100 <= 13) return '${ordinal}th';
  switch (ordinal % 10) {
    case 1:
      return '${ordinal}st';
    case 2:
      return '${ordinal}nd';
    case 3:
      return '${ordinal}rd';
    default:
      return '${ordinal}th';
  }
}

/// 历次平衡性调整（最新在前）
const List<BalancePatch> kBalanceHistory = [
  // 2026-11-30 国际服：龙头炮 ATK 提升、耗电降低
  BalancePatch(
    date: '2026-11-30',
    noteZh: '龙头炮 ATK 提升、耗电降低',
    noteEn: 'Dragon Mortar: higher ATK, lower power cost',
    changes: [
      BalanceChange(
        partName: '龙头炮',
        field: 'atk',
        oldValue: '2,800',
        newValue: '3,808',
        percent: '+36.0%',
      ),
      BalanceChange(
        partName: '龙头炮',
        field: 'power',
        oldValue: '-15',
        newValue: '-10',
      ),
    ],
  ),
  // 2026-11-26 国际服：多个部件数值 / 耗电调整
  BalancePatch(
    date: '2026-11-26',
    noteZh: '烈焰巨龙、骷髅酒杯耗电提高；陀螺精神 ATK 降低；魔法灯 HP 提高',
    noteEn:
        'Blazing Dragon & Skull Goblet use more power; Gyro Spirit ATK down; Magic Lamp HP up',
    changes: [
      BalanceChange(
        partName: '烈焰巨龙',
        field: 'power',
        oldValue: '-5',
        newValue: '-10',
      ),
      BalanceChange(
        partName: '骷髅酒杯',
        field: 'power',
        oldValue: '0',
        newValue: '-5',
      ),
      BalanceChange(
        partName: '陀螺精神',
        field: 'atk',
        oldValue: '6,600',
        newValue: '5,500',
        percent: '-16.7%',
        percentUp: false,
      ),
      BalanceChange(
        partName: '魔法灯',
        field: 'hp',
        oldValue: '2,832',
        newValue: '3,540',
        percent: '+25.0%',
      ),
    ],
  ),
  // 2026-11-05 国服：无人机加强 + 2 个新配件 + 等级上限提升
  BalancePatch(
    date: '2026-11-05',
    server: 'cn',
    noteZh: '无人机加强、2 个新配件、等级上限提升',
    noteEn: 'Drone buffs, 2 new gadgets, level cap increased',
    changes: [
      BalanceChange(
        partName: '猫咪无人机',
        field: 'hp',
        oldValue: '15,000',
        newValue: '15,450',
        percent: '+3.0%',
      ),
      BalanceChange(
        partName: '便当无人机',
        field: 'hp',
        oldValue: '30,000',
        newValue: '31,500',
        percent: '+5.0%',
      ),
      BalanceChange(
        partName: '达摩无人机',
        field: 'hp',
        oldValue: '12,600',
        newValue: '18,900',
        percent: '+50.0%',
      ),
      BalanceChange(
        partName: '达摩无人机',
        field: 'atk',
        oldValue: '8,250',
        newValue: '9,900',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: 'KAPPA无人机',
        field: 'hp',
        oldValue: '25,480',
        newValue: '30,576',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: 'KAPPA无人机',
        field: 'atk',
        oldValue: '8,000',
        newValue: '8,800',
        percent: '+10.0%',
      ),
      BalanceChange(
        partName: '治疗无人机',
        field: 'hp',
        oldValue: '32,000',
        newValue: '33,600',
        percent: '+5.0%',
      ),
      BalanceChange(
        partName: '转向器',
        field: 'note',
        oldValue: '',
        newValue: '新增配件 R6：HP 13,334，供电 5，武器 +15%（机械公司）',
      ),
      BalanceChange(
        partName: '时间沙漏',
        field: 'note',
        oldValue: '',
        newValue: '新增配件 R6：HP 16,520，供电 10，车身 +15%（机械公司）',
      ),
      BalanceChange(
        partName: '全部部件',
        field: 'note',
        oldValue: '',
        newValue: '等级上限提升：R1-R5 20 → 22 级，R6 18 → 20 级',
      ),
    ],
  ),
  // 2026-10-29 国际服：10 个部件 HP / ATK +20%，其中 4 个同时降低耗电
  BalancePatch(
    date: '2026-10-29',
    noteZh: 'HP / ATK 统一 +20%，部分部件同时降低耗电',
    noteEn: 'HP / ATK +20% across the board, some parts use less power',
    changes: [
      BalanceChange(
        partName: '铁娘子',
        field: 'hp',
        oldValue: '53,000',
        newValue: '63,600',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '海怪',
        field: 'atk',
        oldValue: '10,500',
        newValue: '12,600',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '海怪',
        field: 'hp',
        oldValue: '20,000',
        newValue: '24,000',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '海怪',
        field: 'power',
        oldValue: '-15',
        newValue: '-10',
      ),
      BalanceChange(
        partName: '烈焰巨龙',
        field: 'atk',
        oldValue: '12,285',
        newValue: '14,742',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '烈焰巨龙',
        field: 'power',
        oldValue: '-10',
        newValue: '-5',
      ),
      BalanceChange(
        partName: '陀螺精神',
        field: 'atk',
        oldValue: '5,500',
        newValue: '6,600',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '陀螺精神',
        field: 'power',
        oldValue: '-10',
        newValue: '-5',
      ),
      BalanceChange(
        partName: '愤怒之角',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,400',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '愤怒之角',
        field: 'power',
        oldValue: '-10',
        newValue: '-5',
      ),
      BalanceChange(
        partName: '大南瓜车轮',
        field: 'hp',
        oldValue: '8,260',
        newValue: '9,912',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '大南瓜车轮',
        field: 'atk',
        oldValue: '1,750',
        newValue: '2,100',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '小南瓜车轮',
        field: 'hp',
        oldValue: '7,670',
        newValue: '9,204',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '小南瓜车轮',
        field: 'atk',
        oldValue: '1,250',
        newValue: '1,500',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '猫咪鬼魂',
        field: 'hp',
        oldValue: '16,284',
        newValue: '19,540',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '骷髅酒杯',
        field: 'hp',
        oldValue: '5,900',
        newValue: '7,080',
        percent: '+20.0%',
      ),
      BalanceChange(
        partName: '骷髅酒杯',
        field: 'power',
        oldValue: '-5',
        newValue: '0',
      ),
      BalanceChange(
        partName: '魔法灯',
        field: 'hp',
        oldValue: '2,360',
        newValue: '2,832',
        percent: '+20.0%',
      ),
    ],
  ),
  // 2026-10-15 当天第二次调整（最新）
  BalancePatch(
    date: '2026-10-15',
    changes: [
      BalanceChange(
        partName: '口香糖枪',
        field: 'power',
        oldValue: '10',
        newValue: '15',
        percent: '+50.0%',
      ),
      BalanceChange(
        partName: '口香糖枪',
        field: 'atk',
        oldValue: '8,500',
        newValue: '10,920',
        percent: '+28.5%',
      ),
    ],
  ),
  // 2026-10-15 当天第一次调整
  BalancePatch(
    date: '2026-10-15',
    changes: [
      BalanceChange(
        partName: '蝙蝠',
        field: 'atk',
        oldValue: '8,000',
        newValue: '9,000',
        percent: '+12.5%',
      ),
      BalanceChange(
        partName: '口香糖枪',
        field: 'power',
        oldValue: '15',
        newValue: '10',
        percent: '-33.3%',
        percentUp: false,
      ),
      BalanceChange(
        partName: '口香糖枪',
        field: 'atk',
        oldValue: '10,920',
        newValue: '8,500',
        percent: '-22.2%',
        percentUp: false,
      ),
      BalanceChange(
        partName: '等离子哨兵',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,400',
        percent: '+20.0%',
      ),
    ],
  ),
  BalancePatch(
    date: '2026-09-10',
    changes: [
      BalanceChange(
        partName: '肥猫巴士',
        field: 'hp',
        oldValue: '35,750',
        newValue: '32,500',
        percent: '-9.1%',
        percentUp: false,
      ),
    ],
  ),
  BalancePatch(
    date: '2026-09-09',
    noteZh: '',
    noteEn: '',
    changes: [
      BalanceChange(
        partName: '肥猫巴士',
        field: 'hp',
        oldValue: '35,825',
        newValue: '35,750',
        percent: '-0.2%',
        percentUp: false,
      ),
      BalanceChange(
        partName: '幻影马戏团',
        field: 'hp',
        oldValue: '46,088',
        newValue: '51,000',
        percent: '+10.7%',
      ),
      BalanceChange(
        partName: '酷酷鸭',
        field: 'hp',
        oldValue: '52,560',
        newValue: '55,000',
        percent: '+4.6%',
      ),
      BalanceChange(
        partName: '绿龙',
        field: 'hp',
        oldValue: '48,392',
        newValue: '50,000',
        percent: '+3.3%',
      ),
      BalanceChange(
        partName: '繁花之星',
        field: 'hp',
        oldValue: '40,164',
        newValue: '42,000',
        percent: '+4.6%',
      ),
      BalanceChange(
        partName: 'R.A.M.',
        field: 'power',
        oldValue: '35',
        newValue: '40',
        percent: '+14.3%',
      ),
      BalanceChange(
        partName: 'R.A.M.',
        field: 'hp',
        oldValue: '32,568',
        newValue: '33,000',
        percent: '+1.3%',
      ),
      BalanceChange(
        partName: 'R.A.M.',
        field: 'slots',
        oldValue: '3武/3轮/1配',
        newValue: '3武/3轮/2配',
        percent: '配件 +1',
      ),
      BalanceChange(
        partName: '铁娘子',
        field: 'power',
        oldValue: '35',
        newValue: '40',
        percent: '+14.3%',
      ),
    ],
  ),
  BalancePatch(
    date: '2026-08-27',
    noteZh: '',
    noteEn: '',
    changes: [
      BalanceChange(
        partName: '铁娘子',
        field: 'hp',
        oldValue: '48,120',
        newValue: '53,000',
        percent: '+10.1%',
      ),
    ],
  ),
];
