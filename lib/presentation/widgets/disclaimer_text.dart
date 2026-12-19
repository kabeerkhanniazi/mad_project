import 'package:material_ui/material_ui.dart';

const disclaimer =
    'For fitness tracking and motivation only. '
    'This app does not provide medical advice.';

class DisclaimerText extends StatelessWidget {
  const DisclaimerText({super.key, this.textAlign});
  final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) => Text(
    disclaimer,
    textAlign: textAlign,
    style: Theme.of(context).textTheme.bodySmall,
  );
}
