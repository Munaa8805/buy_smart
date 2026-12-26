import '../models/account.dart';
import '../models/product.dart';

/// The seams a real backend plugs into. `local_repositories.dart` holds the
/// on-device versions the app uses today.
abstract interface class ProductRepository {
  Future<List<Product>> fetchProducts();
}

abstract interface class AuthRepository {
  Future<AppUser?> currentUser();
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  });
  Future<void> signOut();
}

abstract interface class AccountRepository {
  /// Loads the data for [email], or for the guest session when null.
  Future<AccountData> load(String? email);
  Future<void> save(String? email, AccountData data);
}

abstract interface class PaymentGateway {
  /// Completes when the charge succeeds; throws if it fails.
  Future<void> charge({required int cents, required PaymentCard card});
}
