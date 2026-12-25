part of 'mechanism_guide_data.dart';

const _championship = GuideChapter(
  id: 'championship',
  titleZh: '锦标赛',
  titleEn: 'Championship',
  summaryZh: '连战选车、直接升段条件、奖牌排名与废铁行动奖励。',
  summaryEn:
      'Choosing a car, instant promotion, medal standings and Scrap Run rewards.',
  icon: Icons.workspace_premium,
  color: Colors.indigo,
  keywords: ['直升', '升阶', '冲段', '14胜', '防守', 'Scrap Run', 'FIGHT'],
  blocks: [
    GuideBlock.heading('选车与连战', 'Cars and runs'),
    GuideBlock.text(
      '点击 **FIGHT**，在赛前预览选择本轮战车并核对副驾。以预览中高亮的车位为准。'
          '连战依次挑战同组对手，单场落败后仍会继续。',
      'Tap **FIGHT** and check the highlighted car preset and co-pilot in the preview. '
          'A run pits your car against the other players in your group. Losing a fight does not end the run.',
    ),
    GuideBlock.heading('直升与排名', 'Promotion and standings'),
    GuideBlock.bullets([
      GuideBullet(
        '**直接升段**按单轮胜场判定。目标以战斗界面为准。例如要求 14 胜时，必须在同一轮取得 14 胜，跨轮不累加。',
        '**Instant promotion** requires the win target shown in the arena. If the target is 14 wins, all 14 must come from one run.',
      ),
      GuideBullet(
        '**排名升段**取决于结算时的奖牌排名和晋级区。防守结果也会影响榜单，暂列第一不保证立即晋级。',
        '**Promotion by rank** depends on your medal position relative to the promotion zone at the end of the season. '
            'Defense can affect standings. Leading the group does not guarantee instant promotion.',
      ),
    ]),
    GuideBlock.heading('奖励与活动进度', 'Rewards and event progress'),
    GuideBlock.text(
      '连战金币、升段奖励和箱子内容分别结算。**废铁行动**期间，击败带螺栓标记的对手可获得螺栓，'
          '计入活动进度。螺栓数量与本轮总胜场可能不同。',
      'Run coins, promotion rewards and box contents are awarded separately. During **Scrap Run**, '
          'defeat opponents marked with a bolt to earn bolts toward event progress. Bolt and win totals can differ.',
    ),
  ],
);

const _synergyGuide = <GuideBlock>[
  GuideBlock.heading('武器协同与车轮协同', 'Weapons Synergy and Wheels Synergy'),
  GuideBlock.text(
    '学习对应爪印天赋后，装备两件**同款武器**或两个**同款车轮**可触发相应协同。材质、星级和词条可以不同。'
        '同倍率不等于同款，例如激光与死亡射灯混装不触发。满级协同倍率为 **1.15**，未触发时为 **1**。',
    'With the corresponding paw skill, equip **two matching weapons** or **two matching wheels**. '
        'Materials, stars and bonuses may differ. A Laser and a Death Lamp share a multiplier but do not trigger synergy together. '
        'Use **1.15** for active max synergy and **1** when inactive.',
  ),
  GuideBlock.text(
    '**单件武器攻击 ≈ 库存攻击 ×（1 + 生效攻击词条之和）× 武器协同倍率**。'
        '按当前等级、不带攻击箱的库存值计算。只加对这件武器生效的词条。',
    '**Weapon attack ≈ inventory attack × (1 + sum of applicable attack bonuses) × weapon synergy factor.** '
        'Use the current unequipped stat without attack toolboxes. Include only bonuses that apply to this weapon.',
  ),
  GuideBlock.table(
    GuideTable(
      headZh: ['生效词条', '无协同', '满级协同'],
      headEn: ['Active bonuses', 'No synergy', 'Max synergy'],
      rowsZh: [
        ['一条 +120%', '2.20 倍', '2.20 × 1.15 = 2.53 倍'],
        ['两条 +120%', '3.40 倍', '3.40 × 1.15 = 3.91 倍'],
      ],
      rowsEn: [
        ['One +120%', '2.20×', '2.20 × 1.15 = 2.53×'],
        ['Two +120%', '3.40×', '3.40 × 1.15 = 3.91×'],
      ],
    ),
  ),
  GuideBlock.text(
    '**车身或车轮生命 ≈（部件生命 ×（1 + 生效生命词条之和）+ 生命箱加值）× 车轮协同倍率**。'
        '部件生命不含工具箱。例如基础生命 1,000、词条 +30%、生命箱 +100，满级协同下为 (1,000 × 1.30 + 100) × 1.15 = **1,610**。',
    '**Body or wheel HP ≈ (base HP × (1 + sum of applicable HP bonuses) + HP from toolboxes) × wheel synergy factor.** '
        'For 1,000 HP before toolboxes, a +30% bonus and 100 toolbox HP, max synergy gives (1,000 × 1.30 + 100) × 1.15 = **1,610**.',
  ),
  GuideBlock.tip(
    '计算时保留中间小数。单件与整车面板可能分别取整。三武器混装、攻击箱和配件生命的加成顺序尚未验证。',
    'Keep intermediate decimals. Parts and vehicle totals may round separately. Mixed weapon triples, attack toolboxes and gadget HP remain unverified.',
  ),
  GuideBlock.synergyCalculator(),
];

const _relayGuide = <GuideBlock>[
  GuideBlock.heading('杠杆融合：材料先喂给谁', 'Chain fusion: choosing a carrier'),
  GuideBlock.text(
    '先把材料融入可消耗的中转件，再将中转件融入目标。中转件作为材料时，它的品质系数会作用于已投入的经验。'
        '每次融合都会消耗材料并收取金币。',
    'Fuse material into a spare part, then feed that carrier to the target. The carrier’s quality factor applies to invested XP when the carrier is consumed. '
        'Each step consumes the material and costs coins.',
  ),
  GuideBlock.text(
    '**已有经验的转出倍率 = 0.70 × 中转件品质系数 ×（1 + 专业机械师加成）**。'
        '专业机械师满级时，普通件为 **0.91 倍**，魔法件 **1.82 倍**，传奇件 **3.64 倍**。'
        '这些倍率不含中转件的固有价值和取整，完整公式见第 9 节。',
    '**Multiplier on invested XP = 0.70 × carrier quality factor × (1 + Pro Mechanic bonus).** '
        'At max skill, common parts transfer **0.91×**, magic **1.82×** and legendary **3.64×**. '
        'These factors exclude intrinsic value and rounding. See section 9 for the full formula.',
  ),
  GuideBlock.text(
    '以两件零经验的军用一星魔法件为例。假设专业机械师和专业交易商均满级，目标剩余容量充足。',
    'Example with two fresh one-star military magic parts, max Pro Mechanic and Pro Dealer, and enough room on the target.',
  ),
  GuideBlock.table(
    GuideTable(
      headZh: ['方式', '目标获得经验', '总金币'],
      headEn: ['Method', 'XP to target', 'Total coins'],
      rowsZh: [
        ['分别直融', '375 × 2 = 750', '15,224'],
        ['先合并再融入目标', '1,057', '19,283'],
      ],
      rowsEn: [
        ['Both directly', '375 × 2 = 750', '15,224'],
        ['Via a carrier', '1,057', '19,283'],
      ],
    ),
  ),
  GuideBlock.tip(
    '**每点有效经验成本 = 总金币 ÷ 最终目标实际获得的经验**。中转件和目标都有等级上限，溢出经验会丢失。中转件获得的经验不再单独计入。',
    '**Coins per effective XP = total coins ÷ XP accepted by the final target.** Both carrier and target lose excess XP at their caps. '
        'Do not add intermediate gains to the final amount.',
  ),
];
