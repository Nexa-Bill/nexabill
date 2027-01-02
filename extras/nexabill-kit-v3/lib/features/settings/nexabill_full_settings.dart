import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum RegularPrintTheme { tallyVat, vatTheme1, bilingualEnAr, vatTheme2 }
enum PaperSizeOption { a4, a5, thermal58, thermal80 }

class NexaBillFullSettings {
  // General & Company
  final String companyName;
  final String currencyCode;
  final int decimalPlaces;
  final String taxRegNo;
  final bool enablePasscode;
  final bool stopSaleOnNegativeStock;
  final bool autoBackup;
  final bool transactionHistoryEnabled;

  // Transaction Message (WhatsApp)
  final bool sendMessageToParty;
  final bool sendCopyToSelf;
  final bool sendTransactionUpdateMessage;
  final bool includePartyBalance;
  final bool includeWebInvoiceLink;
  final bool autoMsgSales;
  final bool autoMsgPurchase;
  final bool autoMsgPaymentIn;
  final bool autoMsgRepairUpdates;

  // Print Settings (Regular & Thermal)
  final RegularPrintTheme regularTheme;
  final PaperSizeOption paperSize;
  final String alternateLanguage; // 'None' | 'Arabic'
  final bool showCompanyLogo;
  final bool showTrnOnBill;
  final bool showPayToQr;

  // Party & Item
  final bool showPartyBalanceOnInvoice;
  final bool enableImeiSerialTracking;
  final bool lowStockAlertEnabled;

  const NexaBillFullSettings({
    this.companyName = 'OUTLOOK MOBILE PHONES LLC',
    this.currencyCode = 'AED',
    this.decimalPlaces = 2,
    this.taxRegNo = '',
    this.enablePasscode = false,
    this.stopSaleOnNegativeStock = false,
    this.autoBackup = true,
    this.transactionHistoryEnabled = true,
    this.sendMessageToParty = true,
    this.sendCopyToSelf = false,
    this.sendTransactionUpdateMessage = true,
    this.includePartyBalance = false,
    this.includeWebInvoiceLink = true,
    this.autoMsgSales = true,
    this.autoMsgPurchase = false,
    this.autoMsgPaymentIn = true,
    this.autoMsgRepairUpdates = true,
    this.regularTheme = RegularPrintTheme.bilingualEnAr,
    this.paperSize = PaperSizeOption.a5,
    this.alternateLanguage = 'Arabic',
    this.showCompanyLogo = true,
    this.showTrnOnBill = true,
    this.showPayToQr = true,
    this.showPartyBalanceOnInvoice = false,
    this.enableImeiSerialTracking = true,
    this.lowStockAlertEnabled = true,
  });
}

class NexaBillFullSettingsScreen extends StatefulWidget {
  final VoidCallback onSyncNow;
  final VoidCallback onBackupNow;
  final VoidCallback onCheckUpdate;

  const NexaBillFullSettingsScreen({
    super.key,
    required this.onSyncNow,
    required this.onBackupNow,
    required this.onCheckUpdate,
  });

  @override
  State<NexaBillFullSettingsScreen> createState() => _NexaBillFullSettingsScreenState();
}

class _NexaBillFullSettingsScreenState extends State<NexaBillFullSettingsScreen> {
  NexaBillFullSettings _s = const NexaBillFullSettings();
  String _version = 'Loading...';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = 'v${info.version} (${info.buildNumber})');
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('NexaBill Settings'),
          actions: [
            IconButton(
              tooltip: 'Refresh & Sync',
              icon: const Icon(Icons.refresh),
              onPressed: widget.onSyncNow,
            ),
            IconButton(
              tooltip: 'Help / Support',
              icon: const Icon(Icons.support_agent),
              onPressed: () {},
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'General & Company'),
              Tab(text: 'Transaction Msg'),
              Tab(text: 'Print Themes'),
              Tab(text: 'Party & Item'),
              Tab(text: 'Sync & About'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. General & Company
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(title: const Text('Company Name'), subtitle: Text(_s.companyName)),
                ListTile(title: const Text('Currency'), subtitle: Text(_s.currencyCode)),
                SwitchListTile(
                  title: const Text('Enable Passcode Lock'),
                  value: _s.enablePasscode,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Stop Sale on Negative Stock'),
                  value: _s.stopSaleOnNegativeStock,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Auto Backup'),
                  value: _s.autoBackup,
                  onChanged: (v) {},
                ),
              ],
            ),
            // 2. Transaction Message (WhatsApp)
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  title: const Text('Send Message to Party (WhatsApp)'),
                  value: _s.sendMessageToParty,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Send Message Copy to Self'),
                  value: _s.sendCopyToSelf,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Include Web Invoice Link'),
                  value: _s.includeWebInvoiceLink,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Auto Message on Sales'),
                  value: _s.autoMsgSales,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Auto Message on Repair Updates'),
                  value: _s.autoMsgRepairUpdates,
                  onChanged: (v) {},
                ),
              ],
            ),
            // 3. Print Settings (Regular A4/A5 & Thermal)
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  title: const Text('Regular Print Theme'),
                  subtitle: Text('${_s.regularTheme.name} (English + ${_s.alternateLanguage})'),
                ),
                ListTile(
                  title: const Text('Paper Size'),
                  subtitle: Text(_s.paperSize.name.toUpperCase()),
                ),
                SwitchListTile(
                  title: const Text('Show Company Logo & TRN'),
                  value: _s.showTrnOnBill,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Show Pay-To QR Code'),
                  value: _s.showPayToQr,
                  onChanged: (v) {},
                ),
              ],
            ),
            // 4. Party & Item
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  title: const Text('IMEI / Serial Tracking'),
                  value: _s.enableImeiSerialTracking,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Low Stock Alert'),
                  value: _s.lowStockAlertEnabled,
                  onChanged: (v) {},
                ),
                SwitchListTile(
                  title: const Text('Show Party Balance on Invoice'),
                  value: _s.showPartyBalanceOnInvoice,
                  onChanged: (v) {},
                ),
              ],
            ),
            // 5. Sync, Share, Backup & About
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  leading: const Icon(Icons.sync),
                  title: const Text('Sync Now (Mobile & PC)'),
                  onTap: widget.onSyncNow,
                ),
                ListTile(
                  leading: const Icon(Icons.backup),
                  title: const Text('Backup Now'),
                  onTap: widget.onBackupNow,
                ),
                ListTile(
                  leading: const Icon(Icons.system_update),
                  title: const Text('Check App Updates'),
                  onTap: widget.onCheckUpdate,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Versions & About NexaBill'),
                  subtitle: Text('Version: $_version'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
