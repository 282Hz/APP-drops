import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bottle.dart';
import 'hydration.dart';
import 'splash.dart';

const ink = Color(0xff10315f);
const blue = Color(0xff0754c9);
const frost = Color(0xffeaf7ff);
const red = Color(0xffa22437);

void main() => runApp(const DropsApp());

class DropsApp extends StatelessWidget {
  const DropsApp({super.key, this.showSplash = true, this.fontFamily});
  final bool showSplash;
  final String? fontFamily;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'DROPS',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: frost,
      fontFamily: fontFamily,
      fontFamilyFallback: const ['Noto Sans KR', 'Malgun Gothic', 'sans-serif'],
    ),
    home: DropsHome(showSplash: showSplash),
  );
}

class DropsHome extends StatefulWidget {
  const DropsHome({super.key, required this.showSplash});
  final bool showSplash;

  @override
  State<DropsHome> createState() => _DropsHomeState();
}

class _DropsHomeState extends State<DropsHome> with SingleTickerProviderStateMixin {
  final sessions = Profile.demos.map(HydrationSession.new).toList();
  late final AnimationController motion;
  late bool splash;
  Timer? ticker;
  HydrationSession? measuring;
  int selected = 0;
  double priorVolume = HydrationSession.baseVolumeL;
  SupplyBatch? activeBatch;

  HydrationSession get session => sessions[selected];
  bool get injecting => motion.isAnimating;

  @override
  void initState() {
    super.initState();
    splash = widget.showSplash;
    motion = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1950),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => activeBatch = null);
      }
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    motion.dispose();
    super.dispose();
  }

  Future<void> measure() async {
    final current = session;
    setState(() => measuring = current);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      current.measured = true;
      measuring = null;
    });
  }

  void toggleRun() {
    setState(() => session.running = !session.running);
    ticker?.cancel();
    if (session.running) {
      ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          session.elapsed++;
          tryDispense();
        });
      });
    }
  }

  void tryDispense() {
    if (injecting) return;
    final oldVolume = session.bottleVolumeL;
    final batch = session.dispense();
    if (batch == null) return;
    priorVolume = oldVolume;
    activeBatch = batch;
    motion.forward(from: 0);
  }

  void toggleSupply() {
    HapticFeedback.lightImpact();
    setState(() {
      session.supplyEnabled = !session.supplyEnabled;
      tryDispense();
    });
  }

  void changeProfile(int index) {
    if (index == selected || injecting || measuring != null) return;
    ticker?.cancel();
    setState(() {
      session.running = false;
      selected = index;
    });
  }

  void resetSession() {
    if (injecting || measuring != null) return;
    ticker?.cancel();
    final measured = session.measured;
    setState(() {
      sessions[selected] = HydrationSession(Profile.demos[selected])
        ..measured = measured;
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 350),
    child: splash
        ? DropsSplash(
            key: const ValueKey('splash'),
            backgroundColor: frost,
            wordmarkColor: blue,
            onFinished: () => setState(() => splash = false),
          )
        : Scaffold(
            key: const ValueKey('dashboard'),
            body: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xffdbf3ff), Color(0xfff4fbff)],
                  stops: [0, .58, 1],
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: CustomScrollView(
                              slivers: [
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      header(),
                                      Expanded(
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(minHeight: 245),
                                          child: stage(),
                                        ),
                                      ),
                                      const SizedBox(height: 9),
                                      losses(),
                                      const SizedBox(height: 10),
                                      actions(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          profiles(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
  );

  Widget header() => Row(
    children: [
      const Image(image: dropsLogo, width: 35, height: 35, excludeFromSemantics: true),
      const SizedBox(width: 7),
      const Text('DROPS', style: TextStyle(
        fontSize: 29, fontWeight: FontWeight.w900, color: blue, letterSpacing: 1.2,
      )),
      const Spacer(),
      const Text('발표 모드', style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
      IconButton(
        tooltip: '계산과 참고값', onPressed: showScience,
        icon: const Icon(Icons.info_outline_rounded, color: blue),
      ),
    ],
  );

  Widget stage() => ClipRRect(
    borderRadius: BorderRadius.circular(32),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xff073aa6), Color(0xff1062d5), Color(0xff0c8cdf)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            top: 37,
            bottom: 61,
            child: AnimatedBuilder(
              animation: motion,
              builder: (context, _) {
                final batch = activeBatch;
                final progress = batch == null ? 1.0 : motion.value;
                final fill = batch == null
                    ? session.bottleVolumeL
                    : priorVolume + batch.volumeL *
                        Curves.easeOut.transform(((progress - .30) / .70).clamp(0, 1).toDouble());
                return CustomPaint(painter: BottlePainter(
                  fraction: fill / HydrationSession.capacityL,
                  progress: progress, injecting: batch != null,
                  fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                ));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 19, color: Color(0xffb6edff)),
                    const SizedBox(width: 5),
                    Text('운동 ${session.elapsed}분', style: const TextStyle(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700,
                    )),
                    const Spacer(),
                    Text('1초 = 1분', style: TextStyle(
                      color: Colors.white.withValues(alpha: .80), fontSize: 11,
                    )),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        session.measured
                            ? '기본액 0.250 L\n'
                              'Na+ ${session.profile.baseNa.toStringAsFixed(0)} · '
                              'K+ ${session.profile.baseK.toStringAsFixed(1)} · '
                              'Cl− ${session.profile.baseConcentration(Ion.chloride).toStringAsFixed(1)} mM'
                            : '기본액  —\n땀 측정 후 개인화',
                        style: const TextStyle(
                          color: Colors.white, fontSize: 10, height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('병에 담긴 용액', style: TextStyle(
                          color: Color(0xffd9f6ff), fontSize: 10,
                        )),
                        Text(
                          session.measured ? '${session.bottleVolumeL.toStringAsFixed(3)} L' : '— L',
                          style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w900, fontSize: 21,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget losses() {
    final remaining = session.remaining;
    const labels = ['수분', 'Na+', 'K+', 'Cl−'];
    final amount = [
      (remaining.volumeL * 1000).toStringAsFixed(0),
      for (final ion in Ion.values) remaining.mg(ion).toStringAsFixed(0),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xffc9e5fa)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
        child: Column(
          children: [
            Row(children: [
              const Text('땀 손실 · 미공급분',
                style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 12)),
              const Spacer(),
              if (session.measured)
                Text('${session.profile.sweatRateLph.toStringAsFixed(2)} L/h',
                  style: const TextStyle(color: blue, fontSize: 11)),
            ]),
            const SizedBox(height: 5),
            Row(children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Column(children: [
                    Text(labels[i], style: const TextStyle(color: ink, fontSize: 11)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        !session.measured ? '—' : '${double.parse(amount[i]) > 0 ? '−' : ''}${amount[i]} ${i == 0 ? 'mL' : 'mg'}',
                        style: TextStyle(
                          color: session.elapsed > 0 && double.parse(amount[i]) > 0 ? red : ink,
                          fontSize: 14, fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ]),
                ),
            ]),
          ],
        ),
      ),
    );
  }

  String get supplyStatus {
    final batch = activeBatch;
    if (batch != null) {
      return '주입 중';
    }
    if (!session.measured) return '땀 측정 → 달리기 → 공급';
    if (!session.hasRoom) return '병 용량 한도 · 병 교체 후 공급 재개';
    if (session.minutesUntilBatch == 0) return '운동 10분 경과 · 공급 가능';
    if (session.supplyEnabled) {
      return '자동 공급 ON · 다음 공급까지 운동 ${session.minutesUntilBatch}분';
    }
    return '운동 10분마다 공급';
  }

  Widget actions() => Column(
    children: [
      Row(
        children: [
          Expanded(child: OutlinedButton(
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 5)),
            onPressed: measuring != null || session.measured ? null : measure,
            child: Text(measuring != null ? '측정 중' : session.measured ? '측정 완료' : '땀 측정'),
          )),
          const SizedBox(width: 6),
          Expanded(child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 5),
            ),
            onPressed: session.measured ? toggleRun : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                session.running ? '일시정지' : session.elapsed > 0 ? '계속 달리기' : '달리기 시작',
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          )),
          const SizedBox(width: 6),
          Expanded(child: FilledButton(
            onPressed: session.measured && session.elapsed > 0 &&
                !injecting && session.hasRoom ? toggleSupply : null,
            style: FilledButton.styleFrom(
              backgroundColor: blue, padding: const EdgeInsets.symmetric(horizontal: 5),
            ),
            child: Text(session.supplyEnabled ? '공급 끄기' : '공급'),
          )),
        ],
      ),
      Row(
        children: [
          Expanded(child: Text(supplyStatus, style: const TextStyle(
            color: ink, fontSize: 10, fontWeight: FontWeight.w600,
          ))),
          if (session.measured && !session.hasRoom)
            TextButton(
              onPressed: injecting ? null : () => setState(() {
                session.refreshBottle();
                tryDispense();
              }),
              child: const Text('병 교체'),
            ),
        ],
      ),
      if (session.measured)
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(_batchDetails(activeBatch ?? SupplyBatch(session.profile, 10)),
              style: const TextStyle(color: blue, fontSize: 10)),
          ),
        ),
    ],
  );

  String _batchDetails(SupplyBatch batch) =>
      '10분 주입량 · 물 ${batch.waterMl.toStringAsFixed(1)} mL · '
      'NaCl ${batch.sodiumStockMl.toStringAsFixed(2)} mL · '
      'KCl ${batch.potassiumStockMl.toStringAsFixed(2)} mL';

  Widget profiles() {
    const resetSlotWidth = 48.0;
    return Row(
      children: [
        const SizedBox(width: resetSlotWidth, height: resetSlotWidth),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              for (int i = 0; i < sessions.length; i++)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(sessions[i].profile.name, style: const TextStyle(fontSize: 11)),
                  showCheckmark: false,
                  selected: i == selected,
                  onSelected: (_) => changeProfile(i),
                ),
            ],
          ),
        ),
        SizedBox(
          width: resetSlotWidth,
          height: resetSlotWidth,
          child: session.elapsed == 0 ? null : IconButton(
            iconSize: 18,
            tooltip: '운동 다시 시작',
            onPressed: injecting || measuring != null ? null : resetSession,
            icon: const Icon(Icons.refresh_rounded, color: blue),
          ),
        ),
      ],
    );
  }

  void showScience() {
    final profile = session.profile;
    final measured = session.measured;
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .76),
          child: ListView(
            shrinkWrap: true, padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
            children: [
              const Text('계산과 참고값', style: TextStyle(
                color: ink, fontSize: 22, fontWeight: FontWeight.w900,
              )),
              const SizedBox(height: 12),
              if (measured) ...[
                Text('${profile.name} · 가상 땀 측정', style: const TextStyle(
                  color: blue, fontWeight: FontWeight.w800,
                )),
                Text('땀 분비율 ${profile.sweatRateLph} L/h · ' +
                  Ion.values.map((ion) => '${ion.symbol} ${profile.sweatConcentration(ion).toStringAsFixed(1)} mM').join(' · ')),
                Text('현재 병 · ' +
                  Ion.values.map((ion) => '${ion.symbol} ${session.bottleConcentration(ion).toStringAsFixed(1)} mM').join(' · ')),
                const SizedBox(height: 12),
              ],
              const Text('성인 혈중 검사 참고 범위 · 기관별 차이\nNa+ 135–145 · K+ 3.7–5.2 · Cl− 96–106 mmol/L'),
              const SizedBox(height: 12),
              const Text('운동 중 문헌 예시\n땀 분비율 약 0.5–2.0 L/h · 땀 Na+ 약 10–90 mmol/L. 가상 프로필의 땀 농도는 혈중 검사값과 독립적으로 설정했습니다.'),
              const SizedBox(height: 12),
              const Text('주입 계산\n손실 부피 = 땀 분비율 × 운동 시간\n이온 질량 = 손실 부피 × 땀 농도 × 몰질량\n10분분마다 1 M NaCl·KCl 가상 저장액을 계산하고 나머지 부피는 물로 채웁니다. 염화물은 두 염에서 공급된 양의 합으로 계산합니다.'),
              const SizedBox(height: 12),
              Text('다음 10분분 · 물 ${measured ? SupplyBatch(profile, 10).waterMl.toStringAsFixed(1) : '—'} mL · '
                'NaCl ${measured ? SupplyBatch(profile, 10).sodiumStockMl.toStringAsFixed(2) : '—'} mL · '
                'KCl ${measured ? SupplyBatch(profile, 10).potassiumStockMl.toStringAsFixed(2) : '—'} mL'),
              const SizedBox(height: 12),
              const Text('발표용 가상 센서 및 병 제어 모델. 실제 섭취량을 결정하는 데 사용하지 않습니다.\n출처 · Baker (Sports Med, 2017), Baker (Temperature, 2019), MedlinePlus'),
            ],
          ),
        ),
      ),
    );
  }
}
