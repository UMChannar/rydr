import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/widgets/measure_size.dart';

class _Harness extends StatefulWidget {
  const _Harness({required this.sizes});

  final List<Size> sizes;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  double height = 40;

  void grow() => setState(() => height = 90);

  void rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: MeasureSize(
      onChange: widget.sizes.add,
      child: SizedBox(width: 100, height: height),
    ),
  );
}

void main() {
  testWidgets('reports the size after the first frame', (tester) async {
    final sizes = <Size>[];
    await tester.pumpWidget(_Harness(sizes: sizes));

    expect(sizes, [const Size(100, 40)]);
  });

  testWidgets('reports again when the child grows', (tester) async {
    final sizes = <Size>[];
    await tester.pumpWidget(_Harness(sizes: sizes));

    tester.state<_HarnessState>(find.byType(_Harness)).grow();
    await tester.pump();

    expect(sizes, [const Size(100, 40), const Size(100, 90)]);
  });

  testWidgets('does not repeat an unchanged size', (tester) async {
    final sizes = <Size>[];
    await tester.pumpWidget(_Harness(sizes: sizes));

    await tester.pump();
    await tester.pump();
    tester.state<_HarnessState>(find.byType(_Harness)).rebuild();
    await tester.pump();

    expect(sizes, hasLength(1));
  });
}
