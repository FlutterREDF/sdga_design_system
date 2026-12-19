import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:sdga_design_system/src/src.dart';

/// Counts down the wait before a verification code can be sent again, for an
/// [SDGAOtpResend].
///
/// The countdown starts when the controller is created (unless `start` is
/// false). [restart] starts it again, for example after the app sent a new
/// code some other way, and [stop] ends it at once, making the resend
/// action available.
///
/// The time left follows the wall clock, so a countdown keeps its pace while
/// the app is in the background.
///
/// Dispose of the controller when it is no longer needed.
///
/// ```dart
/// late final _resend = SDGAOtpResendController(
///   duration: const Duration(seconds: 60),
/// );
///
/// // The server asked the user to wait longer:
/// _resend.restart(const Duration(minutes: 2));
/// ```
class SDGAOtpResendController extends ChangeNotifier {
  /// Creates a controller that counts down [duration] (whole seconds; a
  /// fraction is rounded up), starting now unless [start] is false.
  SDGAOtpResendController({
    this.duration = const Duration(seconds: 60),
    bool start = true,
  }) : assert(!duration.isNegative, 'duration cannot be negative.') {
    if (start) _start(duration);
  }

  /// How long the user waits before the code can be sent again, used by
  /// [restart] when it's given no duration.
  final Duration duration;

  Timer? _timer;
  DateTime _startedAt = DateTime.now();
  int _totalSeconds = 0;
  int _ticks = 0;
  int _remainingSeconds = 0;

  /// The time left before the code can be sent again, in whole seconds;
  /// [Duration.zero] once it can.
  Duration get remaining => Duration(seconds: _remainingSeconds);

  /// Whether the countdown has ended, so the code can be sent again.
  bool get canResend => _remainingSeconds == 0;

  /// Starts the countdown again from [duration], or from the controller's
  /// [SDGAOtpResendController.duration] when it's null, for example after
  /// a new code was sent or when the server sets the wait.
  void restart([Duration? duration]) {
    assert(
      duration == null || !duration.isNegative,
      'duration cannot be negative.',
    );
    _start(duration ?? this.duration);
    notifyListeners();
  }

  /// Ends the countdown now, so the code can be sent again.
  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_remainingSeconds == 0) return;
    _remainingSeconds = 0;
    notifyListeners();
  }

  void _start(Duration duration) {
    _timer?.cancel();
    _timer = null;
    _startedAt = DateTime.now();
    _ticks = 0;
    _totalSeconds = (duration.inMicroseconds / Duration.microsecondsPerSecond)
        .ceil();
    _remainingSeconds = _totalSeconds;
    if (_totalSeconds > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    }
  }

  void _tick(Timer timer) {
    _ticks++;
    // The timer counts the seconds while the app runs; the wall clock also
    // counts those spent in the background, when timers don't fire.
    final int elapsed = math.max(
      _ticks,
      DateTime.now().difference(_startedAt).inSeconds,
    );
    final int remaining = math.max(0, _totalSeconds - elapsed);
    if (remaining == 0) {
      timer.cancel();
      _timer = null;
    }
    if (remaining != _remainingSeconds) {
      _remainingSeconds = remaining;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}

/// The "resend code" action under an [SDGAOtpInput] or [SDGAOtpFormField]:
/// "Resend code in 0:45" while the user has to wait, then a "Resend code"
/// [SDGALink].
///
/// Tapping the link calls [onResend]. When it returns (or completes with)
/// true, the countdown starts again; when it returns false (the code wasn't
/// sent), the link stays, so the user can try again. While a returned
/// future is pending the link is disabled, so the code isn't requested
/// twice.
///
/// The countdown starts when the widget is first built, for [duration]
/// (60 seconds by default). Pass a [controller] instead to restart it from
/// outside, for example when the user goes back and asks for a code again.
///
/// When the countdown ends, screen readers announce
/// [SDGALocalizations.otpResendAvailableAnnouncement] ("You can resend the
/// code now"), politely. The time left isn't announced every second; it is
/// read when the user moves to the text.
///
/// The texts come from [SDGALocalizations] (English or Arabic, following the
/// locale) unless [resendLabel] or [countdownLabel] are given. The time is
/// `m:ss` with Western digits.
///
/// ```dart
/// SDGAOtpResend(
///   onResend: () async {
///     final bool sent = await cubit.sendCode();
///     if (context.mounted) {
///       showSDGANotificationToast(/* "A new code was sent" or the error */);
///     }
///     return sent;
///   },
/// )
/// ```
class SDGAOtpResend extends StatefulWidget {
  /// Creates the resend action of a verification code.
  ///
  /// Pass either a [controller] or a [duration], not both.
  const SDGAOtpResend({
    super.key,
    required this.onResend,
    this.controller,
    this.duration,
    this.resendLabel,
    this.countdownLabel,
    this.textAlign = TextAlign.start,
  }) : assert(
         controller == null || duration == null,
         'Pass the duration to the controller instead.',
       ),
       assert(textAlign != TextAlign.justify, 'textAlign cannot be justify.');

  /// Called when the user taps the resend link. Return true once a new code
  /// was sent, so the countdown starts again, or false to keep the link
  /// (for example when the request failed and the app said so).
  ///
  /// Return false rather than throwing: an error thrown here is reported as
  /// an uncaught error and leaves the link available.
  ///
  /// When null, the link is disabled.
  final FutureOr<bool> Function()? onResend;

  /// Controls the countdown. When null, the widget keeps its own, started
  /// when it's first built.
  final SDGAOtpResendController? controller;

  /// How long the user waits before the code can be sent again, when there
  /// is no [controller]. Defaults to 60 seconds.
  ///
  /// Read when the countdown starts: a change takes effect at the next
  /// resend. To change a running countdown, use a [controller].
  final Duration? duration;

  /// The label of the link. Defaults to [SDGALocalizations.otpResendLabel]
  /// ("Resend code").
  final String? resendLabel;

  /// The text shown while the user waits, given the time left as `m:ss`
  /// (for example "0:45"). Defaults to
  /// [SDGALocalizations.otpResendCountdown] ("Resend code in 0:45").
  final String Function(String time)? countdownLabel;

  /// Where the text and the link sit in the available width.
  ///
  /// Defaults to [TextAlign.start], like [SDGAOtpInput.textAlign]; use
  /// [TextAlign.center] under a centered code input. [TextAlign.justify]
  /// isn't supported.
  final TextAlign textAlign;

  /// Formats [remaining] as `m:ss` with Western digits, like the countdown
  /// text: `0:45`, `1:05`, `12:00`.
  static String formatTime(Duration remaining) {
    final int seconds = math.max(0, remaining.inSeconds);
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  State<SDGAOtpResend> createState() => _SDGAOtpResendState();
}

class _SDGAOtpResendState extends State<SDGAOtpResend> {
  SDGAOtpResendController? _internalController;
  SDGAOtpResendController get _controller =>
      widget.controller ??
      (_internalController ??= SDGAOtpResendController(
        duration: widget.duration ?? const Duration(seconds: 60),
      ));

  final GlobalKey _linkKey = GlobalKey();
  bool _sending = false;
  bool _wasCounting = false;
  // Set when the countdown ended on a platform without announcements: the
  // link is then a polite live region, which TalkBack reads when it appears.
  bool _liveRegion = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleChange);
    _wasCounting = !_controller.canResend;
  }

  @override
  void didUpdateWidget(SDGAOtpResend oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _handleChange,
      );
      if (widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      }
      _controller.addListener(_handleChange);
      _wasCounting = !_controller.canResend;
      _liveRegion = false;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleChange);
    _internalController?.dispose();
    super.dispose();
  }

  void _handleChange() {
    final bool counting = !_controller.canResend;
    if (_wasCounting && !counting) _announceAvailable();
    if (counting) _liveRegion = false;
    _wasCounting = counting;
    setState(() {});
  }

  void _announceAvailable() {
    final String message = SDGALocalizations.of(context)
        .otpResendAvailableAnnouncement;
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ).catchError((Object exception, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: exception,
            stack: stack,
            library: 'sdga_design_system',
            context: ErrorDescription('while announcing the resend link'),
          ),
        );
      });
    } else {
      _liveRegion = true;
    }
  }

  Future<void> _resend() async {
    final FutureOr<bool> Function()? onResend = widget.onResend;
    if (onResend == null || _sending) return;
    final FutureOr<bool> result = onResend();
    final bool sent;
    if (result is Future<bool>) {
      setState(() => _sending = true);
      try {
        sent = await result;
      } finally {
        if (mounted) setState(() => _sending = false);
      }
    } else {
      sent = result;
    }
    if (sent && mounted) _controller.restart();
  }

  @override
  Widget build(BuildContext context) {
    final SDGALocalizations l10n = SDGALocalizations.of(context);
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final AlignmentGeometry alignment = switch (widget.textAlign) {
      TextAlign.left => Alignment.centerLeft,
      TextAlign.right => Alignment.centerRight,
      TextAlign.center => Alignment.center,
      TextAlign.end => AlignmentDirectional.centerEnd,
      TextAlign.start || TextAlign.justify => AlignmentDirectional.centerStart,
    };

    final Widget child;
    if (!_controller.canResend) {
      final String time = SDGAOtpResend.formatTime(_controller.remaining);
      child = Text(
        widget.countdownLabel?.call(time) ?? l10n.otpResendCountdown(time),
        textAlign: widget.textAlign,
        style: SDGATextStyles.textSmallRegular.copyWith(
          color: colors.texts.secondaryParagraph,
        ),
      );
    } else {
      Widget link = SDGALink(
        key: _linkKey,
        size: SDGALinkSize.small,
        onPressed: widget.onResend == null || _sending ? null : _resend,
        child: Text(widget.resendLabel ?? l10n.otpResendLabel),
      );
      if (_liveRegion) {
        link = Semantics(container: true, liveRegion: true, child: link);
      }
      child = link;
    }
    return Align(alignment: alignment, child: child);
  }
}
