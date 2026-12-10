// Version hors navigateur (tests VM) du pont navigateur : valeurs neutres.

bool get isBrowserOnline => true;

Stream<bool> get browserOnlineChanges => const Stream<bool>.empty();

bool get isAppUpdateReady => false;

Stream<void> get appUpdateReadyEvents => const Stream<void>.empty();

void applyAppUpdate() {}

void rememberLanguage(String code) {}
