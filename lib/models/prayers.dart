class PrayersModel {
  final String date;
  final String fajr;
  final String shuruq;
  final String duhr;
  final String asr;
  final String maghrib;
  final String isha;

  PrayersModel(this.date, this.fajr, this.shuruq, this.duhr, this.asr, this.maghrib, this.isha);

  PrayersModel.empty()
      : date = "0.0",
        fajr = "00:00",
        shuruq = "00:00",
        duhr = "00:00",
        asr = "00:00",
        maghrib = "00:00",
        isha = "00:00";

  PrayersModel.emptyForDate(this.date)
      : fajr = '',
        shuruq = '',
        duhr = '',
        asr = '',
        maghrib = '',
        isha = '';

  bool get isEmpty =>
      fajr.isEmpty ||
      shuruq.isEmpty ||
      duhr.isEmpty ||
      asr.isEmpty ||
      maghrib.isEmpty ||
      isha.isEmpty;

  bool get isNotEmpty => !isEmpty;

  PrayersModel.fromJson(Map<String, dynamic> json)
      : date = (json['Date'] ?? json['date'] ?? '').toString(),
        fajr = (json['Fajr'] ?? json['fajr'] ?? '').toString(),
        shuruq = (json['Shuruq'] ?? json['shuruq'] ?? '').toString(),
        duhr = (json['Duhr'] ?? json['duhr'] ?? '').toString(),
        asr = (json['Asr'] ?? json['asr'] ?? '').toString(),
        maghrib = (json['Maghrib'] ?? json['maghrib'] ?? '').toString(),
        isha = (json['Isha'] ?? json['isha'] ?? '').toString();

  Map<String, dynamic> toStorageJson() => {
        'Date': date,
        'Fajr': fajr,
        'Shuruq': shuruq,
        'Duhr': duhr,
        'Asr': asr,
        'Maghrib': maghrib,
        'Isha': isha,
      };

  Map<String, dynamic> toJson() => {
        'date': date,
        'fajr': fajr,
        'shuruq': shuruq,
        'duhr': duhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
      };
}
