import 'package:flutter/material.dart';
import 'package:mivo/website/games/tic_tac_toe/model/game_enums.dart';
import 'package:mivo/website/games/tic_tac_toe/provider/tic_tac_toe_provider.dart';
import 'package:mivo/website/games/tic_tac_toe/widgets/board_cell.dart';
import 'package:provider/provider.dart';

/// The 3x3 grid. Always square, at most [maxSize] wide.
class GameBoard extends StatelessWidget {
  const GameBoard({super.key, required this.maxSize});

  final double maxSize;

  @override
  Widget build(BuildContext context) {
    final game = context.watch<TicTacToeProvider>();
    final roundOver = game.status != GameStatus.playing;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxSize, maxHeight: maxSize),
      child: AspectRatio(
        aspectRatio: 1,
        child: GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemCount: 9,
          itemBuilder: (context, index) {
            final isWinning = game.winningLine?.contains(index) ?? false;
            return BoardCell(
              value: game.board[index],
              isWinning: isWinning,
              dimmed: roundOver && game.winningLine != null && !isWinning,
              position: 'Row ${index ~/ 3 + 1}, column ${index % 3 + 1}',
              onTap: game.isBoardLocked || game.board[index] != null
                  ? null
                  : () => context.read<TicTacToeProvider>().playCell(index),
            );
          },
        ),
      ),
    );
  }
}
