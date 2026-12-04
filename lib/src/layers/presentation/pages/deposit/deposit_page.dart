import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_screen_controller/flutter_screen_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:select_form_field/select_form_field.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../layers/presentation/localization/string_translate_extension.dart';
import '../../../../core/config/wallet_legal_doc.dart';
import '../../../../core/generated/locale_keys.g.dart';
import '../../helpers/legal_links.dart';
import '../../widgets/action_button.dart';
import 'controller/deposit_controller.dart';
import 'widgets/e_u_payment_options.dart';
import 'widgets/payment_zone_switch.dart';

class DepositPage extends StatelessWidget {
  const DepositPage();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const summaryItemTextStyle = TextStyle(
      color: Color(0xFF5D5D5D),
      fontSize: 14,
    );
    const summaryTotalTextStyle = TextStyle(
      color: Colors.black,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );
    return LoaderOverlay(
      child: Scaffold(
        backgroundColor: colorScheme.onPrimary,
        appBar: AppBar(
          backgroundColor: colorScheme.onPrimary,
          elevation: 0,
          centerTitle: false,
          title: const Text(
            'Featlink Wallet',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        body: SafeArea(
          child: ScreenControllerBuilder(
            create: DepositController.new,
            builder: (context, ctrl) => SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Visibility(
                visible: ctrl.initialized,
                replacement: const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ctrl.currentUser == null ||
                        ctrl.currentUser?.monetaryZone == null)
                      PaymentZoneSwitch(
                        isAfricanZone: ctrl.isLocalZone,
                        onAfricanZoneTap: ctrl.switchZone,
                        onOtherZoneTap: ctrl.switchZone,
                      ),

                    Skeletonizer(
                      enabled: ctrl.selectableCurrencies.isEmpty ||
                          ctrl.currentUser == null,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 50),
                        child: SelectFormField(
                          enableSearch: false,
                          type: SelectFormFieldType.dialog,
                          initialValue: ctrl.selectedCurrencyCode,
                          items: <Map<String, dynamic>>[
                            ...ctrl.selectableCurrencies.map(
                              (curr) => {
                                'value': curr.code,
                                'label': ctrl.currencyLabel(curr),
                              },
                            ),
                          ],
                          onChanged: ctrl.selectCurrency,
                          decoration: InputDecoration(
                            suffixIcon: const Icon(Icons.keyboard_arrow_down),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: const BorderSide(
                                color: Color(0xFFD1D1D1),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: const BorderSide(
                                color: Color(0xFFD1D1D1),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: const BorderSide(
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Champ montant
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: TextField(
                        controller: ctrl.amountCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                        ),
                        cursorColor: Colors.black,
                        decoration: InputDecoration(
                          hintText:
                              LocaleKeys.wallet_module_deposit_page_amount.tr(
                            namedArgs: {'amount': ctrl.currency},
                          ),
                          hintStyle: const TextStyle(
                            color: Color(0xFF8A8A8A),
                          ),
                          fillColor: const Color(0xFFD9D9D9),
                          filled: true,
                          contentPadding: const EdgeInsets.all(25),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),

                    // Résumé Prix / Total
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            LocaleKeys.wallet_module_deposit_page_price.tr(),
                            style: summaryItemTextStyle,
                          ),
                          Text(
                            ctrl.formattedAmount,
                            style: summaryItemTextStyle,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            LocaleKeys.wallet_module_deposit_page_total.tr(),
                            style: summaryTotalTextStyle,
                          ),
                          Text(
                            ctrl.formattedTotal,
                            style: summaryTotalTextStyle,
                          ),
                        ],
                      ),
                    ),

                    // Bouton / options de paiement
                    if (ctrl.isLocalZone)
                      SizedBox(
                        width: double.infinity,
                        child: ActionButton(
                          backgroundColor: Colors.black,
                          enabled: !ctrl.isProcessing,
                          isLoading: ctrl.isProcessing,
                          onPressed: ctrl.onContinue,
                          text: LocaleKeys
                              .wallet_module_deposit_page_continue_payment
                              .tr(),
                        ),
                      )
                    else
                      EUPaymentOptions(
                        ctrl: ctrl,
                        onGooglePay: ctrl.onGooglePay,
                        onApplePay: ctrl.onApplePay,
                        onPayPal: ctrl.onPayPal,
                        onCreditOrVisaCard: ctrl.onCreditOrVisaCard,
                      ),

                    const SizedBox(height: 20),
                    Center(
                      child: Text.rich(
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF667085),
                          fontSize: 12,
                        ),
                        TextSpan(
                          children: [
                            TextSpan(
                              text: LocaleKeys
                                  .wallet_module_deposit_page_warning1_your_recharge
                                  .tr(),
                            ),
                            if (LegalLinks.isAvailable) ...[
                              LegalLinks.span(
                                context,
                                WalletLegalDoc.payment,
                                text: LocaleKeys
                                    .wallet_module_deposit_page_warning2_link
                                    .tr(),
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(
                                text: LocaleKeys
                                    .wallet_module_deposit_page_warning3_and
                                    .tr(),
                              ),
                              LegalLinks.span(
                                context,
                                WalletLegalDoc.privacy,
                                text: LocaleKeys
                                    .wallet_module_deposit_page_warning4_link
                                    .tr(),
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(
                                text: LocaleKeys
                                    .wallet_module_deposit_page_warning5_google_play
                                    .tr(),
                              ),
                            ],
                            TextSpan(
                              text: LocaleKeys
                                  .wallet_module_deposit_page_warning6_google_play
                                  .tr(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/gestures.dart' show TapGestureRecognizer;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show FilteringTextInputFormatter;
// import 'package:flutter_screen_controller/flutter_screen_controller.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:loader_overlay/loader_overlay.dart';
// import 'package:select_form_field/select_form_field.dart';
// import 'package:skeletonizer/skeletonizer.dart';
// import 'package:url_launcher/url_launcher_string.dart';

// import '../../../../layers/presentation/localization/string_translate_extension.dart';
// import '../../../../core/generated/locale_keys.g.dart';
// import '../../widgets/action_button.dart';
// import 'controller/deposit_controller.dart';
// import 'widgets/e_u_payment_options.dart';
// import 'widgets/payment_zone_switch.dart';

// class DepositPage extends StatelessWidget {
//   const DepositPage();

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//     const summaryItemTextStyle = TextStyle(
//       color: Color(0xFF5D5D5D),
//       fontSize: 14,
//     );
//     const summaryTotalTextStyle = TextStyle(color: Colors.black, fontSize: 14);
//     return LoaderOverlay(
//       child: Scaffold(
//         backgroundColor: colorScheme.onPrimary,
//         appBar: AppBar(
//           backgroundColor: colorScheme.onPrimary,
//           title: FittedBox(
//             child: Text(LocaleKeys.wallet_module_deposit_page_title.tr()),
//           ),
//         ),
//         body: SafeArea(
//           child: ScreenControllerBuilder(
//             create: DepositController.new,
//             builder: (context, ctrl) => SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Visibility(
//                 visible: ctrl.initialized,
//                 replacement: const Center(
//                   child: CircularProgressIndicator.adaptive(),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Payment Method Selection
//                     if (ctrl.currentUser?.isAfrican ?? true)
//                       PaymentZoneSwitch(
//                         isAfricanZone: ctrl.isAfricanZone,
//                         onAfricanZoneTap: ctrl.switchZone,
//                         onOtherZoneTap: ctrl.switchZone,
//                       ),
//                     // Currency Dropdown
//                     if (ctrl.isAfricanZone)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 20),
//                         child: Text(
//                           LocaleKeys.wallet_module_deposit_page_choose_currency
//                               .tr(),
//                           style: const TextStyle(
//                             fontSize: 18,
//                             color: Color(0xFF5D5D5D),
//                           ),
//                         ),
//                       ),
//                     if (ctrl.isAfricanZone)
//                       Skeletonizer(
//                         enabled: ctrl.africanCurrencies.isEmpty ||
//                             ctrl.currentUser == null,
//                         child: Padding(
//                           padding: const EdgeInsets.only(bottom: 20),
//                           child: SelectFormField(
//                             enableSearch: false,
//                             type: SelectFormFieldType.dialog,
//                             initialValue: ctrl.selectedCurrencyCode,
//                             items: <Map<String, dynamic>>[
//                               ...ctrl.africanCurrencies.map(
//                                 (curr) => {
//                                   'value': curr.code,
//                                   'label': '${curr.code} (${curr.description})',
//                                 },
//                               ),
//                             ],
//                             onChanged: ctrl.selectCurrency,
//                             decoration: InputDecoration(
//                               suffixIcon: const Icon(Icons.keyboard_arrow_down),
//                               contentPadding: const EdgeInsets.all(5),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(8.0),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),

//                     // Amount Input
//                     Padding(
//                       padding: const EdgeInsets.only(top: 15, bottom: 20),
//                       child: TextField(
//                         controller: ctrl.amountCtrl,
//                         keyboardType: TextInputType.number,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         decoration: InputDecoration(
//                           hintText:
//                               LocaleKeys.wallet_module_deposit_page_amount.tr(
//                             namedArgs: {'amount': ctrl.currency},
//                           ),
//                           fillColor: const Color(0xFFD9D9D9), // D1D1D1
//                           filled: true,
//                           contentPadding: const EdgeInsets.all(25),
//                           border: OutlineInputBorder(
//                             borderSide: BorderSide.none,
//                             borderRadius: BorderRadius.circular(13),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 16),

//                     // Summary Section
//                     Padding(
//                       padding: const EdgeInsets.only(bottom: 10),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             LocaleKeys.wallet_module_deposit_page_price.tr(),
//                             style: summaryItemTextStyle,
//                           ),
//                           Text(
//                             ctrl.formattedAmount,
//                             style: summaryItemTextStyle,
//                           ),
//                         ],
//                       ),
//                     ),

//                     /*
//                     if (ctrl.isAfricanZone)
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 10),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Flexible(
//                               child: Text(
//                                 LocaleKeys.wallet_module_deposit_page_fees.tr(
//                                   namedArgs: {
//                                     'percent': DepositController.feesPercent
//                                         .toString(),
//                                   },
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                                 style: summaryItemTextStyle,
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Text(
//                               ctrl.formattedFees,
//                               style: summaryItemTextStyle,
//                             ),
//                           ],
//                         ),
//                       ), */
//                     Padding(
//                       padding: const EdgeInsets.only(bottom: 10),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             LocaleKeys.wallet_module_deposit_page_total.tr(),
//                             style: summaryTotalTextStyle,
//                           ),
//                           Text(
//                             ctrl.formattedTotal,
//                             style: summaryTotalTextStyle,
//                           ),
//                         ],
//                       ),
//                     ),

//                     const SizedBox(height: 16),

//                     // Continue Payment Button
//                     if (ctrl.isAfricanZone)
//                       ActionButton(
//                         onPressed: ctrl.onContinue,
//                         text: LocaleKeys
//                             .wallet_module_deposit_page_continue_payment
//                             .tr(),
//                       ),

//                     if (!ctrl.isAfricanZone)
//                       EUPaymentOptions(
//                         ctrl: ctrl,
//                         onGooglePay: ctrl.onGooglePay,
//                         onApplePay: ctrl.onApplePay,
//                         onPayPal: ctrl.onPayPal,
//                         onCreditOrVisaCard: ctrl.onCreditOrVisaCard,
//                       ),
//                     const SizedBox(height: 20),
//                     Center(
//                       child: Text.rich(
//                         textAlign: TextAlign.center,
//                         style: GoogleFonts.poppins(
//                           color: const Color(0xFF667085),
//                           fontSize: 12,
//                         ),
//                         TextSpan(
//                           children: [
//                             TextSpan(
//                               text: LocaleKeys
//                                   .wallet_module_deposit_page_warning1_your_recharge
//                                   .tr(),
//                             ),
//                             TextSpan(
//                               text: LocaleKeys
//                                   .wallet_module_deposit_page_warning2_link
//                                   .tr(),
//                               style: const TextStyle(
//                                 decoration: TextDecoration.underline,
//                               ),
//                               recognizer: TapGestureRecognizer()
//                                 ..onTap = () {
//                                   launchUrlString(
//                                     'https://legal.bantubeat.com',
//                                   );
//                                 },
//                             ),
//                             TextSpan(
//                               text: LocaleKeys
//                                   .wallet_module_deposit_page_warning3_and
//                                   .tr(),
//                             ),
//                             TextSpan(
//                               text: LocaleKeys
//                                   .wallet_module_deposit_page_warning4_link
//                                   .tr(),
//                               style: const TextStyle(
//                                 decoration: TextDecoration.underline,
//                               ),
//                               recognizer: TapGestureRecognizer()
//                                 ..onTap = () {
//                                   launchUrlString(
//                                     'https://legal.bantubeat.com/bantubeat/privacy-policy',
//                                   );
//                                 },
//                             ),
//                             TextSpan(
//                               text: LocaleKeys
//                                   .wallet_module_deposit_page_warning5_google_play
//                                   .tr(),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
