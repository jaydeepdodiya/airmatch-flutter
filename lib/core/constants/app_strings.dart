/// All user-visible text — no hardcoded strings in widgets.
abstract final class AppStrings {
  // App
  static const appName = 'AirMatch';
  static const tagline = 'Share rides from the airport';

  // Auth
  static const continueWithGoogle = 'Continue with Google';
  static const orUseEmail = 'or use email';
  static const displayName = 'Display name';
  static const email = 'Email';
  static const password = 'Password';
  static const signIn = 'Sign in';
  static const createAccount = 'Create account';
  static const alreadyHaveAccount = 'Already have an account? Sign in';
  static const newHereCreateAccount = 'New here? Create an account';
  static const signOut = 'Sign out';
  static const firebaseNotConfigured =
      'Firebase is not configured yet.\nRun: flutterfire configure';
  static const continueAsDemo = 'Continue as Demo';
  static const demoAuthHint =
      'Local dev only — backend must have SKIP_AUTH=true';

  // Home
  static const activeTrips = 'Active Trips';
  static const newTrip = 'New Trip';
  static const noTripsYet =
      'No trips yet. Tap "New Trip" to create your first airport ride intent.';
  static const failedToLoadTrips = 'Failed to load trips';
  static const backendLabel = 'Backend: Node.js Express';
  static const apiConnecting = 'Connecting to API...';
  static const apiChecking = 'Checking API';
  static String apiConnected(String service) => 'API connected ($service)';
  static const apiOffline = 'API offline';

  // Trips
  static const createTrip = 'Create Trip';
  static const publishTrip = 'Publish Trip';
  static const airportIata = 'Airport (IATA)';
  static const terminal = 'Terminal';
  static const arrivalTime = 'Arrival time';
  static const destination = 'Destination';
  static const latitude = 'Latitude';
  static const longitude = 'Longitude';
  static const partySize = 'Party size';
  static const luggage = 'Luggage';
  static const vehicle = 'Vehicle';
  static const carryOn = 'Carry-on';
  static const checked = 'Checked';
  static const economy = 'Economy';
  static const xl = 'XL';
  static const premium = 'Premium';
  static const matches = 'Matches';
  static String matchesFor(String airport) => 'Matches for $airport';
  static const noMatchesYet = 'No compatible matches yet. Check back later!';
  static String passengerCount(int n) => '$n passenger${n == 1 ? '' : 's'}';

  // Settings
  static const settings = 'Settings';
  static const appearance = 'Appearance';
  static const themeLight = 'Light';
  static const themeDark = 'Dark';
  static const themeSystem = 'System default';
  static const themeDescription = 'Choose how AirMatch looks on your device';

  // Validation
  static const required = 'Required';
  static const invalidEmail = 'Invalid email';
  static const passwordMinLength = 'Min 6 characters';
  static const airportCodeHint = 'Use 3-letter code';

  // Errors
  static const retry = 'Retry';

  // Maps
  static const pickDestination = 'Pick destination';
  static const searchDestination = 'Search address or place';
  static const selectedDestination = 'Selected destination';
  static const tapMapOrSearch = 'Tap the map or search to choose a spot';
  static const confirmDestination = 'Confirm destination';
  static const tapToPickDestination = 'Tap to pick on map';
  static const changeDestination = 'Change';
  static const mapsNotConfigured =
      'Google Maps API key is not set. Add GOOGLE_MAPS_API_KEY via '
      '--dart-define and native config, or enter coordinates manually.';
  static const locationPermissionTitle = 'Use your location?';
  static const locationPermissionMessage =
      'AirMatch uses your location to center the map near you while picking a destination.';
  static const cancel = 'Cancel';
  static const continueLabel = 'Continue';

  // Profile
  static const profile = 'Profile';
  static const onboardingTitle = 'Complete your profile';
  static const onboardingSubtitle =
      'Help other travelers recognize you and find compatible matches.';
  static const languages = 'Languages you speak';
  static const languagesHint = 'Select at least one language';
  static const completeProfile = 'Complete profile';
  static const saveProfile = 'Save profile';
  static const profileSaved = 'Profile saved';
  static const verified = 'Verified';
  static const selectAtLeastOneLanguage = 'Select at least one language';
  static const failedToLoadProfile = 'Failed to load profile';

  // Match requests
  static const matchRequests = 'Match Requests';
  static const matchRequest = 'Match request';
  static const matchDetail = 'Match detail';
  static const tabPending = 'Pending';
  static const tabAccepted = 'Accepted';
  static const requestMatch = 'Request match';
  static const matchRequested = 'Requested';
  static const acceptMatch = 'Accept match';
  static const declineMatch = 'Decline';
  static const incomingRequest = 'Incoming request';
  static const outgoingRequest = 'Waiting for response';
  static const incomingRequestDetail =
      'This traveler wants to share a ride with you.';
  static const outgoingRequestDetail =
      'Your request was sent. You will see updates here.';
  static const compatibilityScore = 'Compatibility';
  static const statusPending = 'Pending';
  static const statusAccepted = 'Accepted — chat unlocked';
  static const statusDeclined = 'Declined';
  static const noPendingMatches = 'No pending match requests.';
  static const noAcceptedMatches = 'No accepted matches yet.';
  static const failedToLoadMatches = 'Failed to load match requests';
  static const matchRequestSent = 'Match request sent';

  // Chat
  static const chat = 'Chat';
  static const openChat = 'Open chat';
  static const loadingChat = 'Connecting to chat…';
  static const chatEmptyHint =
      'Say hi and coordinate your pickup.\nMessages update live.';
  static const chatInputHint = 'Type a message';
  static const chatUnavailable = 'Chat is unavailable for this match';
}
