import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:birdetector/services/mqtt_service.dart';


class _FrameAssembly {
  final int frameId, totalChunks;
  final List<Uint8List?> chunks;
  int receivedCount = 0;
  DateTime lastUpdated;

  _FrameAssembly(this.frameId, this.totalChunks)
      : chunks = List.filled(totalChunks, null),
        lastUpdated = DateTime.now();

  bool addChunk(int chunkId, Uint8List chunkData) {
    if (chunkId >= 0 && chunkId < totalChunks && chunks[chunkId] == null) {
      chunks[chunkId] = chunkData;
      receivedCount++;
      lastUpdated = DateTime.now();
      return true;
    }
    return false;
  }

  bool get isComplete => receivedCount == totalChunks;

  Uint8List assemble() {
    final totalSize = chunks.fold<int>(0, (acc, c) => acc + (c?.length ?? 0));
    final jpeg = Uint8List(totalSize);
    int offset = 0;
    for (final c in chunks) {
      if (c != null) {
        jpeg.setRange(offset, offset + c.length, c);
        offset += c.length;
      }
    }
    return jpeg;
  }
}

class VideoStreamView extends StatefulWidget {
  final double height;
  final BorderRadius borderRadius;

  const VideoStreamView({
    super.key,
    this.height = 200,
    this.borderRadius = const BorderRadius.only(
      bottomLeft: Radius.circular(20),
      bottomRight: Radius.circular(20),
    ),
    this.fit = BoxFit.cover,
  });

  final BoxFit fit;

  @override
  State<VideoStreamView> createState() => _VideoStreamViewState();
}


class _VideoStreamViewState extends State<VideoStreamView> {
  final mqtt = MqttService();
  Uint8List? _currentFrame;

//======added=====
  final Map<int, _FrameAssembly> _incompleteFrames = {};
  final int _headerSize = 8;
  final int _maxFrameAgeMs = 5000;

//======end added=======

  @override
  void initState() {
    super.initState();
    _initMqtt();
  }


  Future<void> _initMqtt() async {
    mqtt.isConnected.addListener(() {
      if (mqtt.isConnected.value) {
        mqtt.subscribe('esp32/frame/#');
      }
    });
    mqtt.messages.listen((msg) {
      final recMess = msg.payload as MqttPublishMessage;
      final payloadBytes = recMess.payload.message;
      final chunk = Uint8List.fromList(payloadBytes);

//=============added myself============
      if (chunk.length < _headerSize) {
        setState(() {
          _currentFrame = null;
        });
        debugPrint('⚠️ Invalid payload: too short');
        return;
      }

      final byteData = ByteData.sublistView(chunk);
      final frameId = byteData.getUint32(0, Endian.little);
      final chunkId = byteData.getUint16(4, Endian.little);
      final totalChunks = byteData.getUint16(6, Endian.little);

      final chunkData = chunk.sublist(_headerSize);
      final now = DateTime.now();

      // Cleanup stale frames
      _incompleteFrames.removeWhere(
            (id, f) =>
        now
            .difference(f.lastUpdated)
            .inMilliseconds > _maxFrameAgeMs,
      );

      final frame = _incompleteFrames.putIfAbsent(
          frameId, () => _FrameAssembly(frameId, totalChunks));
      final added = frame.addChunk(chunkId, chunkData);

      if (added) {
        debugPrint(
            '🧩 Frame $frameId | Chunk ${chunkId +
                1}/$totalChunks | Received ${frame.receivedCount}/${frame
                .totalChunks}');
      }

      if (frame.isComplete) {
        debugPrint('✅ Frame $frameId complete — assembling JPEG...');
        try {
          final jpeg = frame.assemble();
          setState(() {
            _currentFrame = jpeg;
          });
        } catch (e) {
          debugPrint('❌ Failed to assemble frame $frameId: $e');
        }
        _incompleteFrames.remove(frameId);
      }

      //==============added end============
    });
  }

  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Container(
        color: Colors.black,
        height: widget.height,
        alignment: Alignment.center,
        child: _currentFrame == null
            ? const Center(
          child: Text(
            'Waiting for video...',
            style: TextStyle(color: Colors.white54),
          ),
        )
            : Image.memory(
          _currentFrame!,
          gaplessPlayback: true,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}


