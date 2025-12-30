import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/family_member.dart';
import '../widgets/family_card.dart';
import 'member_documents_screen.dart';
import 'add_family_member_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<FamilyMember>('family_members');

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.folder_shared, size: 26),
            SizedBox(width: 8),
            Text(
              "Family Docs",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<FamilyMember> membersBox, _) {
          final members = membersBox.values.toList();

          return CustomScrollView(
            slivers: [
              // 🔹 HEADER
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome to Family Docs",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Keep your family’s important documents safe & organized",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 🔹 EMPTY STATE
              if (members.isEmpty)
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text("Add Family Member"),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                              const AddFamilyMemberScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                )
              else
              // 🔹 MEMBERS GRID
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        // ➕ ADD MEMBER CARD
                        if (index == members.length) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const AddFamilyMemberScreen(),
                                ),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, size: 40),
                                  SizedBox(height: 8),
                                  Text(
                                    "Add Member",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final member = members[index];

                        return GestureDetector(
                          onLongPress: () =>
                              _showMemberOptions(context, member),
                          child: FamilyCard(
                            member: member,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      MemberDocumentsScreen(
                                        memberId: member.id,
                                        memberName: member.name,
                                      ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: members.length + 1,
                    ),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // 🔧 MEMBER OPTIONS
  void _showMemberOptions(
      BuildContext context,
      FamilyMember member,
      ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit Member"),
              onTap: () async {
                Navigator.pop(context);
                await Future.delayed(
                  const Duration(milliseconds: 200),
                );
                await Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        AddFamilyMemberScreen(member: member),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete Member"),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, member);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ⚠️ DELETE CONFIRMATION
  void _confirmDelete(
      BuildContext context,
      FamilyMember member,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Member"),
        content: Text(
          "Delete ${member.name} and all related documents?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              await member.delete();
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
