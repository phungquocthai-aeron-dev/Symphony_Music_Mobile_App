import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/music_player_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/song.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MusicPlayerProvider>();
      _loadLyrics(provider.currentSong);
      provider.addListener(_onProviderChanged);
    });
  }

  void _onProviderChanged() {
    if (!mounted) return;
    final provider = context.read<MusicPlayerProvider>();

    if (provider.currentSong != _currentSong) {
      _currentSong = provider.currentSong;
      _loadLyrics(_currentSong);
    }

    if ((provider.currentPosition - _lastPosition).inMilliseconds.abs() > 700) {
      _lastPosition = provider.currentPosition;
      _updateCurrentLine(provider.currentPosition);
    }
  }

  Future<void> _loadLyrics(Song? song) async {
    if (song == null) {
      if (mounted) {
        setState(() {
          _lyrics = [];
          _currentLineIndex = 0;
        });
      }
      return;
    }

    String? rawLrc;

    try {
      if (song.lrcFile != null && await song.lrcFile!.exists()) {
        rawLrc = await song.lrcFile!.readAsString();
      } else if (song.lrcFileUrl.isNotEmpty) {
        final response = await http.get(Uri.parse(song.lrcFileUrl));
        if (response.statusCode == 200) {
          rawLrc = utf8.decode(response.bodyBytes);
        } else {
          throw Exception("Không thể tải file LRC: ${response.statusCode}");
        }
      }

      if (rawLrc == null || rawLrc.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _lyrics = [
              _LyricLine(
                time: Duration.zero,
                text: 'Bài hát không hỗ trợ hiển thị lời',
              ),
            ];
            _currentLineIndex = 0;
          });
        }
        return;
      }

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

      if (mounted) {
        setState(() {
          _lyrics = newLyrics.isNotEmpty
              ? newLyrics
              : [
                  _LyricLine(
                    time: Duration.zero,
                    text: 'Bài hát không hỗ trợ tính năng này',
                  ),
                ];
          _currentLineIndex = 0;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) _scrollController.jumpTo(0.0);
        });
      }
    } catch (e) {
      debugPrint('Lỗi đọc LRC: $e');
      if (mounted) {
        setState(() {
          _lyrics = [
            _LyricLine(time: Duration.zero, text: 'Không thể tải lời bài hát'),
          ];
        });
      }
    }
  }

  void _updateCurrentLine(Duration currentPosition) {
    if (_lyrics.isEmpty || !mounted) return;

    int newIndex = _currentLineIndex;
    for (int i = 0; i < _lyrics.length; i++) {
      if (i < _lyrics.length - 1) {
        if (currentPosition >= _lyrics[i].time &&
            currentPosition < _lyrics[i + 1].time) {
          newIndex = i;
          break;
        }
      } else if (currentPosition >= _lyrics[i].time) {
        newIndex = i;
      }
    }

    if (newIndex != _currentLineIndex) {
      setState(() {
        _currentLineIndex = newIndex;
      });

      if (_scrollController.hasClients) {
        final targetScroll = (newIndex * 40.0) - 40;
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
    context.read<MusicPlayerProvider>().removeListener(_onProviderChanged);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: theme.blackColor,
      appBar: AppBar(
        title: const Text("Lời bài hát"),
        backgroundColor: theme.blackColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.blackColor, theme.darkGreyColor, theme.blackColor],
            stops: const [0.3, 0.5, 0.8],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 30,
            top: 5,
            right: 30,
            bottom: 80,
          ),
          child: Column(
            children: [
              VinylStackAction(controller: _controller),
              const SizedBox(height: 10),
              Text(
                _currentSong?.songName ?? '',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
              Expanded(
                child: LyricsListAction(
                  lyrics: _lyrics,
                  scrollController: _scrollController,
                  currentLineIndex: _currentLineIndex,
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}

class VinylStackAction extends StatelessWidget {
  final AnimationController controller;
  const VinylStackAction({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Selector<MusicPlayerProvider, bool>(
      selector: (_, provider) => provider.isPlaying,
      builder: (context, isPlaying, _) {
        final song = context.read<MusicPlayerProvider>().currentSong;
        if (isPlaying) {
          controller.repeat();
        } else {
          controller.stop();
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            RotationTransition(
              turns: controller,
              child: Image.asset(
                'assets/other_images/vinyl_record.png',
                width: 320,
              ),
            ),
            Positioned(
              child: RotationTransition(
                turns: controller,
                child: ClipOval(
                  child:
                      song != null &&
                          "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl"
                              .isNotEmpty
                      ? Image.network(
                          "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl",
                          width: 230,
                          height: 230,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return SizedBox(
                              width: 230,
                              height: 230,
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                            (progress.expectedTotalBytes ?? 1)
                                      : null,
                                  color: theme.primaryColor,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 230,
                              height: 230,
                              color: theme.darkGreyColor,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.music_note,
                                color: theme.textPrimary.withAlpha(150),
                                size: 60,
                              ),
                            );
                          },
                        )
                      : Container(
                          width: 230,
                          height: 230,
                          color: theme.darkGreyColor,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.music_note,
                            color: theme.textPrimary.withAlpha(150),
                            size: 60,
                          ),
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
        );
      },
    );
  }
}

class LyricsListAction extends StatelessWidget {
  final List<_LyricLine> lyrics;
  final ScrollController scrollController;
  final int currentLineIndex;

  const LyricsListAction({
    super.key,
    required this.lyrics,
    required this.scrollController,
    required this.currentLineIndex,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    if (lyrics.isEmpty) {
      return Center(
        child: Text(
          'Không có lời bài hát',
          style: TextStyle(
            color: theme.textPrimary.withAlpha(140),
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      itemCount: lyrics.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final isActive = index == currentLineIndex;
        return SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 500),
              style: TextStyle(
                color: isActive
                    ? theme.primaryColor
                    : theme.textPrimary.withAlpha(180),
                fontSize: isActive ? 20 : 16,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
              child: Text(
                lyrics[index].text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
