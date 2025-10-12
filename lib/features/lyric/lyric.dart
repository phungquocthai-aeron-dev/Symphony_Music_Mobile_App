import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/core/constants.dart';
import '../../providers/music_player_provider.dart';
import '../../models/song.dart';
import 'package:flutter/services.dart' show rootBundle;

class LyricScreen extends StatefulWidget {
  const LyricScreen({super.key});

  @override
  State<LyricScreen> createState() => _LyricScreenState();
}

class _LyricScreenState extends State<LyricScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  List<_LyricLine> _lyrics = [];
  int _currentLineIndex = 0;
  final ScrollController _scrollController = ScrollController();
  Song? _currentSong;
  Duration _lastPosition = Duration.zero;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    // Lắng nghe thay đổi từ provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MusicPlayerProvider>();
      _loadLyrics(provider.currentSong);

      // Lắng nghe thay đổi position
      provider.addListener(_onProviderChanged);
    });
  }

  void _onProviderChanged() {
    if (!mounted) return;

    final provider = context.read<MusicPlayerProvider>();

    // Kiểm tra nếu bài hát thay đổi
    if (provider.currentSong != _currentSong) {
      _currentSong = provider.currentSong;
      _loadLyrics(_currentSong);
    }

    // Cập nhật vị trí lời bài hát (throttle để tránh cập nhật quá nhiều)
    if ((provider.currentPosition - _lastPosition).inMilliseconds.abs() > 700) {
      _lastPosition = provider.currentPosition;
      _updateCurrentLine(provider.currentPosition);
    }
  }

  Future<void> _loadLyrics(Song? song) async {
    if (song == null || song.lrc.isEmpty) {
      if (mounted) {
        setState(() {
          _lyrics = [];
          _currentLineIndex = 0;
        });
      }
      return;
    }

    try {
      // 🟢 1️⃣ Đọc file .lrc
      String rawLrc = await rootBundle.loadString(song.lrc);
      if (rawLrc.trim().isEmpty) {
        // File trống
        if (mounted) {
          setState(() {
            _lyrics = [
              _LyricLine(
                time: Duration.zero,
                text: 'Bài hát không hỗ trợ tính năng này',
              ),
            ];
          });
        }
        return;
      }

      // 🟢 2️⃣ Tách dòng và phân tích timestamp
      final lines = rawLrc.split('\n');
      final newLyrics = lines
          .map((line) {
            final regExp = RegExp(r'\[(\d{2}):(\d{2}\.\d{2})\](.*)');
            final match = regExp.firstMatch(line);
            if (match != null) {
              final minute = int.parse(match.group(1)!);
              final second = double.parse(match.group(2)!);
              final text = match.group(3)!.trim();
              return _LyricLine(
                time: Duration(
                  milliseconds: (minute * 60 * 1000 + (second * 1000)).toInt(),
                ),
                text: text.isNotEmpty ? text : '♪',
              );
            } else {
              final clean = line.trim();
              return clean.isNotEmpty
                  ? _LyricLine(time: Duration.zero, text: clean)
                  : null;
            }
          })
          .whereType<_LyricLine>()
          .toList();

      // 🟢 3️⃣ Nếu không có dòng hợp lệ → báo "không hỗ trợ"
      if (newLyrics.isEmpty) {
        if (mounted) {
          setState(() {
            _lyrics = [
              _LyricLine(
                time: Duration.zero,
                text: 'Bài hát không hỗ trợ tính năng này',
              ),
            ];
          });
        }
        return;
      }

      // 🟢 4️⃣ Nếu hợp lệ → hiển thị bình thường
      if (mounted) {
        setState(() {
          _lyrics = newLyrics;
          _currentLineIndex = 0;
        });

        // Cuộn lên đầu
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(0.0);
          }
        });
      }
    } catch (e) {
      print('Error loading lyrics: $e');
      if (mounted) {
        setState(() {
          _lyrics = [
            _LyricLine(
              time: Duration.zero,
              text: 'Bài hát không hỗ trợ tính năng này',
            ),
          ];
        });
      }
    }
  }

  void _updateCurrentLine(Duration currentPosition) {
    if (_lyrics.isEmpty || !mounted) return;

    int newIndex = _currentLineIndex;

    // Tìm dòng hiện tại
    for (int i = 0; i < _lyrics.length; i++) {
      if (i < _lyrics.length - 1) {
        if (currentPosition >= _lyrics[i].time &&
            currentPosition < _lyrics[i + 1].time) {
          newIndex = i;
          break;
        }
      } else {
        // Dòng cuối cùng
        if (currentPosition >= _lyrics[i].time) {
          newIndex = i;
        }
      }
    }

    // Chỉ setState khi thực sự thay đổi
    if (newIndex != _currentLineIndex) {
      setState(() {
        _currentLineIndex = newIndex;
      });

      // Tự động cuộn
      if (_scrollController.hasClients) {
        // Tính toán vị trí cuộn để dòng hiện tại ở giữa màn hình
        // final screenHeight = MediaQuery.of(context).size.height;
        final targetScroll = (newIndex * 40.0) - 10;

        _scrollController.animateTo(
          targetScroll.clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  void dispose() {
    final provider = context.read<MusicPlayerProvider>();
    provider.removeListener(_onProviderChanged);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Chỉ lắng nghe currentSong để cập nhật UI, KHÔNG lắng nghe position
    return Consumer<MusicPlayerProvider>(
      builder: (context, provider, _) {
        final song = provider.currentSong;

        if (provider.isPlaying) {
          _controller.repeat(); // đang phát → xoay
        } else {
          _controller.stop(); // tạm dừng → ngừng xoay
        }

        return Scaffold(
          backgroundColor: AppColors.blackColor,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.blackColor,
                  AppColors.darkGreyColor,
                  AppColors.blackColor, // ✅ được phép
                  // ✅ được phép
                ],
                stops: const [0.3, 0.5, 0.8],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                left: 30.0,
                top: 20.0,
                right: 30.0,
                bottom: 60.0,
              ),
              child: Column(
                children: [
                  // --- ẢNH ĐĨA THAN + ẢNH BÀI HÁT + THANH ĐỌC ---
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      RotationTransition(
                        turns: _controller,
                        child: Image.asset(
                          'assets/other_images/vinyl_record.png',
                          width: 320,
                        ),
                      ),
                      Positioned(
                        child: RotationTransition(
                          turns: _controller,
                          child: ClipOval(
                            child: Image.asset(
                              song?.songImg ??
                                  'assets/song_images/thangdien.jpg',
                              width: 230,
                              height: 230,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 10,
                        child: Transform.rotate(
                          angle: math.pi / 20,
                          child: Image.asset(
                            'assets/other_images/tonearm.png',
                            width: 45,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // --- TÊN BÀI HÁT ---
                  Text(
                    song?.songName ?? "Đang phát...",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- LỜI BÀI HÁT ---
                  Expanded(
                    child: _lyrics.isEmpty
                        ? const Center(
                            child: Text(
                              'Không có lời bài hát',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: _lyrics.length,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final isActive = index == _currentLineIndex;
                              return SizedBox(
                                height: 40, // 👈 cố định mỗi dòng cao 40px
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8.0,
                                  ),
                                  child: AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 500),
                                    style: TextStyle(
                                      color: isActive
                                          ? AppColors.primaryColor
                                          : AppColors.textPrimary.withOpacity(
                                              0.6,
                                            ),
                                      fontSize: isActive ? 20 : 16,
                                      fontWeight: isActive
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                    child: Text(
                                      _lyrics[index].text,
                                      textAlign: TextAlign.center,
                                      maxLines:
                                          1, // 👈 tránh text cao hơn 1 dòng
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LyricLine {
  final Duration time;
  final String text;
  _LyricLine({required this.time, required this.text});
}

// class LyricScreen extends StatefulWidget {
//   const LyricScreen({super.key});

//   @override
//   State<LyricScreen> createState() => _LyricScreenState();
// }

// class _LyricScreenState extends State<LyricScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   List<_LyricLine> _lyrics = [];
//   int _currentLineIndex = 0;
//   final ScrollController _scrollController = ScrollController();
//   Song? _currentSong;
//   Duration _lastPosition = Duration.zero;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 20),
//     );

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final provider = context.read<MusicPlayerProvider>();
//       _loadLyrics(provider.currentSong);
//       provider.addListener(_onProviderChanged);
//     });
//   }

//   void _onProviderChanged() {
//     if (!mounted) return;
//     final provider = context.read<MusicPlayerProvider>();

//     if (provider.currentSong != _currentSong) {
//       _currentSong = provider.currentSong;
//       _loadLyrics(_currentSong);
//     }

//     if ((provider.currentPosition - _lastPosition).inMilliseconds.abs() > 700) {
//       _lastPosition = provider.currentPosition;
//       _updateCurrentLine(provider.currentPosition);
//     }
//   }

//   Future<void> _loadLyrics(Song? song) async {
//     if (song == null || song.lrc.isEmpty) {
//       if (mounted) {
//         setState(() {
//           _lyrics = [];
//           _currentLineIndex = 0;
//         });
//       }
//       return;
//     }

//     try {
//       String rawLrc = await rootBundle.loadString(song.lrc);
//       final lines = rawLrc.split('\n');
//       final newLyrics = lines.map((line) {
//         final regExp = RegExp(r'\[(\d{2}):(\d{2}\.\d{2})\](.*)');
//         final match = regExp.firstMatch(line);
//         if (match != null) {
//           final minute = int.parse(match.group(1)!);
//           final second = double.parse(match.group(2)!);
//           final text = match.group(3)!.trim();
//           return _LyricLine(
//             time: Duration(milliseconds: (minute * 60 * 1000 + (second * 1000)).toInt()),
//             text: text.isNotEmpty ? text : '♪',
//           );
//         } else {
//           final clean = line.trim();
//           return clean.isNotEmpty ? _LyricLine(time: Duration.zero, text: clean) : null;
//         }
//       }).whereType<_LyricLine>().toList();

//       if (mounted) {
//         setState(() {
//           _lyrics = newLyrics.isNotEmpty
//               ? newLyrics
//               : [_LyricLine(time: Duration.zero, text: 'Bài hát không hỗ trợ tính năng này')];
//           _currentLineIndex = 0;
//         });

//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           if (_scrollController.hasClients) _scrollController.jumpTo(0.0);
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _lyrics = [_LyricLine(time: Duration.zero, text: 'Bài hát không hỗ trợ tính năng này')];
//         });
//       }
//     }
//   }

//   void _updateCurrentLine(Duration currentPosition) {
//     if (_lyrics.isEmpty || !mounted) return;

//     int newIndex = _currentLineIndex;
//     for (int i = 0; i < _lyrics.length; i++) {
//       if (i < _lyrics.length - 1) {
//         if (currentPosition >= _lyrics[i].time && currentPosition < _lyrics[i + 1].time) {
//           newIndex = i;
//           break;
//         }
//       } else if (currentPosition >= _lyrics[i].time) {
//         newIndex = i;
//       }
//     }

//     if (newIndex != _currentLineIndex) {
//       setState(() {
//         _currentLineIndex = newIndex;
//       });

//       if (_scrollController.hasClients) {
//         final targetScroll = (newIndex * 40.0) - 10;
//         _scrollController.animateTo(
//           targetScroll.clamp(0.0, _scrollController.position.maxScrollExtent),
//           duration: const Duration(milliseconds: 400),
//           curve: Curves.easeOut,
//         );
//       }
//     }
//   }

//   @override
//   void dispose() {
//     context.read<MusicPlayerProvider>().removeListener(_onProviderChanged);
//     _controller.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.blackColor,
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               AppColors.blackColor,
//               AppColors.darkGreyColor,
//               AppColors.blackColor,
//             ],
//             stops: const [0.3, 0.5, 0.8],
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.only(left: 30, top: 20, right: 30, bottom: 60),
//           child: Column(
//             children: [
//               VinylStackAction(controller: _controller),
//               const SizedBox(height: 20),
//               Expanded(
//                 child: LyricsListAction(
//                   lyrics: _lyrics,
//                   scrollController: _scrollController,
//                   currentLineIndex: _currentLineIndex,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class VinylStackAction extends StatelessWidget {
//   final AnimationController controller;
//   const VinylStackAction({super.key, required this.controller});

//   @override
//   Widget build(BuildContext context) {
//     return Selector<MusicPlayerProvider, bool>(
//       selector: (_, provider) => provider.isPlaying,
//       builder: (context, isPlaying, _) {
//         final song = context.read<MusicPlayerProvider>().currentSong;
//         if (isPlaying) {
//           controller.repeat();
//         } else {
//           controller.stop();
//         }

//         return Stack(
//           alignment: Alignment.center,
//           children: [
//             RotationTransition(
//               turns: controller,
//               child: Image.asset('assets/other_images/vinyl_record.png', width: 320),
//             ),
//             Positioned(
//               child: RotationTransition(
//                 turns: controller,
//                 child: ClipOval(
//                   child: Image.asset(
//                     song?.songImg ?? 'assets/song_images/thangdien.jpg',
//                     width: 230,
//                     height: 230,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 0,
//               right: 10,
//               child: Transform.rotate(
//                 angle: math.pi / 20,
//                 child: Image.asset('assets/other_images/tonearm.png', width: 45),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class LyricsListAction extends StatelessWidget {
//   final List<_LyricLine> lyrics;
//   final ScrollController scrollController;
//   final int currentLineIndex;

//   const LyricsListAction({
//     super.key,
//     required this.lyrics,
//     required this.scrollController,
//     required this.currentLineIndex,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (lyrics.isEmpty) {
//       return const Center(
//         child: Text(
//           'Không có lời bài hát',
//           style: TextStyle(color: Colors.white54, fontSize: 16),
//         ),
//       );
//     }

//     return ListView.builder(
//       controller: scrollController,
//       itemCount: lyrics.length,
//       physics: const BouncingScrollPhysics(),
//       itemBuilder: (context, index) {
//         final isActive = index == currentLineIndex;
//         return SizedBox(
//           height: 40,
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 8.0),
//             child: AnimatedDefaultTextStyle(
//               duration: const Duration(milliseconds: 500),
//               style: TextStyle(
//                 color: isActive ? AppColors.primaryColor : AppColors.textPrimary.withOpacity(0.6),
//                 fontSize: isActive ? 20 : 16,
//                 fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
//               ),
//               child: Text(
//                 lyrics[index].text,
//                 textAlign: TextAlign.center,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _LyricLine {
//   final Duration time;
//   final String text;
//   _LyricLine({required this.time, required this.text});
// }
