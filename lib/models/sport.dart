enum Sport { padel, tennis }

extension SportX on Sport {
  String get label => this == Sport.padel ? 'Padel' : 'Tennis';
}
