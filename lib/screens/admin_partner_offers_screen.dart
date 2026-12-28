import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/partner_offer.dart';
import '../services/partner_offers_service.dart';
import '../utils/app_snackbar.dart';
import '../widgets/recommended_products_section.dart';

/// Admin list of `partner_offers` (embedded as a tab of the admin panel).
class AdminPartnerOffersScreen extends StatefulWidget {
  const AdminPartnerOffersScreen({this.service, super.key});

  final PartnerOffersService? service;

  @override
  State<AdminPartnerOffersScreen> createState() =>
      _AdminPartnerOffersScreenState();
}

class _AdminPartnerOffersScreenState extends State<AdminPartnerOffersScreen> {
  late final PartnerOffersService _service =
      widget.service ?? PartnerOffersService.instance;
  late final Stream<List<PartnerOffer>> _offers = _service.watchAllOffers();
  String? _locale;
  final Set<String> _updating = {};

  Future<void> _openForm([PartnerOffer? offer]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AdminPartnerOfferFormScreen(offer: offer, service: _service),
      ),
    );
    if (saved == true && mounted) {
      context.showAppSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.adminPartnerOfferSaved),
        ),
      );
    }
  }

  Future<void> _run(String id, Future<void> Function() action) async {
    if (_updating.contains(id)) return;
    setState(() => _updating.add(id));
    try {
      await action();
    } on Object catch (error) {
      if (!mounted) return;
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.adminLoadError(error.toString()),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _updating.remove(id));
    }
  }

  Future<void> _confirmDelete(PartnerOffer offer) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminPartnerOfferDeleteTitle),
        content: Text(l10n.adminPartnerOfferDeleteMessage(offer.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('adminPartnerOfferConfirmDelete'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.adminPartnerOfferDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(offer.id, () => _service.deleteOffer(offer.id));
    if (!mounted) return;
    context.showAppSnackBar(
      SnackBar(content: Text(l10n.adminPartnerOfferDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<PartnerOffer>>(
      stream: _offers,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.adminLoadError(snapshot.error.toString())),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data!;
        final offers = _locale == null
            ? all
            : all.where((offer) => offer.locale == _locale).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  l10n.adminPartnerOffersSummary(
                    all.length,
                    all.where((offer) => offer.active).length,
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                FilledButton.icon(
                  key: const Key('adminPartnerOfferAdd'),
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.adminPartnerOffersAdd),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: Text(l10n.adminPartnerOffersAllLocales),
                  selected: _locale == null,
                  onSelected: (_) => setState(() => _locale = null),
                ),
                for (final locale in kPartnerOfferLocales)
                  ChoiceChip(
                    key: Key('adminPartnerOfferLocale_$locale'),
                    label: Text(locale.toUpperCase()),
                    selected: _locale == locale,
                    onSelected: (_) => setState(() => _locale = locale),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (offers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  l10n.adminPartnerOffersEmpty,
                  textAlign: TextAlign.center,
                ),
              ),
            for (final offer in offers)
              _AdminOfferTile(
                offer: offer,
                busy: _updating.contains(offer.id),
                onToggle: (active) => _run(
                  offer.id,
                  () => _service.toggleActive(offer.id, active),
                ),
                onEdit: () => _openForm(offer),
                onDelete: () => _confirmDelete(offer),
              ),
          ],
        );
      },
    );
  }
}

class _AdminOfferTile extends StatelessWidget {
  const _AdminOfferTile({
    required this.offer,
    required this.busy,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final PartnerOffer offer;
  final bool busy;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      key: Key('adminPartnerOffer_${offer.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${offer.partnerName} · ${offer.locale.toUpperCase()}'
                        ' · ${l10n.adminPartnerOfferPriorityShort(offer.priority)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  key: Key('adminPartnerOfferActive_${offer.id}'),
                  value: offer.active,
                  onChanged: busy ? null : onToggle,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final tag in offer.tags)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(partnerOfferTagLabel(l10n, tag)),
                  ),
                if (offer.proCouponCode != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.local_offer_outlined, size: 16),
                    label: Text(offer.proCouponCode!),
                  ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  key: Key('adminPartnerOfferEdit_${offer.id}'),
                  onPressed: busy ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.adminPartnerOfferEdit),
                ),
                TextButton.icon(
                  key: Key('adminPartnerOfferDelete_${offer.id}'),
                  onPressed: busy ? null : onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.adminPartnerOfferDelete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Create/edit form with a live preview of the offer card for Free and PRO.
class AdminPartnerOfferFormScreen extends StatefulWidget {
  const AdminPartnerOfferFormScreen({this.offer, this.service, super.key});

  final PartnerOffer? offer;
  final PartnerOffersService? service;

  @override
  State<AdminPartnerOfferFormScreen> createState() =>
      _AdminPartnerOfferFormScreenState();
}

class _AdminPartnerOfferFormScreenState
    extends State<AdminPartnerOfferFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _partnerName;
  late final TextEditingController _url;
  late final TextEditingController _ctaLabel;
  late final TextEditingController _coupon;
  late final TextEditingController _discount;
  late final TextEditingController _priority;
  late String _locale;
  late Set<String> _tags;
  late bool _active;
  bool _tagsError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;
    _title = TextEditingController(text: offer?.title ?? '');
    _subtitle = TextEditingController(text: offer?.subtitle ?? '');
    _partnerName = TextEditingController(text: offer?.partnerName ?? '');
    _url = TextEditingController(text: offer?.url ?? 'https://');
    _ctaLabel = TextEditingController(text: offer?.ctaLabel ?? '');
    _coupon = TextEditingController(text: offer?.proCouponCode ?? '');
    _discount = TextEditingController(text: offer?.proDiscountLabel ?? '');
    _priority = TextEditingController(
      text: '${offer?.priority ?? kDefaultPartnerOfferPriority}',
    );
    _locale = offer?.locale ?? 'pl';
    _tags = {...?offer?.tags};
    _active = offer?.active ?? true;
    for (final controller in _controllers) {
      controller.addListener(_refreshPreview);
    }
  }

  List<TextEditingController> get _controllers => [
    _title,
    _subtitle,
    _partnerName,
    _url,
    _ctaLabel,
    _coupon,
    _discount,
    _priority,
  ];

  void _refreshPreview() => setState(() {});

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  PartnerOffer _draft() => PartnerOffer(
    id: widget.offer?.id ?? '',
    title: _title.text.trim(),
    subtitle: _optional(_subtitle),
    partnerName: _partnerName.text.trim(),
    url: _url.text.trim(),
    ctaLabel: _optional(_ctaLabel),
    locale: _locale,
    tags: [
      for (final tag in kPartnerOfferTags)
        if (_tags.contains(tag)) tag,
    ],
    proCouponCode: _optional(_coupon) == null
        ? null
        : normalizePartnerCouponCode(_coupon.text),
    proDiscountLabel: _optional(_discount),
    priority:
        int.tryParse(_priority.text.trim()) ?? kDefaultPartnerOfferPriority,
    active: _active,
  );

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    setState(() => _tagsError = _tags.isEmpty);
    if (!valid || _tags.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      await (widget.service ?? PartnerOffersService.instance).saveOffer(
        _draft(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showAppSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            )!.adminPartnerOfferSaveError(error.toString()),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.adminPartnerOfferRequired : null;
    final draft = _draft();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.offer == null
              ? l10n.adminPartnerOfferNewTitle
              : l10n.adminPartnerOfferEditTitle,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              TextFormField(
                key: const Key('adminPartnerOfferTitle'),
                controller: _title,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldTitle,
                ),
                validator: required,
              ),
              TextFormField(
                key: const Key('adminPartnerOfferSubtitle'),
                controller: _subtitle,
                maxLength: 160,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldSubtitle,
                ),
              ),
              TextFormField(
                key: const Key('adminPartnerOfferPartner'),
                controller: _partnerName,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldPartner,
                ),
                validator: required,
              ),
              TextFormField(
                key: const Key('adminPartnerOfferUrl'),
                controller: _url,
                maxLength: 1000,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldUrl,
                ),
                validator: (value) => isValidPartnerOfferUrl(value ?? '')
                    ? null
                    : l10n.adminPartnerOfferUrlInvalid,
              ),
              TextFormField(
                key: const Key('adminPartnerOfferCta'),
                controller: _ctaLabel,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldCta,
                  hintText: l10n.partnerOfferOpenShop,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.adminPartnerOfferFieldLocale,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                key: const Key('adminPartnerOfferLocale'),
                segments: [
                  for (final locale in kPartnerOfferLocales)
                    ButtonSegment(
                      value: locale,
                      label: Text(locale.toUpperCase()),
                    ),
                ],
                selected: {_locale},
                onSelectionChanged: (value) =>
                    setState(() => _locale = value.first),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.adminPartnerOfferFieldTags,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final tag in kPartnerOfferTags)
                    FilterChip(
                      key: Key('adminPartnerOfferTag_$tag'),
                      label: Text(partnerOfferTagLabel(l10n, tag)),
                      selected: _tags.contains(tag),
                      onSelected: (selected) => setState(() {
                        selected ? _tags.add(tag) : _tags.remove(tag);
                        if (_tags.isNotEmpty) _tagsError = false;
                      }),
                    ),
                ],
              ),
              if (_tagsError)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.adminPartnerOfferTagsRequired,
                    key: const Key('adminPartnerOfferTagsError'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('adminPartnerOfferCoupon'),
                controller: _coupon,
                maxLength: 40,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldCoupon,
                  helperText: l10n.adminPartnerOfferCouponHint,
                ),
              ),
              TextFormField(
                key: const Key('adminPartnerOfferDiscount'),
                controller: _discount,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldDiscount,
                  hintText: l10n.partnerOfferProDiscountDefault,
                ),
              ),
              TextFormField(
                key: const Key('adminPartnerOfferPriority'),
                controller: _priority,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.adminPartnerOfferFieldPriority,
                  helperText: l10n.adminPartnerOfferPriorityHint,
                ),
                validator: (value) => int.tryParse((value ?? '').trim()) == null
                    ? l10n.adminPartnerOfferPriorityInvalid
                    : null,
              ),
              SwitchListTile(
                key: const Key('adminPartnerOfferActiveSwitch'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.adminPartnerOfferFieldActive),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.adminPartnerOfferPreviewPro,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              PartnerOfferCard(
                key: const Key('adminPartnerOfferPreviewPro'),
                offer: _previewOf(draft, l10n),
                isPro: true,
              ),
              Text(
                l10n.adminPartnerOfferPreviewFree,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              PartnerOfferCard(
                key: const Key('adminPartnerOfferPreviewFree'),
                offer: _previewOf(draft, l10n),
                isPro: false,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('adminPartnerOfferSave'),
                onPressed: _saving ? null : () => unawaited(_save()),
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PartnerOffer _previewOf(PartnerOffer draft, AppLocalizations l10n) =>
      PartnerOffer(
        id: 'preview',
        title: draft.title.isEmpty
            ? l10n.adminPartnerOfferFieldTitle
            : draft.title,
        subtitle: draft.subtitle,
        partnerName: draft.partnerName.isEmpty
            ? l10n.adminPartnerOfferFieldPartner
            : draft.partnerName,
        url: draft.url,
        ctaLabel: draft.ctaLabel,
        locale: draft.locale,
        tags: draft.tags,
        proCouponCode: draft.proCouponCode,
        proDiscountLabel: draft.proDiscountLabel,
        priority: draft.priority,
        active: draft.active,
      );
}
