import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'model_app_state.dart';
import 'widget_text_pattern_painter.dart';

class TransportCardWidget extends StatefulWidget {
  final String saldoFinal;
  final String cardUID;
  final bool showUID;
  final bool isDarkMode;
  final VoidCallback onTap;

  const TransportCardWidget({
    super.key,
    required this.saldoFinal,
    required this.cardUID,
    required this.showUID,
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  State<TransportCardWidget> createState() => _TransportCardWidgetState();
}

class _TransportCardWidgetState extends State<TransportCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  // Conserva el saldo en pantalla hasta llegar a los 90° al volver al estado inicial
  String _displayedSaldo = "";

  @override
  void initState() {
    super.initState();
    _displayedSaldo = widget.saldoFinal;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    if (widget.saldoFinal.isNotEmpty) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant TransportCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.saldoFinal.isNotEmpty) {
      _displayedSaldo = widget.saldoFinal;
    }

    final bool hadBalance = oldWidget.saldoFinal.isNotEmpty;
    final bool hasBalance = widget.saldoFinal.isNotEmpty;

    if (!hadBalance && hasBalance) {
      _controller.forward();
    } else if (hadBalance && !hasBalance) {
      _controller.reverse().then((_) {
        if (mounted && widget.saldoFinal.isEmpty) {
          setState(() => _displayedSaldo = "");
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final double t = _animation.value;
          final bool isBackVisible = t >= 0.5;

          // Giro limpio en 180° sin efecto espejo al cambiar de cara en el punto medio
          final double angle = isBackVisible
              ? (t - 1.0) * math.pi
              : t * math.pi;

          // Se aleja al 82% en el punto medio del giro (90°) y vuelve al 100%
          final double scale = 1.0 - (0.18 * math.sin(t * math.pi));

          final Matrix4 matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..scaleByDouble(scale, scale, 1.0, 1.0)
            ..rotateY(angle);

          return Transform(
            transform: matrix,
            alignment: Alignment.center,
            child: _buildCardFace(showBalanceFace: isBackVisible),
          );
        },
      ),
    );
  }

  Widget _buildCardFace({required bool showBalanceFace}) {
    return Card(
      elevation: 5,
      clipBehavior: Clip.antiAlias,
      shadowColor: widget.isDarkMode ? Colors.white24 : Colors.black38,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide.none,
      ),
      child: Container(
        color: colorPaleAqua,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Franja superior de la tarjeta
            Container(
              width: double.infinity,
              color: colorJungleGreen,
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
                horizontal: 16.0,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  showBalanceFace
                      ? "SALDO DISPONIBLE"
                      : "Consorcio de Transportes",
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontStyle:
                        showBalanceFace ? FontStyle.normal : FontStyle.italic,
                  ),
                ),
              ),
            ),
            // Cuerpo de la tarjeta con el saldo y el UID
            SizedBox(
              width: double.infinity,
              child: CustomPaint(
                painter: TextPatternPainter(
                  text: cardPattern[patternIndex],
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white24,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 58,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              showBalanceFace ? _displayedSaldo : "",
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: colorJungleGreen,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 20,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.showUID
                                  ? "UID Tarjeta: ${widget.cardUID}"
                                  : "",
                              maxLines: 1,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 14,
                                color: Colors.black54,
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
          ],
        ),
      ),
    );
  }
}
