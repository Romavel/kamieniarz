class Quote {
  final String id;
  final String client;
  final String date;
  final String category;
  final String status;
  final int value;

  const Quote({
    required this.id,
    required this.client,
    required this.date,
    required this.category,
    required this.status,
    required this.value,
  });

  factory Quote.fromMap(String id, Map<String, dynamic> m) {
    return Quote(
      id: id,
      client: m['client'] as String? ?? '',
      date: m['date'] as String? ?? '',
      category: m['category'] as String? ?? '',
      status: m['status'] as String? ?? 'Szkic',
      value: (m['value'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'client': client,
        'date': date,
        'category': category,
        'status': status,
        'value': value,
      };

  Quote copyWith({
    String? id,
    String? client,
    String? date,
    String? category,
    String? status,
    int? value,
  }) {
    return Quote(
      id: id ?? this.id,
      client: client ?? this.client,
      date: date ?? this.date,
      category: category ?? this.category,
      status: status ?? this.status,
      value: value ?? this.value,
    );
  }

  static List<Quote> get samples => const [
        Quote(
          id: 'WYC-2026-0142',
          client: 'Rodzina Kowalczyk',
          date: '14.06',
          category: 'Nagrobek',
          status: 'Zaakceptowana',
          value: 8400,
        ),
        Quote(
          id: 'WYC-2026-0141',
          client: 'Mariusz Wiśniewski',
          date: '13.06',
          category: 'Blaty',
          status: 'Oczekuje',
          value: 3200,
        ),
        Quote(
          id: 'WYC-2026-0140',
          client: 'Rodzina Nowak',
          date: '12.06',
          category: 'Nagrobek',
          status: 'Wysłana',
          value: 12600,
        ),
        Quote(
          id: 'WYC-2026-0139',
          client: 'Anna Lewandowska',
          date: '11.06',
          category: 'Parapety',
          status: 'Zaakceptowana',
          value: 1850,
        ),
        Quote(
          id: 'WYC-2026-0138',
          client: 'Rodzina Wójcik',
          date: '10.06',
          category: 'Nagrobek',
          status: 'Oczekuje',
          value: 9750,
        ),
        Quote(
          id: 'WYC-2026-0137',
          client: 'Krzysztof Zając',
          date: '09.06',
          category: 'Blaty',
          status: 'Szkic',
          value: 4200,
        ),
        Quote(
          id: 'WYC-2026-0136',
          client: 'Rodzina Krawczyk',
          date: '08.06',
          category: 'Nagrobek',
          status: 'Zaakceptowana',
          value: 11300,
        ),
        Quote(
          id: 'WYC-2026-0135',
          client: 'Monika Szymańska',
          date: '07.06',
          category: 'Parapety',
          status: 'Odrzucona',
          value: 2100,
        ),
      ];
}
