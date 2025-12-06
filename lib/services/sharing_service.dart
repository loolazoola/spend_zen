import 'dart:async';
import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class SharingService {
  StreamSubscription? _intentDataStreamSubscription;
  final ValueNotifier<String?> sharedUrlNotifier = ValueNotifier<String?>(null);

  void initialize() {
    // For sharing images coming from outside the app while the app is in the memory
    _intentDataStreamSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen(
          (List<SharedMediaFile> value) {
            if (value.isNotEmpty && value.first.type == SharedMediaType.text) {
              sharedUrlNotifier.value =
                  value.first.path; // path contains the text/url
              debugPrint("Shared URL received in stream: ${value.first.path}");
            }
          },
          onError: (err) {
            debugPrint("getIntentDataStream error: $err");
          },
        );

    // For sharing images coming from outside the app while the app is closed
    ReceiveSharingIntent.instance.getInitialMedia().then((
      List<SharedMediaFile> value,
    ) {
      if (value.isNotEmpty && value.first.type == SharedMediaType.text) {
        sharedUrlNotifier.value = value.first.path;
        debugPrint("Shared URL received initial: ${value.first.path}");
        // Tell the library that we are done processing the intent
        ReceiveSharingIntent.instance.reset();
      }
    });
  }

  void dispose() {
    _intentDataStreamSubscription?.cancel();
    sharedUrlNotifier.dispose();
  }
}
