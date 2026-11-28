import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/subpage_shell.dart';

class PlanSubpage extends StatefulWidget {
  const PlanSubpage({super.key});

  @override
  State<PlanSubpage> createState() => _PlanSubpageState();
}

class _PlanSubpageState extends State<PlanSubpage> {
  String? _activePlanId;

  @override
  void initState() {
    super.initState();
    _activePlanId = AppState.i.planId;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final plan = _activePlanId == null ? null : app.data.planById(_activePlanId!);

    return SubpageShell(
      title: '数字化防汛预案库',
      onBack: app.closePlan,
      trailing: const WhiteBadge('辅助处置'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        children: plan == null ? _list(c) : _detail(c, plan),
      ),
    );
  }

  List<Widget> _list(Pal c) {
    final app = AppState.i;
    return [
      PCard(
        padding: const EdgeInsets.all(11),
        child: Text(
          '涵盖防汛总体、水库、河道防洪、山洪灾害、暴雨应急、超警处置、超汛限处置及工程险情等预案体系。',
          style: TextStyle(fontSize: 11.5, color: c.textSub, height: 1.6),
        ),
      ),
      for (final p in app.data.plans)
        PCard(
          onTap: () => setState(() => _activePlanId = p['id'] as String),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Tag(p['type'], fg: c.blueWarn, bg: c.blueBg),
                  const Spacer(),
                  Text(p['version'], style: TextStyle(fontSize: 10, color: c.muted)),
                ],
              ),
              const SizedBox(height: 6),
              Text(p['name'], style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.textMain)),
              const SizedBox(height: 4),
              Text('适用区域：${p['area']} · ${p['target']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: c.textSub)),
            ],
          ),
        ),
    ];
  }

  List<Widget> _detail(Pal c, Map<String, dynamic> plan) {
    final app = AppState.i;
    final steps = (plan['steps'] as List).cast<String>();
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: GestureDetector(
          onTap: () => setState(() => _activePlanId = null),
          child: Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: c.border),
            ),
            child: Text('← 返回全部预案列表', style: TextStyle(fontSize: 11, color: c.textSub)),
          ),
        ),
      ),
      PCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Tag(plan['type'], fg: c.orangeWarn, bg: c.orangeBg),
                const Spacer(),
                Text(plan['version'], style: TextStyle(fontSize: 10, color: c.muted)),
              ],
            ),
            const SizedBox(height: 7),
            Text(plan['name'], style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.textMain, height: 1.35)),
            const SizedBox(height: 8),
            LabelValue('适用区域：', plan['area']),
            LabelValue('适用工程：', plan['target']),
            LabelValue('风险等级：', plan['risk'], valueColor: c.redWarn),
            LabelValue('启动条件：', plan['condition']),
          ],
        ),
      ),
      PCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CardHeader('标准化应急响应流程图'),
            for (var i = 0; i < steps.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Column(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == 0 ? c.primaryLight : c.blueBg,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.primaryLight.withValues(alpha: 0.35)),
                            ),
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: i == 0 ? Colors.white : c.primaryLight)),
                          ),
                          if (i != steps.length - 1)
                            Expanded(
                              child: Container(
                                width: 1.5,
                                margin: const EdgeInsets.symmetric(vertical: 3),
                                color: c.primaryLight.withValues(alpha: 0.22),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('阶段 ${i + 1}', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.primaryLight)),
                            const SizedBox(height: 2),
                            Text(steps[i], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textMain, height: 1.5)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      PCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CardHeader('组织职责与处置措施'),
            LabelValue('组织职责：', plan['org']),
            const SizedBox(height: 2),
            LabelValue('处置措施：', plan['measures']),
            const SizedBox(height: 2),
            LabelValue('应急物资：', plan['materials']),
            const SizedBox(height: 2),
            LabelValue('值班联系：', plan['contacts'], valueColor: c.primaryLight, valueSize: 11.5),
            const SizedBox(height: 7),
            Text('注：预案内容为演示数据，实际业务以各级防指正式印发版本为准。',
                style: TextStyle(fontSize: 10, color: c.muted)),
          ],
        ),
      ),
    ];
  }
}
