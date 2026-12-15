import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

List<SDGAAvatar> _avatars(int n) => [
  for (var i = 0; i < n; i++) SDGAAvatar.initials(initials: 'A$i'),
];

Widget _group(AlignmentGeometry alignment) => Center(
  child: SizedBox(
    width: 400,
    child: SDGAAvatarGroup(alignment: alignment, avatars: _avatars(2)),
  ),
);

Rect _avatarsRect(WidgetTester tester) => tester
    .widgetList(find.byType(SDGAAvatar))
    .map((w) => tester.getRect(find.byWidget(w)))
    .reduce((a, b) => a.expandToInclude(b));

void main() {
  testWidgets('shows "+N" when avatars overflow', (tester) async {
    await pumpSDGA(
      tester,
      SizedBox(width: 100, child: SDGAAvatarGroup(avatars: _avatars(10))),
    );
    expect(find.textContaining('+'), findsOneWidget);
  });

  testWidgets('LTR centerStart aligns the group to the left edge', (
    tester,
  ) async {
    await pumpSDGA(tester, _group(AlignmentDirectional.centerStart));
    final box = tester.getRect(find.byType(SDGAAvatarGroup));
    expect(_avatarsRect(tester).left, moreOrLessEquals(box.left, epsilon: 1));
  });

  reviewTestWidgets('Actions M2: empty avatar list builds', (tester) async {
    await pumpSDGA(tester, const SDGAAvatarGroup(avatars: []));
    expect(tester.takeException(), isNull);
  });

  reviewTestWidgets(
    'Actions M2: avatar group in a Row (unbounded width) builds',
    (tester) async {
      await pumpSDGA(
        tester,
        Row(
          children: [
            const Text('Participants'),
            SDGAAvatarGroup(avatars: _avatars(3)),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );

  reviewTestWidgets(
    'Actions M3: RTL centerStart aligns the group to the right edge',
    (tester) async {
      await pumpSDGA(
        tester,
        _group(AlignmentDirectional.centerStart),
        textDirection: TextDirection.rtl,
      );
      final box = tester.getRect(find.byType(SDGAAvatarGroup));
      expect(
        _avatarsRect(tester).right,
        moreOrLessEquals(box.right, epsilon: 1),
      );
    },
  );

  reviewTestWidgets(
    'Actions M3: RTL Alignment.centerRight stays on the right',
    (tester) async {
      await pumpSDGA(
        tester,
        _group(Alignment.centerRight),
        textDirection: TextDirection.rtl,
      );
      final box = tester.getRect(find.byType(SDGAAvatarGroup));
      expect(
        _avatarsRect(tester).right,
        moreOrLessEquals(box.right, epsilon: 1),
      );
    },
  );

  reviewTestWidgets('Actions M4: group size applies to its avatars', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      SizedBox(
        width: 400,
        child: SDGAAvatarGroup(
          size: SDGAAvatarSizes.large,
          avatars: _avatars(2),
        ),
      ),
    );
    for (final w in tester.widgetList(find.byType(SDGAAvatar))) {
      expect(
        tester.getSize(find.byWidget(w)).height,
        SDGAAvatarSizes.large.size,
      );
    }
  });

  testWidgets('Actions M4: group square applies to its avatars', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      SizedBox(
        width: 400,
        child: SDGAAvatarGroup(square: true, avatars: _avatars(2)),
      ),
    );
    for (final w in tester.widgetList<SDGAAvatar>(find.byType(SDGAAvatar))) {
      expect(w.square, isTrue);
    }
  });

  testWidgets('the deprecated type parameter is accepted and ignored', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      SizedBox(
        width: 400,
        child: SDGAAvatarGroup(
          // ignore: deprecated_member_use_from_same_package
          type: SDGAAvatarType.image,
          avatars: [
            const SDGAAvatar.initials(initials: 'AB'),
            const SDGAAvatar.icon(icon: Icon(Icons.person)),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final avatars = tester
        .widgetList<SDGAAvatar>(find.byType(SDGAAvatar))
        .toList();
    expect(avatars.map((a) => a.type), [
      SDGAAvatarType.initials,
      SDGAAvatarType.icon,
    ]);
    expect(find.text('AB'), findsOneWidget);
  });
}
