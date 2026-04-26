import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/invoice.dart';
import '../models/contact.dart';

class InvoiceService {
  static final InvoiceService _instance = InvoiceService._internal();
  factory InvoiceService() => _instance;
  InvoiceService._internal();

  // Générer un PDF de facture
  Future<pw.Document> generateInvoicePdf(Invoice invoice, Contact? client) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader(invoice),
            pw.SizedBox(height: 30),
            _buildClientInfo(invoice, client),
            pw.SizedBox(height: 30),
            _buildInvoiceTable(invoice),
            pw.SizedBox(height: 20),
            _buildTotals(invoice),
            pw.SizedBox(height: 30),
            _buildFooter(invoice),
          ];
        },
      ),
    );

    return pdf;
  }

  pw.Widget _buildHeader(Invoice invoice) {
    String typeLabel;
    switch (invoice.type) {
      case InvoiceType.facture:
        typeLabel = 'FACTURE';
        break;
      case InvoiceType.proforma:
        typeLabel = 'FACTURE PROFORMA';
        break;
      case InvoiceType.bonLivraison:
        typeLabel = 'BON DE LIVRAISON';
        break;
      case InvoiceType.avoir:
        typeLabel = 'AVOIR';
        break;
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'FlaGest',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('6C63FF'),
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'Votre magasin de confiance',
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
                ),
                pw.Text(
                  'Électronique & Quincaillerie',
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  typeLabel,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('6C63FF'),
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'N° ${invoice.number}',
                  style: pw.TextStyle(fontSize: 14),
                ),
                pw.Text(
                  'Date: ${_formatDate(invoice.issueDate)}',
                  style: pw.TextStyle(fontSize: 12),
                ),
                if (invoice.dueDate != null)
                  pw.Text(
                    'Échéance: ${_formatDate(invoice.dueDate!)}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildClientInfo(Invoice invoice, Contact? client) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'CLIENT',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('6C63FF'),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(invoice.clientName, style: pw.TextStyle(fontSize: 14)),
              if (client?.companyName != null)
                pw.Text(client!.companyName!, style: pw.TextStyle(fontSize: 12)),
              if (client?.address != null)
                pw.Text(client!.address!, style: pw.TextStyle(fontSize: 12)),
              if (client?.phone != null)
                pw.Text('Tél: ${client!.phone}', style: pw.TextStyle(fontSize: 12)),
              if (client?.email != null)
                pw.Text('Email: ${client!.email}', style: pw.TextStyle(fontSize: 12)),
            ],
          ),
          if (client?.taxId != null || client?.registrationNumber != null)
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                if (client?.taxId != null)
                  pw.Text('N° Fiscal: ${client!.taxId}', style: pw.TextStyle(fontSize: 12)),
                if (client?.registrationNumber != null)
                  pw.Text('RCCM: ${client!.registrationNumber}', style: pw.TextStyle(fontSize: 12)),
              ],
            ),
        ],
      ),
    );
  }

  pw.Widget _buildInvoiceTable(Invoice invoice) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1),
        4: const pw.FlexColumnWidth(1.5),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _buildTableCell('Désignation', bold: true),
            _buildTableCell('Qté', bold: true, align: pw.Alignment.centerRight),
            _buildTableCell('Prix Unit.', bold: true, align: pw.Alignment.centerRight),
            _buildTableCell('Remise', bold: true, align: pw.Alignment.centerRight),
            _buildTableCell('Total', bold: true, align: pw.Alignment.centerRight),
          ],
        ),
        ...invoice.items.map((item) {
          return pw.TableRow(
            children: [
              _buildTableCell(item.productName),
              _buildTableCell('${item.quantity} ${item.unit}', align: pw.Alignment.centerRight),
              _buildTableCell(_formatCurrency(item.unitPrice), align: pw.Alignment.centerRight),
              _buildTableCell('${item.discount}%', align: pw.Alignment.centerRight),
              _buildTableCell(_formatCurrency(item.total), align: pw.Alignment.centerRight),
            ],
          );
        }),
      ],
    );
  }

  pw.Widget _buildTableCell(String text, {bool bold = false, pw.Alignment? align}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Align(
        alignment: align ?? pw.Alignment.centerLeft,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ),
    );
  }

  pw.Widget _buildTotals(Invoice invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      child: pw.Container(
        width: 300,
        child: pw.Column(
          children: [
            _buildTotalRow('Sous-total:', _formatCurrency(invoice.subtotal)),
            if (invoice.globalDiscount > 0)
              _buildTotalRow('Remise globale (${invoice.globalDiscount}%):', 
                '-${_formatCurrency(invoice.subtotal * invoice.globalDiscount / 100)}'),
            _buildTotalRow('Total HT:', _formatCurrency(invoice.totalHT), bold: true),
            _buildTotalRow('TVA (${invoice.taxRate}%):', _formatCurrency(invoice.totalTVA)),
            if (invoice.shippingCost > 0)
              _buildTotalRow('Frais de livraison:', _formatCurrency(invoice.shippingCost)),
            pw.Divider(),
            _buildTotalRow('Total TTC:', _formatCurrency(invoice.totalTTC), 
              bold: true, fontSize: 16, color: PdfColor.fromHex('6C63FF')),
            pw.SizedBox(height: 10),
            _buildTotalRow('Déjà payé:', _formatCurrency(invoice.totalPaid)),
            _buildTotalRow('Reste à payer:', _formatCurrency(invoice.remainingBalance), 
              bold: true, fontSize: 14),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildTotalRow(String label, String value, {bool bold = false, double fontSize = 12, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: fontSize,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: fontSize,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(Invoice invoice) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
          pw.Text(
            'Notes:',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Text(invoice.notes!, style: pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 15),
        ],
        if (invoice.terms != null && invoice.terms!.isNotEmpty) ...[
          pw.Text(
            'Conditions de paiement:',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Text(invoice.terms!, style: pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 15),
        ],
        pw.Divider(),
        pw.Center(
          child: pw.Text(
            'Merci de votre confiance !',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('6C63FF')),
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Center(
          child: pw.Text(
            'FlaGest - Votre partenaire de confiance',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(2)} FCFA';
  }

  // Sauvegarder le PDF
  Future<String?> saveInvoicePdf(Invoice invoice, Contact? client) async {
    try {
      final pdf = await generateInvoicePdf(invoice, client);
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/factures/${invoice.number}.pdf';
      
      // Créer le dossier factures s'il n'existe pas
      final file = File(filePath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(await pdf.save());
      
      return filePath;
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde du PDF: $e');
      return null;
    }
  }

  // Imprimer la facture
  Future<void> printInvoice(Invoice invoice, Contact? client) async {
    try {
      final pdf = await generateInvoicePdf(invoice, client);
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
    } catch (e) {
      debugPrint('Erreur lors de l\'impression: $e');
      rethrow;
    }
  }

  // Partager la facture
  Future<void> shareInvoice(Invoice invoice, Contact? client) async {
    try {
      final pdf = await generateInvoicePdf(invoice, client);
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/factures/${invoice.number}.pdf';
      
      final file = File(filePath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(await pdf.save());
      
      await Share.shareXFiles([XFile(filePath)], text: 'Facture ${invoice.number}');
    } catch (e) {
      debugPrint('Erreur lors du partage: $e');
      rethrow;
    }
  }

  // Envoyer par email
  Future<void> sendInvoiceByEmail(Invoice invoice, Contact? client, {
    required String smtpHost,
    required int smtpPort,
    required String username,
    required String password,
    String? fromEmail,
  }) async {
    try {
      if (client?.email == null) {
        throw Exception('Le client n\'a pas d\'adresse email');
      }

      final pdf = await generateInvoicePdf(invoice, client);
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/factures/${invoice.number}.pdf';
      
      final file = File(filePath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(await pdf.save());

      final smtpServer = SmtpServer(
        smtpHost,
        port: smtpPort,
        username: username,
        password: password,
        ssl: true,
      );

      String typeLabel;
      switch (invoice.type) {
        case InvoiceType.facture:
          typeLabel = 'Facture';
          break;
        case InvoiceType.proforma:
          typeLabel = 'Facture Proforma';
          break;
        case InvoiceType.bonLivraison:
          typeLabel = 'Bon de Livraison';
          break;
        case InvoiceType.avoir:
          typeLabel = 'Avoir';
          break;
      }

      final message = Message()
        ..from = Address(fromEmail ?? username, 'FlaGest')
        ..recipients.add(client!.email!)
        ..subject = '$typeLabel N° ${invoice.number} - FlaGest'
        ..text = '''
Bonjour ${client.name},

Veuillez trouver ci-joint votre $typeLabel N° ${invoice.number}.

Montant total: ${_formatCurrency(invoice.totalTTC)}
${invoice.isFullyPaid ? 'Statut: Payé' : 'Reste à payer: ${_formatCurrency(invoice.remainingBalance)}'}

Merci de votre confiance !

Cordialement,
L'équipe FlaGest
'''
        ..attachments.add(
          Attachment(
            file,
            disposition: AttachmentDisposition.attachment,
          ),
        );

      await send(message, smtpServer);
      debugPrint('✅ Email envoyé avec succès à ${client.email}');
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'envoi de l\'email: $e');
      rethrow;
    }
  }

  // Ouvrir le PDF dans une visionneuse
  Future<void> viewInvoice(Invoice invoice, Contact? client) async {
    try {
      final pdf = await generateInvoicePdf(invoice, client);
      await Printing.sharePdf(bytes: await pdf.save(), filename: '${invoice.number}.pdf');
    } catch (e) {
      debugPrint('Erreur lors de l\'ouverture du PDF: $e');
      rethrow;
    }
  }

  /// Convertir un devis en facture
  /// Crée une nouvelle facture basée sur le devis avec un nouveau numéro
  Future<Invoice> convertProformaToFacture(Invoice proforma, String newFactureNumber) async {
    if (!proforma.isProforma) {
      throw Exception('Le document doit être un devis (proforma) pour être converti en facture');
    }

    // Créer une nouvelle facture avec les mêmes données
    final facture = proforma.convertToFacture(newNumber: newFactureNumber);
    
    // Ici, vous devriez sauvegarder la nouvelle facture dans Firestore
    // via votre InvoiceService ou DatabaseService
    // await _saveInvoice(facture);
    
    return facture;
  }

  /// Filtrer les factures par statut
  List<Invoice> filterInvoicesByStatus(List<Invoice> invoices, InvoiceStatus? status) {
    if (status == null) return invoices;
    return invoices.where((invoice) => invoice.status == status).toList();
  }

  /// Filtrer les factures par date (date de création)
  List<Invoice> filterInvoicesByDateRange(
    List<Invoice> invoices, 
    DateTime? startDate, 
    DateTime? endDate
  ) {
    if (startDate == null && endDate == null) return invoices;
    
    return invoices.where((invoice) {
      final issueDate = invoice.issueDate;
      
      if (startDate != null && issueDate.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && issueDate.isAfter(endDate.add(const Duration(days: 1)))) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Filtrer les factures par type (facture, proforma, etc.)
  List<Invoice> filterInvoicesByType(List<Invoice> invoices, InvoiceType? type) {
    if (type == null) return invoices;
    return invoices.where((invoice) => invoice.type == type).toList();
  }

  /// Obtenir tous les statuts disponibles pour le filtrage
  static List<Map<String, dynamic>> getAvailableStatusFilters() {
    return [
      {'value': null, 'label': 'Tous'},
      {'value': InvoiceStatus.brouillon, 'label': 'Brouillon'},
      {'value': InvoiceStatus.envoyee, 'label': 'Envoyée'},
      {'value': InvoiceStatus.validee, 'label': 'Validée'},
      {'value': InvoiceStatus.partiellementPayee, 'label': 'Partiellement payée'},
      {'value': InvoiceStatus.payee, 'label': 'Payée'},
      {'value': InvoiceStatus.annulee, 'label': 'Annulée'},
    ];
  }

  /// Obtenir tous les types disponibles pour le filtrage
  static List<Map<String, dynamic>> getAvailableTypeFilters() {
    return [
      {'value': null, 'label': 'Tous'},
      {'value': InvoiceType.facture, 'label': 'Facture'},
      {'value': InvoiceType.proforma, 'label': 'Devis/Proforma'},
      {'value': InvoiceType.bonLivraison, 'label': 'Bon de Livraison'},
      {'value': InvoiceType.avoir, 'label': 'Avoir'},
    ];
  }
}
