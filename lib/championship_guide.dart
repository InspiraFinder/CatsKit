part of 'mechanism_guide_data.dart';

/// 国际服第 12 阶的对照记录。赛季门槛、奖励和实测面板分开写。
const _championship = GuideChapter(
  id: 'championship',
  titleZh: '锦标赛',
  titleEn: 'Championship',
  summaryZh: '怎样直接升段？看懂连战胜场、榜单奖牌和废铁行动的螺栓，再根据回放调整战车。',
  summaryEn:
      'Read the instant promotion target, tell wins from medals and bolts, and use replays to tune a build.',
  icon: Icons.workspace_premium,
  color: Colors.indigo,
  keywords: <String>[
    '直升',
    '升阶',
    '冲段',
    '14胜',
    '战报',
    '防守',
    '渔网',
    '悬浮轮',
    'Scrap Run',
    'FIGHT',
    'Championship Logs',
  ],
  blocks: <GuideBlock>[
    GuideBlock.heading('从车库到连战', 'Starting a run'),
    GuideBlock.text(
      '从车库左下角进入锦标赛。废铁行动期间，入口会显示 **SCRAP RUN**。点 **START** 看本组榜单，点右下角 **FIGHT** 进入赛前预览。'
          '在左下选 1、2 或 3 号车，核对生命、攻击和副驾，再点 **TAP TO WATCH**。',
      'Open Championship at the lower left of the garage. During Scrap Run, open **SCRAP RUN** and tap **START** to see your group. '
          'Tap **FIGHT**, choose preset 1, 2 or 3 at the lower left, and check HP, attack and co-pilot before tapping **TAP TO WATCH**.',
    ),
    GuideBlock.tip(
      '车库当前展示的车和连战实际用车可以不同。想知道哪辆车赢了，核对赛前高亮的车位和开战面板。颁奖台有时展示的是车库默认车。',
      'Your garage display and the car in the run can differ. Check the highlighted preset and opening stats. The podium may show the garage car.',
    ),
    GuideBlock.heading('直升看胜场，排名看奖牌', 'Instant promotion and standings'),
    GuideBlock.text(
      '先读战斗画面下方的 **WIN … FIGHTS TO GET INSTANT PROMOTION**。国际服第 12 阶实测为 15 人一组，对战其余 14 人。'
          '本轮输一场仍会打完后续对手。下一轮重新计胜，不把几轮的胜场相加。其他组别以画面上写的目标为准。',
      'Read **WIN … FIGHTS TO GET INSTANT PROMOTION** below the arena. In a 15-player group at Stage 12 on the international server, '
          'one run covered all 14 opponents. A loss did not stop the remaining fights. Wins start over on the next run. Use the target shown for your group.',
    ),
    GuideBlock.table(
      GuideTable(
        headZh: ['第 12 阶实测', '结算后看到什么'],
        headEn: ['Stage 12 run', 'What happened'],
        rowsZh: [
          ['10 胜', '回榜时有 11 牌，排名第 3'],
          ['13 胜', '13 牌暂列第 1，仍在第 12 阶'],
          ['14 胜', '直接升到第 13 阶，地图标记 INSTANT'],
        ],
        rowsEn: [
          ['10 wins', '11 medals on return, ranked third'],
          ['13 wins', 'First with 13 medals, still at Stage 12'],
          ['14 wins', 'Promoted to Stage 13, marked INSTANT on the map'],
        ],
      ),
    ),
    GuideBlock.bullets([
      GuideBullet(
        '**连战胜场**看 RESULTS。达到直升目标时，结算页会写明立即晋级。用颁奖页的目标阶数和地图再确认。',
        '**Run wins** appear in RESULTS. Check the immediate promotion message, then confirm the new stage on the podium and map.',
      ),
      GuideBullet(
        '**奖牌**看榜单。防守和对手离组都会影响你看到的榜单。暂列第一仍可能留在原阶，未直升时要看赛季倒计时和晋级区。',
        '**Medals** are on the leaderboard. Defense and departures can change the board. A temporary lead can still leave you in the same stage. Check the timer and promotion zone.',
      ),
      GuideBullet(
        '**螺栓**看废铁行动个人进度。先找名字旁带螺栓的对手。实测一轮 10 胜只增加 2 栓，也有 10 胜增加 10 栓的情况。',
        '**Bolts** count toward Scrap Run. Look for opponents with bolt icons. Two observed ten-win runs earned two and ten bolts respectively.',
      ),
    ]),
    GuideBlock.tip(
      '连战和升段的金币会分开结算，开箱还会单独到账。做收益记录时，先记 RESULTS，再记升段页和开箱汇总，最后核对车库余额。',
      'Run coins, promotion rewards and box contents arrive separately. Record RESULTS, the podium and the box summary, then check the garage balance.',
    ),
    GuideBlock.heading('看回放找败因', 'Reading a replay'),
    GuideBlock.bullets([
      GuideBullet(
        '**子弹落在地面**。大后轮配小前轮会压低枪口。被网住后姿态可能一直不变。先用等高轮复测，再决定是否补攻击。',
        '**Shots hit the floor.** A large rear wheel and small front wheel can point the gun down. A net can hold that angle. Try level wheels first.',
      ),
      GuideBullet(
        '**子弹从头顶飞过**。双悬浮轮能避开低位平射，但自己的机枪也可能打空。死亡射灯能转向下方。对面也能升空或开局撒网时，前射机枪仍有用。',
        '**Shots pass overhead.** Two hover tires can clear low fire. Your Minigun may also miss, while a Death Lamp can track downward. Forward fire still helps against other hover cars or an early net.',
      ),
      GuideBullet(
        '**总在同一轮齐射爆车**。先看双方每次掉多少血。多加一点生命若仍扛不住下一轮，可能连一发也没多打。比较改装前后对手剩余的白色血条。',
        '**You die on the same volley.** Compare the size of each HP drop. A small HP gain may buy no extra shots if the same volley still kills you. Check the white HP left on the opponent.',
      ),
    ]),
    GuideBlock.text(
      '一套直升实测配置为滑头、前机枪、后死亡射灯、双悬浮轮，空副驾，11,376 生命、11,467 攻击，耗电 16/16。'
          '两轮 13 胜后，之前唯一打输的对手已在日志中显示直升离组。比较改装要核对名字、面板和装备，同一场次可能已换人。',
      'One winning build ran a Sneaky with a front Minigun, rear Death Lamp, two hover tires and no co-pilot at 11,376 HP, 11,467 attack and 16/16 power. '
          'After two 13-win runs, the logs showed the one remaining rival had moved up. Match names, stats and equipment across runs before crediting a change.',
    ),
    GuideBlock.tip(
      '**遇到 44,259 生命的低位火力车，先看命中率。** 上述组合的机枪占 7,084 攻击，射灯占 4,383。'
          '换上带全武器 +120% 的第二盏射灯后，双灯合计 8,262。假设两盏灯都能照到对手，'
          '机枪有效输出低于面板的 (8,262 − 4,383) ÷ 7,084 ≈ **55%** 时，双灯值得试。'
          '这只比较面板，未计开火间隔、夹墙和命中时机。该对手在复赛前已离组，未实战验证双灯能取胜。',
      '**Against a low-firing car with 44,259 HP, check how often you hit.** The Minigun contributed 7,084 attack and the lamp 4,383. '
          'A second lamp with +120% to all weapons brought the pair to 8,262. If both lamps connect, try them when the gun delivers less than '
          '(8,262 − 4,383) ÷ 7,084 ≈ **55%** of its displayed attack. This estimate ignores firing intervals, the walls and timing. '
          'The opponent left before a rematch, so this setup has no confirmed win against that car.',
    ),
  ],
);

const _synergyGuide = <GuideBlock>[
  GuideBlock.heading('武器协同与车轮协同', 'Weapons Synergy and Wheels Synergy'),
  GuideBlock.text(
    '下文的机枪指急射小机枪（Minigun），射灯指死亡射灯（Death Lamp）。先确认已学协同。国际服实测，**两件同款**能触发满级 15% 协同，星级、材质和词条可以不同。'
        '激光和死亡射灯的基础倍数都是 0.4，混装却没有触发。以下用单件卡片做对照，讨论的是编辑器数值。',
    'The Minigun and Death Lamp appear as Rapid gun and Death ray in the reference tables. Check your paw skills first. On the international server, **two of the same type** triggered the max 15% synergy across materials, stars and bonuses. '
        'A Laser and Death Lamp both have a 0.4 multiplier but did not trigger it together. These tests use individual cards in the editor.',
  ),
  GuideBlock.text(
    '**武器攻击 ≈ 未装车攻击 ×（1 + 对这件武器生效的词条之和）× 协同倍率**。满级协同生效时乘 1.15，未触发时乘 1。'
        '下例武器没装攻击箱。起点用当前等级的库存攻击，已经包含的等级和类别技能不再重复计算。',
    '**Attack ≈ inventory attack × (1 + sum of applicable part bonuses) × synergy factor.** Use 1.15 for active max synergy and 1 for no synergy. '
        'These weapons have no attack toolboxes. Start with the current unequipped stat, including any level and class effects already shown.',
  ),
  GuideBlock.table(
    GuideTable(
      headZh: ['只看被测武器', '计算', '面板'],
      headEn: ['Weapon under test', 'Calculation', 'Shown'],
      rowsZh: [
        ['机枪配射灯', '3,220 × 2.20', '7,084'],
        ['同一把机枪配普通机枪', '3,220 × 2.20 × 1.15', '8,147'],
        ['射灯配机枪', '193 × 2.20', '425'],
        ['射灯配无有效词条的射灯', '193 × 2.20 × 1.15', '488'],
        ['射灯配全武器 +120% 的射灯', '193 × 3.40 × 1.15', '755'],
      ],
      rowsEn: [
        ['Minigun with Death Lamp', '3,220 × 2.20', '7,084'],
        ['Same gun with a plain Minigun', '3,220 × 2.20 × 1.15', '8,147'],
        ['Death Lamp with Minigun', '193 × 2.20', '425'],
        ['Paired lamps, no extra bonus', '193 × 2.20 × 1.15', '488'],
        ['Paired lamps, +120% to weapons', '193 × 3.40 × 1.15', '755'],
      ],
    ),
  ),
  GuideBlock.bullets([
    GuideBullet(
      '**加法放哪里？** 机枪的 +120% 来自自身适配滑头。把协同也相加只会得到 3,220 × 2.35 = 7,567。实测是 8,147，'
          '所以一条 +120% 和满协同合计为基础的 **253%**，增幅 +153%。',
      '**Where does addition apply?** The Minigun has +120% on Sneaky. Adding 15 percentage points would give 3,220 × 2.35 = 7,567. '
          'The observed 8,147 gives **253% of base**, a 153% increase.',
    ),
    GuideBullet(
      '**两条 +120%**。滑头给死亡射灯 +120%，另一盏灯给所有武器 +120%，先算 1 + 1.2 + 1.2 = 3.4，再乘 1.15 得 3.91。'
          '换回不加全武器的灯，被测灯回到 488。用 193 直接算到最后，若中途先把 424.6 取成 425，就会多算 1。',
      '**Two +120% bonuses.** The body boosts Death Lamps and the second lamp boosts all weapons. Add 1 + 1.2 + 1.2 = 3.4, then multiply by 1.15 to get 3.91. '
          'Removing the all-weapons bonus restored 488. Starting at 193 avoids the extra point from rounding 424.6 to 425 too soon.',
    ),
  ]),
  GuideBlock.text(
    '**车轮协同也加车身生命**。固定 16 级滑头和后悬浮轮，只换前轮。后轮一直给滑头 +30%，前轮在两组都不给滑头加成。'
        '两只悬浮轮分别是军用二星和三星。表中只比较两次都没换下的部件。',
    '**Wheels Synergy also affects body HP.** Only the front wheel changed on a level 16 Sneaky. The rear hover tire always gave the body +30%. '
        'Neither front wheel boosted the Sneaky. The hover tires were military two- and three-star parts. Compare the two unchanged cards.',
  ),
  GuideBlock.table(
    GuideTable(
      headZh: ['固定部件', '大脚轮 + 悬浮轮', '双悬浮轮'],
      headEn: ['Unchanged part', 'Bigfoot + hover', 'Two hover tires'],
      rowsZh: [
        ['滑头车身', '6,280', '7,222'],
        ['后悬浮轮', '1,184', '1,362'],
      ],
      rowsEn: [
        ['Sneaky body', '6,280', '7,222'],
        ['Rear hover tire', '1,184', '1,362'],
      ],
    ),
  ),
  GuideBlock.text(
    '这组读数符合 **生命 ≈（部件生命 ×（1 + 生效的生命词条之和）+ 生命箱加值）× 协同倍率**。'
        '后轮为 (553 + 631) × 1.15 ≈ 1,362。车身为 (4,149 × 1.30 + 886) × 1.15 ≈ 7,222。'
        '换回两只各加 30% 的轮子后，车身为 (4,149 × 1.60 + 886) × 1.15 ≈ 8,653。',
    'The readings fit **HP ≈ (part HP × (1 + sum of active HP bonuses) + HP toolbox points) × synergy factor**. '
        'Rear tire: (553 + 631) × 1.15 ≈ 1,362. Body: (4,149 × 1.30 + 886) × 1.15 ≈ 7,222. '
        'Restoring two tires with +30% each gave (4,149 × 1.60 + 886) × 1.15 ≈ 8,653.',
  ),
  GuideBlock.tip(
    '单件显示和整车显示可能分别取整。恢复原车后，8,653 + 1,362 + 1,362 = 11,377，整车显示 11,376。'
        '尚未验证三武器混装、攻击箱的乘区或配件生命能否套用上述顺序。',
    'Individual cards and the total can round separately. The original cards summed to 11,377 (8,653 + 1,362 + 1,362), while total HP showed 11,376. '
        'Mixed triples, attack toolboxes and gadget HP have not been tested here.',
  ),
  GuideBlock.synergyCalculator(),
];

const _relayGuide = <GuideBlock>[
  GuideBlock.heading('杠杆融合：材料先喂给谁', 'Chain fusion: choosing a carrier'),
  GuideBlock.text(
    '先选一件可以消耗的魔法部件做中转，把第一件材料拖到它的卡片上。再把这件已经升级的魔法部件当材料，喂给下一件。'
        '每一步都会消耗上一件并扣金币。可以在库存里完成，不需要把中转件装上车。最后一步再选要保留的目标。',
    'Select a spare magic part as a carrier. Drag the first material onto its card, then feed that leveled carrier into the next part. '
        'Each step consumes the previous part and charges coins. You can do this in inventory. Select the part you want to keep as the last target.',
  ),
  GuideBlock.text(
    '原因见第 9 节的经验公式。满级专业机械师下，已有经验先保留 70%，再乘上本次材料的品质系数和 1.30。'
        '不计材料自身价值和取整，普通件能转出已有经验的 **0.91 倍**，魔法件 **1.82 倍**，传奇件 **3.64 倍**。'
        '先查中转件的经验上限。把接近满级的件喂给低星件，超出容量的经验会丢失。',
    'With max Pro Mechanic, 70% of invested XP carries over before multiplying by the material quality factor and 1.30. '
        'Ignoring intrinsic value and rounding, the contribution from previous XP is **0.91×** for common, **1.82×** for magic and **3.64×** for legendary. '
        'Check each carrier’s cap first. Excess XP is lost. See section 9 for the full formula.',
  ),
  GuideBlock.text(
    '**实测路线**。专业机械师和专业交易商均满级。准备 5 个无投入经验的军用魔法件，星级依次为 3、2、3、2、3。'
        '每一步都把左边整件喂给右边。最后的目标是原有 982 经验的军用三星死亡射灯。',
    '**Tested route.** With max Pro Mechanic and Pro Dealer, take five fresh military magic parts with 3, 2, 3, 2 and 3 stars, in order. '
        'Feed the entire left part into the right part. The final target is a three-star military Death Lamp with 982 XP already invested.',
  ),
  GuideBlock.table(
    GuideTable(
      headZh: ['材料 → 接收件', '公式经验', '实扣金币', '结果等级'],
      headEn: ['Material → recipient', 'XP offered', 'Coins paid', 'New level'],
      rowsZh: [
        ['三星 → 二星', '981', '10,632', '3'],
        ['二星 → 三星', '2,392', '14,908', '5'],
        ['三星 → 二星', '5,334', '18,503', '8'],
        ['二星 → 三星', '10,314', '21,742', '11'],
        ['三星 → 目标射灯', '19,752', '25,179', '16（满）'],
      ],
      rowsEn: [
        ['3★ → 2★', '981', '10,632', '3'],
        ['2★ → 3★', '2,392', '14,908', '5'],
        ['3★ → 2★', '5,334', '18,503', '8'],
        ['2★ → 3★', '10,314', '21,742', '11'],
        ['3★ → Death Lamp', '19,752', '25,179', '16 (max)'],
      ],
    ),
  ),
  GuideBlock.tip(
    '同样五件分开直融，按公式共花 50,010 金币、提供 4,155 经验。接力实扣 **90,964** 金币，末次可提供 **19,752** 经验。'
        '目标上限 19,440，实际只接收 18,458，溢出 1,294。每点有效经验的成本从约 12.04 降至 **4.93 金币**。不要把中途的经验再加一次。',
    'Direct fusion would cost 50,010 coins for 4,155 XP. The chain cost **90,964** and offered **19,752** on the last step. '
        'With a cap of 19,440, the target accepted 18,458 and lost 1,294. Coins per accepted XP fell from about 12.04 to **4.93**. Count only XP received by the final target.',
  ),
  GuideBlock.text(
    '满级专业交易商的军用一星零经验材料实扣 **7,612** 金币。10,875 × 0.7 在游戏里取整会比手算四舍五入少 1。'
        '工具箱另算。满级生命工具箱天赋下，军用二星生命箱为 368 × 1.45 向下取整得 **533**。'
        '军用一星生命箱分给没有装过箱子的车身和两个车轮，实扣 13,800 × 3 = 41,400 金币。'
        '若连续装在同一件新部件上，按第 9 节的倍率会花 13,800 × (1 + 2 + 4) = 96,600。',
    'A fresh one-star military material cost **7,612** coins with max Pro Dealer, one less than rounding 10,875 × 0.7 up by hand. '
        'Budget toolboxes separately. With the max HP toolbox skill, a two-star military box gives floor(368 × 1.45) = **533**. '
        'Three one-star military HP boxes placed on a fresh body and two fresh wheels cost 13,800 × 3 = 41,400 coins. '
        'Stacking all three on one fresh part would cost 13,800 × (1 + 2 + 4) = 96,600.',
  ),
];
