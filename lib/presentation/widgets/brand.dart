import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';

/// The Sprint Poker mark, with the name next to it.
class BrandLogo extends StatelessWidget {
  final Color color;
  final bool showName;

  const BrandLogo({super.key, this.color = AppColors.ink, this.showName = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -0.12,
          child: Container(
            width: 24,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.brand, borderRadius: BorderRadius.circular(6)),
            child: const Text(
              'S',
              style: TextStyle(fontSize: 16, height: 1, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
          ),
        ),
        if (showName) ...[
          const SizedBox(width: 12),
          Text('Sprint Poker', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        ],
      ],
    );
  }
}

/// The frame shared by the pages before a room: a brand panel beside the form
/// on wide screens, and only the form on narrow ones.
class EntryShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const EntryShell({super.key, required this.title, required this.subtitle, required this.children});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide) ...[
                const Align(alignment: Alignment.centerLeft, child: BrandLogo()),
                const SizedBox(height: 40),
              ],
              Text(title, style: const TextStyle(fontSize: 30, height: 1.2, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(subtitle, style: const TextStyle(fontSize: 16, height: 1.5, color: AppColors.muted)),
              const SizedBox(height: 32),
              ...children,
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      body: wide
          ? Row(
              children: [
                const Expanded(flex: 5, child: _BrandPanel()),
                Expanded(flex: 6, child: form),
              ],
            )
          : SafeArea(child: form),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.table,
      padding: const EdgeInsets.all(48),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BrandLogo(color: Colors.white),
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: _CardFan()))),
          Text(
            'Estimate work as a team',
            style: TextStyle(fontSize: 32, height: 1.25, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          SizedBox(height: 12),
          Text(
            'Everyone picks a card, then all the cards are revealed at once.',
            style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xffC9CABD)),
          ),
        ],
      ),
    );
  }
}

class _CardFan extends StatelessWidget {
  const _CardFan();

  @override
  Widget build(BuildContext context) {
    const values = ['2', '3', '5', '8'];
    return SizedBox(
      width: 420,
      height: 300,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          for (var i = 0; i < values.length; i++)
            Transform.rotate(
              angle: (i - 1.5) * 0.24,
              origin: const Offset(0, 220),
              child: Container(
                width: 132,
                height: 188,
                margin: const EdgeInsets.only(bottom: 56),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                alignment: Alignment.topLeft,
                decoration: BoxDecoration(
                  color: i == 2 ? AppColors.brand : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.table, width: 3),
                ),
                child: Text(
                  values[i],
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
