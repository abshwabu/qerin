import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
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
                    _buildUnpairedView(context)
                  else if (_overview.status == 'pending')
                    _buildPendingView(context)
                  else
                    _buildActivePartnerView(context),
                ],
              ),
            ),
    );
  }

  Widget _buildUnpairedView(BuildContext context) {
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
                  'Accountability Partner',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Private by default. Your partner only sees whether you completed a session today and your streak-free consistency summary — never Salah data or recall details.',
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(communityRepositoryProvider)
                        .createInvite();
                    await _load();
                  },
                  child: const Text('Create Invite Code'),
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
                  'Have an invite code?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _inviteCodeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Enter 8-character invite code',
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
                  child: const Text('Pair with Partner'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingView(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share your invite code',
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
            const Text('Waiting for your partner to accept.'),
          ],
        ),
      ),
    );
  }

  Widget _buildActivePartnerView(BuildContext context) {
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
                _overview.partnerName ?? 'Your Partner',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(color: AppColors.warmSand),
              ),
              const SizedBox(height: 8),
              Text(
                'Completed session today: ${_overview.completedSessionToday == true ? "Yes" : "Not yet"}',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppColors.offWhite),
              ),
              const SizedBox(height: 4),
              Text(
                'Consistency: ${_overview.activeDaysLast7 ?? 0} days (7d) · ${_overview.activeDaysLast30 ?? 0} days (30d)',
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
                          label: Text(m),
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
          decoration: const InputDecoration(
            labelText: 'Optional note for your partner',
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
                'May Allah bless your Hifz today!',
              ),
              child: const Text('Send Encouragement'),
            ),
            OutlinedButton(
              onPressed: () => _sendAction(
                'weekly_checkin',
                'Assalamu alaykum — how is your week going?',
              ),
              child: const Text('Weekly Check-In'),
            ),
            OutlinedButton(
              onPressed: () => _sendAction(
                'help_me_return',
                'Please keep me in your dua, I am easing back in.',
              ),
              child: const Text('Help Me Return'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SwitchListTile(
          title: const Text('Share my milestones with partner'),
          subtitle: const Text('Off by default. Salah & recall stay private.'),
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
                child: const Text('Unpair'),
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
                child: const Text('Block & Report'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
