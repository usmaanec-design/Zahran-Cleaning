import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @driverManagement.
  ///
  /// In en, this message translates to:
  /// **'Driver Management'**
  String get driverManagement;

  /// No description provided for @addDriver.
  ///
  /// In en, this message translates to:
  /// **'Add Driver'**
  String get addDriver;

  /// No description provided for @editDriver.
  ///
  /// In en, this message translates to:
  /// **'Edit Driver'**
  String get editDriver;

  /// No description provided for @driverName.
  ///
  /// In en, this message translates to:
  /// **'Driver Name'**
  String get driverName;

  /// No description provided for @driverArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get driverArea;

  /// No description provided for @iqamaNumber.
  ///
  /// In en, this message translates to:
  /// **'Iqama Number'**
  String get iqamaNumber;

  /// No description provided for @totalWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Total Work Days'**
  String get totalWorkDays;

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

  /// No description provided for @noDriversAdded.
  ///
  /// In en, this message translates to:
  /// **'No drivers added yet. Tap \'+\' to add one.'**
  String get noDriversAdded;

  /// No description provided for @supervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get supervisor;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @adminPanelLogin.
  ///
  /// In en, this message translates to:
  /// **'Admin Panel Login'**
  String get adminPanelLogin;

  /// No description provided for @enterPasswordToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please enter the admin password to continue.'**
  String get enterPasswordToContinue;

  /// No description provided for @adminPassword.
  ///
  /// In en, this message translates to:
  /// **'Admin Password'**
  String get adminPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @incorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get incorrectPassword;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @supervisorsSummary.
  ///
  /// In en, this message translates to:
  /// **'Supervisors Summary'**
  String get supervisorsSummary;

  /// No description provided for @totalSupervisors.
  ///
  /// In en, this message translates to:
  /// **'Total Supervisors'**
  String get totalSupervisors;

  /// No description provided for @allSupervisors.
  ///
  /// In en, this message translates to:
  /// **'All Supervisors'**
  String get allSupervisors;

  /// No description provided for @supervisorDetails.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Details'**
  String get supervisorDetails;

  /// No description provided for @foremenSummary.
  ///
  /// In en, this message translates to:
  /// **'Foremen Summary'**
  String get foremenSummary;

  /// No description provided for @totalForemen.
  ///
  /// In en, this message translates to:
  /// **'Total Foremen'**
  String get totalForemen;

  /// No description provided for @vehiclesSummary.
  ///
  /// In en, this message translates to:
  /// **'Vehicles Summary'**
  String get vehiclesSummary;

  /// No description provided for @totalVehicles.
  ///
  /// In en, this message translates to:
  /// **'Total Vehicles'**
  String get totalVehicles;

  /// No description provided for @inWorkshop.
  ///
  /// In en, this message translates to:
  /// **'In Workshop?'**
  String get inWorkshop;

  /// No description provided for @driversSummary.
  ///
  /// In en, this message translates to:
  /// **'Drivers Summary'**
  String get driversSummary;

  /// No description provided for @totalDrivers.
  ///
  /// In en, this message translates to:
  /// **'Total Drivers'**
  String get totalDrivers;

  /// No description provided for @foremen.
  ///
  /// In en, this message translates to:
  /// **'Foremen'**
  String get foremen;

  /// No description provided for @vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicles;

  /// No description provided for @labour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get labour;

  /// No description provided for @attendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance Summary'**
  String get attendanceSummary;

  /// No description provided for @complaintsHandled.
  ///
  /// In en, this message translates to:
  /// **'Complaints Handled'**
  String get complaintsHandled;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @manageInventory.
  ///
  /// In en, this message translates to:
  /// **'Manage Inventory'**
  String get manageInventory;

  /// No description provided for @addNewItem.
  ///
  /// In en, this message translates to:
  /// **'Add New Item'**
  String get addNewItem;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItem;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @manageSupervisors.
  ///
  /// In en, this message translates to:
  /// **'Manage Supervisors'**
  String get manageSupervisors;

  /// No description provided for @searchBySupervisorOrArea.
  ///
  /// In en, this message translates to:
  /// **'Search by Supervisor or Area...'**
  String get searchBySupervisorOrArea;

  /// No description provided for @editSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Edit Supervisor'**
  String get editSupervisor;

  /// No description provided for @addNewSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Add New Supervisor'**
  String get addNewSupervisor;

  /// No description provided for @supervisorName.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Name'**
  String get supervisorName;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @noSupervisorsFound.
  ///
  /// In en, this message translates to:
  /// **'No supervisors found. Please add one.'**
  String get noSupervisorsFound;

  /// No description provided for @foreman.
  ///
  /// In en, this message translates to:
  /// **'Foreman'**
  String get foreman;

  /// No description provided for @manageForemen.
  ///
  /// In en, this message translates to:
  /// **'Manage Foremen'**
  String get manageForemen;

  /// No description provided for @searchByForemanOrSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Search by Foreman or Supervisor...'**
  String get searchByForemanOrSupervisor;

  /// No description provided for @editForeman.
  ///
  /// In en, this message translates to:
  /// **'Edit Foreman'**
  String get editForeman;

  /// No description provided for @addNewForeman.
  ///
  /// In en, this message translates to:
  /// **'Add New Foreman'**
  String get addNewForeman;

  /// No description provided for @foremanName.
  ///
  /// In en, this message translates to:
  /// **'Foreman\'s Name'**
  String get foremanName;

  /// No description provided for @assignSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Assign Supervisor'**
  String get assignSupervisor;

  /// No description provided for @noForemenFound.
  ///
  /// In en, this message translates to:
  /// **'No foremen found. Please add one.'**
  String get noForemenFound;

  /// No description provided for @roundNumber.
  ///
  /// In en, this message translates to:
  /// **'Round Number'**
  String get roundNumber;

  /// No description provided for @totalAssignedLabour.
  ///
  /// In en, this message translates to:
  /// **'Total Assigned Labour'**
  String get totalAssignedLabour;

  /// No description provided for @totalAssignedVehicles.
  ///
  /// In en, this message translates to:
  /// **'Total Assigned Vehicles'**
  String get totalAssignedVehicles;

  /// No description provided for @vehicleDoorNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Door Number'**
  String get vehicleDoorNumber;

  /// No description provided for @assignedInventory.
  ///
  /// In en, this message translates to:
  /// **'Assigned Inventory'**
  String get assignedInventory;

  /// No description provided for @addNewInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Add New Inventory Item'**
  String get addNewInventoryItem;

  /// No description provided for @addInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Add Inventory Item'**
  String get addInventoryItem;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @manageVehicles.
  ///
  /// In en, this message translates to:
  /// **'Manage Vehicles'**
  String get manageVehicles;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add New Vehicle'**
  String get addVehicle;

  /// No description provided for @editVehicle.
  ///
  /// In en, this message translates to:
  /// **'Edit Vehicle'**
  String get editVehicle;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Type'**
  String get vehicleType;

  /// No description provided for @doorNumber.
  ///
  /// In en, this message translates to:
  /// **'Door Number'**
  String get doorNumber;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate Number'**
  String get plateNumber;

  /// No description provided for @vehicleWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Weight (Kg)'**
  String get vehicleWeightKg;

  /// No description provided for @workshopStatus.
  ///
  /// In en, this message translates to:
  /// **'Workshop Status'**
  String get workshopStatus;

  /// No description provided for @assignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get assignment;

  /// No description provided for @assignDriver.
  ///
  /// In en, this message translates to:
  /// **'Assign Driver'**
  String get assignDriver;

  /// No description provided for @assignForeman.
  ///
  /// In en, this message translates to:
  /// **'Assign Foreman'**
  String get assignForeman;

  /// No description provided for @noVehiclesFound.
  ///
  /// In en, this message translates to:
  /// **'No vehicles found. Tap \'+\' to add one.'**
  String get noVehiclesFound;

  /// No description provided for @driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// No description provided for @manageDrivers.
  ///
  /// In en, this message translates to:
  /// **'Manage Drivers'**
  String get manageDrivers;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @manageAttendance.
  ///
  /// In en, this message translates to:
  /// **'Manage Attendance'**
  String get manageAttendance;

  /// No description provided for @markAttendanceForSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance for Supervisor'**
  String get markAttendanceForSupervisor;

  /// No description provided for @viewAttendanceSheet.
  ///
  /// In en, this message translates to:
  /// **'View Attendance Sheet'**
  String get viewAttendanceSheet;

  /// No description provided for @markAttendancePanel.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance Panel'**
  String get markAttendancePanel;

  /// No description provided for @noSupervisorsFoundCta.
  ///
  /// In en, this message translates to:
  /// **'No supervisors found. Please add supervisors first.'**
  String get noSupervisorsFoundCta;

  /// No description provided for @mark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mark;

  /// No description provided for @marked.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get marked;

  /// No description provided for @attendanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Attendance Sheet'**
  String get attendanceSheet;

  /// No description provided for @noAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'No attendance records found'**
  String get noAttendanceRecords;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get viewOnMap;

  /// No description provided for @complaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get complaints;

  /// No description provided for @manageComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints Management'**
  String get manageComplaints;

  /// No description provided for @individualComplaintTracking.
  ///
  /// In en, this message translates to:
  /// **'Individual Complaint Tracking'**
  String get individualComplaintTracking;

  /// No description provided for @reportsAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Reports & Analysis'**
  String get reportsAnalysis;

  /// No description provided for @amanaComplaints.
  ///
  /// In en, this message translates to:
  /// **'Amana Complaints'**
  String get amanaComplaints;

  /// No description provided for @mwmsrComplaints.
  ///
  /// In en, this message translates to:
  /// **'MWMSR Complaints'**
  String get mwmsrComplaints;

  /// No description provided for @addComplaint.
  ///
  /// In en, this message translates to:
  /// **'Add Complaint'**
  String get addComplaint;

  /// No description provided for @complaintNo.
  ///
  /// In en, this message translates to:
  /// **'Complaint No.'**
  String get complaintNo;

  /// No description provided for @selectSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Select Supervisor'**
  String get selectSupervisor;

  /// No description provided for @complaintReports.
  ///
  /// In en, this message translates to:
  /// **'Complaint Reports'**
  String get complaintReports;

  /// No description provided for @reportForDate.
  ///
  /// In en, this message translates to:
  /// **'Report for'**
  String get reportForDate;

  /// No description provided for @totalReceived.
  ///
  /// In en, this message translates to:
  /// **'Total Received'**
  String get totalReceived;

  /// No description provided for @solved.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get solved;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @markSolved.
  ///
  /// In en, this message translates to:
  /// **'Mark Solved'**
  String get markSolved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @totalToday.
  ///
  /// In en, this message translates to:
  /// **'Total Today'**
  String get totalToday;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @inventoryManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory Management'**
  String get inventoryManagementTitle;

  /// No description provided for @searchAssignmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Search assignments...'**
  String get searchAssignmentsHint;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty: {count}'**
  String quantityLabel(Object count);

  /// No description provided for @supervisorLabel.
  ///
  /// In en, this message translates to:
  /// **'SUPERVISOR'**
  String get supervisorLabel;

  /// No description provided for @foremanLabel.
  ///
  /// In en, this message translates to:
  /// **'FOREMAN'**
  String get foremanLabel;

  /// No description provided for @assignedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned: {date}'**
  String assignedDateLabel(Object date);

  /// No description provided for @noItemsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No items assigned yet.'**
  String get noItemsAssigned;

  /// No description provided for @assignNewItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign New Inventory Item'**
  String get assignNewItemTitle;

  /// No description provided for @selectSupervisorHint.
  ///
  /// In en, this message translates to:
  /// **'Select Supervisor First'**
  String get selectSupervisorHint;

  /// No description provided for @selectForemanHint.
  ///
  /// In en, this message translates to:
  /// **'Select Foreman'**
  String get selectForemanHint;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemNameLabel;

  /// No description provided for @quantityInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityInputLabel;

  /// No description provided for @assignItemButton.
  ///
  /// In en, this message translates to:
  /// **'Assign Item'**
  String get assignItemButton;

  /// No description provided for @errorSelectSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Please select a supervisor'**
  String get errorSelectSupervisor;

  /// No description provided for @errorSelectForeman.
  ///
  /// In en, this message translates to:
  /// **'Please select a foreman'**
  String get errorSelectForeman;

  /// No description provided for @errorEnterItemName.
  ///
  /// In en, this message translates to:
  /// **'Please enter item name'**
  String get errorEnterItemName;

  /// No description provided for @errorEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter quantity'**
  String get errorEnterQuantity;

  /// No description provided for @errorValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get errorValidNumber;

  /// No description provided for @itemAssignedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Item Assigned Successfully!'**
  String get itemAssignedSuccess;

  /// No description provided for @errorSelectBoth.
  ///
  /// In en, this message translates to:
  /// **'Please select supervisor and foreman'**
  String get errorSelectBoth;

  /// No description provided for @quickStatsLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get quickStatsLabour;

  /// No description provided for @quickStatsVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get quickStatsVehicles;

  /// No description provided for @quickStatsForemen.
  ///
  /// In en, this message translates to:
  /// **'Foremen'**
  String get quickStatsForemen;

  /// No description provided for @complaintsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Complaints Summary'**
  String get complaintsSummaryTitle;

  /// No description provided for @receivedShort.
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get receivedShort;

  /// No description provided for @solvedShort.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get solvedShort;

  /// No description provided for @pendingShort.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get pendingShort;

  /// No description provided for @assignedInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned Inventory'**
  String get assignedInventoryTitle;

  /// No description provided for @noInventoryAssigned.
  ///
  /// In en, this message translates to:
  /// **'No inventory assigned.'**
  String get noInventoryAssigned;

  /// No description provided for @assignedVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned Vehicles'**
  String get assignedVehiclesTitle;

  /// No description provided for @noVehiclesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No vehicles assigned.'**
  String get noVehiclesAssigned;

  /// No description provided for @recentAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Attendance'**
  String get recentAttendanceTitle;

  /// No description provided for @noAttendanceMarked.
  ///
  /// In en, this message translates to:
  /// **'No attendance marked.'**
  String get noAttendanceMarked;

  /// No description provided for @teamAndRoundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Team & Rounds'**
  String get teamAndRoundsTitle;

  /// No description provided for @foremenListTitle.
  ///
  /// In en, this message translates to:
  /// **'Foremen.'**
  String get foremenListTitle;

  /// No description provided for @roundsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Round Numbers:'**
  String get roundsListTitle;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this vehicle?'**
  String get confirmDelete;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @vehicleDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Vehicle deleted successfully.'**
  String get vehicleDeletedSuccess;

  /// No description provided for @vehicleDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete vehicle'**
  String get vehicleDeleteFailed;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Zahran Cleaning'**
  String get appTitle;

  /// No description provided for @managementSystem.
  ///
  /// In en, this message translates to:
  /// **'Management System'**
  String get managementSystem;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get createNewAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @pleaseEnterIqamaAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter Iqama and Password'**
  String get pleaseEnterIqamaAndPassword;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login Successful! Welcome,'**
  String get loginSuccessful;

  /// No description provided for @loginSuccessfulBasicProfile.
  ///
  /// In en, this message translates to:
  /// **'Login Successful! (Basic Profile)'**
  String get loginSuccessfulBasicProfile;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login Failed'**
  String get loginFailed;

  /// No description provided for @invalidIqamaOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid Iqama or Password'**
  String get invalidIqamaOrPassword;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found. Please check your Iqama number.'**
  String get userNotFound;

  /// No description provided for @invalidIqamaFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid Iqama number format.'**
  String get invalidIqamaFormat;

  /// No description provided for @accountDisabled.
  ///
  /// In en, this message translates to:
  /// **'Account has been disabled. Contact administrator.'**
  String get accountDisabled;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again later.'**
  String get tooManyAttempts;

  /// No description provided for @notRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered?'**
  String get notRegistered;

  /// No description provided for @demoCredentials.
  ///
  /// In en, this message translates to:
  /// **'Demo Credentials:'**
  String get demoCredentials;

  /// No description provided for @adminCredentials.
  ///
  /// In en, this message translates to:
  /// **'Admin: iqama=admin, password=admin123'**
  String get adminCredentials;

  /// No description provided for @supervisorCredentials.
  ///
  /// In en, this message translates to:
  /// **'Supervisor: Use your assigned credentials'**
  String get supervisorCredentials;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @pleaseEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterYourName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @pleaseEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterYourEmail;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @pleaseEnterIqamaNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter Iqama number'**
  String get pleaseEnterIqamaNumber;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @pleaseSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Please select a role'**
  String get pleaseSelectRole;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @signupSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Signup successful!'**
  String get signupSuccessful;

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Signup failed. Please try again.'**
  String get signupFailed;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'Email is already in use.'**
  String get emailAlreadyInUse;

  /// No description provided for @passwordTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Password should be at least 6 characters.'**
  String get passwordTooWeak;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @errorLoadingVehicles.
  ///
  /// In en, this message translates to:
  /// **'Error loading vehicles'**
  String get errorLoadingVehicles;

  /// No description provided for @iqamaMustBeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Iqama number must be numeric'**
  String get iqamaMustBeNumeric;

  /// Label for area selection dropdown
  ///
  /// In en, this message translates to:
  /// **'Select Area'**
  String get selectArea;

  /// Error message when no area is selected
  ///
  /// In en, this message translates to:
  /// **'Please select an area'**
  String get pleaseSelectArea;

  /// Hint text for area name input field
  ///
  /// In en, this message translates to:
  /// **'Enter area name'**
  String get enterAreaName;

  /// Validation message when area name is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter an area name'**
  String get pleaseEnterArea;

  /// No description provided for @noDriversFound.
  ///
  /// In en, this message translates to:
  /// **'No drivers found'**
  String get noDriversFound;

  /// No description provided for @errorLoadingDrivers.
  ///
  /// In en, this message translates to:
  /// **'Error loading drivers'**
  String get errorLoadingDrivers;

  /// No description provided for @confirmDeleteDriver.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this driver?'**
  String get confirmDeleteDriver;

  /// No description provided for @driverDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Driver deleted successfully'**
  String get driverDeletedSuccess;

  /// No description provided for @driverDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete driver'**
  String get driverDeleteFailed;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get errorLoadingData;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get deleteFailed;

  /// No description provided for @deleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully'**
  String get deleteSuccess;

  /// No description provided for @markAttendanceAtCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Mark your attendance at current location'**
  String get markAttendanceAtCurrentLocation;

  /// No description provided for @attendanceMarkedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attendance marked successfully'**
  String get attendanceMarkedSuccess;

  /// No description provided for @mapOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the map'**
  String get mapOpenFailed;

  /// No description provided for @markAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance'**
  String get markAttendance;

  /// No description provided for @pendingComplaints.
  ///
  /// In en, this message translates to:
  /// **'Pending Complaints'**
  String get pendingComplaints;

  /// No description provided for @totalComplaints.
  ///
  /// In en, this message translates to:
  /// **'Total Complaints'**
  String get totalComplaints;

  /// No description provided for @noEntriesFound.
  ///
  /// In en, this message translates to:
  /// **'No entries found'**
  String get noEntriesFound;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @enterBothNames.
  ///
  /// In en, this message translates to:
  /// **'Please enter name in both English and Arabic'**
  String get enterBothNames;

  /// No description provided for @saveVehicle.
  ///
  /// In en, this message translates to:
  /// **'Save Vehicle'**
  String get saveVehicle;

  /// No description provided for @noSupervisorData.
  ///
  /// In en, this message translates to:
  /// **'No Supervisor Data'**
  String get noSupervisorData;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @confirmSignOut.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get confirmSignOut;

  /// No description provided for @signedOutSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Successfully signed out'**
  String get signedOutSuccessfully;

  /// No description provided for @signOutError.
  ///
  /// In en, this message translates to:
  /// **'Error signing out: {error}'**
  String signOutError(Object error);

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
