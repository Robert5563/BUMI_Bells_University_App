class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Bells University';
  static const String appFullName = 'Bells University of Technology';
  static const String appTagline = 'Technology for a Better Tomorrow';
  static const String appMotto = 'Excellence in Learning';

  // University Info
  static const String aboutBells =
      'Bells University of Technology is a private university located in Ota, Ogun State, Nigeria. '
      'Established in 2005, it is one of Nigeria\'s leading private universities with a focus on technology, '
      'science, and innovation. The university is accredited by the National Universities Commission (NUC) '
      'and offers a wide range of undergraduate and postgraduate programmes.';

  static const String universityLocation = 'Km 8, Idiroko Road, Benja Village, Ota, Ogun State, Nigeria';
  static const String universityPhone = '+234 (0) 806 000 0000';
  static const String universityEmail = 'info@bellsuniversity.edu.ng';
  static const String universityWebsite = 'www.bellsuniversity.edu.ng';

  // Auth
  static const String login = 'Sign In';
  static const String register = 'Create Account';
  static const String logout = 'Sign Out';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String verificationId = 'Verification ID';
  static const String verificationIdHint =
      'e.g. 2021/10414 or STF001';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account? ";
  static const String hasAccount = 'Already have an account? ';
  static const String signInHere = 'Sign In';
  static const String registerHere = 'Register';

  // Errors
  static const String invalidVerificationId =
      'Verification ID not found. Please contact the admin.';
  static const String alreadyRegistered =
      'This ID has already been used to register. Contact admin if this is an error.';
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError =
      'Network error. Please check your connection.';
  static const String emailInUse =
      'An account with this email already exists.';
  static const String weakPassword = 'Password must be at least 8 characters.';
  static const String invalidEmail = 'Please enter a valid email address.';
  static const String wrongCredentials =
      'Invalid email or password. Please try again.';
  static const String fieldRequired = 'This field is required.';

  // Roles
  static const String roleStudent = 'Student';
  static const String roleStaff = 'Staff';
  static const String roleSecretary = 'Secretary';
  static const String roleAdmin = 'Admin';
  static const String roleGuest = 'Guest';
  static const String roleHOD = 'HOD';
  static const String roleDean = 'Dean';
  static const String roleLecturer = 'Lecturer';

  // Navigation
  static const String home = 'Home';
  static const String dashboard = 'Dashboard';
  static const String announcements = 'Announcements';
  static const String groups = 'Groups';
  static const String chat = 'Chat';
  static const String profile = 'Profile';
  static const String events = 'Events';
  static const String departments = 'Departments';

  // Navigation
  static const String resources = 'Resources';

  // Firestore Collections
  static const String colAuthorizedUsers = 'authorized_users';
  static const String colUsers = 'users';
  static const String colGroups = 'groups';
  static const String colMessages = 'messages';
  static const String colAnnouncements = 'announcements';
  static const String colEvents = 'events';
  static const String colResources = 'resources';

  // Resource categories
  static const String catLectureNote = 'lecture_note';
  static const String catAssignment = 'assignment';
  static const String catPastQuestion = 'past_question';
  static const String catMemo = 'memo';
  static const String catTimetable = 'timetable';
  static const String catCircular = 'circular';

  static const Map<String, String> resourceCategoryLabels = {
    'lecture_note': 'Lecture Notes',
    'assignment': 'Assignments',
    'past_question': 'Past Questions',
    'memo': 'Memos',
    'timetable': 'Timetables',
    'circular': 'Circulars',
  };

  /// Firestore key → display name for all Bells University departments.
  static const Map<String, String> departmentLabels = {
    'computer_science': 'Computer Science',
    'electrical_engineering': 'Electrical & Electronics Engineering',
    'civil_engineering': 'Civil Engineering',
    'mechanical_engineering': 'Mechanical Engineering',
    'chemical_engineering': 'Chemical Engineering',
    'architecture': 'Architecture',
    'biochemistry': 'Biochemistry',
    'microbiology': 'Microbiology',
    'physics': 'Physics',
    'chemistry': 'Chemistry',
    'mathematics': 'Mathematics',
    'business_administration': 'Business Administration',
    'economics': 'Economics',
    'accounting': 'Accounting',
    'banking_and_finance': 'Banking & Finance',
    'mass_communication': 'Mass Communication',
    'law': 'Law',
    'public_administration': 'Public Administration',
    'sociology': 'Sociology',
  };

  static const List<String> studentLevels = [
    '100L', '200L', '300L', '400L', '500L',
  ];
}
