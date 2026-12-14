class RadioStation {
  final String name;
  final String url;
  const RadioStation({required this.name, required this.url});
}

class Reciter {
  final String name;
  final String serverUrl;
  const Reciter({required this.name, required this.serverUrl});

  /// mp3quran servers store each sura as a zero padded 3 digit file name.
  String suraUrl(int suraIndex) => '$serverUrl${suraIndex.toString().padLeft(3, '0')}.mp3';
}
