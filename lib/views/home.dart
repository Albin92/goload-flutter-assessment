import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth.dart';
import '../widgets/common.dart';

const _muted = Color(0xff697789);
const _shadow = BoxShadow(
  color: Color(0x08000000),
  blurRadius: 14,
  offset: Offset(0, 5),
);

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final a = context.watch<Auth>();
    final names = [
      a.tr('Home', '\u0627\u0644\u0631\u0626\u064a\u0633\u064a\u0629'),
      a.tr('Orders', '\u0627\u0644\u0637\u0644\u0628\u0627\u062a'),
      a.tr('Profile', '\u0627\u0644\u0645\u0644\u0641'),
    ];
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return ColoredBox(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  key: ValueKey(tab),
                  padding: EdgeInsets.only(bottom: bottom + 2),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - bottom - 2)
                          .clamp(0.0, double.infinity)
                          .toDouble(),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/home_logo.png',
                                    width: 125,
                                    fit: BoxFit.contain,
                                  ),
                                  const Spacer(),
                                  const _NotificationIcon(),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (tab == 0) ...[
                                _PickupCard(auth: a),
                                const SizedBox(height: 18),
                                Text(
                                  a.tr(
                                    'Select Purpose',
                                    '\u0627\u062e\u062a\u0631 \u0627\u0644\u063a\u0631\u0636',
                                  ),
                                  style: const TextStyle(
                                    color: ink,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _PurposeCard(
                                        image: 'fast',
                                        label: a.tr(
                                          'Instant time delivery',
                                          '\u062a\u0648\u0635\u064a\u0644 \u0641\u0648\u0631\u064a',
                                        ),
                                        subtitle: a.tr(
                                          'Delivered in a Flash',
                                          '\u062a\u0648\u0635\u064a\u0644 \u0633\u0631\u064a\u0639',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _PurposeCard(
                                        image: 'later',
                                        label: a.tr(
                                          'Scheduled delivery',
                                          '\u062a\u0648\u0635\u064a\u0644 \u0645\u062c\u062f\u0648\u0644',
                                        ),
                                        subtitle: a.tr(
                                          'Your Time. We Deliver',
                                          '\u062d\u0633\u0628 \u0645\u0648\u0639\u062f\u0643',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                _PurposeCard(
                                  image: 'recovery',
                                  label: a.tr(
                                    'Emergency Recovery',
                                    '\u0627\u0644\u0625\u0646\u0642\u0627\u0630 \u0627\u0644\u0637\u0627\u0631\u0626',
                                  ),
                                  subtitle: a.tr(
                                    'Help is just a tap away',
                                    '\u0627\u0644\u0645\u0633\u0627\u0639\u062f\u0629 \u0639\u0644\u0649 \u0628\u0639\u062f \u0646\u0642\u0631\u0629',
                                  ),
                                  wide: true,
                                ),
                                const SizedBox(height: 14),
                                _ReferralBanner(auth: a),
                              ] else ...[
                                title(names[tab]),
                                if (tab == 2) ...[
                                  const SizedBox(height: 18),
                                  action(
                                    a.tr(
                                      'Logout',
                                      '\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c',
                                    ),
                                    a.logout,
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                        if (tab == 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: SizedBox(
                              height: constraints.maxWidth * 0.66,
                              child: Image.asset(
                                'assets/home_city.png',
                                width: double.infinity,
                                fit: BoxFit.cover,
                                alignment: Alignment.bottomCenter,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          )
                        else
                          const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottom + 10,
              child: Center(
                child: _BottomNav(
                  selected: tab,
                  labels: names,
                  onSelect: (i) => setState(() => tab = i),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickupCard extends StatelessWidget {
  const _PickupCard({required this.auth});
  final Auth auth;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [_shadow],
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 19,
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          child: Icon(Icons.arrow_upward, size: 20),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                auth.tr(
                  'PICK UP FROM',
                  '\u0645\u0643\u0627\u0646 \u0627\u0644\u0627\u0633\u062a\u0644\u0627\u0645',
                ),
                style: const TextStyle(
                  color: Color(0xff91a1b6),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                auth.tr(
                  'Choose your location',
                  '\u0627\u062e\u062a\u0631 \u0645\u0648\u0642\u0639\u0643',
                ),
                style: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: Color(0xff9eacbf)),
      ],
    ),
  );
}

class _PurposeCard extends StatelessWidget {
  const _PurposeCard({
    required this.image,
    required this.label,
    required this.subtitle,
    this.wide = false,
  });
  final String image, label, subtitle;
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: ink,
            fontSize: 16,
            height: 1.12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(color: _muted, fontSize: 11.5, height: 1.15),
        ),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        color: wide ? const Color(0xfffff1ef) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: wide ? Border.all(color: Colors.white) : null,
        boxShadow: const [_shadow],
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: wide ? 105 : 85,
            child: Image.asset(
              'assets/$image.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          SizedBox(height: wide ? 12 : 10),
          if (wide)
            Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 8),
                const _ArrowCircle(),
              ],
            )
          else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 61),
              child: text,
            ),
            const SizedBox(height: 5),
            const Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _ArrowCircle(),
            ),
          ],
        ],
      ),
    );
  }
}

class _ArrowCircle extends StatelessWidget {
  const _ArrowCircle();
  @override
  Widget build(BuildContext context) => const CircleAvatar(
    radius: 14,
    backgroundColor: Colors.black,
    foregroundColor: Colors.white,
    child: Icon(Icons.arrow_forward_rounded, size: 17),
  );
}

class _ReferralBanner extends StatelessWidget {
  const _ReferralBanner({required this.auth});
  final Auth auth;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        colors: [Color(0xffd4f4ef), Color(0xfffcffff)],
        stops: [0, 0.85],
      ),
      border: Border.all(color: const Color(0xffdcefeb)),
    ),
    child: Row(
      children: [
        Image.asset(
          'assets/referral_gift.png',
          width: 42,
          height: 42,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                auth.tr(
                  'Refer & Earn',
                  '\u0627\u062f\u0639\u064f \u0648\u0627\u0631\u0628\u062d',
                ),
                style: const TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                auth.tr(
                  'Invite your friends and earn rewards',
                  '\u0627\u062f\u0639\u064f \u0623\u0635\u062f\u0642\u0627\u0621\u0643 \u0648\u0627\u0643\u0633\u0628 \u0645\u0643\u0627\u0641\u0622\u062a',
                ),
                style: const TextStyle(color: _muted, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: Color(0xff9eacbf)),
      ],
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.selected,
    required this.labels,
    required this.onSelect,
  });
  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.home_filled,
      Icons.receipt_long_outlined,
      Icons.person_outline,
    ];
    return FractionallySizedBox(
      widthFactor: 0.76,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Material(
          color: Colors.black,
          borderRadius: BorderRadius.circular(40),
          clipBehavior: Clip.antiAlias,
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: selected == i,
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(32),
                        onTap: () => onSelect(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: selected == i
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                icons[i],
                                color: selected == i
                                    ? Colors.black
                                    : Colors.white,
                                size: 22,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                labels[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: selected == i
                                      ? Colors.black
                                      : Colors.white70,
                                  fontSize: 10,
                                  fontWeight: selected == i
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Notifications',
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x25000000),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 25,
              color: Color(0xff424242),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xffffa000),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: 6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
