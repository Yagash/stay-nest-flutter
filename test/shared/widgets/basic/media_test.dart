import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/basic/app_carousel.dart';
import 'package:state/shared/widgets/basic/app_image_viewer.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppCarousel', () {
    Widget carousel({
      bool autoPlay = false,
      ValueChanged<int>? onPageChanged,
    }) => AppCarousel(
      height: 150,
      itemCount: 3,
      autoPlay: autoPlay,
      autoPlayInterval: const Duration(seconds: 2),
      onPageChanged: onPageChanged,
      itemBuilder: (context, i) => Center(child: Text('Slide $i')),
    );

    testWidgets('dot indicator tap navigates', (tester) async {
      final pages = <int>[];
      await tester.pumpApp(carousel(onPageChanged: pages.add));
      expect(find.text('Slide 0'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('app-carousel-dot-2')));
      await tester.pumpAndSettle();
      expect(find.text('Slide 2'), findsOneWidget);
      expect(pages.last, 2);
      expect(find.bySemanticsLabel('Go to slide 1 of 3'), findsOneWidget);
    });

    testWidgets('swipe changes page', (tester) async {
      await tester.pumpApp(carousel());
      await tester.fling(find.text('Slide 0'), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Slide 1'), findsOneWidget);
    });

    testWidgets('auto-play advances and timer is cancelled on dispose', (
      tester,
    ) async {
      final pages = <int>[];
      await tester.pumpApp(carousel(autoPlay: true, onPageChanged: pages.add));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(pages, [1]);
      await tester.pumpApp(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
      expect(pages, [1]);
    });

    testWidgets('auto-play pauses when animations are disabled', (
      tester,
    ) async {
      final pages = <int>[];
      await tester.pumpApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: carousel(autoPlay: true, onPageChanged: pages.add),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(pages, isEmpty);
    });
  });

  group('AppImageViewer', () {
    testWidgets('opens, shows counter, swipes and closes', (tester) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppImageViewer.open(
              context,
              images: const [
                'https://invalid.example/1.jpg',
                'https://invalid.example/2.jpg',
                'https://invalid.example/3.jpg',
              ],
              initialIndex: 1,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AppImageViewer), findsNothing);
    });

    testWidgets('double tap toggles zoom', (tester) async {
      await tester.pumpApp(
        const AppImageViewer(
          images: [NetworkImage('https://invalid.example/a')],
        ),
      );
      Future<void> doubleTap() async {
        final center = tester.getCenter(find.byType(InteractiveViewer));
        await tester.tapAt(center);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(center);
        await tester.pumpAndSettle();
      }

      TransformationController ctrl() => tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;

      await doubleTap();
      expect(ctrl().value.getMaxScaleOnAxis(), greaterThan(1.5));
      await doubleTap();
      expect(ctrl().value.getMaxScaleOnAxis(), closeTo(1, 0.01));
    });

    test('providerFor converts urls and rejects others', () {
      expect(AppImageViewer.providerFor('https://a/b'), isA<NetworkImage>());
      expect(() => AppImageViewer.providerFor(3), throwsArgumentError);
    });
  });
}
