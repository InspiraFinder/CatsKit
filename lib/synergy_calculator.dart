import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 单件面板的估算。中间值按万分之一保存，避免先把词条加成取整。
int synergyUnits({
  required int base,
  required int bonusPercent,
  required bool synergy,
  int flatHp = 0,
}) => (base * (100 + bonusPercent) + flatHp * 100) * (synergy ? 115 : 100);

enum _Example {
  minigun('机枪', 'Minigun', 3220, 120),
  lamp('死亡射灯', 'Death Lamp', 193, 240),
  body('滑头车身', 'Sneaky', 4149, 30, 886),
  wheel('后悬浮轮', 'Rear tire', 553, 0, 631);

  const _Example(this.zh, this.en, this.base, this.bonus, [this.hp]);
  final String zh;
  final String en;
  final int base;
  final int bonus;
  final int? hp;
}

class SynergyCalculator extends StatefulWidget {
  const SynergyCalculator({super.key, required this.locale});

  final String locale;

  @override
  State<SynergyCalculator> createState() => _SynergyCalculatorState();
}

class _SynergyCalculatorState extends State<SynergyCalculator> {
  final _base = TextEditingController();
  final _bonus = TextEditingController();
  final _flatHp = TextEditingController();
  bool _active = true;
  bool _isHp = false;

  @override
  void initState() {
    super.initState();
    _load(_Example.minigun);
  }

  void _load(_Example example) {
    _base.text = example.base.toString();
    _bonus.text = example.bonus.toString();
    _isHp = example.hp != null;
    _flatHp.text = (example.hp ?? 0).toString();
    _active = true;
  }

  @override
  void dispose() {
    _base.dispose();
    _bonus.dispose();
    _flatHp.dispose();
    super.dispose();
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    bool percent = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(percent ? 4 : 7),
        ],
        decoration: InputDecoration(
          labelText: label,
          suffixText: percent ? '%' : null,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zh = widget.locale == 'zh';
    final theme = Theme.of(context);
    final base = int.tryParse(_base.text);
    final bonus = int.tryParse(_bonus.text);
    final hp = int.tryParse(_flatHp.text);
    final stat = _isHp ? 'HP' : 'ATK';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              zh ? '协同计算器' : 'Synergy calculator',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              zh
                  ? '点选实测样例，再改成自己的数值。武器按未装攻击箱计算。'
                  : 'Load a tested example, then edit the values. Weapons assume no attack toolboxes.',
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                for (final example in _Example.values)
                  ActionChip(
                    label: Text(zh ? example.zh : example.en),
                    onPressed: () => setState(() => _load(example)),
                  ),
              ],
            ),
            _input(_base, zh ? '未装车 $stat（不含工具箱）' : 'Base $stat without boxes'),
            _input(_bonus, zh ? '生效词条之和' : 'Active bonuses', percent: true),
            if (_isHp) _input(_flatHp, zh ? '生命箱加值之和' : 'Total HP from boxes'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(zh ? '满级协同 +15%' : 'Max synergy +15%'),
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            if (base == null || bonus == null || hp == null)
              Text(
                zh
                    ? '请填全数值。没有加成时填 0。'
                    : 'Enter all values. Use 0 for no bonus.',
              )
            else
              _result(theme, stat, base, bonus, hp),
          ],
        ),
      ),
    );
  }

  Widget _result(ThemeData theme, String stat, int base, int bonus, int hp) {
    final units = synergyUnits(
      base: base,
      bonusPercent: bonus,
      flatHp: hp,
      synergy: _active,
    );
    final factor = (1 + bonus / 100).toStringAsFixed(2);
    final withBonus = _isHp ? '($base × $factor + $hp)' : '$base × $factor';
    final exact = (units / 10000)
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    final rounded = (units + 5000) ~/ 10000;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$withBonus × ${_active ? '1.15' : '1'} = $exact"),
        Text(
          '$stat ≈ $rounded',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
