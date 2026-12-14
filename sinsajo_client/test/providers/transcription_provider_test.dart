import 'package:flutter_test/flutter_test.dart';
import 'package:sinsajo_client/providers/transcription_provider.dart';
import 'package:sinsajo_client/services/ws_service.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('TranscriptionState', () {
    test('segments accumulate correctly', () {
      var state = const TranscriptionState();

      state = state.copyWith(
        segments: [...state.segments, const TranscriptionSegment('Hello')],
      );
      expect(state.fullText, 'Hello');

      state = state.copyWith(
        segments: [...state.segments, const TranscriptionSegment('world')],
      );
      expect(state.fullText, 'Hello world');

      state = state.copyWith(
        segments: [...state.segments, const TranscriptionSegment('test')],
      );
      expect(state.fullText, 'Hello world test');
    });

    test('fullText appends a newline after each segment when enabled', () {
      const state = TranscriptionState(
        segments: [
          TranscriptionSegment('Hello'),
          TranscriptionSegment('world'),
          TranscriptionSegment('test'),
        ],
        newlineAfterTranscription: true,
      );

      expect(state.fullText, 'Hello\nworld\ntest\n');
    });

    test('fullText does not duplicate existing trailing newlines', () {
      const state = TranscriptionState(
        segments: [
          TranscriptionSegment('Hello\n'),
          TranscriptionSegment('world'),
        ],
        newlineAfterTranscription: true,
      );

      expect(state.fullText, 'Hello\nworld\n');
    });

    test(
      'fullText prefixes each segment with its receive time when enabled',
      () {
        final state = TranscriptionState(
          segments: [
            TranscriptionSegment(
              'Hello',
              receivedAt: DateTime(2026, 12, 11, 14, 3, 22),
            ),
            TranscriptionSegment(
              'world',
              receivedAt: DateTime(2026, 12, 11, 14, 4, 5),
            ),
          ],
          newlineAfterTranscription: true,
          showTranscriptionTimestamps: true,
        );

        expect(state.fullText, '[14:03:22] Hello\n[14:04:05] world\n');
      },
    );

    test('fullText ignores timestamps when newlines are disabled', () {
      final state = TranscriptionState(
        segments: [
          TranscriptionSegment(
            'Hello',
            receivedAt: DateTime(2026, 12, 11, 14, 3, 22),
          ),
          TranscriptionSegment(
            'world',
            receivedAt: DateTime(2026, 12, 11, 14, 4, 5),
          ),
        ],
        showTranscriptionTimestamps: true,
      );

      expect(state.fullText, 'Hello world');
    });

    test('segments without timestamps render without a prefix', () {
      const state = TranscriptionState(
        segments: [
          TranscriptionSegment('Hello'),
          TranscriptionSegment('world'),
        ],
        newlineAfterTranscription: true,
        showTranscriptionTimestamps: true,
      );

      expect(state.fullText, 'Hello\nworld\n');
    });

    test('clear transcription resets segments', () {
      var state = const TranscriptionState(
        segments: [
          TranscriptionSegment('Hello'),
          TranscriptionSegment('world'),
        ],
      );

      expect(state.fullText, 'Hello world');

      state = state.copyWith(segments: []);

      expect(state.fullText, '');
      expect(state.segments, isEmpty);
    });

    test('recording state transitions', () {
      var state = const TranscriptionState();

      state = state.copyWith(isRecording: true);
      expect(state.isRecording, true);

      state = state.copyWith(isRecording: false);
      expect(state.isRecording, false);
    });

    test('connection state transitions', () {
      var state = const TranscriptionState();

      state = state.copyWith(wsStatus: WsStatus.connecting);
      expect(state.wsStatus, WsStatus.connecting);

      state = state.copyWith(wsStatus: WsStatus.connected);
      expect(state.wsStatus, WsStatus.connected);

      state = state.copyWith(wsStatus: WsStatus.disconnected);
      expect(state.wsStatus, WsStatus.disconnected);
    });

    test('error state handling', () {
      var state = const TranscriptionState();

      state = state.copyWith(error: 'Connection failed');
      expect(state.error, 'Connection failed');

      state = state.copyWith(clearError: true);
      expect(state.error, isNull);
    });

    test('model info state handling', () {
      var state = const TranscriptionState();

      expect(state.serverModel, isNull);
      expect(state.supportedLanguages, isNull);

      state = state.copyWith(
        serverModel: 'ParakeetTDT',
        supportedLanguages: const ['en'],
      );
      expect(state.serverModel, 'ParakeetTDT');
      expect(state.supportedLanguages, ['en']);
    });

    test('local audio path state handling', () {
      var state = const TranscriptionState();

      expect(state.localAudioPath, isNull);

      state = state.copyWith(localAudioPath: '/docs/sinsajo_1.wav');
      expect(state.localAudioPath, '/docs/sinsajo_1.wav');

      state = state.copyWith(clearLocalAudioPath: true);
      expect(state.localAudioPath, isNull);
    });

    test('complex state update', () {
      var state = const TranscriptionState();

      state = state.copyWith(wsStatus: WsStatus.connecting);
      state = state.copyWith(wsStatus: WsStatus.connected);
      state = state.copyWith(isRecording: true);
      state = state.copyWith(segments: [const TranscriptionSegment('Hello')]);
      state = state.copyWith(
        segments: [...state.segments, const TranscriptionSegment('world')],
      );
      state = state.copyWith(isRecording: false);

      expect(state.wsStatus, WsStatus.connected);
      expect(state.isRecording, false);
      expect(state.fullText, 'Hello world');
      expect(state.error, isNull);
    });
  });
}
