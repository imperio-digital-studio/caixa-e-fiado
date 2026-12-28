import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/app_state.dart';
import '../../core/i18n/strings.dart';
import '../../core/models/company_profile.dart';
import '../../core/services/backup_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/apoiar.dart';
import '../../core/widgets/common.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _shop = TextEditingController();
  final _owner = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _ntn = TextEditingController();
  final _strn = TextEditingController();
  final _tax = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [_shop, _owner, _phone, _address, _ntn, _strn, _tax]) {
      c.dispose();
    }
    super.dispose();
  }

  void _loadFrom(CompanyProfile p) {
    _shop.text = p.shopName;
    _owner.text = p.ownerName;
    _phone.text = p.phone;
    _address.text = p.address;
    _ntn.text = p.ntn;
    _strn.text = p.strn;
    _tax.text = p.defaultTaxRate.toString();
    _loaded = true;
  }

  CompanyProfile _currentProfile(CompanyProfile base) => base.copyWith(
    shopName: _shop.text.trim().isEmpty ? base.shopName : _shop.text.trim(),
    ownerName: _owner.text.trim(),
    phone: _phone.text.trim(),
    address: _address.text.trim(),
    ntn: _ntn.text.trim(),
    strn: _strn.text.trim(),
    defaultTaxRate: parseAmount(_tax.text),
  );

  Future<void> _exportBackup() async {
    final state = ref.read(shopProvider);
    final text = BackupService.buildBackupFile(state);
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    await FileSaver.instance.saveFile(
      name: 'caixa-e-fiado-backup-$stamp',
      bytes: Uint8List.fromList(utf8.encode(text)),
      ext: 'erpbackup',
      mimeType: MimeType.other,
    );
    if (mounted) {
      showMsg(
        context,
        'Backup baixado. Guarde no celular, no pen drive ou na nuvem — ele guarda a loja inteira.',
      );
    }
  }

  Future<void> _importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['erpbackup', 'json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final bytes = result.files.first.bytes;
    if (bytes == null) {
      if (mounted) showMsg(context, 'Não foi possível ler esse arquivo.');
      return;
    }
    BackupPreview preview;
    try {
      preview = BackupService.parseBackupFile(utf8.decode(bytes));
    } on FormatException catch (e) {
      if (mounted) showMsg(context, e.message);
      return;
    } catch (_) {
      if (mounted) showMsg(context, 'Não foi possível ler esse arquivo como backup.');
      return;
    }
    if (!mounted) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar este backup?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Loja: ${preview.shopName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('Exportado em: ${dateTimeFmt(preview.exportedAt)}'),
            const SizedBox(height: 10),
            for (final e in preview.counts.entries)
              Text('${e.key}: ${e.value}'),
            const SizedBox(height: 12),
            const Text(
              'Substituir apaga os dados atuais do app e restaura o arquivo. Mesclar mantém os dados atuais e adiciona ou atualiza os registros do arquivo.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, 'merge'),
            child: const Text('Mesclar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'replace'),
            child: const Text('Substituir tudo'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    final notifier = ref.read(shopProvider.notifier);
    if (choice == 'replace') {
      notifier.replaceAll(preview.state);
    } else {
      notifier.mergeAll(preview.state);
    }
    setState(() => _loaded = false);
    if (mounted) showMsg(context, 'Backup restaurado.');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shopProvider);
    final p = state.profile;
    final s = Strings(p.isUrdu);
    if (!_loaded) _loadFrom(p);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Tema', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        const Text(
          'Escolha como o app fica: claro, escuro ou automático '
          '(segue o celular). A escolha fica guardada.',
        ),
        const SizedBox(height: 10),
        ValueListenableBuilder<ThemeMode>(
          valueListenable: temaNotifier,
          builder: (context, modo, _) => SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_outlined),
                label: Text('Claro'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_outlined),
                label: Text('Escuro'),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_outlined),
                label: Text('Automático'),
              ),
            ],
            selected: {modo},
            onSelectionChanged: (escolha) => guardarTema(escolha.first),
          ),
        ),
        const SizedBox(height: 20),
        Text('Dados da loja', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _shop,
                        decoration: const InputDecoration(
                          labelText: 'Nome da loja',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _owner,
                        decoration: const InputDecoration(
                          labelText: 'Nome do dono',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phone,
                        decoration: const InputDecoration(
                          labelText: 'Telefone / WhatsApp',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _address,
                        decoration: const InputDecoration(labelText: 'Endereço'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ntn,
                        decoration: const InputDecoration(
                          labelText: 'CPF/CNPJ (opcional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _strn,
                        decoration: const InputDecoration(
                          labelText:
                              'Chave Pix (opcional, vai na cobrança)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _tax,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText:
                        'Taxa/imposto padrão % na venda (0 se o preço já inclui)',
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () {
                      ref
                          .read(shopProvider.notifier)
                          .updateProfile(_currentProfile(p));
                      showMsg(context, 'Dados da loja salvos.');
                    },
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Salvar dados da loja'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('Apoiar o app ❤️'),
        const ApoiarCard(),
        SectionTitle(s.backup),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Seus dados ficam só neste aparelho. O arquivo de backup guarda a loja inteira — produtos, fiado, vendas e despesas — em um único arquivo conferido. Exporte toda semana, guarde onde quiser e restaure em qualquer aparelho.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: _exportBackup,
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Exportar arquivo de backup'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _importBackup,
                      icon: const Icon(Icons.upload_outlined, size: 18),
                      label: const Text('Enviar / restaurar backup'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final ok = await confirmDialog(
                          context,
                          'Carregar dados de exemplo?',
                          'Isso substitui os dados atuais pelos dados de exemplo de um mercadinho.',
                        );
                        if (ok) {
                          ref.read(shopProvider.notifier).loadSampleData();
                          setState(() => _loaded = false);
                        }
                      },
                      icon: const Icon(Icons.dataset_outlined, size: 18),
                      label: Text(s.loadSample),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('Zona de perigo'),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.delete_forever_outlined,
              color: AppTheme.danger,
            ),
            title: const Text('Apagar todos os dados do app'),
            subtitle: const Text(
              'Produtos, fiado, vendas e despesas serão apagados. Exporte um backup antes, se puder precisar deles.',
            ),
            trailing: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.danger,
                side: const BorderSide(color: AppTheme.danger),
              ),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  'Apagar tudo?',
                  'Não dá para desfazer isso dentro do app.',
                );
                if (ok) {
                  ref.read(shopProvider.notifier).clearAll();
                  setState(() => _loaded = false);
                }
              },
              child: const Text('Apagar'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Controle de Fiado e Caixa é grátis e de código aberto (MIT), da Império Digital 👑. Sem conta, sem servidor, sem mensalidade. Base original: DukaanERP, de Asad Ullah (MIT).',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
