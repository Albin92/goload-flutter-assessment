import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/common.dart';
import '../controllers/auth.dart';

Widget language(BuildContext context, Auth a) => page(context, [
  art('language', MediaQuery.sizeOf(context).height * .51),
  title(a.tr('Choose a language', 'اختر اللغة')),
  Row(
    children: [
      for (final code in ['en', 'ar'])
        Expanded(
          child: Card(
            color: a.language == code
                ? const Color(0xffdef8ed)
                : const Color(0xfff6f7fa),
            child: InkWell(
              onTap: () => a.select(code),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      a.language == code
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: mint,
                    ),
                    Text(
                      code == 'en' ? 'English' : 'العربية',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(code == 'en' ? 'English' : 'Arabic'),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  ),
  action(
    a.tr('Continue →', 'متابعة'),
    a.language == null ? null : a.continueLanguage,
  ),
]);

class Intro extends StatefulWidget {
  const Intro({super.key});
  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> {
  final controller = PageController();
  int index = 0;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.read<Auth>();
    final slides = [
      (
        'move',
        a.tr('Move Anything, Anywhere', 'انقل أي شيء إلى أي مكان'),
        a.tr(
          'Reliable on-demand delivery for all your goods.',
          'توصيل موثوق عند الطلب لجميع بضائعك.',
        ),
      ),
      (
        'instant',
        a.tr('Instant Booking', 'حجز فوري'),
        a.tr(
          'Get a vehicle and deliver your items within minutes.',
          'احصل على مركبة خلال دقائق.',
        ),
      ),
      (
        'scheduled',
        a.tr('Scheduled Booking', 'حجز مجدول'),
        a.tr(
          'Plan your deliveries in advance at your preferred time.',
          'حدد موعد التوصيل مسبقاً.',
        ),
      ),
    ];
    return SafeArea(
      child: Column(
        children: [
       Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: a.phone,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF555555),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                minimumSize: const Size(48, 48),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    a.tr('Skip', 'تخطي'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.skip_next, size: 24),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: 3,
              onPageChanged: (i) => setState(() => index = i),
              itemBuilder: (context, i) {
                final s = slides[i];
                return page(context, [
                  art(s.$1, MediaQuery.sizeOf(context).height * .43),
                  title(s.$2),
                  Text(s.$3, textAlign: TextAlign.center),
                ]);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 3; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  width: i == index ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == index ? mint : Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: index == 2
                  ? action(a.tr('Get Started →', 'ابدأ'), a.phone)
                  : action(
                      a.tr('Next →', 'التالي'),
                      () => controller.nextPage(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOut,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
