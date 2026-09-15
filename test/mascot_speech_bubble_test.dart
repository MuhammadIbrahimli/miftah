import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/shared/widgets/mascot_speech_bubble.dart';

void main() {
  testWidgets('MascotSpeechBubble показывает позу thinking и реплику', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MascotSpeechBubble(
            pose: MascotPose.thinking,
            text: MascotLines.tryAgain,
          ),
        ),
      ),
    );

    expect(find.byType(MascotSpeechBubble), findsOneWidget);
    expect(find.byKey(const ValueKey('mascot_thinking')), findsOneWidget);
    expect(find.text(MascotLines.tryAgain), findsOneWidget);
  });

  test('MascotAssets.forPose покрывает три PNG', () {
    expect(MascotAssets.forPose(MascotPose.happy), MascotAssets.happy);
    expect(MascotAssets.forPose(MascotPose.thinking), MascotAssets.thinking);
    expect(MascotAssets.forPose(MascotPose.celebrate), MascotAssets.celebrate);
    expect(MascotAssets.thinking, contains('mascot_thinking.png'));
  });
}
