abstract class AppFailure {
  const AppFailure(this.message);
  final String message;
}

class ServerFailure extends AppFailure {
  const ServerFailure(super.message);
}

class ReportNotFoundFailure extends AppFailure {
  const ReportNotFoundFailure() : super('Report not found');
}

class NetworkFailure extends AppFailure {
  const NetworkFailure()
    : super('No internet connection. Please check your settings.');
}

class AuthFailure extends AppFailure {
  const AuthFailure() : super('You need to be logged in to use this feature.');
}

class QuotaFailure extends AppFailure {
  const QuotaFailure()
    : super('You have reached your limit. Upgrade to Premium!');
}
