import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FarmNet'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FarmNet'**
  String get welcomeMessage;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @roleFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get roleFarmer;

  /// No description provided for @roleBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get roleBuyer;

  /// No description provided for @roleTransporter.
  ///
  /// In en, this message translates to:
  /// **'Transporter'**
  String get roleTransporter;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @farmDetails.
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get farmDetails;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @accountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get accountInfo;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @addressBook.
  ///
  /// In en, this message translates to:
  /// **'My Address Book'**
  String get addressBook;

  /// No description provided for @roleSpecifics.
  ///
  /// In en, this message translates to:
  /// **'Role Specifics'**
  String get roleSpecifics;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @switchRole.
  ///
  /// In en, this message translates to:
  /// **'Switch Role'**
  String get switchRole;

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditions;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @farmDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your farm info'**
  String get farmDetailsSubtitle;

  /// No description provided for @switchRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change between Farmer, Buyer, or Transporter'**
  String get switchRoleSubtitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @enterVal.
  ///
  /// In en, this message translates to:
  /// **'Enter {value}'**
  String enterVal(Object value);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signupTitle;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @editPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit Personal Details'**
  String get editPersonalDetails;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @myHarvest.
  ///
  /// In en, this message translates to:
  /// **'My Harvest'**
  String get myHarvest;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @addListing.
  ///
  /// In en, this message translates to:
  /// **'Add Listing'**
  String get addListing;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'available'**
  String get available;

  /// No description provided for @currencyRs.
  ///
  /// In en, this message translates to:
  /// **'LKR'**
  String get currencyRs;

  /// No description provided for @perKg.
  ///
  /// In en, this message translates to:
  /// **'/kg'**
  String get perKg;

  /// No description provided for @farmerDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Farmer Dashboard'**
  String get farmerDashboardTitle;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get totalSales;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @labelTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get labelTotal;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get statusPending;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'ACCEPTED'**
  String get statusAccepted;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'REJECTED'**
  String get statusRejected;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get statusCompleted;

  /// No description provided for @statusInTransit.
  ///
  /// In en, this message translates to:
  /// **'IN TRANSIT'**
  String get statusInTransit;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'DELIVERED'**
  String get statusDelivered;

  /// No description provided for @marketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplaceTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search items (e.g. Carrot)'**
  String get searchHint;

  /// No description provided for @myCart.
  ///
  /// In en, this message translates to:
  /// **'My Cart'**
  String get myCart;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @orderHistory.
  ///
  /// In en, this message translates to:
  /// **'Order History'**
  String get orderHistory;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @catVegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get catVegetables;

  /// No description provided for @catFruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get catFruits;

  /// No description provided for @catGrains.
  ///
  /// In en, this message translates to:
  /// **'Grains'**
  String get catGrains;

  /// No description provided for @catSpices.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get catSpices;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catAll;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noDataFound;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @noListings.
  ///
  /// In en, this message translates to:
  /// **'No listings added yet'**
  String get noListings;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @labelAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get labelAvailable;

  /// No description provided for @labelMinOrder.
  ///
  /// In en, this message translates to:
  /// **'Min Order'**
  String get labelMinOrder;

  /// No description provided for @labelHarvested.
  ///
  /// In en, this message translates to:
  /// **'Harvested'**
  String get labelHarvested;

  /// No description provided for @labelExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get labelExpires;

  /// No description provided for @labelDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get labelDescription;

  /// No description provided for @titlePlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get titlePlaceOrder;

  /// No description provided for @labelQuantityKg.
  ///
  /// In en, this message translates to:
  /// **'Quantity (kg)'**
  String get labelQuantityKg;

  /// No description provided for @labelDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get labelDeliveryAddress;

  /// No description provided for @labelPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get labelPaymentMethod;

  /// No description provided for @paymentCOD.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get paymentCOD;

  /// No description provided for @btnConfirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get btnConfirmOrder;

  /// No description provided for @msgOrderHistoryIntro.
  ///
  /// In en, this message translates to:
  /// **'Your past and current orders will be listed here'**
  String get msgOrderHistoryIntro;

  /// No description provided for @labelTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get labelTotalPrice;

  /// No description provided for @errEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter quantity'**
  String get errEnterQuantity;

  /// No description provided for @errRequiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errRequiredField;

  /// No description provided for @errInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get errInvalidPhone;

  /// No description provided for @msgOrderPlacedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order placed successfully!'**
  String get msgOrderPlacedSuccess;

  /// No description provided for @msgListingAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Listing added successfully!'**
  String get msgListingAddedSuccess;

  /// No description provided for @msgProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get msgProfileUpdated;

  /// No description provided for @msgProcessingOrder.
  ///
  /// In en, this message translates to:
  /// **'Processing Order...'**
  String get msgProcessingOrder;

  /// No description provided for @errSelectDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery address'**
  String get errSelectDeliveryAddress;

  /// No description provided for @errSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one image'**
  String get errSelectImage;

  /// No description provided for @errSelectHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a harvest date'**
  String get errSelectHarvestDate;

  /// No description provided for @errSelectExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Please select an expiry date'**
  String get errSelectExpiryDate;

  /// No description provided for @errSelectProduct.
  ///
  /// In en, this message translates to:
  /// **'Please select a product'**
  String get errSelectProduct;

  /// No description provided for @transporterDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Transporter Dashboard'**
  String get transporterDashboardTitle;

  /// No description provided for @availableJobs.
  ///
  /// In en, this message translates to:
  /// **'Available Jobs'**
  String get availableJobs;

  /// No description provided for @myJobs.
  ///
  /// In en, this message translates to:
  /// **'My Jobs'**
  String get myJobs;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get vehicleDetails;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @btnAcceptJob.
  ///
  /// In en, this message translates to:
  /// **'Accept Job'**
  String get btnAcceptJob;

  /// No description provided for @btnStartTrip.
  ///
  /// In en, this message translates to:
  /// **'Start Trip'**
  String get btnStartTrip;

  /// No description provided for @btnPickUp.
  ///
  /// In en, this message translates to:
  /// **'Pick Up Goods'**
  String get btnPickUp;

  /// No description provided for @btnDeliver.
  ///
  /// In en, this message translates to:
  /// **'Mark as Delivered'**
  String get btnDeliver;

  /// No description provided for @locationFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get locationFrom;

  /// No description provided for @locationTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get locationTo;

  /// No description provided for @statusSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for Driver'**
  String get statusSearching;

  /// No description provided for @statusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get statusAssigned;

  /// No description provided for @filterByDistrict.
  ///
  /// In en, this message translates to:
  /// **'Filter by District'**
  String get filterByDistrict;

  /// No description provided for @btnApplySave.
  ///
  /// In en, this message translates to:
  /// **'Apply & Save'**
  String get btnApplySave;

  /// No description provided for @distAmpara.
  ///
  /// In en, this message translates to:
  /// **'Ampara'**
  String get distAmpara;

  /// No description provided for @distAnuradhapura.
  ///
  /// In en, this message translates to:
  /// **'Anuradhapura'**
  String get distAnuradhapura;

  /// No description provided for @distBadulla.
  ///
  /// In en, this message translates to:
  /// **'Badulla'**
  String get distBadulla;

  /// No description provided for @distBatticaloa.
  ///
  /// In en, this message translates to:
  /// **'Batticaloa'**
  String get distBatticaloa;

  /// No description provided for @distColombo.
  ///
  /// In en, this message translates to:
  /// **'Colombo'**
  String get distColombo;

  /// No description provided for @distGalle.
  ///
  /// In en, this message translates to:
  /// **'Galle'**
  String get distGalle;

  /// No description provided for @distGampaha.
  ///
  /// In en, this message translates to:
  /// **'Gampaha'**
  String get distGampaha;

  /// No description provided for @distHambantota.
  ///
  /// In en, this message translates to:
  /// **'Hambantota'**
  String get distHambantota;

  /// No description provided for @distJaffna.
  ///
  /// In en, this message translates to:
  /// **'Jaffna'**
  String get distJaffna;

  /// No description provided for @distKalutara.
  ///
  /// In en, this message translates to:
  /// **'Kalutara'**
  String get distKalutara;

  /// No description provided for @distKandy.
  ///
  /// In en, this message translates to:
  /// **'Kandy'**
  String get distKandy;

  /// No description provided for @distKegalle.
  ///
  /// In en, this message translates to:
  /// **'Kegalle'**
  String get distKegalle;

  /// No description provided for @distKilinochchi.
  ///
  /// In en, this message translates to:
  /// **'Kilinochchi'**
  String get distKilinochchi;

  /// No description provided for @distKurunegala.
  ///
  /// In en, this message translates to:
  /// **'Kurunegala'**
  String get distKurunegala;

  /// No description provided for @distMannar.
  ///
  /// In en, this message translates to:
  /// **'Mannar'**
  String get distMannar;

  /// No description provided for @distMatale.
  ///
  /// In en, this message translates to:
  /// **'Matale'**
  String get distMatale;

  /// No description provided for @distMatara.
  ///
  /// In en, this message translates to:
  /// **'Matara'**
  String get distMatara;

  /// No description provided for @distMonaragala.
  ///
  /// In en, this message translates to:
  /// **'Monaragala'**
  String get distMonaragala;

  /// No description provided for @distMullaitivu.
  ///
  /// In en, this message translates to:
  /// **'Mullaitivu'**
  String get distMullaitivu;

  /// No description provided for @distNuwaraEliya.
  ///
  /// In en, this message translates to:
  /// **'Nuwara Eliya'**
  String get distNuwaraEliya;

  /// No description provided for @distPolonnaruwa.
  ///
  /// In en, this message translates to:
  /// **'Polonnaruwa'**
  String get distPolonnaruwa;

  /// No description provided for @distPuttalam.
  ///
  /// In en, this message translates to:
  /// **'Puttalam'**
  String get distPuttalam;

  /// No description provided for @distRatnapura.
  ///
  /// In en, this message translates to:
  /// **'Ratnapura'**
  String get distRatnapura;

  /// No description provided for @distTrincomalee.
  ///
  /// In en, this message translates to:
  /// **'Trincomalee'**
  String get distTrincomalee;

  /// No description provided for @distVavuniya.
  ///
  /// In en, this message translates to:
  /// **'Vavuniya'**
  String get distVavuniya;

  /// No description provided for @labelAllDistricts.
  ///
  /// In en, this message translates to:
  /// **'All Districts'**
  String get labelAllDistricts;

  /// No description provided for @vehThreeWheeler.
  ///
  /// In en, this message translates to:
  /// **'Three Wheeler'**
  String get vehThreeWheeler;

  /// No description provided for @vehLorry.
  ///
  /// In en, this message translates to:
  /// **'Lorry'**
  String get vehLorry;

  /// No description provided for @vehVan.
  ///
  /// In en, this message translates to:
  /// **'Van'**
  String get vehVan;

  /// No description provided for @vehTruck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get vehTruck;

  /// No description provided for @vehBike.
  ///
  /// In en, this message translates to:
  /// **'Motorbike'**
  String get vehBike;

  /// No description provided for @districtsSelected.
  ///
  /// In en, this message translates to:
  /// **'Districts Selected'**
  String get districtsSelected;

  /// No description provided for @titleChooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose your Role'**
  String get titleChooseRole;

  /// No description provided for @subtitleHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How will you use FarmNet?'**
  String get subtitleHowToUse;

  /// No description provided for @searchOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by item name...'**
  String get searchOrdersHint;

  /// No description provided for @filterDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by Date'**
  String get filterDate;

  /// No description provided for @headerToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get headerToday;

  /// No description provided for @headerYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get headerYesterday;

  /// No description provided for @btnCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get btnCancelOrder;

  /// No description provided for @statusCancelledByBuyer.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED (BY YOU)'**
  String get statusCancelledByBuyer;

  /// No description provided for @dialogCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order?'**
  String get dialogCancelTitle;

  /// No description provided for @dialogCancelContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this order?'**
  String get dialogCancelContent;

  /// No description provided for @msgOrderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled successfully'**
  String get msgOrderCancelled;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
