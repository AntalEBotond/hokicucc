part of menu_screen;

mixin _FeedSection on State<MenuScreen> {
  /// TODO(menu): Restore advanced interactions (comment sheet, multi-reaction bar)
  /// when product requirements are clarified.
  final List<Map<String, dynamic>> _posts = [];
  bool _loadingPosts = false;
  final Map<int, Map<String, int>> _reactionCounts = {};
  final Map<int, String?> _userReactions = {};
  final Map<int, int> _commentCounts = {};
  final ScrollController _feedCtrl = ScrollController();

  void initFeed() {
    _fetchPosts();
  }

  void disposeFeed() {
    _feedCtrl.dispose();
  }

  List<Widget> buildHomeActions(BuildContext context) {
    final iconColor = Theme.of(context).colorScheme.onSurface;
    Widget circle(IconData icon, {VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: InkResponse(
            onTap: onTap,
            radius: 20,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: iconColor),
            ),
          ),
        );
    return [
      circle(Icons.add_box_outlined, onTap: () => _toast(context, I18n.t(context, 'create'))),
      circle(Icons.search, onTap: () => _toast(context, I18n.t(context, 'search'))),
      circle(Icons.message_outlined, onTap: () => _toast(context, I18n.t(context, 'messages'))),
      const SizedBox(width: 6),
    ];
  }

  Widget _buildFeed(BuildContext context, ThemeData theme) {
    final width = MediaQuery.of(context).size.width;
    final isCompact = width < 700;

    final children = <Widget>[
      if (!isCompact) _homeTopBar(context),
      const SizedBox(height: 8),
      _homeComposer(context),
      const Divider(height: 24),
      if (_loadingPosts)
        ...List.generate(4, (_) => const SkeletonPostCard()).expand((w) => [w, const SizedBox(height: 12)]),
      if (!_loadingPosts && _posts.isEmpty)
        Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text('Nu exista', style: theme.textTheme.bodyMedium)),
        ),
      if (!_loadingPosts && _posts.isNotEmpty)
        ..._posts.map((p) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: _postCard(context, p),
            )),
    ];

    return RefreshIndicator(
      onRefresh: _fetchPosts,
      child: ListView(
        controller: _feedCtrl,
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        children: children,
      ),
    );
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(milliseconds: 900)),
    );
  }

  Widget _homeTopBar(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Text('Aplicatie', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          ...buildHomeActions(context),
        ],
      ),
    );
  }

  Widget _homeComposer(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withOpacity(0.2)),
        ),
        child: FutureBuilder<_ComposerAvatar>(
          future: _loadAvatarForComposer(),
          builder: (context, snap) {
            final data = snap.data;
            return Row(
              children: [
                FramedAvatar(
                  image: data?.img,
                  name: data?.initials ?? '🙂',
                  radius: 16,
                  frameStyle: data?.frame ?? 'none',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () => _openCreatePost(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        I18n.t(context, 'whats_on_your_mind'),
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _openCreatePost(context),
                  icon: const Icon(Icons.image_outlined),
                  splashRadius: 20,
                  color: theme.iconTheme.color,
                )
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _fetchPosts() async {
    if (!mounted) return;
    setState(() => _loadingPosts = true);
    try {
      final api = ApiService();
      final list = await api.getPosts(limit: 20, offset: 0);
      if (!mounted) return;
      setState(() {
        _posts
          ..clear()
          ..addAll(list);
        _loadingPosts = false;
      });
      for (final p in list) {
        final pid = (p['id'] as num?)?.toInt();
        if (pid != null) {
          unawaited(_refreshReactionsFor(pid));
          unawaited(_ensureCommentsCount(pid));
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingPosts = false);
      _toast(context, 'Nu s-au putut încărca postările');
    }
  }

  Future<void> _openCreatePost(BuildContext context, {Map<String, dynamic>? existing}) async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString('auth_token');
    if (token == null) {
      _toast(context, I18n.t(context, 'not_authenticated'));
      return;
    }
    final isEdit = existing != null;
    final controller = TextEditingController(text: (existing?['content'] as String?) ?? '');
    final theme = Theme.of(context);
    XFile? pickedImage;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: StatefulBuilder(builder: (ctx2, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: Text(
                            isEdit ? I18n.t(context, 'edit_post') : I18n.t(context, 'create_post'),
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: I18n.t(context, 'close'),
                        onPressed: () => Navigator.pop(ctx, false),
                        icon: const Icon(Icons.close),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    maxLines: 6,
                    minLines: 3,
                    decoration: InputDecoration(
                      hintText: I18n.t(context, 'share_something'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: () async {
                          final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                          if (file != null) {
                            setSheetState(() => pickedImage = file);
                          }
                        },
                        icon: const Icon(Icons.image),
                        label: Text(I18n.t(context, 'add_image')),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: controller.text.trim().isEmpty
                            ? null
                            : () => Navigator.pop(ctx, true),
                        child: Text(isEdit ? I18n.t(context, 'save') : I18n.t(context, 'publish')),
                      ),
                    ],
                  ),
                  if (pickedImage != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: FutureBuilder<Uint8List>(
                        future: pickedImage!.readAsBytes(),
                        builder: (context, snap) {
                          if (!snap.hasData) {
                            return const SizedBox(
                              height: 160,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return Image.memory(snap.data!, height: 160, fit: BoxFit.cover);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        );
      },
    );

    if (result != true) {
      controller.dispose();
      return;
    }

    try {
      final content = controller.text.trim();
      if (content.isEmpty) return;
      if (pickedImage != null) {
        if (kIsWeb) {
          final bytes = await pickedImage!.readAsBytes();
          await ApiService().createPostWithImageBytes(
            token,
            content,
            bytes,
            filename: pickedImage!.name.isNotEmpty ? pickedImage!.name : 'upload.jpg',
          );
        } else {
          await ApiService().createPostWithImage(
            token,
            content,
            pickedImage!.path,
            filename: pickedImage!.name,
          );
        }
      } else {
        await ApiService().createPost(token, content);
      }
      await _fetchPosts();
      _toast(context, I18n.t(context, 'post_published'));
    } catch (e) {
      _toast(context, '${I18n.t(context, 'save_failed')}: $e');
    } finally {
      controller.dispose();
    }
  }

  String _normalizeUploadUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    return ApiService.uploadBaseUrl + url;
  }

  Widget _postCard(BuildContext context, Map<String, dynamic> post) {
    final theme = Theme.of(context);
    final postId = (post['id'] as num?)?.toInt() ?? 0;
    final liked = (_userReactions[postId] == 'like');
    final likeCount = _reactionCounts[postId]?['like'] ?? (post['likes'] as int? ?? 0);
    final commentCount = _commentCounts[postId] ?? (post['comments_count'] as int? ?? 0);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 10)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _postHeader(context, post),
          if ((post['content'] as String?)?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(post['content'] as String, style: theme.textTheme.bodyMedium),
          ],
          if ((post['image_url'] as String?)?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            _postMedia(context, post['image_url'] as String),
          ],
          const SizedBox(height: 12),
          _postFooter(context, postId: postId, liked: liked, likeCount: likeCount, commentCount: commentCount),
        ],
      ),
    );
  }

  Widget _postHeader(BuildContext context, Map<String, dynamic> post) {
    final theme = Theme.of(context);
    final user = post['user'] as Map<String, dynamic>?;
    final name = (user?['name'] as String?) ?? 'Utilizator';
    final avatar = (user?['avatar'] as String?) ?? '';
    final initials = name.isNotEmpty ? name[0] : 'U';
    final frame = (user?['frame'] as String?) ?? 'none';
    final createdAt = post['created_at'] as String?;
    final visibility = post['visibility'] as String? ?? 'public';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FramedAvatar(
          image: avatar.isNotEmpty ? NetworkImage(_normalizeUploadUrl(avatar)) : null,
          name: name,
          radius: 20,
          frameStyle: frame,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(_timeAgo(createdAt), style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                  const SizedBox(width: 6),
                  Icon(_visibilityIcon(visibility), size: 14, color: theme.hintColor),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.more_horiz),
          onPressed: () => _toast(context, I18n.t(context, 'coming_soon')),
        )
      ],
    );
  }

  Widget _postMedia(BuildContext context, String url) {
    final normalized = _normalizeUploadUrl(url);
    return GestureDetector(
      onTap: () => _openImageViewer(context, normalized),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          normalized,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                    : null),
              ),
            );
          },
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            color: Colors.black12,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image, size: 32),
          ),
        ),
      ),
    );
  }

  Widget _postFooter(BuildContext context,
      {required int postId, required bool liked, required int likeCount, required int commentCount}) {
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          icon: AnimatedLikeIcon(active: liked),
          onPressed: () => _toggleLike(context, postId),
        ),
        Text('$likeCount', style: theme.textTheme.bodySmall),
        const SizedBox(width: 16),
        IconButton(
          icon: const Icon(Icons.mode_comment_outlined),
          onPressed: () => _toast(context, I18n.t(context, 'coming_soon')),
        ),
        Text('$commentCount', style: theme.textTheme.bodySmall),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () => _toast(context, I18n.t(context, 'coming_soon')),
        ),
      ],
    );
  }

  Future<void> _toggleLike(BuildContext context, int postId) async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString('auth_token');
    if (token == null) {
      _toast(context, I18n.t(context, 'not_authenticated'));
      return;
    }
    try {
      await ApiService().reactToPost(token, postId, type: 'like');
      await _refreshReactionsFor(postId);
    } catch (e) {
      _toast(context, 'Eroare: $e');
    }
  }

  Future<void> _ensureCommentsCount(int postId) async {
    if (_commentCounts.containsKey(postId)) return;
    try {
      final list = await ApiService().getComments(postId);
      if (!mounted) return;
      setState(() => _commentCounts[postId] = list.length);
    } catch (_) {}
  }

  Future<void> _refreshReactionsFor(int postId) async {
    try {
      final data = await ApiService().getReactions(postId);
      final countsRaw = (data['counts'] as Map?) ?? const {};
      final parsed = <String, int>{};
      for (final entry in countsRaw.entries) {
        final v = entry.value;
        if (v is num) parsed[entry.key.toString()] = v.toInt();
      }
      if (!mounted) return;
      setState(() {
        _reactionCounts[postId] = parsed;
        _userReactions[postId] = data['user_reaction'] as String?;
      });
    } catch (_) {}
  }

  IconData _visibilityIcon(String value) {
    switch (value) {
      case 'friends':
        return Icons.group;
      case 'private':
        return Icons.lock;
      default:
        return Icons.public;
    }
  }

  String _timeAgo(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.tryParse(iso)?.toLocal();
      if (dt == null) return '';
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'acum câteva sec.';
      if (diff.inMinutes < 60) return 'acum ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'acum ${diff.inHours} h';
      if (diff.inDays < 7) return 'acum ${diff.inDays} z';
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  Future<_ComposerAvatar> _loadAvatarForComposer() async {
    final sp = await SharedPreferences.getInstance();
    final name = sp.getString('profile_name') ?? 'U';
    final frame = sp.getString('profile_avatar_frame') ?? 'none';
    final avatarUrl = sp.getString('profile_avatar_url');
    ImageProvider? image;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      image = NetworkImage(_normalizeUploadUrl(avatarUrl));
    }
    return _ComposerAvatar(image, name.isNotEmpty ? name[0] : 'U', frame);
  }

  void _openImageViewer(BuildContext context, String url) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          child: Image.network(url, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _ComposerAvatar {
  const _ComposerAvatar(this.img, this.initials, this.frame);
  final ImageProvider? img;
  final String initials;
  final String frame;
}

class AnimatedLikeIcon extends StatefulWidget {
  const AnimatedLikeIcon({super.key, required this.active});

  final bool active;

  @override
  State<AnimatedLikeIcon> createState() => _AnimatedLikeIconState();
}

class _AnimatedLikeIconState extends State<AnimatedLikeIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedLikeIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _controller.forward(from: 0).then((_) {
        if (mounted) {
          _controller.reverse();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.active ? Theme.of(context).colorScheme.primary : Theme.of(context).iconTheme.color;
    return ScaleTransition(
      scale: _scale,
      child: Icon(widget.active ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined, size: 18, color: color),
    );
  }
}
