abstract class Failure {
  const Failure(this.message);
  final String message;
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure()
    : super('No internet connection. Please check your settings.');
}

class AuthFailure extends Failure {
  const AuthFailure()
    : super('You need to be logged in to use this feature.');
}

class QuotaFailure extends Failure {
  const QuotaFailure()
    : super('You have reached your limit. Upgrade to Premium!');
}
