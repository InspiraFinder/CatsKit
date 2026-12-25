part of 'mechanism_guide_data.dart';

/// 按卡片上的绿格列上限，同名的三种工具箱分别计数。
const _pawSkills = GuideChapter(
  id: 'paw_skills',
  titleZh: '爪印天赋',
  titleEn: 'Paw Skills',
  summaryZh: '52 项天赋的满级效果与等级上限。按车身、武器、车轮、协同、工具箱和竞猜等类别查找。',
  summaryEn:
      'Look up level caps and max effects for 52 skills, including synergy, fusion and betting.',
  icon: Icons.pets,
  color: Colors.deepOrange,
  keywords: [
    '爪子',
    '爪印',
    '技能树',
    '天赋点',
    '技能点',
    '同种武器',
    '同种车轮',
    '同款',
    '下注',
    'skill points',
    'talents',
    'perks',
  ],
  blocks: [
    GuideBlock.text(
      '点车库右上角的**爪印**。左右滑动查看天赋，点卡片读左栏说明。底部 **YOU HAVE** 显示可用点数。读完返回车库，红色提示可能消失，点数仍在。',
      'Tap the **paw** at the top right of the garage. Swipe horizontally and select a card to read its effect on the left. '
          '**YOU HAVE** shows unspent points. Dismissing the garage badge does not spend them.',
    ),
    GuideBlock.text(
      '下表按国际服满级卡片记录。每张卡的绿格数是等级上限，升级所需点数另算。部分天赋要到指定段位或威名才解锁。'
          '在指南里搜索英文卡名也能查到对应天赋。部分天赋的分级效果与解锁条件见「锦标赛战车」。',
      'These are maxed cards observed on the international server. Green bars count levels. The point cost can vary by level. '
          'Some cards require a specific stage or prestige. Championship Car lists unlocks and per-level bonuses for selected skills.',
    ),
    GuideBlock.heading('协同', 'Synergy'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['武器协同', '3', '装同款武器时伤害 +15%'],
          ['车轮协同', '3', '装同款车轮时生命 +15%'],
        ],
        rowsEn: [
          ['Weapons Synergy', '3', 'Matching weapons: damage +15%'],
          ['Wheels Synergy', '3', 'Matching wheels: HP +15%'],
        ],
      ),
    ),
    GuideBlock.tip(
      '双机枪、双死亡射灯、双悬浮轮均能跨星级触发协同。激光配死亡射灯没有触发。计算示例见「锦标赛战车」的「武器协同与车轮协同」。',
      'Pairs of Miniguns, Death Lamps and hover tires triggered synergy even across star ratings. A Laser plus a Death Lamp did not. See Championship Car for the math.',
    ),
    GuideBlock.heading('融合、开箱与金币', 'Fusion, boxes and coins'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['专业机械师', '3', '融合获得的经验 +30%'],
          ['专业交易商', '3', '融合金币花费 −30%'],
          ['商人', '3', '卖出部件所得金币 +30%'],
          ['额外金币', '3', '补给箱金币 +30%'],
          ['锦标赛防守', '3', '锦标赛防守成功时的金币奖励 +60%'],
          ['跳过折扣', '3', '快速战斗跳过对手费用 −45%'],
          ['强化超级部件', '4', '从箱子获得的超级部件永久加成 +10'],
          ['强化传奇部件', '4', '从箱子获得的传奇部件永久加成 +20'],
        ],
        rowsEn: [
          ['Pro Mechanic', '3', 'Fusion XP +30%'],
          ['Pro Dealer', '3', 'Fusion cost −30%'],
          ['Merchant', '3', 'Part sale proceeds +30%'],
          ['Bonus Coins', '3', 'Supply box coins +30%'],
          ['Championship Defense', '3', 'Coins for a successful defense +60%'],
          ['Cheaper Skips', '3', 'Quick Fight skip cost −45%'],
          ['Better Super Parts', '4', 'Super parts from boxes: permanent +10'],
          [
            'Better Legendary Parts',
            '4',
            'Legendary parts from boxes: permanent +20',
          ],
        ],
      ),
    ),
    GuideBlock.heading('工具箱', 'Toolboxes'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['生命工具箱', '3', '生命加成 +45%'],
          ['攻击工具箱', '3', '攻击加成 +45%'],
          ['供电工具箱', '1', '供电加成 +1'],
        ],
        rowsEn: [
          ['Better Toolboxes', '3', 'HP bonus +45%'],
          ['Better Toolboxes', '3', 'Attack bonus +45%'],
          ['Better Toolboxes', '1', 'Power bonus +1'],
        ],
      ),
    ),
    GuideBlock.tip(
      '三张英文卡都叫 Better Toolboxes。认图标，红心加生命，交叉的武器加攻击，闪电加供电。前两张加百分比，第三张直接加 1 点。',
      'All three cards say Better Toolboxes. Look for the heart, crossed weapons or lightning bolt. Only the power card adds a flat point.',
    ),
    GuideBlock.heading('车身', 'Bodies'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['滑头供电', '3', '供电 +3'],
          ['滑头生命', '3', '生命 +30%'],
          ['泰坦供电', '3', '供电 +3'],
          ['泰坦生命', '3', '生命 +30%'],
          ['浪板供电', '3', '供电 +3'],
          ['浪板生命', '3', '生命 +30%'],
          ['磐石供电', '3', '供电 +3'],
          ['磐石生命', '3', '生命 +30%'],
          ['经典供电', '3', '供电 +3'],
          ['经典生命', '3', '生命 +30%'],
          ['金字塔生命', '3', '生命 +30%'],
          ['巨鲸生命', '3', '生命 +30%'],
        ],
        rowsEn: [
          ['Power for Sneakies', '3', 'Power +3'],
          ['Custom Sneakies', '3', 'HP +30%'],
          ['Power for Titans', '3', 'Power +3'],
          ['Custom Titans', '3', 'HP +30%'],
          ['Power for Surfers', '3', 'Power +3'],
          ['Custom Surfers', '3', 'HP +30%'],
          ['Power for Boulders', '3', 'Power +3'],
          ['Custom Boulders', '3', 'HP +30%'],
          ['Power for Classics', '3', 'Power +3'],
          ['Custom Classics', '3', 'HP +30%'],
          ['Custom Pyramids', '3', 'HP +30%'],
          ['Custom Whales', '3', 'HP +30%'],
        ],
      ),
    ),
    GuideBlock.heading('武器伤害', 'Weapon damage'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['长钉', '3', '伤害 +30%'],
          ['火箭', '3', '伤害 +30%'],
          ['电钻', '3', '伤害 +30%'],
          ['电锯', '3', '伤害 +30%'],
          ['圆锯', '3', '伤害 +30%'],
          ['激光', '3', '伤害 +30%'],
          ['双管火箭', '3', '伤害 +30%'],
        ],
        rowsEn: [
          ['Master of Stingers', '3', 'Damage +30%'],
          ['Master of Rockets', '3', 'Damage +30%'],
          ['Master of Drills', '3', 'Damage +30%'],
          ['Master of Chainsaws', '3', 'Damage +30%'],
          ['Master of Blades', '3', 'Damage +30%'],
          ['Master of Laser', '3', 'Damage +30%'],
          ['Master of Double Rockets', '3', 'Damage +30%'],
        ],
      ),
    ),
    GuideBlock.heading('车轮生命', 'Wheel HP'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['滚轮', '3', '生命 +45%'],
          ['旋钮轮', '3', '生命 +45%'],
          ['大脚轮', '3', '生命 +45%'],
          ['黏地滚轮', '3', '生命 +45%'],
          ['滑板轮', '3', '生命 +45%'],
          ['轱辘轮', '3', '生命 +45%'],
          ['黏地轱辘轮', '3', '生命 +45%'],
        ],
        rowsEn: [
          ['Tuned Rollers', '3', 'HP +45%'],
          ['Tuned Knobs', '3', 'HP +45%'],
          ['Tuned Bigfoots', '3', 'HP +45%'],
          ['Tuned Sticky Rollers', '3', 'HP +45%'],
          ['Tuned Scooters', '3', 'HP +45%'],
          ['Tuned Tires', '3', 'HP +45%'],
          ['Tuned Sticky Tires', '3', 'HP +45%'],
        ],
      ),
    ),
    GuideBlock.heading('配件', 'Gadgets'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['推进器生命', '3', '生命 +45%'],
          ['推进器推力', '3', '威力 +30%'],
          ['叉车生命', '3', '生命 +45%'],
          ['反弹器生命', '3', '生命 +45%'],
          ['反弹器威力', '3', '威力 +30%'],
          ['反推器生命', '3', '生命 +45%'],
        ],
        rowsEn: [
          ['Tweaked Boosters', '3', 'HP +45%'],
          ['Stronger Boosters', '3', 'Thrust +30%'],
          ['Tweaked Forklifts', '3', 'HP +45%'],
          ['Tweaked Repulses', '3', 'HP +45%'],
          ['Stronger Repulse', '3', 'Force +30%'],
          ['Tweaked Backpedals', '3', 'HP +45%'],
        ],
      ),
    ),
    GuideBlock.heading('竞猜', 'Bets'),
    GuideBlock.table(
      GuideTable(
        headZh: ['天赋', '上限', '满级效果'],
        headEn: ['Skill', 'Cap', 'Max effect'],
        rowsZh: [
          ['增加快速竞猜', '1', '额外解锁 1 场快速竞猜'],
          ['增加长期竞猜', '1', '额外解锁 1 场长期竞猜'],
          ['超级竞猜', '1', '解锁 1 种耗时更长、奖励更高的竞猜'],
          ['快速竞猜槽位', '1', '快速竞猜可多放 1 件部件'],
          ['长期竞猜槽位', '2', '长期竞猜可多放 2 件部件'],
          ['快速竞猜奖励', '2', '赢得快速竞猜后，超级部件额外加成 +2'],
          ['长期竞猜奖励', '3', '赢得长期竞猜后，超级部件额外加成 +3'],
        ],
        rowsEn: [
          ['More Quick Bets', '1', 'Unlock 1 extra quick bet'],
          ['More Long Bets', '1', 'Unlock 1 extra long bet'],
          ['Super Bet', '1', 'Unlock a longer bet with bigger rewards'],
          ['Quick Bets Slot', '1', '1 more part per quick bet'],
          ['Long Bets Slot', '2', '2 more parts per long bet'],
          ['Quick Bet Reward', '2', 'Quick bet win: super part bonus +2'],
          ['Long Bet Reward', '3', 'Long bet win: super part bonus +3'],
        ],
      ),
    ),
    GuideBlock.text(
      '开箱与竞猜奖励按卡片显示抄录。卡片只写数字的地方，表中也不补百分号。',
      'Box and bet bonuses use the numbers on the cards. Values shown without a percent sign are left as displayed.',
    ),
  ],
);
