import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../services/firestore_service.dart';
import '../models/task.dart';
import '../widgets/custom_widgets.dart';
import 'create_task_screen.dart';
import 'task_details_screen.dart';
import 'my_tasks_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'notifications_screen.dart';
import 'backlog_screen.dart';
import 'team_members_screen.dart';
import 'project_settings_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const _BoardPage(),
      const MyTasksScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _pages[_selectedTab],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Color(0x1A000000), blurRadius: 10),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (i) => setState(() => _selectedTab = i),
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textGrey,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Board',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.task_alt_outlined),
              activeIcon: Icon(Icons.task_alt),
              label: 'My Tasks',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ─── MAIN BOARD PAGE ──────────────────────────────────────────────────────────
class _BoardPage extends StatefulWidget {
  const _BoardPage();

  @override
  State<_BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<_BoardPage> {
  final _user = FirebaseAuth.instance.currentUser;

  String get projectId => _user?.uid ?? 'default';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TaskFlow',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              'Hello, ${_user?.displayName ?? 'User'} 👋',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.7), fontSize: 12),
            ),
          ],
        ),
        actions: [
          // ─── Search ─────────────────────────────────────────
          IconButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SearchScreen())),
            icon: const Icon(Icons.search, color: Colors.white),
          ),

          // ─── Notification bell with badge ───────────────────
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirestoreService().getNotifications(_user?.uid ?? ''),
            builder: (context, snapshot) {
              final unread = (snapshot.data ?? [])
                  .where((n) => n['read'] == false)
                  .length;
              return Stack(
                children: [
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotificationsScreen()),
                    ),
                    icon: const Icon(Icons.notifications_none,
                        color: Colors.white),
                  ),
                  if (unread > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // ─── Menu ───────────────────────────────────────────
          Builder(
            builder: (ctx) => IconButton(
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              icon: const Icon(Icons.menu, color: Colors.white),
            ),
          ),
        ],
      ),
      endDrawer: _AppDrawer(projectId: projectId),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatsRow(projectId: projectId),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Active Tasks'),
              const SizedBox(height: 12),
              _TaskList(projectId: projectId),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreateTaskScreen(projectId: projectId),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ─── STATS ROW ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final String projectId;
  const _StatsRow({required this.projectId});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return StreamBuilder<List<Task>>(
      stream: service.getProjectTasks(projectId),
      builder: (context, snapshot) {
        final tasks = snapshot.data ?? [];
        final todo = tasks.where((t) => t.status == 'To Do').length;
        final inProgress =
            tasks.where((t) => t.status == 'In Progress').length;
        final done = tasks.where((t) => t.status == 'Done').length;

        return Row(
          children: [
            _StatCard(
                label: 'To Do', count: todo, color: AppColors.statusTodo),
            const SizedBox(width: 10),
            _StatCard(
                label: 'In Progress',
                count: inProgress,
                color: AppColors.statusInProgress),
            const SizedBox(width: 10),
            _StatCard(
                label: 'Done', count: done, color: AppColors.statusDone),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                  color: AppColors.textGrey, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── STATUS FILTER ────────────────────────────────────────────────────────────
class _StatusFilter extends StatefulWidget {
  final ValueChanged<String> onChanged;
  const _StatusFilter({required this.onChanged});

  @override
  State<_StatusFilter> createState() => _StatusFilterState();
}

class _StatusFilterState extends State<_StatusFilter> {
  String _selected = 'All';
  final _statuses = ['All', 'To Do', 'In Progress', 'Done', 'Blocked'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _statuses.map((s) {
          final isSelected = s == _selected;
          return GestureDetector(
            onTap: () {
              setState(() => _selected = s);
              widget.onChanged(s);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.inputBorder,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3))
                      ]
                    : [],
              ),
              child: Text(
                s,
                style: TextStyle(
                  color:
                      isSelected ? Colors.white : AppColors.textGrey,
                  fontSize: 13,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── TASK LIST ────────────────────────────────────────────────────────────────
class _TaskList extends StatefulWidget {
  final String projectId;
  const _TaskList({required this.projectId});

  @override
  State<_TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<_TaskList> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return Column(
      children: [
        _StatusFilter(
          onChanged: (val) => setState(() => _filter = val),
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Task>>(
          stream: service.getProjectTasks(widget.projectId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary)),
              );
            }

            final allTasks = snapshot.data ?? [];
            final tasks = _filter == 'All'
                ? allTasks
                : allTasks
                    .where((t) => t.status == _filter)
                    .toList();

            if (tasks.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined,
                        size: 60, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text(
                      _filter == 'All'
                          ? 'No tasks yet.\nTap + to create your first task!'
                          : 'No tasks with status "$_filter"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.textGrey, fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: tasks.map((task) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: TaskCard(
                    title: task.name,
                    assignee: task.assignedToName,
                    status: task.status,
                    priority: task.priority,
                    workType: task.workType,
                    endDate: task.endDate,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              TaskDetailsScreen(task: task)),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

// ─── SIDE DRAWER ──────────────────────────────────────────────────────────────
class _AppDrawer extends StatelessWidget {
  final String projectId;
  const _AppDrawer({required this.projectId});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              _DrawerItem(
                icon: Icons.inventory_2_outlined,
                label: 'Backlog',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            BacklogScreen(projectId: projectId)),
                  );
                },
              ),
              _DrawerItem(
                icon: Icons.group_outlined,
                label: 'Team Members',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            TeamMembersScreen(projectId: projectId)),
                  );
                },
              ),
              _DrawerItem(
                icon: Icons.settings_outlined,
                label: 'Project Settings',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            ProjectSettingsScreen(projectId: projectId)),
                  );
                },
              ),
              const Spacer(),
              _DrawerItem(
                icon: Icons.logout,
                label: 'Logout',
                color: Colors.red,
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginScreen()),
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

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color ?? Colors.white70, size: 22),
      title: Text(
        label,
        style:
            TextStyle(color: color ?? Colors.white, fontSize: 15),
      ),
      onTap: onTap,
    );
  }
}






