import 'package:flutter_bantu_wallet_module/src/layers/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps the featlink auth user payload', () {
    final user = UserModel.fromJson({
      'id': 137,
      'uuid': '9e3c68e1-73d6-4723-8a01-a9b31dd22008',
      'app_account_token': '01a1db65-7e50-7178-93c6-90951de7e614',
      'slug': 'chercheur-azeye',
      'username': 'ch-azeye',
      'name': 'bertho AZE',
      'email': 'chercheurazeye00@gmail.com',
      'phone_number': null,
      'country_iso2': 'CM',
      'birthyear': 2001,
      'gender': null,
      'prenom': 'bertho',
      'nom': 'AZE',
      'pays': null,
      'city_name': 'Douala',
      'created_at': '2026-01-06T14:46:41.000000Z',
      'updated_at': '2026-11-14T18:50:24.000000Z',
      'picture_url': 'https://ui-avatars.com/api/?name=ch-azeye',
      'zone': {
        'zone_id': 1,
        'zone_name': 'CEMAC',
        'currency_name': 'FRANC CFA',
        'currency_iso': 'XAF',
        'currency_symbol': 'F CFA',
      },
      'is_blocked_user': false,
      'pro_profile': {'gender': 'M'},
    });

    expect(user.id, 137);
    expect(user.nom, 'AZE');
    expect(user.prenom, 'bertho');
    expect(user.noms, 'bertho AZE');
    expect(user.pays, 'CM');
    expect(user.city, 'Douala');
    expect(user.telephone, isNull);
    expect(user.gender, 'M');
    expect(user.photoUrl, 'https://ui-avatars.com/api/?name=ch-azeye');
    expect(user.status, isTrue);
    expect(user.monetaryZone?.id, 1);
    expect(user.monetaryZone?.name, 'CEMAC');
    expect(user.currencyCode, 'XAF');
    expect(user.isAfrican, isTrue);
  });

  test('still maps the legacy bantubeat user payload', () {
    final user = UserModel.fromJson({
      'id': 1,
      'uuid': 'uuid-1',
      'nom': 'Doe',
      'prenom': 'Jane',
      'email': 'jane@example.com',
      'pays': 'CM',
      'username': 'jane',
      'slug': 'jane-doe',
      'telephone': '+237600000000',
      'city': 'Yaounde',
      'birthyear': 1990,
      'noms': 'Jane Doe',
      'photo_url': 'https://example.com/avatar.png',
      'monetary_zone': {
        'id': 1,
        'name': 'CEMAC',
        'currency_iso': 'XAF',
        'currency_name': 'FRANC CFA',
        'currency_symbol': 'F CFA',
      },
      'status': true,
    });

    expect(user.noms, 'Jane Doe');
    expect(user.pays, 'CM');
    expect(user.telephone, '+237600000000');
    expect(user.city, 'Yaounde');
    expect(user.monetaryZone?.name, 'CEMAC');
  });
}
