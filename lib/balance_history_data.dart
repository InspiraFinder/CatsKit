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
  BalancePatch(
    date: '2026-12-24',
    server: 'intl',
    noteZh: '增幅按 1 级实测白值与旧表计算，部分数值与公告不同。',
    noteEn: 'Changes compare measured Lv. 1 base stats with the previous table. '
        'Some percentages differ from the announcement.',
    changes: [
      BalanceChange(
        partName: '圣诞老人的粘辊',
        field: 'hp',
        oldValue: '4,720',
        newValue: '6,844',
        percent: '+45%',
      ),
      BalanceChange(
        partName: '圣诞老人的粘性轮胎',
        field: 'hp',
        oldValue: '6,560',
        newValue: '8,200',
        percent: '+25%',
      ),
      BalanceChange(
        partName: '圣诞老人的双火箭',
        field: 'atk',
        oldValue: '1,750',
        newValue: '3,325',
        percent: '+90%',
      ),
      BalanceChange(
        partName: '圣诞老人的冷冻礼物',
        field: 'hp',
        oldValue: '4,720',
        newValue: '8,496',
        percent: '+80%',
      ),
      BalanceChange(
        partName: '圣诞老人的激光铃铛',
        field: 'atk',
        oldValue: '3,000',
        newValue: '4,950',
        percent: '+65%',
      ),
      BalanceChange(
        partName: '圣诞老人的雪橇',
        field: 'hp',
        oldValue: '16,520',
        newValue: '21,476',
        percent: '+30%',
      ),
      BalanceChange(
        partName: '冰激凌瓦斯',
        field: 'atk',
        oldValue: '2,000',
        newValue: '3,500',
        percent: '+75%',
      ),
      BalanceChange(
        partName: '龙头炮',
        field: 'atk',
        oldValue: '3,808',
        newValue: '4,570',
        percent: '+20.01%',
      ),
      BalanceChange(
        partName: '魔法灯',
        field: 'hp',
        oldValue: '3,540',
        newValue: '8,496',
        percent: '+140%',
      ),
      BalanceChange(
        partName: '骷髅酒杯',
        field: 'hp',
        oldValue: '7,080',
        newValue: '10,207',
        percent: '+44.17%',
      ),
      BalanceChange(
        partName: '音铃',
        field: 'atk',
        oldValue: '7,500',
        newValue: '9,690',
        percent: '+29.2%',
      ),
      BalanceChange(
        partName: '太空钻头',
        field: 'atk',
        oldValue: '8,000',
        newValue: '12,007',
        percent: '+50.09%',
      ),
      BalanceChange(
        partName: '疯狂原木',
        field: 'atk',
        oldValue: '7,500',
        newValue: '10,500',
        percent: '+40%',
      ),
      BalanceChange(
        partName: '繁花之星',
        field: 'slots',
        oldValue: '2武/2轮/2配',
        newValue: '3武/2轮/2配',
        percent: '武器 +1',
      ),
      BalanceChange(
        partName: '公告增幅',
        field: 'note',
        oldValue: '',
        newValue:
            '双火箭 +45%、激光铃铛 +39%、冰激凌圆锯（冰激凌瓦斯）+43%、'
            '龙头炮 +16%、音铃 +23%、太空钻头 +33%、疯狂原木 +29%（攻击），'
            '骷髅酒杯 +44%（生命）。',
      ),
      BalanceChange(
        partName: '音铃',
        field: 'note',
        oldValue: '',
        newValue: '公告另列攻击范围 +43%、攻击持续时间 +33%。',
      ),
      BalanceChange(
        partName: '太空钻头',
        field: 'note',
        oldValue: '',
        newValue: '公告另列冷却时间 2.2 秒 → 1.8 秒、水平速度 +50%、垂直速度 +140%。',
      ),
    ],
  ),
  // 2026-12-09 国服：武器 / 有攻击力部件 ATK 约 +30%，另调整 19/20（R6）与 21/22（其余）级成长曲线
  // （新曲线只作用于 HP / ATK，随从 HP 仍用旧曲线）
  BalancePatch(
    date: '2026-12-09',
    server: 'cn',
    noteZh:
        '武器与有攻击力部件 ATK 约 +30%；R6 的 19/20 级、其余稀有度的 21/22 级'
        '改用新成长曲线（仅 HP / ATK，随从 HP 不变）',
    noteEn:
        'Weapons/ATK parts get ~+30% ATK; new curve for R6 Lv19-20 and other '
        'rarities Lv21-22 (HP/ATK only, minion HP unchanged)',
    changes: [
      BalanceChange(
        partName: '爆米花发射器',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,850',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '壁炉',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,850',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '蝙蝠',
        field: 'atk',
        oldValue: '8,000',
        newValue: '10,400',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '便当无人机',
        field: 'atk',
        oldValue: '9,000',
        newValue: '11,700',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '冰激凌瓦斯',
        field: 'atk',
        oldValue: '2,000',
        newValue: '2,600',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '炽烈狼牙棒',
        field: 'atk',
        oldValue: '2,500',
        newValue: '3,250',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '达摩无人机',
        field: 'atk',
        oldValue: '9,900',
        newValue: '12,870',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '大男孩',
        field: 'atk',
        oldValue: '3,500',
        newValue: '4,550',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '大南瓜车轮',
        field: 'atk',
        oldValue: '1,750',
        newValue: '2,275',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '等离子哨兵',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,850',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '电鳗',
        field: 'atk',
        oldValue: '10,000',
        newValue: '13,000',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '愤怒之角',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,850',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '疯狂原木',
        field: 'atk',
        oldValue: '7,500',
        newValue: '9,750',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '根茎之鞭',
        field: 'atk',
        oldValue: '5,250',
        newValue: '6,825',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '海怪',
        field: 'atk',
        oldValue: '10,500',
        newValue: '13,650',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '火箭切割机',
        field: 'atk',
        oldValue: '3,000',
        newValue: '3,900',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '火焰喷射器',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,850',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '机器人头',
        field: 'atk',
        oldValue: '10,000',
        newValue: '13,000',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '锦鲤',
        field: 'atk',
        oldValue: '2,000',
        newValue: '2,600',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '口香糖枪',
        field: 'atk',
        oldValue: '10,920',
        newValue: '14,196',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '篮球大炮',
        field: 'atk',
        oldValue: '2,800',
        newValue: '3,640',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '链锯切割机',
        field: 'atk',
        oldValue: '4,000',
        newValue: '5,200',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '烈焰巨龙',
        field: 'atk',
        oldValue: '12,285',
        newValue: '15,971',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '流星雨',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,849',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '龙头炮',
        field: 'atk',
        oldValue: '2,800',
        newValue: '3,640',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '落羽弓',
        field: 'atk',
        oldValue: '10,550',
        newValue: '13,715',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '猫咪地雷炮',
        field: 'atk',
        oldValue: '3,750',
        newValue: '4,875',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '猫咪无人机',
        field: 'atk',
        oldValue: '6,000',
        newValue: '7,800',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '毛球投掷机',
        field: 'atk',
        oldValue: '9,000',
        newValue: '11,700',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '强酸外星人',
        field: 'atk',
        oldValue: '9,000',
        newValue: '11,700',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '三文鱼大炮',
        field: 'atk',
        oldValue: '3,000',
        newValue: '3,900',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '山姆大叔',
        field: 'atk',
        oldValue: '3,000',
        newValue: '3,900',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '圣诞老人的激光铃铛',
        field: 'atk',
        oldValue: '3,000',
        newValue: '3,900',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '圣诞老人的双火箭',
        field: 'atk',
        oldValue: '1,750',
        newValue: '2,275',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '石巨人之拳',
        field: 'atk',
        oldValue: '3,750',
        newValue: '4,875',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '双刃推土机',
        field: 'atk',
        oldValue: '3,500',
        newValue: '4,550',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '双头猫咪仙人掌',
        field: 'atk',
        oldValue: '3,500',
        newValue: '4,550',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '双重激光',
        field: 'atk',
        oldValue: '2,500',
        newValue: '3,250',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '水纹三叉戟',
        field: 'atk',
        oldValue: '10,000',
        newValue: '13,000',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '死亡之眼',
        field: 'atk',
        oldValue: '5,625',
        newValue: '7,313',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '太空钻头',
        field: 'atk',
        oldValue: '8,000',
        newValue: '10,400',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '突刺',
        field: 'atk',
        oldValue: '3,500',
        newValue: '4,550',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '陀螺精神',
        field: 'atk',
        oldValue: '5,500',
        newValue: '7,150',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '鲜花悬浮器',
        field: 'atk',
        oldValue: '1,200',
        newValue: '1,560',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '向日葵',
        field: 'atk',
        oldValue: '3,500',
        newValue: '4,550',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '小南瓜车轮',
        field: 'atk',
        oldValue: '1,250',
        newValue: '1,625',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '辛辣弹幕',
        field: 'atk',
        oldValue: '9,000',
        newValue: '11,700',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '旋转巨型钻头G-19',
        field: 'atk',
        oldValue: '3,500',
        newValue: '4,550',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '旋转双曲面G-27',
        field: 'atk',
        oldValue: '2,500',
        newValue: '3,250',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '迅捷激光',
        field: 'atk',
        oldValue: '2,200',
        newValue: '2,860',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '洋葱推进器',
        field: 'atk',
        oldValue: '1,200',
        newValue: '1,560',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '音铃',
        field: 'atk',
        oldValue: '7,500',
        newValue: '9,750',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '隐秘之爪',
        field: 'atk',
        oldValue: '5,000',
        newValue: '6,500',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '长号大炮',
        field: 'atk',
        oldValue: '4,000',
        newValue: '5,200',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '钻石鲤',
        field: 'atk',
        oldValue: '4,000',
        newValue: '5,200',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: 'BBQ枪',
        field: 'atk',
        oldValue: '4,500',
        newValue: '5,850',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: 'KAPPA无人机',
        field: 'atk',
        oldValue: '8,800',
        newValue: '11,441',
        percent: '+30.0%',
      ),
      BalanceChange(
        partName: '全部部件',
        field: 'note',
        oldValue: '',
        newValue:
            '等级曲线：R6 19/20 级、其余 21/22 级改为新版曲线（倒数第二级 ×1.02，最高级再按旧公式递进后 ×1.02）；该曲线只用于 HP / ATK，随从 HP 仍用旧曲线',
      ),
    ],
  ),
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
