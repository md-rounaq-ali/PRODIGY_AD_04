import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ════════════════════════════════════════════════════════════════════
//  PRODIGY_AD_04 — TIC TAC TOE GAME
//  Prodigy InfoTech | Android Development Internship
//  Intern: Md Rounaq Ali
// ════════════════════════════════════════════════════════════════════

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe — Prodigy InfoTech',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE91E63),
          secondary: Color(0xFFFF4081),
          surface: Color(0xFF16162A),
        ),
      ),
      home: const TicTacToeScreen(),
    );
  }
}

// ── Screen ────────────────────────────────────────────────────────────
class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  // ── State ──────────────────────────────────────────────────────────
  List<String> _board = List.filled(9, '');
  bool _isXTurn = true;
  String _winner = '';
  
  // Scores
  int _scoreX = 0;
  int _scoreO = 0;
  int _draws = 0;

  // ── Logic ──────────────────────────────────────────────────────────
  void _handleTap(int index) {
    if (_board[index].isNotEmpty || _winner.isNotEmpty) return;

    HapticFeedback.lightImpact();
    setState(() {
      _board[index] = _isXTurn ? 'X' : 'O';
      _isXTurn = !_isXTurn;
      _checkWinner();
    });
  }

  void _checkWinner() {
    const lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Cols
      [0, 4, 8], [2, 4, 6],            // Diags
    ];

    for (var line in lines) {
      String a = _board[line[0]];
      String b = _board[line[1]];
      String c = _board[line[2]];
      
      if (a.isNotEmpty && a == b && a == c) {
        setState(() {
          _winner = a;
          if (_winner == 'X') _scoreX++;
          if (_winner == 'O') _scoreO++;
        });
        _showGameOverDialog('Player $_winner Wins!');
        HapticFeedback.heavyImpact();
        return;
      }
    }

    if (!_board.contains('')) {
      setState(() {
        _winner = 'Draw';
        _draws++;
      });
      _showGameOverDialog("It's a Draw!");
      HapticFeedback.mediumImpact();
    }
  }

  void _resetGame() {
    HapticFeedback.selectionClick();
    setState(() {
      _board = List.filled(9, '');
      _isXTurn = true;
      _winner = '';
    });
  }

  void _resetScores() {
    HapticFeedback.heavyImpact();
    setState(() {
      _scoreX = 0;
      _scoreO = 0;
      _draws = 0;
      _resetGame();
    });
  }

  // ── UI Helpers ─────────────────────────────────────────────────────
  void _showGameOverDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E1E35), Color(0xFF16162A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF2A2A4A)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _winner == 'Draw' ? '🤝' : '🎉',
                  style: const TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _resetGame();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: const Color(0xFFE91E63).withOpacity(0.5),
                    ),
                    child: Text(
                      'Play Again',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Build ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0D1A), Color(0xFF12122B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildScoreBoard(),
              const Spacer(),
              _buildTurnIndicator(),
              const SizedBox(height: 24),
              _buildGrid(),
              const Spacer(),
              _buildControls(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFE91E63), Color(0xFFFF4081)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'PRODIGY INFOTECH',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE91E63).withOpacity(0.5)),
            ),
            child: Text(
              'Task 04',
              style: GoogleFonts.poppins(
                color: const Color(0xFFFF4081),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF16162A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF2A2A4A)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ScoreItem(label: 'Player X', score: _scoreX, color: const Color(0xFF00E5FF)),
            Container(width: 1, height: 40, color: const Color(0xFF2A2A4A)),
            _ScoreItem(label: 'Draws', score: _draws, color: const Color(0xFFB0B0CC)),
            Container(width: 1, height: 40, color: const Color(0xFF2A2A4A)),
            _ScoreItem(label: 'Player O', score: _scoreO, color: const Color(0xFFFF4081)),
          ],
        ),
      ),
    );
  }

  Widget _buildTurnIndicator() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(_isXTurn),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: _isXTurn
              ? const Color(0xFF00E5FF).withOpacity(0.1)
              : const Color(0xFFFF4081).withOpacity(0.1),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: _isXTurn
                ? const Color(0xFF00E5FF).withOpacity(0.3)
                : const Color(0xFFFF4081).withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Player ",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              _isXTurn ? "X" : "O",
              style: GoogleFonts.poppins(
                color: _isXTurn ? const Color(0xFF00E5FF) : const Color(0xFFFF4081),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              "'s Turn",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return Container(
      width: 320,
      height: 320,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E35),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: 9,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => _handleTap(index),
              child: Container(
                color: const Color(0xFF16162A),
                child: Center(
                  child: AnimatedScale(
                    scale: _board[index].isEmpty ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: Text(
                      _board[index],
                      style: GoogleFonts.poppins(
                        color: _board[index] == 'X'
                            ? const Color(0xFF00E5FF)
                            : const Color(0xFFFF4081),
                        fontSize: 64,
                        fontWeight: FontWeight.w800,
                        shadows: [
                          if (_board[index].isNotEmpty)
                            Shadow(
                              color: (_board[index] == 'X'
                                      ? const Color(0xFF00E5FF)
                                      : const Color(0xFFFF4081))
                                  .withOpacity(0.5),
                              blurRadius: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton.icon(
            onPressed: _resetScores,
            icon: const Icon(Icons.restart_alt_rounded, color: Color(0xFF6060A0)),
            label: Text(
              'Reset Scores',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6060A0),
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: Text(
              'New Game',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
              shadowColor: const Color(0xFFE91E63).withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreItem extends StatelessWidget {
  final String label;
  final int score;
  final Color color;

  const _ScoreItem({
    required this.label,
    required this.score,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          score.toString(),
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
