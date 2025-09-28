import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;
import 'dart:typed_data';
import 'dart:io';


/// 뷰 모드 정의
enum ViewMode {
  normal,
  common,
  two,
  three,
  four,
  five,
  six,
  seven,
  eight,
  nine
}

const String blynkToken = 'Yl3Fo0EeOEMTfFXTRRGgWR0gG20nNVOs';
// 오른쪽 Yl3Fo0EeOEMTfFXTRRGgWR0gG20nNVOs
// 왼쪽 KIMNz0mxgDXrIS24oBjjlZutRJ5SUF_n
// 중간간 _cfsQybk2THVyNUjDLlCrhaQ-_NSVVVM
// test   1L9mXg9GE7Ytu6eHi8sWZSdezFNOrBEe

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blynk-Controlled UI',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SerialPortScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 콘텐츠 아이템 모델
class ContentItem {
  final String imagePath;
  final String text;
  final int countdown;

  // 기존 static 값
  final List<String>? circleTexts;
  final List<bool>? blinkFlags;
  final List<Color>? circleColors;

  // 분기용 빌더(있으면 이걸 우선 사용)
  final List<String> Function()? circleTextsBuilder;
  final List<bool> Function()? blinkFlagsBuilder;
  final List<Color> Function()? circleColorsBuilder;

  ContentItem({
    required this.imagePath,
    required this.text,
    required this.countdown,
    this.circleTexts,
    this.blinkFlags,
    this.circleColors,
    this.circleTextsBuilder,
    this.blinkFlagsBuilder,
    this.circleColorsBuilder,
  });
}

const List<Color> _leftPreset = [
  Colors.yellow, // 좌상
  Colors.red, // 우상
  Colors.white, // 좌하
  Colors.blue, // 우하
];

const List<Color> _middlePreset = [
  Colors.white, // 좌하
  Colors.yellow, // 우하
  Colors.blue, // 좌상
  Colors.green, // 우상
];

const List<Color> _rightPreset = [
  Colors.white, // 좌상
  Colors.blue, // 우상
  Colors.red, // 좌하
  Colors.green, // 우하
];

const List<String> lefttext = ['', '', '', ''];
const List<String> middletext = ['', '', '', ''];
const List<String> righttext = ['', '', '', ''];
const List<bool> right = [false, false, false, true];
const List<bool> middle = [false, false, false, true];
const List<bool> left = [false, true, false, false];

class PendingCommand {
  final String pin;
  final String cmd;
  PendingCommand(this.pin, this.cmd);
}

class SerialPortScreen extends StatefulWidget {
  const SerialPortScreen();

  @override
  _SerialPortScreenState createState() => _SerialPortScreenState();
}

class _SerialPortScreenState extends State<SerialPortScreen>
    with TickerProviderStateMixin {


  final Map<String, String> _lowerMap = {
    'a': '깜빡이는 버튼을\n 누르고 계세요!',
    'b': '시작 위치로\n돌아가세요',
    'fail': '실패!',
    'timeron': '게임 스타트!',
    'gameover': '게임 종료!\n소지품 확인하세요.\n빨간버튼 누른 상태로 문열기',
    'victory': '미션 성공\n 재시작 가능!',
  };

  List<ContentItem> get _contentItems => [
        ContentItem(
          imagePath: 'assets/images/1.png',
          text: '신발을 벗었으면\n 다음 버튼을\n 누르세요',
          circleTexts: ['', '다음', '', ''],
          blinkFlags: [false, true, false, false],
          circleColors: _rightPreset,
          countdown: 0,
        ),
        ContentItem(
          imagePath: 'assets/images/2.png',
          text: '반드시 설명을\n 읽으세요',
          circleTexts: ['', '', '', ''],
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 7,//8,
        ),
        ContentItem(
          imagePath: 'assets/images/3.png',
          text: '반드시 설명을\n 읽으세요',
          circleTexts: ['', '', '', ''],
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 10,//10,
        ),

        ContentItem(
          imagePath: 'assets/images/4.png',
          text: '반드시 설명을\n 읽으세요',
          circleTexts: ['', '', '', ''],
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 7,//7,
        ),
        ContentItem(
          imagePath: 'assets/images/5.png',
          text: '반드시 설명을\n 읽으세요',
          circleTexts: ['', '', '', ''],
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 7,//7,
        ),
        ContentItem(
          imagePath: 'assets/images/6.png',
          text: '반드시 설명을\n 읽으세요',
          circleTexts: ['', '', '', ''],
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 5,//7,
        ),
        ContentItem(
          imagePath: 'assets/images/7.png',
          text: '반드시 설명을\n 읽으세요',
          circleTexts: ['', '', '', ''],
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 5,//7,
        ),
        ContentItem(
  imagePath: 'assets/images/8.png',
  text: '모드를\n 선택하세요.',
  circleTextsBuilder: () {
    switch(_branchIndex) {
      case 0: return ['준비중', '기본', '준비중', '준비중'];
      case 1: return ['준비중', '기본', '준비중', '준비중'];
      case 2: return ['준비중', '기본', '준비중', '준비중'];
      //case 3: return ['준비중', '준비중', '준비중', '5인'];
      default: return ['준비중', '기본', '준비중', '준비중'];
    }
  },
  blinkFlagsBuilder: () {
    switch(_branchIndex) {
      case 0: return [false, true, false,  false];  // 2인
      case 1: return [false, true,  false,  false]; // 3인
      case 2: return [false,  true,  false, false]; // 4인
      //case 3: return [true,  false, false, true];  // 5인
      default: return [false, true, false, false];
    }
  },
  circleColors: _rightPreset,
  countdown: 0,
),


        ContentItem(
          imagePath: 'assets/images/9.png',
          text: '입구의\n 시작 버튼!',
          circleTexts: ['', '', '', ''], // 첫 아이템 예시
          blinkFlags: [false, false, false, false],
          circleColors: _rightPreset,
          countdown: 30,
        ),
        // … 나머지 아이템 …
      ];










   ViewMode _mode = ViewMode.common;
  int _slideIndex = 0;
  int _currentContentIndex = 0;

  String _lowerText = '신발을 벗었으면\n 다음 버튼을\n 누르세요';
  String _normalLowerText = '';
  int _failCount = 0;
  String _failValue = '0';
  int? _currentDifficulty = 1;
  bool _isPolling = false;
  bool _hasGameStarted = false;
  bool _isGameOver = false;

  int _branchIndex = 0;

  final Set<int> _noCountdownIndices = {7, 8};

  bool _showWarning = false;
  AnimationController? _warningController;
  Animation<double>? _warningOpacity;

  late final AudioPlayer _audioPlayer;
  late final AudioPlayer _alertPlayer;
  late final AudioPlayer _bgmPlayer; // BGM 전용 플레이어
  late final AudioPlayer _aptPlayer;
  final AudioPlayer _warningPlayer = AudioPlayer();

  late final List<Uint8List> _bgmData;
  late List<Uint8List> _bgmQueue;

  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;

  // (기존) 에셋 경로 리스트rr
  final List<String> _bgmTracks = [
    'assets/mp3/bgm1.wav',
    'assets/mp3/bgm2.wav',
    'assets/mp3/bgm3.wav',
  ];

  double _sfxVolume = 0.4; // 효과음(AudioPlayer) 볼륨
  double _bgmVolume = 0.3; // BGM(AudioPlayer) 볼륨
  double _aptVolume = 0.3;
  double _alertVolume = 0.5;
  double _warningVolume = 0.5;

// normal 모드 하단 깜빡임 컨트롤러
  late final AnimationController _blinkController;
  late final Animation<Color?> _blinkColor;

  // 원형 아이콘 깜빡임 컨트롤러
  late final AnimationController _circleBlinkController;
  late final Animation<Color?> _circleBlinkColor;

  final Set<int> _playedAlerts = {};   

  // 타이머/카운트다운 상태
  Duration _remaining = Duration(minutes: 10);
  Timer? _countdownTimer;
  bool _isTimerRunning = false;

  int _contentCountdown = 10;
  Timer? _contentTimer;

  // Blynk 폴링 & 로그 상태
  String _lastV50 = '';
  String _lastV51 = '';
  final List<String> _blynkLog = [];
  Map<String, String> _lastRawByPin = {
    'V50': '',
    'V51': '',
    'V52': '',
  };
  final List<Map<String, String>> _pendingCommands = [];

  @override
  void initState() {
    super.initState();

    _initBranchIndex();

    _circleBlinkController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    )..repeat(reverse: true);
    _circleBlinkColor = ColorTween(
      begin: Colors.white,
      end: Colors.white.withOpacity(0.5),
    ).animate(_circleBlinkController);

    // 깜빡임 애니메이션 설정
    _blinkController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    )..repeat(reverse: true);
    _blinkColor = ColorTween(begin: Colors.white, end: Colors.black)
        .animate(_blinkController);

    final sharedAudioContext = AudioContextConfig(
      route: AudioContextConfigRoute.system,
      focus: AudioContextConfigFocus.gain,
      respectSilence: false,
      stayAwake: false,
    ).build();

    _audioPlayer = AudioPlayer();
    _bgmPlayer = AudioPlayer();
    _loadBgmAssets();
    _audioPlayer.setVolume(_sfxVolume);
    _bgmPlayer.setVolume(_bgmVolume);
    // 곡 끝나면 다음 곡 재생
    _bgmPlayer.onPlayerComplete.listen((_) {
      _playNextBgm();
    });

    _aptPlayer = AudioPlayer();
    _aptPlayer.setReleaseMode(ReleaseMode.loop);
    _aptPlayer.setVolume(20);
    _aptPlayer.play(AssetSource('mp3/apt.mp3'));
    _aptPlayer.setVolume(_aptVolume);

    _alertPlayer = AudioPlayer();
    _alertPlayer.setVolume(_alertVolume);

    _slideController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
    );

    _slideAnimation = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: Offset(-1, 0), end: Offset(0, 0))
            .chain(CurveTween(curve: Curves.easeOut)), // 빠르게 진입
        weight: 0.3,
      ),
      TweenSequenceItem(
        tween: Tween(begin: Offset(0, 0), end: Offset(0.0, 0))
            .chain(CurveTween(curve: Curves.easeInOut)), // 천천히 중앙~오른쪽
        weight: 5,
      ),
      TweenSequenceItem(
        tween: Tween(begin: Offset(0.0, 0), end: Offset(1, 0))
            .chain(CurveTween(curve: Curves.easeIn)), // 빠르게 퇴장
        weight: 0.3,
      ),
    ]).animate(_slideController);

    _warningController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _warningOpacity =
        Tween<double>(begin: 0.3, end: 1.0).animate(_warningController!);

    // Blynk 가상핀 폴링 시작
    _startBlynkPolling();
  }

  Future<void> _loadBgmAssets() async {
    final tracks = [
      'assets/mp3/bgm1.wav',
      'assets/mp3/bgm2.wav',
      'assets/mp3/bgm3.wav'
    ];
    _bgmData = await Future.wait(tracks.map((path) async {
      final bd = await rootBundle.load(path);
      return bd.buffer.asUint8List();
    }));
    _bgmQueue = List.from(_bgmData)..shuffle();
    //_playNextBgm();
  }

  Future<void> _playNextBgm() async {
    if (_bgmQueue.isEmpty) {
      _bgmQueue = List.from(_bgmData)..shuffle();
    }
    final data = _bgmQueue.removeAt(0);

    // 임시 디렉토리에 파일로 저장
    final tempDir = await getTemporaryDirectory();
    final file = File(
        '${tempDir.path}/bgm_${DateTime.now().millisecondsSinceEpoch}.wav');
    await file.writeAsBytes(data, flush: true);

    // 파일 소스로 재생
    await _bgmPlayer.play(DeviceFileSource(file.path));
  }

  @override
  void dispose() {
    _circleBlinkController.dispose();
    _blinkController.dispose();
    _countdownTimer?.cancel();
    _audioPlayer.dispose();
    _bgmPlayer.dispose();
    _contentTimer?.cancel();
    _warningController?.dispose();
    _slideController.dispose();
    super.dispose();
  }

  /// 로그 추가 헬퍼 (최대 200줄 유지)
  void _addLog(String msg) {
    final entry = '[${DateTime.now().toIso8601String()}] $msg';
    print(entry); // 콘솔에도 찍기
    setState(() {
      _blynkLog.add(entry);
      if (_blynkLog.length > 200) _blynkLog.removeAt(0);
    });
  }

// 1) V50/V51/V52 폴링으로 수정
  void _startBlynkPolling() {
    _addLog('▶️ 폴링 시작');
    Timer.periodic(Duration(seconds: 1), (_) async {
      if (_isPolling) return;
      _isPolling = true;
      try {
        await _readAndQueuePin('V50');
        await _readAndQueuePin('V51');
        await _readAndQueuePin('V52'); // ★ 추가
      } catch (e) {
        _addLog('폴링 오류: $e');
      } finally {
        _isPolling = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _processPending();
        });
      }
    });
  }

  void _startContentCountdown() {
    if (_currentContentIndex == 7) {
      final baseUri = 'https://blynk.cloud/external/api/update'
          '?token=$blynkToken'
          '&V51=';

      void send(String value) {
        final uri = Uri.parse(baseUri + value);
        http.get(uri).catchError((e) {
          print('V51 전송 오류($value): $e');
        });
      }

      // 1) 즉시 'o' 전송
      send('o');

      // 재귀 루프 시작
      void loopSend() {
        // 인덱스가 바뀌면 더 이상 반복하지 않음
        if (_currentContentIndex != 7) return;

        // 0.5초 후 빈 문자열 전송
        Future.delayed(Duration(milliseconds: 500), () {
          send('');

          // 다시 0.5초 후 'o' 전송하고, 재귀 호출
          Future.delayed(Duration(milliseconds: 500), () {
            send('o');
            loopSend();
          });
        });
      }

      loopSend();
    }

    // (1) common 모드가 아니거나, 제외 인덱스면 타이머 취소만
    if (_mode != ViewMode.common ||
        _noCountdownIndices.contains(_currentContentIndex)) {
      _contentTimer?.cancel();
      return;
    }

    if (_currentContentIndex == 8) {
      _contentTimer?.cancel();
      setState(() => _contentCountdown = 30); // 30초 세팅

      _contentTimer = Timer.periodic(Duration(seconds: 1), (timer) {
        setState(() => _contentCountdown--);

        if (_contentCountdown <= 0) {
          timer.cancel();

          // 'start' 명령과 동일한 효과
          _processSerial('start');
        }
      });
      return;
    }

    final duration = _contentItems[_currentContentIndex].countdown;
    if (duration <= 0) {
      // 0 이하인 경우 카운트 자체를 스킵
      return;
    }

    // 초기화
    _contentTimer?.cancel();
    setState(() => _contentCountdown = duration);

    _contentTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() => _contentCountdown--);
      if (_contentCountdown <= 0) {
        timer.cancel();

        // 체크 사운드
        _audioPlayer.play(AssetSource('mp3/check.mp3'));

        // 다음 컨텐츠로 이동
        _goToNextContent();
      }
    });
  }

  void _goToNextContent() {
    setState(() {
      _currentContentIndex = (_currentContentIndex + 1) % _contentItems.length;
      _lowerText = _contentItems[_currentContentIndex].text;
    });

    // 컨텐츠별 카운트다운 다시 시작
    _startContentCountdown();
  }

  Future<void> _initBranchIndex() async {
    try {
      final uri = Uri.parse('https://blynk.cloud/external/api/get'
          '?token=$blynkToken'
          '&pin=V51');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final raw = res.body.trim(); // e.g. "two" or "three"
        // 매핑 테이블
        const mapping = {
          'two': 0,
          'three': 1,
          'four': 2,
        };
        setState(() {
          _branchIndex = mapping[raw] ?? 0;
        });
        print('초기 V51="$raw" → branchIndex=$_branchIndex');
      } else {
        print('V51 초기값 불러오기 실패: ${res.statusCode}');
      }
    } catch (e) {
      print('V51 초기값 불러오기 에러: $e');
    }
  }

  Future<void> _readAndQueuePin(String pin) async {
    final uri = Uri.parse(
        'https://blynk.cloud/external/api/get?token=$blynkToken&pin=$pin'
        // count 파라미터가 필요없으면 빼셔도 됩니다
        );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      _addLog('$pin 오류 상태코드: ${res.statusCode}');
      return;
    }

    final body = res.body.trim();
    if (body.isEmpty) return;

    // 대괄호·따옴표 벗기고
    final raw = body.replaceAll(RegExp(r'[\[\]"]'), '').trim();

    // ★ V52만 예외 처리: raw가 비어있지 않으면 무조건 큐잉
    if (raw.isEmpty) return;
    if (pin != 'V52' && raw == _lastRawByPin[pin]) {
      // V52가 아니면 동일값 중복 방지
      return;
    }

    // 큐에 넣기
    _lastRawByPin[pin] = raw;
    _addLog('$pin 큐잉: $raw');
    _pendingCommands.add({'pin': pin, 'cmd': raw});
  }

// 2) _processPending: V52=1 이면 start
  void _processPending() {
    while (_pendingCommands.isNotEmpty) {
      final entry = _pendingCommands.removeAt(0);
      final pin = entry['pin']!;
      final cmd = entry['cmd']!;
      _addLog('명령 처리: $cmd (from $pin)');

      if (pin == 'V52' && !_hasGameStarted) {
        // 다른 핀에서 start 받았을 때와 동일한 setState 블록
        setState(() {
          _aptPlayer.stop();
          _mode = ViewMode.normal;
          _normalLowerText = _lowerMap['timeron']!;
          _hasGameStarted = true;
        });

        _ackCommand('V52');

        // 6.5초 뒤에 실제 카운트다운 시작하도록
        _contentTimer?.cancel();
        Future.delayed(Duration(milliseconds: 6500), () {
          if (!mounted) return;
          setState(() {
            _normalLowerText = _lowerMap['a']!;
          });
          _startCountdown();
        });

        // 이후 반복 방지

        continue;
      }

      // 기존 로직
      _processSerial(cmd);
      if (pin != 'V51') _ackCommand(pin);
    }
  }

  Future<void> _ackCommand(String pin) async {
    try {
      final res =
          await http.get(Uri.parse('https://blynk.cloud/external/api/update'
              '?token=$blynkToken&pin=$pin&value='));
      _addLog('ACK → $pin 클리어: ${res.statusCode}');
      _lastRawByPin[pin] = ''; // 다음에 같은 raw도 다시 잡히게
    } catch (e) {
      _addLog('ACK 오류($pin): $e');
    }
  }

  /// 수신된 명령을 기존 _processSerial 로직으로 전달
  void _processSerial(String data) {
    final raw = data.trim();
    final cmd = raw.toLowerCase();

    print(
        '▶ _processSerial: cmd=$cmd, before mode=$_mode, index=$_currentContentIndex');

    setState(() {
      if (cmd == 'reset') {
        setState(() {
          _softReset();
        });
        return;
      }

      if (_isGameOver) {
        return;
      }

      if (cmd.startsWith('next:') || cmd == 'next') {
        // _currentContentIndex가 8이면 아예 처리하지 않음
        if (_currentContentIndex == 8) {
          // 필요하다면 로그만 찍거나 리턴
          print('마지막 항목이므로 next 무시');
          return;
        }

        // 그 외에는 평소대로 next 처리
        setState(() {
          _currentContentIndex =
              (_currentContentIndex + 1) % _contentItems.length;
          _lowerText = _contentItems[_currentContentIndex].text;
        });

        _audioPlayer.play(AssetSource('mp3/check.mp3'));
        _startContentCountdown();

        final uri = Uri.parse('https://blynk.cloud/external/api/update'
            '?token=$blynkToken'
            '&V51=p');
        http.get(uri).catchError((e) {
          print('V51 전송 오류: $e');
        });
      } else if (cmd == 'start') {
        if (_hasGameStarted) return;
        // 모드 전환은 즉시, 카운트다운은 6.5초 뒤에 시작
        setState(() {
          _aptPlayer.stop();
          _mode = ViewMode.normal;
          _normalLowerText = _lowerMap['timeron']!;
          _hasGameStarted = true;
        });

        _contentTimer?.cancel();

        Future.delayed(Duration(milliseconds: 6500), () {
          if (!mounted) return;
          setState(() {
            _normalLowerText = _lowerMap['a']!;
          });
          _startCountdown();
        });
        return;
      } else if (cmd == 'timeron' && !_isTimerRunning) {
        _startCountdown();
        _normalLowerText = _lowerMap['timeron']!;
      } else if (cmd.startsWith('lower:')) {
        final key = raw.substring('lower:'.length);
        final msg = _lowerMap[key] ?? '미등록 키: $key';
        if (_mode == ViewMode.common) {
          _lowerText = msg;
        } else {
          _normalLowerText = msg;
        }
      } else if (cmd.startsWith('level:')) {
        final levelStr = raw.substring('level:'.length);
        final lvl = int.tryParse(levelStr);
        if (lvl != null) {
          _currentDifficulty = lvl;
          _checkDifficultyWarning();
        }
        // 원하시면 아래처럼 텍스트로도 표시 가능
        _normalLowerText = '레벨 성공!';
      } else if (cmd == 'fail') {
        // 1) 카운터 증가
        _failCount++;
        // 2) 하단 텍스트를 "실패!" 로
        _normalLowerText = "실패!";
        // 3) 정보 박스용 문자열 업데이트
        _failValue = '$_failCount';
        return;
      } else if (cmd == 'common' || cmd == 'normal') {
        switch (cmd) {
          case 'common':
            _mode = ViewMode.common;
            break;
          case 'two':
            //_mode = ViewMode.two;
            //_slideIndex = (_slideIndex + 1) % 3;
            break;
          case 'three':
            //_mode = ViewMode.three;
            break;
          case 'normal':
            _mode = ViewMode.normal;
            break;
        }
      } else if (cmd == 'gameover') {
      } else if (cmd == 'two' || cmd == 'three' || cmd == 'four') {
        const mapping = {
          'two': 0,
          'three': 1,
          'four': 2,
        };
        _branchIndex = mapping[cmd]!;
        _mode = ViewMode.common; // 모드 선택 화면으로 돌아가기
        _lowerText = _contentItems[_currentContentIndex].text;
        return;
      } else {
        // 그 외 모든 입력은 raw 그대로 표시
        if (_mode == ViewMode.common) {
          //_lowerText = raw;
        } else {
          // ViewMode.normal (or others) 일 때는 여기에
          //_normalLowerText = raw;
        }
      }
    });
  }

  /// 타이머 카운트다운 시작
  void _startCountdown() {
    _countdownTimer?.cancel();
    _isTimerRunning = true;
    _playedAlerts.clear();

    _bgmQueue = List.from(_bgmData)..shuffle();
    _playNextBgm();

    _countdownTimer = Timer.periodic(Duration(milliseconds: 100), (_) async {
      // 1) UI 상태만 갱신
      setState(() {
        final newMs = _remaining.inMilliseconds - 100;
        _remaining = newMs <= 0 ? Duration.zero : Duration(milliseconds: newMs);

        final secs = _remaining.inSeconds;
        const alertTimes = [60, 30, 10, 5];
        for (final alertTime in alertTimes) {
          if (secs == alertTime + 1 && !_playedAlerts.contains(alertTime)) {
            _alertPlayer.play(AssetSource('mp3/${alertTime}sec.mp3'));
            _playedAlerts.add(alertTime);
          }
        }
      });

      // 2) 0초 도달 시 Blynk에 쓰고, Snackbar 띄우기
      if (_remaining == Duration.zero) {
        _countdownTimer?.cancel();
        _isTimerRunning = false;
        _isGameOver = true;
        _bgmPlayer.stop();

        if (mounted) {
          setState(() {
            _mode = ViewMode.normal;
            _normalLowerText = _lowerMap['gameover']!;
          });
        }

        // V51에 gameover 쓰기
        final uri = Uri.parse('https://blynk.cloud/external/api/update'
            '?token=$blynkToken&pin=V51&value=gameover');
        try {
          final res = await http.get(uri);
          _addLog('V51 쓰기: gameover (${res.statusCode})');
          _normalLowerText = _lowerMap['gameover']!;
        } catch (e) {
          _addLog('V51 쓰기 실패: $e');
        }
      }
    });
  }

  /// 상태 초기화
  void _softReset() {
    // 모든 타이머 중지
    _countdownTimer?.cancel();
    _contentTimer?.cancel();

    setState(() {
      // 화면 인덱스 & 모드 초기화
      _currentContentIndex = 0;
      _mode = ViewMode.common;

      // 하단 텍스트 초기값
      _lowerText = _contentItems[0].text;
      _normalLowerText = '';

      // 실패 횟수·레벨 초기화
      _failCount = 0;
      _failValue = '0';
      _currentDifficulty = 1;

      // 카운트다운 초기화
      _remaining = Duration(minutes: 10);
      _isTimerRunning = false;

      // 게임 상태 리셋
      _hasGameStarted = false;
      _isGameOver = false;

      // 컨텐츠별 카운트다운 초기값
      _contentCountdown = _contentItems[0].countdown;
    });

    // BGM 강제 정지
    _bgmPlayer.stop();

    _aptPlayer.setReleaseMode(ReleaseMode.loop);
    _aptPlayer.play(AssetSource('mp3/apt.mp3'));
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final t = (d.inMilliseconds.remainder(1000) ~/ 100).toString();
    return '$m:$s.$t';
  }

  void _checkDifficultyWarning() {
    if (_currentDifficulty == 5 || _currentDifficulty == 10 || _currentDifficulty == 15) {
      setState(() => _showWarning = true);
      _warningPlayer.setVolume(0.3);
      _warningPlayer.play(AssetSource('mp3/warning.wav'));
      _slideController.forward(from: 0); // ← 슬라이드 애니메이션 시작

      Future.delayed(Duration(seconds: 5), () {
        if (mounted) {
          setState(() => _showWarning = false);
        }
        _warningPlayer.stop();
      });
    }
  }

  /// 로그 다이얼로그
  Future<void> _showLogDialog() async {
    // 미리 듣기용 플레이어 생성
    final previewSfx = AudioPlayer();
    final previewBgm = AudioPlayer()..setReleaseMode(ReleaseMode.loop);

    // 초기 볼륨 설정
    previewSfx.setVolume(_sfxVolume);
    previewBgm.setVolume(_bgmVolume);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('볼륨 설정'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 효과음(체크 사운드) 볼륨 & 프리뷰
                  Text('효과음 볼륨: ${(_sfxVolume * 100).round()}%'),
                  Slider(
                    value: _sfxVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 20,
                    label: '${(_sfxVolume * 100).round()}%',
                    onChanged: (v) {
                      setState(() => _sfxVolume = v);
                      _audioPlayer.setVolume(v);
                      // 미리 듣기
                      previewSfx.stop();
                      previewSfx.setVolume(v);
                      previewSfx.play(AssetSource('mp3/check.mp3'));
                    },
                  ),
                  SizedBox(height: 16),

                  Text('보스 볼륨: ${(_warningVolume * 100).round()}%'),
                  Slider(
                    value: _warningVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 20,
                    label: '${(_warningVolume * 100).round()}%',
                    onChanged: (v) {
                      setState(() => _warningVolume = v);
                      _audioPlayer.setVolume(v);
                      // 미리 듣기
                      previewSfx.stop();
                      previewSfx.setVolume(v);
                      previewSfx.play(AssetSource('mp3/warning.wav'));
                    },
                  ),
                  SizedBox(height: 16),

                  Text('알림볼륨: ${(_alertVolume * 100).round()}%'),
                  Slider(
                    value: _alertVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 20,
                    label: '${(_alertVolume * 100).round()}%',
                    onChanged: (v) {
                      setState(() => _alertVolume = v);
                      _alertPlayer.setVolume(v);
                      // 즉시 미리 듣기 (예: 첫 bgm 트랙)
                      _alertPlayer.stop();
                      _alertPlayer.play(AssetSource('mp3/60sec.mp3'));
                    },
                  ),
                  SizedBox(height: 16),

                  // 게임 BGM 볼륨 & 프리뷰
                  Text('BGM 볼륨: ${(_bgmVolume * 100).round()}%'),
                  Slider(
                    value: _bgmVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 20,
                    label: '${(_bgmVolume * 100).round()}%',
                    onChanged: (v) {
                      setState(() => _bgmVolume = v);
                      _bgmPlayer.setVolume(v);
                      // 미리 듣기 (첫 번째 트랙)
                      previewBgm.stop();
                      previewBgm.setVolume(v);
                      previewBgm.play(AssetSource('mp3/bgm1.wav'));
                    },
                  ),
                  SizedBox(height: 16),

                  // apt.mp3 볼륨 (프리뷰 없이 바로 적용)
                  Text('아파트 볼륨: ${(_aptVolume * 100).round()}%'),
                  Slider(
                    value: _aptVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 20,
                    label: '${(_aptVolume * 100).round()}%',
                    onChanged: (v) {
                      setState(() => _aptVolume = v);
                      _aptPlayer.setVolume(v);
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('닫기'),
            ),
          ],
        );
      },
    );

    // 설정창 닫히면 프리뷰 중지
    await previewSfx.stop();
    await previewBgm.stop();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_mode == ViewMode.common) {
      final item = _contentItems[_currentContentIndex];

      final texts = item.circleTextsBuilder?.call() ?? item.circleTexts!;
      final flags = item.blinkFlagsBuilder?.call() ?? item.blinkFlags!;
      final colors = item.circleColorsBuilder?.call() ?? item.circleColors!;

      body = Stack(
        children: [
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Image.asset(item.imagePath, fit: BoxFit.cover),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      // 원형 아이콘 2×2 그리드
                      Expanded(
                        flex: 4,
                        child: Container(
                          color: const Color.fromARGB(255, 99, 0, 99),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [0, 1]
                                    .map((i) => Expanded(
                                          child: _buildCircle(
                                            texts[i],
                                            colors[i],
                                            blink: flags[i],
                                            size: 200,
                                          ),
                                        ))
                                    .toList(),
                              ),
                              Row(
                                children: [2, 3]
                                    .map((i) => Expanded(
                                          child: _buildCircle(
                                            texts[i],
                                            colors[i],
                                            blink: flags[i],
                                            size: 200,
                                          ),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          color: const Color.fromARGB(255, 0, 217, 255),
                          alignment: Alignment.center,
                          child: Text(
                            _lowerText,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 50,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 0, 0, 0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 오른쪽 하단 카운트다운 표시
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$_contentCountdown',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      body = Stack(
        children: [
          // 기존 UI
          Column(
            children: [
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    _buildInfoBox(
                        '남은 시간', _formatDuration(_remaining), Colors.lightBlue,
                        flex: 2),
                    _buildInfoBox(
                        '현재 레벨', '${_currentDifficulty ?? '-'}', Colors.green),
                    _buildInfoBox('실패 횟수', _failValue, Colors.purple),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  color: const Color.fromARGB(255, 255, 81, 217),
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _blinkColor,
                      builder: (_, __) {
                        final isGameOver =
                            _normalLowerText == _lowerMap['gameover'];
                        return Text(
                          _normalLowerText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: isGameOver ? 80 : 170,
                            height: 1,
                            letterSpacing: -2.0,
                            fontWeight: FontWeight.bold,
                            color: _blinkColor.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ✅ 여기에 warning 오버레이
          if (_showWarning)
  Positioned.fill(
    child: Container(
      color: const Color.fromRGBO(255, 0, 0, 1).withOpacity(0.8),
      alignment: Alignment.center,
      child: SlideTransition(
        position: _slideAnimation,
        child: Transform.scale(
          scaleY: 1.8, // 세로 방향 2배 확대
          child: Text(
            '⚠️어려운 난이도⚠️',
            style: TextStyle(
              fontSize: 200,
              color: Colors.amberAccent,
              letterSpacing: 3.0,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  blurRadius: 50,
                  color: Color.fromARGB(255, 0, 255, 21),
                  offset: Offset(2, 2),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  ),

        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          '문제 발생시 010-9651-2300으로 연락 주세요.',
          style: TextStyle(
              color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: Icon(Icons.settings), onPressed: _showLogDialog),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _buildCircle(
    String text,
    Color fill, {
    bool blink = false,
    double size = 50, // ★ 기본 크기 100px
    double fontScale = 0.3,
  }) {
    final double fontSize = size * fontScale;

    Widget circle = Container(
      width: size,
      height: size,
      margin: EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: Colors.black, width: size * 0.05),
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );

    if (!blink) return circle;

    // 깜빡임 적용
    return AnimatedBuilder(
      animation: _circleBlinkColor,
      builder: (_, __) {
        final t = _circleBlinkColor.value!.opacity;
        final opacity = 0.2 + 0.8 * t;
        return Container(
          width: size,
          height: size,
          margin: EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill.withOpacity(opacity),
            border: Border.all(color: Colors.black, width: size * 0.05),
          ),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoBox(String label, String value, Color color,
      {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        color: color,
        alignment: Alignment.center, // Column 자체를 컨테이너 중앙에 배치
        child: Column(
          mainAxisSize: MainAxisSize.min, // 자식 위젯 크기만큼만 높이 확보
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 70,
                height: 1.0, // 라인 높이 최소화
              ),
            ),
            SizedBox(height: 2), // 여기를 4 → 2 → 0 식으로 조절
            Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 180,
                height: 1.0, // 기본 줄높이 1.0
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
