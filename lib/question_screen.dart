import 'package:flutter/material.dart';
import 'package:animations/animations.dart';
import 'dart:math' as math;
import 'view_model.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  void Function()? _openGameOver;
  late final QuizViewModel viewModel = QuizViewModel(
    onGameOver: _handleGameOver,
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final progress = viewModel.totalQuestions > 0
            ? viewModel.answeredQuestionCount / viewModel.totalQuestions
            : 0.0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tech Stack Quiz'),
            actions: [
              TextButton.icon(
                onPressed:
                    viewModel.hasNextQuestion && viewModel.didAnswerQuestion
                        ? () => viewModel.getNextQuestion()
                        : null,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next'),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(6),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(begin: 0, end: progress),
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                  );
                },
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                QuestionCard(
                  question: viewModel.currentQuestion?.question,
                  score: viewModel.score,
                  totalQuestions: viewModel.totalQuestions,
                  onOpenGameOverReady: (action) => _openGameOver = action,
                ),
                const Spacer(),
                AnswerCards(
                  onTapped: (index) => viewModel.checkAnswer(index),
                  answers: viewModel.currentQuestion?.possibleAnswers ?? [],
                  correctAnswer: viewModel.didAnswerQuestion
                      ? viewModel.currentQuestion?.correctAnswer
                      : null,
                  selectedAnswer: viewModel.selectedAnswerIndex,
                ),
                const SizedBox(height: 8),
                StatusBar(viewModel: viewModel),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleGameOver() {
    _openGameOver?.call();
  }
}

class QuestionCard extends StatelessWidget {
  final String? question;
  final int score;
  final int totalQuestions;
  final ValueChanged<void Function()> onOpenGameOverReady;

  const QuestionCard({
    required this.question,
    required this.score,
    required this.totalQuestions,
    required this.onOpenGameOverReady,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PageTransitionSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
        return SharedAxisTransition(
          animation: primaryAnimation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        );
      },
      child: OpenContainer(
        key: ValueKey(question),
        closedElevation: 4,
        closedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        closedColor: Theme.of(context).colorScheme.surfaceContainerLow,
        openColor: Theme.of(context).scaffoldBackgroundColor,
        closedBuilder: (context, action) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            onOpenGameOverReady(action);
          });
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0),
            child: Text(
              question ?? '',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          );
        },
        openBuilder: (context, action) {
          return GameOverScreen(score: score, totalQuestions: totalQuestions);
        },
      ),
    );
  }
}

class AnswerCards extends StatelessWidget {
  final List<String> answers;
  final ValueChanged<int> onTapped;
  final int? correctAnswer;
  final int? selectedAnswer;

  const AnswerCards({
    required this.answers,
    required this.onTapped,
    required this.correctAnswer,
    required this.selectedAnswer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.2,
      children: List.generate(answers.length, (index) {
        final isCorrect = correctAnswer == index;
        final isWrongSelected =
            selectedAnswer == index && correctAnswer != null && !isCorrect;

        var color = colorScheme.primaryContainer;
        if (isCorrect) {
          color = Colors.teal.shade300;
        } else if (isWrongSelected) {
          color = colorScheme.errorContainer;
        }

        return CardFlipEffect(
          delayAmount: index.toDouble() / 2,
          child: ShakeOnWrongEffect(
            key: ValueKey('shake_${answers[index]}'),
            shouldShake: isWrongSelected,
            child: Card.filled(
              key: ValueKey(answers[index]),
              color: color,
              elevation: 2,
              margin: const EdgeInsets.all(6),
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                onTap: () => onTapped(index),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Center(
                    child: Text(
                      answers.length > index ? answers[index] : '',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isWrongSelected
                                ? colorScheme.onErrorContainer
                                : null,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class ShakeOnWrongEffect extends StatefulWidget {
  final bool shouldShake;
  final Widget child;

  const ShakeOnWrongEffect({
    required this.shouldShake,
    required this.child,
    super.key,
  });

  @override
  State<ShakeOnWrongEffect> createState() => _ShakeOnWrongEffectState();
}

class _ShakeOnWrongEffectState extends State<ShakeOnWrongEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _offsetAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: 0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(covariant ShakeOnWrongEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldShake && !oldWidget.shouldShake) {
      _shakeController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offsetAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_offsetAnimation.value, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class CardFlipEffect extends StatefulWidget {
  final double delayAmount;
  final Widget child;

  const CardFlipEffect({
    required this.delayAmount,
    required this.child,
    super.key,
  });

  @override
  State<CardFlipEffect> createState() => _CardFlipEffectState();
}

class _CardFlipEffectState extends State<CardFlipEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late Animation<double> _animationWithDelay;
  Widget? _previousChild;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _setupAnimation();
  }

  void _setupAnimation() {
    _animationWithDelay = TweenSequence<double>([
      if (widget.delayAmount > 0)
        TweenSequenceItem(
          tween: ConstantTween<double>(0.0),
          weight: widget.delayAmount,
        ),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1.0),
    ]).animate(_animationController);
  }

  @override
  void didUpdateWidget(covariant CardFlipEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child.key != widget.child.key) {
      _previousChild = oldWidget.child;
      _animationController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..rotateX(_animationWithDelay.value * math.pi),
          child: _animationController.isAnimating
              ? _animationWithDelay.value < 0.5
                  ? _previousChild
                  : Transform.flip(flipY: true, child: widget.child)
              : widget.child,
        );
      },
    );
  }
}

class AnimatedScoreIcon extends StatelessWidget {
  final bool isActive;
  final Duration _duration = const Duration(milliseconds: 900);
  final Curve _curve = Curves.bounceOut;

  const AnimatedScoreIcon({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.0 : 0.55,
      curve: _curve,
      duration: _duration,
      child: TweenAnimationBuilder<Color?>(
        curve: _curve,
        duration: _duration,
        tween: ColorTween(
          begin: Colors.grey.shade400,
          end: isActive ? Colors.deepOrange : Colors.grey.shade400,
        ),
        builder: (context, value, child) {
          return Icon(Icons.bolt_rounded, size: 36, color: value);
        },
      ),
    );
  }
}

class StatusBar extends StatelessWidget {
  final QuizViewModel viewModel;

  const StatusBar({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Soal ${viewModel.answeredQuestionCount} / ${viewModel.totalQuestions}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  'Skor: ${viewModel.score}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                viewModel.totalQuestions,
                (index) => AnimatedScoreIcon(
                  isActive: index < viewModel.score,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameOverScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;

  const GameOverScreen({
    required this.score,
    required this.totalQuestions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.military_tech_rounded,
              size: 84,
              color: Colors.deepOrange,
            ),
            const SizedBox(height: 16),
            Text(
              'Skor Akhir Anda',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: score),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Text(
                  '$value / $totalQuestions',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                );
              },
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              icon: const Icon(Icons.home_rounded),
              label: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }
}
