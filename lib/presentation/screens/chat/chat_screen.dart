import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khetify/core/theme/app_colors.dart';
import 'package:khetify/core/theme/app_spacing.dart';
import 'package:khetify/core/theme/app_typography.dart';
import 'package:khetify/core/widgets/app_button.dart';
import 'package:khetify/domain/models/chat_model.dart';
import 'package:khetify/presentation/providers/chat_provider.dart';
import 'package:khetify/core/utils/app_utils.dart';
import 'package:khetify/core/widgets/connectivity_indicator.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isVoiceMode = false;
  bool _isRecording = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).sendMessage(text.trim());
    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(500.ms, () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messagesAsync = ref.watch(chatProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            _buildAppBar(theme),

            // Messages
            Expanded(
              child: messagesAsync.when(
                data: (messages) {
                  if (messages.isEmpty) {
                    return _buildEmptyState(theme);
                  }
                  return _buildMessageList(theme, messages);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => _buildEmptyState(theme),
              ),
            ),

            // Suggestions / Quick Replies
            _buildSuggestionsRow(theme),

            // Input Bar
            _buildInputBar(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
            splashRadius: 20,
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.eco_rounded, color: AppColors.primary, size: 24),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Farming Assistant',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    const ConnectivityIndicator(),
                    AppSpacing.hGapXs,
                    Text(
                      'Assistant',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () {
              ref.read(chatProvider.notifier).clearChat();
            },
            splashRadius: 20,
            tooltip: 'Clear chat',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.eco_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            AppSpacing.vGapMd,
            Text(
              'Ask me anything about farming!',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGapSm,
            Text(
              'Crops, pests, weather, market prices,\nsoil health, and more',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(ThemeData theme, List<ChatMessage> messages) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppSpacing.md),
      physics: const BouncingScrollPhysics(),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isLast = index == messages.length - 1;
        return _buildMessageBubble(theme, message, isLast);
      },
    );
  }

  Widget _buildMessageBubble(ThemeData theme, ChatMessage message, bool isLast) {
    final isAi = message.type == MessageType.ai;
    final isSystem = message.type == MessageType.system;

    if (isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              message.content,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    if (message.isLoading) {
      return _buildTypingIndicator(theme);
    }

    return Padding(
      padding: EdgeInsets.only(
        left: isAi ? 0 : 60,
        right: isAi ? 60 : 0,
        top: 8,
        bottom: isLast ? 0 : 4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isAi ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isAi) ...[
            const Spacer(),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isAi
                    ? theme.colorScheme.surfaceVariant
                    : theme.colorScheme.primary,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isAi ? 4 : 16),
                  bottomRight: Radius.circular(isAi ? 16 : 4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.content,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isAi
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onPrimary,
                      height: 1.5,
                    ),
                  ),
                  if (isAi && message.content.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppUtils.formatTime(message.timestamp),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: (isAi
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onPrimary)
                                .withOpacity(0.6),
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.copy_rounded,
                          size: 12,
                          color: (isAi
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onPrimary)
                              .withOpacity(0.4),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ).animate().fadeIn(
                  duration: 300.ms,
                  curve: Curves.easeOutCubic,
                ).slideX(
                  begin: isAi ? -0.1 : 0.1,
                  duration: 300.ms,
                  curve: Curves.easeOutCubic,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(right: 60, top: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant,
                    shape: BoxShape.circle,
                  ),
                ).animate(
                  delay: (index * 200).ms,
                ).scale(
                  begin: 0.5,
                  end: 1.2,
                  duration: 600.ms,
                  curve: Curves.easeInOutSine,
                ).then().scale(
                  begin: 1.2,
                  end: 0.5,
                  duration: 600.ms,
                  curve: Curves.easeInOutSine,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsRow(ThemeData theme) {
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: ChatMessage.quickReplies.take(4).map((reply) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: Text(reply['icon']!, style: const TextStyle(fontSize: 16)),
              label: Text(reply['text']!, style: const TextStyle(fontSize: 12)),
              onPressed: () => _sendMessage(reply['text']!),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInputBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Voice / Text toggle
          GestureDetector(
            onTap: () {
              setState(() => _isVoiceMode = !_isVoiceMode);
              HapticFeedback.lightImpact();
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _isVoiceMode
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _isVoiceMode ? Icons.keyboard_rounded : Icons.mic_rounded,
                color: _isVoiceMode ? AppColors.primary : theme.colorScheme.onSurfaceVariant,
                size: 22,
              ),
            ),
          ),

          AppSpacing.hGapSm,

          // Input field
          Expanded(
            child: _isVoiceMode ? _buildVoiceButton(theme) : _buildTextField(theme),
          ),

          AppSpacing.hGapSm,

          // Send button
          GestureDetector(
            onTap: () {
              if (_messageController.text.trim().isNotEmpty) {
                _sendMessage(_messageController.text);
              }
            },
            child: AnimatedContainer(
              duration: 200.ms,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _messageController.text.trim().isNotEmpty
                    ? AppColors.primary
                    : theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.send_rounded,
                color: _messageController.text.trim().isNotEmpty
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(ThemeData theme) {
    return TextField(
      controller: _messageController,
      textCapitalization: TextCapitalization.sentences,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Ask about farming...',
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        filled: true,
        fillColor: theme.colorScheme.surfaceVariant,
      ),
      maxLines: 1,
      textInputAction: TextInputAction.send,
      onSubmitted: _sendMessage,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildVoiceButton(ThemeData theme) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isRecording = true);
        HapticFeedback.mediumImpact();
      },
      onTapUp: (_) {
        setState(() => _isRecording = false);
        HapticFeedback.lightImpact();
      },
      onTapCancel: () {
        setState(() => _isRecording = false);
      },
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: _isRecording
              ? AppColors.dangerRed.withOpacity(0.1)
              : theme.colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: _isRecording
              ? Border.all(color: AppColors.dangerRed, width: 1)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
              color: _isRecording ? AppColors.dangerRed : theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
            AppSpacing.hGapSm,
            Text(
              _isRecording ? 'Recording...' : 'Tap to Speak',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _isRecording
                    ? AppColors.dangerRed
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

