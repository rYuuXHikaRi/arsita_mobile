/// Contract-shaped JSON fixtures using invented values for unit tests.
abstract final class ApiFixtures {
  static const Map<String, dynamic> health = {
    'status': 'ok',
    'writes_enabled': true,
    'extra_ignored': 'value',
  };

  static const Map<String, dynamic> ready = {
    'status': 'ok',
    'writes_enabled': true,
    'staff_schema': {
      'ready': true,
      'missing_tables': <String>[],
      'missing_columns': <String>[],
    },
  };

  static const Map<String, dynamic> login = {
    'token': 'tok-invented-001',
    'expires_at': '2026-12-21T16:48:30',
  };

  static const Map<String, dynamic> session = {
    'karyawan_id': 101,
    'expires_at': '2026-12-21T16:48:30',
  };

  static const Map<String, dynamic> statusOk = {'status': 'ok'};

  static const Map<String, dynamic> me = {
    'id': 101,
    'name': 'Budi Santoso',
    'nip': '199001012020121001',
    'active': true,
    'division': {'id': 12, 'name': 'Instalasi Gawat Darurat'},
    'device': {'bound': true, 'id': 'DEV-TEST-001'},
  };

  /// `GET /v1/me` as the server sends it today (README §Kontrak HTTP and
  /// `src/profile.rs` `view`). Invented values; the shape is the server's.
  static const Map<String, dynamic> meFull = {
    'id': 101,
    'name': 'Budi Santoso, S.Kom',
    'real_name': 'Budi Santoso',
    'email': 'budi@example.test',
    'phone': '0812-0000-0000',
    'birth_date': '1990-01-31',
    'gender': 'L',
    'position': 'Staf IT',
    'nip': '199001012020121001',
    'nik': '3201000000000001',
    'employment_status': 'BLU',
    'division': {'id': 12, 'name': 'Instalasi Gawat Darurat'},
    'employee_type': {'id': 1, 'name': 'Dokter'},
    'sip': {
      'required': true,
      'number': 'SIP-0001',
      'valid_until': '2027-06-30',
    },
    'active': true,
    'device': {'id': 'DEV-TEST-001', 'bound': true},
    'options': {
      'divisions': [
        {'id': 12, 'name': 'Instalasi Gawat Darurat'},
        {'id': 13, 'name': 'Instalasi Farmasi'},
      ],
      'employee_types': [
        {'id': 1, 'name': 'Dokter'},
      ],
      'employment_statuses': ['PNS', 'BLU'],
    },
  };

  /// A new employee: every optional text is `null`, the type table is missing
  /// so `employee_types` is empty (the develop server today).
  static const Map<String, dynamic> meSparse = {
    'id': 102,
    'name': null,
    'real_name': null,
    'email': null,
    'phone': null,
    'birth_date': null,
    'gender': null,
    'position': null,
    'nip': null,
    'nik': null,
    'employment_status': null,
    'division': {'id': null, 'name': null},
    'employee_type': {'id': null, 'name': null},
    'sip': {'required': false, 'number': null, 'valid_until': null},
    'active': true,
    'device': {'id': 'DEV-TEST-001', 'bound': true},
    'options': {
      'divisions': [
        {'id': 12, 'name': 'Instalasi Gawat Darurat'},
      ],
      'employee_types': [],
      'employment_statuses': ['PNS'],
    },
  };

  static const Map<String, dynamic> photoNone = {
    'user_photo': null,
    'has_photo': false,
    'photo_url': null,
    'default_photo': 'icon_cowo.png',
  };

  static const Map<String, dynamic> photoUploaded = {
    'user_photo': 'abc.jpg',
    'has_photo': true,
    'photo_url': '/v1/profile/photo/file',
    'default_photo': 'icon_cewe.png',
    'message': 'Foto profil berhasil diperbarui.',
  };

  static const Map<String, dynamic> pinChanged = {
    'status': 'ok',
    'message': 'PIN berhasil diperbarui',
    'revoked_other_sessions': 2,
  };

  static const Map<String, dynamic> schedule = {
    'days': [
      {
        'date': '2026-12-14',
        'source': 'individu',
        'shifts': [
          {
            'shift': 1,
            'start': '2026-12-14T08:00:00',
            'end': '2026-12-14T17:00:00',
          },
        ],
      },
      {
        'date': '2026-12-18',
        'source': 'divisi',
        'shifts': [
          {
            'shift': null,
            'start': '2026-12-18T07:30:00',
            'end': '2026-12-18T11:30:00',
          },
        ],
      },
    ],
  };

  static const Map<String, dynamic> scheduleToday = {
    'status': 'belum',
    'open_since': null,
    'last_scan': null,
    'earliest_checkout': null,
    'schedule': {
      'date': '2026-12-14',
      'source': 'individu',
      'shifts': [
        {
          'shift': 1,
          'start': '2026-12-14T08:00:00',
          'end': '2026-12-14T17:00:00',
        },
      ],
    },
  };

  static const Map<String, dynamic> locations = {
    'locations': [
      {
        'id': 1,
        'name': 'Gedung Utama',
        'lat': -6.175392,
        'lng': 106.827153,
        'radius': 100,
      },
    ],
  };

  static const Map<String, dynamic> scanSuccess = {
    'attendance_id': 5001,
    'status': 'masuk',
    'scanned_at': '2026-12-14T08:02:11',
    'auto_closed': false,
    'message': 'Masuk berhasil',
    'retry_after_seconds': 30,
  };

  static const Map<String, dynamic> attendanceSummary = {
    'days': [
      {
        'date': '2026-12-14',
        'first_in': '2026-12-14T08:02:11',
        'scheduled_end': '2026-12-14T17:00:00',
      },
    ],
    'days_present': 1,
  };

  static const Map<String, dynamic> attendanceHistory = {
    'records': [
      {
        'id': 5001,
        'scanned_at': '2026-12-14T08:02:11',
        'status': 'masuk',
        'type': 'qr',
        'auto_closed': false,
      },
    ],
    'page': 1,
    'per_page': 20,
    'has_more': false,
  };

  static const Map<String, dynamic> leaveTypes = {
    'types': ['Tahunan', 'Sakit', 'Izin'],
  };

  static const Map<String, dynamic> leaveList = {
    'requests': [
      {
        'id': 10,
        'type': 'Izin',
        'start_date': '2026-12-19',
        'end_date': '2026-12-20',
        'reason': 'Urusan keluarga',
        'status': 'Menunggu',
        'rejection_reason': null,
        'created_at': '2026-12-14T13:55:57',
      },
    ],
  };

  static const Map<String, dynamic> leaveSubmit = {
    'id': 11,
    'status': 'Menunggu',
  };

  static Map<String, dynamic> errorBody({
    required String code,
    required String message,
    int? retryAfterSeconds,
    String? reason,
  }) {
    return {
      'code': code,
      'message': message,
      'retry_after_seconds': retryAfterSeconds,
      if (reason != null) 'reason': reason,
    };
  }
}
