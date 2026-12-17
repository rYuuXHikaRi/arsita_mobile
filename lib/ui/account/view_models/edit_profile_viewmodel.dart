import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../data/repositories/profile/profile_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/employee_profile.dart';
import '../../../domain/models/profile_photo.dart';
import '../../../utils/result.dart';
import '../../../utils/wib_time.dart';
import '../../core/strings/error_messages.dart';
import '../account_strings.dart';

/// Active tab inside Edit Profil (`js/account.js:153-163`).
enum EditProfileTab { data, photo }

/// Outcome of an alert triggered by a save/upload/delete action.
final class AccountFeedback {
  const AccountFeedback({
    required this.isSuccess,
    required this.title,
    required this.message,
  });

  final bool isSuccess;
  final String title;
  final String message;
}

/// Optional photo picker callback injected once `image_picker` (CR-T4-4) lands.
typedef PhotoBytesPicker = Future<Uint8List?> Function();

/// Loads the app version string (mockable in tests).
typedef AppVersionLoader = Future<String> Function();

Future<String> defaultAppVersionLoader() async {
  try {
    final info = await PackageInfo.fromPlatform();
    if (info.version.isEmpty) return '';
    return info.buildNumber.isEmpty
        ? info.version
        : '${info.version}+${info.buildNumber}';
  } on Exception {
    return '';
  }
}

/// ViewModel for Edit Profil (`Data Diri` and `Foto Profil` tabs).
///
/// Follows `js/account.js:189-1087` for layout/states and `.agents/docs/api-contract.md`
/// lines 120–134 for server field limits and error handling.
class EditProfileViewModel extends ChangeNotifier {
  EditProfileViewModel({
    required ProfileRepository profileRepository,
    required bool useFakeRepositories,
    PhotoBytesPicker? photoPicker,
    AppVersionLoader? versionLoader,
    DateTime Function()? nowProvider,
    Random? random,
    bool? forcedDemoSipSuccess,
  }) : _profileRepository = profileRepository,
       _useFakeRepositories = useFakeRepositories,
       _photoPicker = photoPicker,
       _versionLoader = versionLoader ?? defaultAppVersionLoader,
       _nowProvider = nowProvider ?? (() => DateTime.now().toUtc()),
       _random = random ?? Random(),
       _forcedDemoSipSuccess = forcedDemoSipSuccess;

  final ProfileRepository _profileRepository;
  final bool _useFakeRepositories;
  final PhotoBytesPicker? _photoPicker;
  final AppVersionLoader _versionLoader;
  final DateTime Function() _nowProvider;
  final Random _random;
  final bool? _forcedDemoSipSuccess;

  static const int maxPhotoBytes = 204800; // 200 KB (`api-contract.md:36`)

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phonePattern = RegExp(r'^[-+().\d\s]*$');
  static final RegExp _nikDigitsPattern = RegExp(r'^[0-9]{16}$');
  static final RegExp _allZerosPattern = RegExp(r'^0+$');
  static final RegExp _controlCharsPattern = RegExp(r'[\u0000-\u001f\u007f]');

  final TextEditingController nameController = TextEditingController();
  final TextEditingController realNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController nikController = TextEditingController();
  final TextEditingController positionController = TextEditingController();
  final TextEditingController nipController = TextEditingController();
  final TextEditingController sipNumberController = TextEditingController();

  EditProfileTab _activeTab = EditProfileTab.data;
  EditProfileTab get activeTab => _activeTab;

  EmployeeProfile? _loadedProfile;
  EmployeeProfile? get loadedProfile => _loadedProfile;

  ProfileOptions get options => _loadedProfile?.options ?? ProfileOptions.empty;

  DateTime? _birthDate;
  DateTime? get birthDate => _birthDate;

  String? _gender;
  String? get gender => _gender;

  int? _divisionId;
  int? get divisionId => _divisionId;

  String? _employmentStatus;
  String? get employmentStatus => _employmentStatus;

  int? _employeeTypeId;
  int? get employeeTypeId => _employeeTypeId;

  DateTime? _sipValidUntil;
  DateTime? get sipValidUntil => _sipValidUntil;

  bool get sipRequired => _loadedProfile?.sipRequired ?? false;
  bool get isDoctorSip => _loadedProfile?.employeeTypeId == 1;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _isSavingSip = false;
  bool get isSavingSip => _isSavingSip;

  bool _isPhotoBusy = false;
  bool get isPhotoBusy => _isPhotoBusy;

  bool get isAnyBusy => _isLoading || _isSaving || _isSavingSip || _isPhotoBusy;

  String? _noticeMessage;
  String? get noticeMessage => _noticeMessage;

  bool _noticeIsError = false;
  bool get noticeIsError => _noticeIsError;

  bool _noticeIsSuccess = false;
  bool get noticeIsSuccess => _noticeIsSuccess;

  String? _sipNoticeMessage;
  String? get sipNoticeMessage => _sipNoticeMessage;

  String? _photoNoticeMessage;
  String? get photoNoticeMessage => _photoNoticeMessage;

  bool _photoNoticeIsError = false;
  bool get photoNoticeIsError => _photoNoticeIsError;

  bool _photoNoticeIsSuccess = false;
  bool get photoNoticeIsSuccess => _photoNoticeIsSuccess;

  ProfilePhoto? _photoState;
  ProfilePhoto? get photoState => _photoState;

  Uint8List? _persistedPhotoBytes;
  Uint8List? _draftPhotoBytes;
  Uint8List? get displayPhotoBytes => _draftPhotoBytes ?? _persistedPhotoBytes;
  bool get hasPhotoDraft => _draftPhotoBytes != null;
  bool get hasCustomPhoto => _photoState?.hasPhoto ?? false;

  bool get isFemaleAvatar =>
      _photoState?.defaultPhoto == 'icon_cewe.png' ||
      _gender == AccountStrings.genderCodeFemale;

  String _appVersion = '';
  String get appVersion => _appVersion;

  final Map<String, String> _fieldErrors = {};
  String? errorFor(String field) => _fieldErrors[field];

  bool _disposed = false;

  DateTime get maxBirthDate {
    final wib = WibTime.toWibWall(_nowProvider());
    return DateTime(wib.year, wib.month, wib.day);
  }

  Future<void> initialize() async {
    await Future.wait([loadProfile(), _loadVersion()]);
  }

  Future<void> _loadVersion() async {
    final version = await _versionLoader();
    if (_disposed || version.isEmpty) return;
    _appVersion = version;
    notifyListeners();
  }

  Future<void> loadProfile() async {
    if (_disposed || isAnyBusy) return;
    _isLoading = true;
    _loadFailed = false;
    _fieldErrors.clear();
    _noticeMessage = AccountStrings.loadingProfile;
    _noticeIsError = false;
    _noticeIsSuccess = false;
    notifyListeners();

    final result = await _profileRepository.loadProfile(forceRefresh: true);
    if (_disposed) return;

    _isLoading = false;
    switch (result) {
      case Ok<EmployeeProfile>(:final value):
        _applyProfile(value);
        _noticeMessage = null;
        _loadFailed = false;
        await _loadPhotoState();
      case Error<EmployeeProfile>(:final error):
        _loadFailed = true;
        _noticeMessage = error is ApiException
            ? ErrorMessages.forException(error)
            : AccountStrings.loadProfileFailed;
        _noticeIsError = true;
        _noticeIsSuccess = false;
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadPhotoState() async {
    final photoResult = await _profileRepository.loadPhoto();
    if (_disposed) return;
    if (photoResult is Ok<ProfilePhoto>) {
      _photoState = photoResult.value;
      if (photoResult.value.hasPhoto) {
        final bytesResult = await _profileRepository.fetchPhotoBytes();
        if (_disposed) return;
        if (bytesResult is Ok<Uint8List>) {
          _persistedPhotoBytes = bytesResult.value;
        }
      } else {
        _persistedPhotoBytes = null;
      }
    }
  }

  void _applyProfile(EmployeeProfile profile) {
    _loadedProfile = profile;
    nameController.text = profile.name;
    realNameController.text = profile.realName ?? '';
    emailController.text = profile.email ?? '';
    phoneController.text = profile.phone ?? '';
    nikController.text = profile.nik ?? '';
    positionController.text = profile.position ?? '';
    nipController.text = profile.nip;
    sipNumberController.text = profile.sipNumber ?? '';
    _birthDate = profile.birthDate;
    _gender = profile.gender;
    _divisionId = profile.divisionId;
    _employmentStatus = profile.employmentStatus;
    _employeeTypeId = profile.employeeTypeId;
    _sipValidUntil = profile.sipValidUntil;
    _sipNoticeMessage = null;
  }

  void switchTab(EditProfileTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  void setBirthDate(DateTime? date) {
    _birthDate = date;
    _clearFieldError(ProfileFields.birthDate);
    notifyListeners();
  }

  void setGender(String? value) {
    _gender = value;
    _clearFieldError(ProfileFields.gender);
    notifyListeners();
  }

  void setDivisionId(int? value) {
    _divisionId = value;
    _clearFieldError(ProfileFields.divisionId);
    notifyListeners();
  }

  void setEmploymentStatus(String? value) {
    _employmentStatus = value;
    _clearFieldError(ProfileFields.employmentStatus);
    notifyListeners();
  }

  void setEmployeeTypeId(int? value) {
    _employeeTypeId = value;
    _clearFieldError(ProfileFields.employeeTypeId);
    notifyListeners();
  }

  void setSipValidUntil(DateTime? date) {
    _sipValidUntil = date;
    _clearFieldError(ProfileFields.sipValidUntil);
    notifyListeners();
  }

  void clearFieldError(String field) {
    if (_fieldErrors.remove(field) != null) {
      notifyListeners();
    }
  }

  void _clearFieldError(String field) {
    _fieldErrors.remove(field);
  }

  Future<AccountFeedback?> saveProfile() async {
    if (_disposed || isAnyBusy || _loadFailed || _loadedProfile == null) {
      return null;
    }

    _fieldErrors.clear();
    if (!_validateForm()) {
      notifyListeners();
      return null;
    }

    final changes = _buildChangedFields(_loadedProfile!);
    if (changes.isEmpty) {
      _noticeMessage = AccountStrings.noProfileChanges;
      _noticeIsError = false;
      _noticeIsSuccess = false;
      notifyListeners();
      return null;
    }

    _isSaving = true;
    _noticeMessage = AccountStrings.savingChanges;
    _noticeIsError = false;
    _noticeIsSuccess = false;
    notifyListeners();

    final result = await _profileRepository.updateProfile(changes);
    if (_disposed) return null;

    _isSaving = false;
    switch (result) {
      case Ok<EmployeeProfile>(:final value):
        _applyProfile(value);
        _noticeMessage = AccountStrings.profileSaved;
        _noticeIsError = false;
        _noticeIsSuccess = true;
        notifyListeners();
        return const AccountFeedback(
          isSuccess: true,
          title: AccountStrings.successTitle,
          message: AccountStrings.profileSaved,
        );
      case Error<EmployeeProfile>(:final error):
        final message = _applySaveError(error);
        _noticeMessage = message;
        _noticeIsError = true;
        _noticeIsSuccess = false;
        notifyListeners();
        return AccountFeedback(
          isSuccess: false,
          title: AccountStrings.profileSaveFailedTitle,
          message: message,
        );
    }
  }

  String _applySaveError(Exception error) {
    if (error is! ApiException) {
      return ErrorMessages.generic;
    }
    if (error.code == ApiErrorCode.validationError &&
        error.field != null &&
        error.message.isNotEmpty) {
      _fieldErrors[error.field!] = error.message;
      return error.message;
    }
    return ErrorMessages.forException(error);
  }

  bool _validateForm() {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      _fieldErrors[ProfileFields.name] = AccountStrings.nameRequiredError;
    } else if (name.length > 200) {
      _fieldErrors[ProfileFields.name] = AccountStrings.nameTooLongError;
    }

    final realName = realNameController.text.trim();
    if (realName.length > 150) {
      _fieldErrors[ProfileFields.realName] =
          AccountStrings.realNameTooLongError;
    }

    final email = emailController.text.trim();
    if (email.isNotEmpty) {
      if (email.length > 50) {
        _fieldErrors[ProfileFields.email] = AccountStrings.emailTooLongError;
      } else if (!_emailPattern.hasMatch(email)) {
        _fieldErrors[ProfileFields.email] = AccountStrings.emailInvalidError;
      }
    }

    final phone = phoneController.text.trim();
    if (phone.isNotEmpty) {
      if (phone.length > 20) {
        _fieldErrors[ProfileFields.phone] = AccountStrings.phoneTooLongError;
      } else if (!_phonePattern.hasMatch(phone)) {
        _fieldErrors[ProfileFields.phone] = AccountStrings.phoneInvalidError;
      }
    }

    final nik = nikController.text.trim();
    if (nik.isNotEmpty &&
        (!_nikDigitsPattern.hasMatch(nik) || _allZerosPattern.hasMatch(nik))) {
      _fieldErrors[ProfileFields.nik] = AccountStrings.nikInvalidError;
    }

    final position = positionController.text.trim();
    if (position.length > 50) {
      _fieldErrors[ProfileFields.position] =
          AccountStrings.positionTooLongError;
    }

    final nip = nipController.text.trim();
    if (nip.length > 50) {
      _fieldErrors[ProfileFields.nip] = AccountStrings.nipTooLongError;
    }

    return _fieldErrors.isEmpty;
  }

  Map<String, Object?> _buildChangedFields(EmployeeProfile current) {
    final changes = <String, Object?>{};

    void checkText(String field, String rawValue, String? currentValue) {
      final trimmed = rawValue.trim();
      final old = (currentValue ?? '').trim();
      if (trimmed != old) {
        changes[field] = trimmed.isEmpty ? null : trimmed;
      }
    }

    checkText(ProfileFields.name, nameController.text, current.name);
    checkText(
      ProfileFields.realName,
      realNameController.text,
      current.realName,
    );
    checkText(ProfileFields.email, emailController.text, current.email);
    checkText(ProfileFields.phone, phoneController.text, current.phone);
    checkText(ProfileFields.nik, nikController.text, current.nik);
    checkText(
      ProfileFields.position,
      positionController.text,
      current.position,
    );
    checkText(ProfileFields.nip, nipController.text, current.nip);

    final formattedBirth = _formatIsoDate(_birthDate);
    final oldBirth = _formatIsoDate(current.birthDate);
    if (formattedBirth != oldBirth) {
      changes[ProfileFields.birthDate] = formattedBirth;
    }

    if (_gender != current.gender) {
      changes[ProfileFields.gender] = _gender;
    }
    if (_divisionId != current.divisionId) {
      changes[ProfileFields.divisionId] = _divisionId;
    }
    if (_employmentStatus != current.employmentStatus) {
      changes[ProfileFields.employmentStatus] = _employmentStatus;
    }
    if (_employeeTypeId != current.employeeTypeId) {
      changes[ProfileFields.employeeTypeId] = _employeeTypeId;
    }

    if (sipRequired) {
      if (!isDoctorSip) {
        checkText(
          ProfileFields.sipNumber,
          sipNumberController.text,
          current.sipNumber,
        );
      }
      final formattedSipUntil = _formatIsoDate(_sipValidUntil);
      final oldSipUntil = _formatIsoDate(current.sipValidUntil);
      if (formattedSipUntil != oldSipUntil) {
        changes[ProfileFields.sipValidUntil] = formattedSipUntil;
      }
    }

    return changes;
  }

  static String? _formatIsoDate(DateTime? date) {
    if (date == null) return null;
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Doctor SIMRS SIP save (`POST /v1/profile/sip`).
  ///
  /// Always `503 SIMRS_UNAVAILABLE` outside demo mode (`api-contract.md:39`).
  /// In demo mode, follows Decision D4 random success or failure.
  Future<AccountFeedback?> saveSimrsSip() async {
    if (_disposed || isAnyBusy || !sipRequired || !isDoctorSip) return null;

    final value = sipNumberController.text.trim();
    if (value.length > 60 || _controlCharsPattern.hasMatch(value)) {
      _fieldErrors[ProfileFields.sipNumber] = AccountStrings.sipTooLongError;
      notifyListeners();
      return null;
    }

    if (!_useFakeRepositories) {
      final pendingMessage = ErrorMessages.forCode(
        ApiErrorCode.simrsUnavailable,
      );
      _sipNoticeMessage = pendingMessage;
      notifyListeners();
      return AccountFeedback(
        isSuccess: false,
        title: AccountStrings.sipFailedTitle,
        message: pendingMessage,
      );
    }

    _isSavingSip = true;
    _sipNoticeMessage = AccountStrings.savingSipNumber;
    notifyListeners();

    final succeeded = _forcedDemoSipSuccess ?? _random.nextBool();
    _isSavingSip = false;

    if (succeeded) {
      _sipNoticeMessage = AccountStrings.sipSaved;
      notifyListeners();
      return const AccountFeedback(
        isSuccess: true,
        title: AccountStrings.sipSavedTitle,
        message: AccountStrings.sipSaved,
      );
    }

    _sipNoticeMessage = AccountStrings.sipSaveFailed;
    notifyListeners();
    return const AccountFeedback(
      isSuccess: false,
      title: AccountStrings.sipFailedTitle,
      message: AccountStrings.sipSaveFailed,
    );
  }

  Future<void> pickPhoto() async {
    if (_disposed || isAnyBusy) return;
    final picker = _photoPicker;
    if (picker == null) {
      _photoNoticeMessage = AccountStrings.photoPickerPending;
      _photoNoticeIsError = true;
      _photoNoticeIsSuccess = false;
      notifyListeners();
      return;
    }

    final Uint8List? picked;
    try {
      picked = await picker();
    } on Exception {
      if (_disposed) return;
      _photoNoticeMessage = AccountStrings.photoPickFailed;
      _photoNoticeIsError = true;
      _photoNoticeIsSuccess = false;
      notifyListeners();
      return;
    }
    if (_disposed || picked == null) return;
    stagePhotoDraft(picked);
  }

  void stagePhotoDraft(Uint8List bytes) {
    if (!_looksLikeJpeg(bytes)) {
      _photoNoticeMessage = AccountStrings.photoInvalid;
      _photoNoticeIsError = true;
      _photoNoticeIsSuccess = false;
      notifyListeners();
      return;
    }
    if (bytes.length > maxPhotoBytes) {
      _photoNoticeMessage = AccountStrings.photoTooLarge;
      _photoNoticeIsError = true;
      _photoNoticeIsSuccess = false;
      notifyListeners();
      return;
    }
    _draftPhotoBytes = bytes;
    _photoNoticeMessage = AccountStrings.photoDraftNotice;
    _photoNoticeIsError = false;
    _photoNoticeIsSuccess = false;
    notifyListeners();
  }

  static bool _looksLikeJpeg(Uint8List bytes) =>
      bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;

  void discardPhotoDraft() {
    if (_isPhotoBusy || _draftPhotoBytes == null) return;
    _draftPhotoBytes = null;
    _photoNoticeMessage = null;
    _photoNoticeIsError = false;
    _photoNoticeIsSuccess = false;
    notifyListeners();
  }

  Future<AccountFeedback?> savePhoto() async {
    final draft = _draftPhotoBytes;
    if (_disposed || isAnyBusy || draft == null) return null;

    _isPhotoBusy = true;
    _photoNoticeMessage = AccountStrings.photoSaving;
    _photoNoticeIsError = false;
    _photoNoticeIsSuccess = false;
    notifyListeners();

    final result = await _profileRepository.uploadPhoto(draft);
    if (_disposed) return null;

    _isPhotoBusy = false;
    switch (result) {
      case Ok<ProfilePhoto>(:final value):
        _photoState = value;
        _persistedPhotoBytes = draft;
        _draftPhotoBytes = null;
        final msg = value.message ?? AccountStrings.photoSaved;
        _photoNoticeMessage = msg;
        _photoNoticeIsError = false;
        _photoNoticeIsSuccess = true;
        notifyListeners();
        return AccountFeedback(
          isSuccess: true,
          title: AccountStrings.successTitle,
          message: msg,
        );
      case Error<ProfilePhoto>(:final error):
        final msg = error is ApiException
            ? ErrorMessages.forException(error)
            : ErrorMessages.generic;
        _photoNoticeMessage = msg;
        _photoNoticeIsError = true;
        _photoNoticeIsSuccess = false;
        notifyListeners();
        return AccountFeedback(
          isSuccess: false,
          title: AccountStrings.photoSaveFailedTitle,
          message: msg,
        );
    }
  }

  Future<AccountFeedback?> deletePhoto() async {
    if (_disposed || isAnyBusy || !hasCustomPhoto) return null;

    _isPhotoBusy = true;
    _photoNoticeMessage = AccountStrings.photoRemoving;
    _photoNoticeIsError = false;
    _photoNoticeIsSuccess = false;
    notifyListeners();

    final result = await _profileRepository.deletePhoto();
    if (_disposed) return null;

    _isPhotoBusy = false;
    switch (result) {
      case Ok<ProfilePhoto>(:final value):
        _photoState = value;
        _persistedPhotoBytes = null;
        _draftPhotoBytes = null;
        final msg = value.message ?? AccountStrings.photoRemoved;
        _photoNoticeMessage = msg;
        _photoNoticeIsError = false;
        _photoNoticeIsSuccess = true;
        notifyListeners();
        return AccountFeedback(
          isSuccess: true,
          title: AccountStrings.successTitle,
          message: msg,
        );
      case Error<ProfilePhoto>(:final error):
        final msg = error is ApiException
            ? ErrorMessages.forException(error)
            : ErrorMessages.generic;
        _photoNoticeMessage = msg;
        _photoNoticeIsError = true;
        _photoNoticeIsSuccess = false;
        notifyListeners();
        return AccountFeedback(
          isSuccess: false,
          title: AccountStrings.photoRemoveFailedTitle,
          message: msg,
        );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    nameController.dispose();
    realNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    nikController.dispose();
    positionController.dispose();
    nipController.dispose();
    sipNumberController.dispose();
    super.dispose();
  }
}
