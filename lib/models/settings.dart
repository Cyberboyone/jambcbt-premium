class AppSettings {
  final bool soundOn;
  final bool lowDataMode;
  final bool isDarkMode;

  AppSettings({
    this.soundOn = true,
    this.lowDataMode = false,
    this.isDarkMode = true,
  });

  AppSettings copyWith({
    bool? soundOn,
    bool? lowDataMode,
    bool? isDarkMode,
  }) {
    return AppSettings(
      soundOn: soundOn ?? this.soundOn,
      lowDataMode: lowDataMode ?? this.lowDataMode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'soundOn': soundOn,
      'lowDataMode': lowDataMode,
      'isDarkMode': isDarkMode,
    };
  }

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) {
    return AppSettings(
      soundOn: map['soundOn'] as bool? ?? true,
      lowDataMode: map['lowDataMode'] as bool? ?? false,
      isDarkMode: map['isDarkMode'] as bool? ?? true,
    );
  }
}

