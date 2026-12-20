import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/borrowbox_service.dart';
import '../../ui/borrowbox_ui.dart';

class BorrowingsScreen extends StatefulWidget {
  const BorrowingsScreen({super.key});
  @override
  State<BorrowingsScreen> createState() => _BorrowingsScreenState();
}

class _BorrowingsScreenState extends State<BorrowingsScreen> {
  String _status = 'All statuses';
  String _search = '';

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Column(children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: const Color(0xFFE4F1EB),
                borderRadius: BorderRadius.circular(16)),
            child: const TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: BorrowBoxUi.primary,
                unselectedLabelColor: BorrowBoxUi.muted,
                labelStyle:
                    TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                unselectedLabelStyle:
                    TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x12143C31),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ]),
                tabs: [Tab(text: 'My requests'), Tab(text: 'Incoming')]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded,
                        color: BorrowBoxUi.primary),
                    hintText: 'Search item or person',
                  ),
                  onChanged: (value) =>
                      setState(() => _search = value.trim().toLowerCase()),
                ),
              ),
              const SizedBox(width: 8),
              FilterMenuChip(
                label: 'Status',
                value: _status,
                icon: Icons.filter_list_rounded,
                accentColor: BorrowBoxUi.tertiary,
                options: const [
                  'All statuses',
                  'Pending',
                  'Approved',
                  'Active',
                  'Returned',
                  'Rejected',
                  'Cancelled',
                  'Overdue',
                ],
                onChanged: (v) => setState(() => _status = v),
              ),
            ]),
          ),
          Expanded(
              child: TabBarView(children: [
            _Requests(owner: false, status: _status, search: _search),
            _Requests(owner: true, status: _status, search: _search),
          ]))
        ]),
      );
}

class _Requests extends StatelessWidget {
  const _Requests(
      {required this.owner, required this.status, required this.search});
  final bool owner;
  final String status;
  final String search;

  @override
  Widget build(BuildContext context) {
    final field = owner ? 'ownerId' : 'borrowerId';
    final stream = FirebaseFirestore.instance
        .collection('borrow_requests')
        .where(field, isEqualTo: BorrowBoxService.instance.uid)
        .snapshots();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, s) {
          if (s.hasError) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(20),
              child: SoftPanel(
                color: const Color(0xFFFFECEA),
                borderColor: const Color(0xFFFFC8C2),
                child: Text('Could not load requests: ${s.error}',
                    textAlign: TextAlign.center),
              ),
            ));
          }
          if (!s.hasData) {
            return const SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: ShimmerItemList(count: 3),
            );
          }
          if (s.data!.docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SoftPanel(
                  color: const Color(0xFFEAF7F1),
                  borderColor: const Color(0xFFC5E8D8),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                          owner
                              ? Icons.inbox_rounded
                              : Icons.handshake_outlined,
                          color: BorrowBoxUi.primary,
                          size: 28),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      owner
                          ? 'No incoming requests.'
                          : 'You have not requested any items yet.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ]),
                ),
              ),
            );
          }
          final docs = s.data!.docs.toList()
            ..sort((a, b) => ((b.data()['createdAt'] as Timestamp?)
                        ?.millisecondsSinceEpoch ??
                    0)
                .compareTo((a.data()['createdAt'] as Timestamp?)
                        ?.millisecondsSinceEpoch ??
                    0));
          final filtered = docs.where((doc) {
            final data = doc.data();
            final statusMatches =
                status == 'All statuses' || data['status'] == status;
            final person = (owner ? data['borrowerName'] : data['ownerName'])
                    ?.toString()
                    .toLowerCase() ??
                '';
            final textMatches = search.isEmpty ||
                (data['itemName'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(search) ||
                person.contains(search);
            return statusMatches && textMatches;
          }).toList();
          if (filtered.isEmpty) {
            return const Center(
                child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No requests match these filters.',
                  style: TextStyle(
                      color: BorrowBoxUi.muted, fontWeight: FontWeight.w600)),
            ));
          }
          return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final d = filtered[i];
                final x = d.data();
                final itemStatus = (x['status'] ?? 'Pending').toString();
                final hasMessage =
                    (x['message'] ?? '').toString().trim().isNotEmpty;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeSlideIn(
                    delay: i.clamp(0, 5) * 45,
                    child: SoftPanel(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: owner
                                      ? const Color(0xFFEDE9FE)
                                      : BorrowBoxUi.mint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  owner
                                      ? Icons.move_to_inbox_rounded
                                      : Icons.outbox_rounded,
                                  color: owner
                                      ? BorrowBoxUi.tertiary
                                      : BorrowBoxUi.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(x['itemName'] ?? 'Item',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${owner ? 'Borrower' : 'Owner'}: ${owner ? x['borrowerName'] ?? 'Member' : x['ownerName'] ?? 'Owner'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: BorrowBoxUi.muted,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusPill(label: itemStatus),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: BorrowBoxUi.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.date_range_rounded,
                                    size: 15, color: BorrowBoxUi.primary),
                                const SizedBox(width: 6),
                                Text(
                                  '${_date(x['startAt'])} → ${_date(x['returnAt'])}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: BorrowBoxUi.ink),
                                ),
                              ],
                            ),
                          ),
                          BorrowTimeline(status: itemStatus),
                          if (hasMessage) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F7FF),
                                borderRadius: BorderRadius.circular(12),
                                border: Border(
                                  left: BorderSide(
                                      color: BorrowBoxUi.tertiary
                                          .withValues(alpha: 0.6),
                                      width: 3),
                                ),
                              ),
                              child: Text('“${x['message']}”',
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      color: BorrowBoxUi.ink,
                                      height: 1.35)),
                            ),
                          ],
                          if (owner && itemStatus == 'Pending') ...[
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(44),
                                      foregroundColor: const Color(0xFFC83A32),
                                      side: const BorderSide(
                                          color: Color(0xFFF3C4C1)),
                                    ),
                                    onPressed: () =>
                                        _decide(context, d.id, false),
                                    child: const Text('Reject')),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(44),
                                    ),
                                    onPressed: () =>
                                        _decide(context, d.id, true),
                                    child: const Text('Approve')),
                              ),
                            ]),
                          ],
                          if (itemStatus == 'Approved') ...[
                            const SizedBox(height: 12),
                            Builder(builder: (context) {
                              final myConfirmed = x[field == 'ownerId'
                                      ? 'ownerHandoverConfirmed'
                                      : 'borrowerHandoverConfirmed'] ==
                                  true;
                              return SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(44)),
                                    onPressed: myConfirmed
                                        ? null
                                        : () => _handover(context, d.id, x),
                                    icon: Icon(
                                        myConfirmed
                                            ? Icons.hourglass_top_rounded
                                            : Icons.handshake_outlined,
                                        size: 18),
                                    label: Text(myConfirmed
                                        ? 'Waiting for confirmation'
                                        : 'Confirm handover')),
                              );
                            }),
                          ],
                          if (itemStatus == 'Active') ...[
                            const SizedBox(height: 12),
                            Builder(builder: (context) {
                              final myConfirmed = x[field == 'ownerId'
                                      ? 'ownerReturnConfirmed'
                                      : 'borrowerReturnConfirmed'] ==
                                  true;
                              return SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(44)),
                                    onPressed: myConfirmed
                                        ? null
                                        : () => _return(context, d.id, x),
                                    icon: Icon(
                                        myConfirmed
                                            ? Icons.hourglass_top_rounded
                                            : Icons.assignment_return_outlined,
                                        size: 18),
                                    label: Text(myConfirmed
                                        ? 'Waiting for confirmation'
                                        : 'Confirm item returned')),
                              );
                            }),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(42),
                                  ),
                                  onPressed: () => _openChat(
                                    context,
                                    d.id,
                                    (x['itemName'] ?? 'Item').toString(),
                                  ),
                                  icon: const Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 17),
                                  label: const Text('Message'),
                                ),
                              ),
                              if (itemStatus == 'Returned') ...[
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(42),
                                      backgroundColor: BorrowBoxUi.amber,
                                    ),
                                    onPressed: () => _openRating(
                                      context,
                                      (x['itemName'] ?? 'Item').toString(),
                                    ),
                                    icon: const Icon(Icons.star_rounded,
                                        size: 18),
                                    label: const Text('Rate'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              });
        });
  }

  String _date(dynamic value) => value is Timestamp
      ? value.toDate().toLocal().toString().split(' ').first
      : '—';

  Future<void> _decide(BuildContext context, String id, bool approve) async {
    try {
      await BorrowBoxService.instance.decideRequest(id, approve: approve);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _handover(
      BuildContext context, String id, Map<String, dynamic> x) async {
    try {
      await BorrowBoxService.instance.confirmHandover(id, x);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _return(
      BuildContext context, String id, Map<String, dynamic> x) async {
    try {
      await BorrowBoxService.instance.confirmReturn(id, x);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}

void _openChat(BuildContext context, String requestId, String itemName) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ChatSheet(requestId: requestId, itemName: itemName),
  );
}

void _openRating(BuildContext context, String itemName) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _RatingSheet(itemName: itemName),
  );
}

class _ChatSheet extends StatefulWidget {
  const _ChatSheet({required this.requestId, required this.itemName});
  final String requestId;
  final String itemName;

  @override
  State<_ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<_ChatSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    _controller.clear();
    await FirebaseFirestore.instance
        .collection('borrow_requests')
        .doc(widget.requestId)
        .collection('messages')
        .add({
      'senderId': BorrowBoxService.instance.uid,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      height: MediaQuery.of(context).size.height * 0.65 + bottomInset,
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: BorrowBoxUi.muted.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 12),
          Text('Chat • ${widget.itemName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('borrow_requests')
                  .doc(widget.requestId)
                  .collection('messages')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (_, snap) {
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Could not load chat: ${snap.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFB3322A)),
                      ),
                    ),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data!.docs;
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No messages yet. Say hello!',
                        style: TextStyle(color: BorrowBoxUi.muted)),
                  );
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final m = docs[i].data();
                    final isMe = m['senderId'] == BorrowBoxService.instance.uid;
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? BorrowBoxUi.primary : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          (m['text'] ?? '').toString(),
                          style: TextStyle(
                            color: isMe ? Colors.white : BorrowBoxUi.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Write a message…',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _send,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingSheet extends StatefulWidget {
  const _RatingSheet({required this.itemName});
  final String itemName;

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  int _stars = 5;
  final Set<String> _tags = {};
  static const _quickTags = ['On time', 'Great condition', 'Friendly'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: BorrowBoxUi.muted.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 14),
          Text('Rate "${widget.itemName}"',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => IconButton(
                onPressed: () => setState(() => _stars = i + 1),
                icon: Icon(
                  i < _stars ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 34,
                  color: BorrowBoxUi.amber,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _quickTags
                .map((tag) => FilterChip(
                      label: Text(tag),
                      selected: _tags.contains(tag),
                      onSelected: (v) => setState(
                          () => v ? _tags.add(tag) : _tags.remove(tag)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 18),
          GradientButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Thanks for your $_stars-star rating!'),
                ),
              );
            },
            label: 'Submit rating',
          ),
        ],
      ),
    );
  }
}
