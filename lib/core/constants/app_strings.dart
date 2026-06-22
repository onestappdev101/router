abstract final class AppStrings {
  // App
  static const String appName = 'RouterHub';
  static const String appTagline = 'Control every router, from one place.';

  // Welcome
  static const String welcomeTitle = 'Welcome to RouterHub';
  static const String welcomeSubtitle =
      'Detect, manage, and configure any router from a single unified interface.';
  static const String getStarted = 'Get Started';

  // Onboarding
  static const String onboardingSkip = 'Skip';
  static const String onboardingNext = 'Next';
  static const String onboardingDone = 'Get Started';
  static const String onboarding1Title = 'Universal Router Support';
  static const String onboarding1Desc =
      'Supports TP-Link, Huawei, ASUS, OpenWrt, MikroTik and more — all from one app.';
  static const String onboarding2Title = 'Smart Auto-Discovery';
  static const String onboarding2Desc =
      'Automatically scans your network to find and identify your router in seconds.';
  static const String onboarding3Title = 'Secure & Private';
  static const String onboarding3Desc =
      'Credentials are stored in your device\'s secure enclave. Nothing leaves your network.';

  // Setup
  static const String setupTitle = 'Router Setup';
  static const String setupBrandTitle = 'Select Your Router Brand';
  static const String setupBrandSubtitle = 'Choose the brand of your router to continue.';
  static const String setupFirmwareTitle = 'Select Firmware Type';
  static const String setupFirmwareSubtitle =
      'Which firmware is running on your router?';
  static const String setupDiscoveryTitle = 'Discovering Router';
  static const String setupDiscoverySubtitle =
      'Scanning your network for a connected router...';
  static const String setupFingerprintTitle = 'Identifying Router';
  static const String setupFingerprintSubtitle =
      'Analyzing router signature to load the correct driver.';
  static const String setupDriverTitle = 'Driver Selected';
  static const String setupDriverSubtitle =
      'The optimal driver has been loaded for your router.';
  static const String setupLoginTitle = 'Login to Router';
  static const String setupLoginSubtitle =
      'Enter your router admin credentials.';
  static const String next = 'Next';
  static const String back = 'Back';
  static const String connect = 'Connect';
  static const String connecting = 'Connecting...';
  static const String retry = 'Retry';
  static const String cancel = 'Cancel';

  // Discovery status
  static const String discoveryCheckingGateway = 'Checking default gateway...';
  static const String discoveryGatewayFound = 'Gateway found';
  static const String discoverySubnetScan = 'Scanning subnet...';
  static const String discoveryHostnameScan = 'Trying known hostnames...';
  static const String discoveryFailed = 'No router found on this network.';
  static const String discoverySuccess = 'Router detected!';

  // Auth
  static const String usernameLabel = 'Username';
  static const String passwordLabel = 'Password';
  static const String usernamePlaceholder = 'admin';
  static const String passwordPlaceholder = 'Enter router password';
  static const String authMethodBasic = 'Basic Auth';
  static const String authMethodDigest = 'Digest Auth';
  static const String authMethodCookie = 'Session Cookie';
  static const String authMethodBearer = 'Bearer Token';
  static const String authFailed = 'Authentication failed. Check your credentials.';
  static const String authLocked = 'Account locked. Try again later.';
  static const String attemptsRemaining = 'attempts remaining';
  static const String captchaRequired = 'CAPTCHA required — open in browser';
  static const String certWarning = 'Self-signed certificate detected';
  static const String trustCert = 'Trust & Continue';

  // Dashboard
  static const String dashboardTitle = 'Dashboard';
  static const String wifiCardTitle = 'Wi-Fi';
  static const String internetCardTitle = 'Internet';
  static const String devicesCardTitle = 'Connected Devices';
  static const String adminCardTitle = 'Administration';
  static const String ssidLabel = 'Network Name (SSID)';
  static const String passwordLabel2 = 'Wi-Fi Password';
  static const String securityLabel = 'Security';
  static const String channelLabel = 'Channel';
  static const String wanStatusLabel = 'WAN Status';
  static const String publicIpLabel = 'Public IP';
  static const String uptimeLabel = 'Uptime';
  static const String firmwareLabel = 'Firmware Version';
  static const String rebootLabel = 'Reboot Router';
  static const String rebootConfirm = 'Reboot this router?';
  static const String rebootConfirmMessage =
      'The router will restart. This will interrupt internet access for 30–60 seconds.';
  static const String rebootNow = 'Reboot Now';
  static const String deviceCount = 'devices connected';
  static const String online = 'Online';
  static const String offline = 'Offline';
  static const String limitedMode = 'Limited Mode';
  static const String unknownDevice = 'Unknown Device';

  // Fallback / Error
  static const String fallbackTitle = 'Something Went Wrong';
  static const String fallbackRetry = 'Retry';
  static const String fallbackManualEntry = 'Enter Manually';
  static const String fallbackGenericMode = 'Try Generic Mode';
  static const String fallbackOpenBrowser = 'Open in Browser';
  static const String fallbackReportIssue = 'Report Issue';
  static const String manualEntryTitle = 'Manual Router Entry';
  static const String manualIpLabel = 'Router IP Address';
  static const String manualPortLabel = 'Port (default: 80)';
  static const String manualIpPlaceholder = '192.168.1.1';

  // Error codes (user-friendly)
  static const Map<String, String> errorMessages = {
    'NO_ROUTER_FOUND': 'No router was found on your network.',
    'CONNECTION_TIMEOUT': 'Connection to router timed out.',
    'UNREACHABLE': 'Router is unreachable at the detected address.',
    'FINGERPRINT_FAILED': 'Could not identify the router model.',
    'NO_MATCHING_DRIVER': 'No driver found for this router.',
    'AUTH_FAILED': 'Login failed. Please check your credentials.',
    'AUTH_LOCKED': 'Account is temporarily locked.',
    'AUTH_TIMEOUT': 'Authentication timed out.',
    'SESSION_EXPIRED': 'Session expired. Please log in again.',
    'SESSION_EXPIRED_NO_CREDENTIALS': 'Session expired and no credentials are saved.',
  };

  // Bottom navigation
  static const String navDashboard = 'Dashboard';
  static const String navDevices = 'Devices';
  static const String navSettings = 'Settings';
  static const String navProfile = 'Profile';

  // Tabs & sections
  static const String brand = 'Brand';
  static const String firmware = 'Firmware';
  static const String discovery = 'Discovery';
  static const String login = 'Login';
  static const String fingerprint = 'Identify';
  static const String driver = 'Driver';
}
