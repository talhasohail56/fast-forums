// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forums_repository/forums_repository.dart';

import '../../auth/bloc/auth_bloc.dart';
import '../../common/time_format.dart';
import '../bloc/replies_bloc.dart';

class TopicDetailPage extends StatelessWidget {
  const TopicDetailPage({super.key, required this.topic});
  final Topic topic;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RepliesBloc>(
      create: (ctx) => RepliesBloc(
        repository: ctx.read<ForumsDbRepository>(),
        topicId: topic.id,
      )..add(const RepliesSubscribed()),
      child: _TopicDetailView(topic: topic),
    );
  }
}

class _TopicDetailView extends StatefulWidget {
  const _TopicDetailView({required this.topic});
  final Topic topic;

  @override
  State<_TopicDetailView> createState() => _TopicDetailViewState();
}

class _TopicDetailViewState extends State<_TopicDetailView> {
  final _replyCtrl = TextEditingController();
  final _replyFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _replyCtrl.dispose();
    _replyFocus.dispose();
    super.dispose();
  }

  void _post() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final author = context.read<AuthBloc>().state.user;
    context.read<RepliesBloc>().add(
          ReplyPostRequested(body: _replyCtrl.text, author: author),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Topic')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: BlocConsumer<RepliesBloc, RepliesState>(
                listenWhen: (a, b) =>
                    (a.errorMessage != b.errorMessage &&
                        b.errorMessage != null) ||
                    (a.posting && !b.posting && b.errorMessage == null),
                listener: (context, state) {
                  if (state.errorMessage != null) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                          SnackBar(content: Text(state.errorMessage!)));
                  } else {
                    _replyCtrl.clear();
                    _replyFocus.unfocus();
                  }
                },
                builder: (context, state) {
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _TopicHeader(topic: t),
                      const SizedBox(height: 16),
                      Text(
                        'Replies (${state.replies.length})',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (state.status == RepliesStatus.loading ||
                          state.status == RepliesStatus.initial)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child:
                              Center(child: CircularProgressIndicator()),
                        )
                      else if (state.replies.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'No replies yet. Be the first to respond.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        ...state.replies.map((r) => _ReplyTile(reply: r)),
                    ],
                  );
                },
              ),
            ),
            _Composer(
              formKey: _formKey,
              controller: _replyCtrl,
              focusNode: _replyFocus,
              onSend: _post,
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicHeader extends StatelessWidget {
  const _TopicHeader({required this.topic});
  final Topic topic;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(topic.title,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'By ${topic.authorName} · ${formatPostedAt(topic.createdAt)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(topic.body, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _ReplyTile extends StatelessWidget {
  const _ReplyTile({required this.reply});
  final Reply reply;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  reply.authorName.isEmpty
                      ? '?'
                      : reply.authorName[0].toUpperCase(),
                  style: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reply.authorName,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(formatPostedAt(reply.createdAt),
                  style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(reply.body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.formKey,
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });
  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          8,
          12,
          8 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: formKey,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    hintText: 'Write a reply…',
                    counterText: '',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Cannot be empty';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 8),
              BlocBuilder<RepliesBloc, RepliesState>(
                buildWhen: (a, b) => a.posting != b.posting,
                builder: (context, state) {
                  return IconButton.filled(
                    onPressed: state.posting ? null : onSend,
                    icon: state.posting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
