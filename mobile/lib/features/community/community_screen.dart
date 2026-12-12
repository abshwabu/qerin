import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/theme/app_colors.dart';
import '../auth/presentation/auth_controller.dart';
import 'data/community_repository.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  PartnerOverview _overview = const PartnerOverview();
  bool _loading = true;
  final _inviteCodeController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inviteCodeController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data =
          await ref.read(communityRepositoryProvider).fetchActivePartnership();
      if (mounted) {
        setState(() {
          _overview = data;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendAction(String type, String defaultMessage) async {
    final id = _overview.partnershipId;
    if (id == null) return;
    final text = _messageController.text.trim().isNotEmpty
        ? _messageController.text.trim()
        : defaultMessage;

    await ref.read(communityRepositoryProvider).sendCheckin(
          partnershipId: id,
          type: type,
          message: text,
        );
    _messageController.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;

    if (user?.isOfflineGuest == true) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navCommunity)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 44,
                      color: AppColors.deepForest,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Companion & Ustaz Require an Account',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'You are currently using Offline Mode. To connect with an accountability companion or an Ustaz, please sign in or create a free account.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        ref.read(authControllerProvider.notifier).logout();
                      },
                      child: const Text('Sign In / Create Account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCommunity)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_overview.partnershipId == null)
                    _buildUnpairedView(context, l10n)
                  else if (_overview.status == 'pending')
                    _buildPendingView(context, l10n)
                  else
                    _buildActivePartnerView(context, l10n),
                ],
              ),
            ),
    );
  }

  Widget _buildUnpairedView(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.partnerTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(l10n.partnerPrivacyDesc),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(communityRepositoryProvider)
                        .createInvite();
                    await _load();
                  },
                  child: Text(l10n.createInviteCode),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.haveInviteCode,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _inviteCodeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: l10n.enterInviteCode,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () async {
                    final code = _inviteCodeController.text.trim();
                    if (code.isEmpty) return;
                    await ref
                        .read(communityRepositoryProvider)
                        .acceptInvite(code);
                    _inviteCodeController.clear();
                    await _load();
                  },
                  child: Text(l10n.pairWithPartner),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingView(BuildContext context, AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.shareInviteCodeTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            SelectableText(
              _overview.inviteCode ?? '',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppColors.deepForest,
                    letterSpacing: 3,
                  ),
            ),
            const SizedBox(height: 12),
            Text(l10n.waitingForPartner),
          ],
        ),
      ),
    );
  }

  Widget _buildActivePartnerView(BuildContext context, AppLocalizations l10n) {
    final id = _overview.partnershipId!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.deepForest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _overview.partnerName ?? l10n.yourPartnerFallback,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(color: AppColors.warmSand),
              ),
              const SizedBox(height: 8),
              Text(
                _overview.completedSessionToday == true
                    ? l10n.completedTodayYes
                    : l10n.completedTodayNo,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppColors.offWhite),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.consistencySummaryLine(
                  _overview.activeDaysLast7 ?? 0,
                  _overview.activeDaysLast30 ?? 0,
                ),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.offWhite.withValues(alpha: 0.85)),
              ),
              if (_overview.sharedMilestones.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: _overview.sharedMilestones
                      .map(
                        (m) => Chip(
                          label: Text(
                            localizeMilestoneTitle(l10n, m.key, m.title),
                          ),
                          backgroundColor: AppColors.warmSandLight,
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _messageController,
          decoration: InputDecoration(
            labelText: l10n.optionalNoteForPartner,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () => _sendAction(
                'encouragement',
                l10n.sendEncouragement,
              ),
              child: Text(l10n.sendEncouragement),
            ),
            OutlinedButton(
              onPressed: () => _sendAction(
                'weekly_checkin',
                l10n.weeklyCheckin,
              ),
              child: Text(l10n.weeklyCheckin),
            ),
            OutlinedButton(
              onPressed: () => _sendAction(
                'help_me_return',
                l10n.helpMeReturn,
              ),
              child: Text(l10n.helpMeReturn),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SwitchListTile(
          title: Text(l10n.shareMyMilestones),
          subtitle: Text(l10n.shareMyMilestonesSubtitle),
          value: _overview.shareMyMilestones,
          onChanged: (v) async {
            await ref.read(communityRepositoryProvider).updatePrivacy(v);
            await _load();
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  await ref.read(communityRepositoryProvider).unpair(id);
                  await _load();
                },
                child: Text(l10n.unpairAction),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  await ref
                      .read(communityRepositoryProvider)
                      .block(id, reason: 'User blocked');
                  await _load();
                },
                child: Text(l10n.blockAndReport),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
