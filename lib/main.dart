import 'package:flutter/material.dart';

void main() {
  runApp(const StudyFlowApp());
}

const _blue = Color(0xFF3269E8);
const _blueDark = Color(0xFF204FC5);
const _ink = Color(0xFF19243A);
const _muted = Color(0xFF8490A5);
const _canvas = Color(0xFFF4F7FC);
const _line = Color(0xFFE9EEF6);
const _green = Color(0xFF31B98B);
const _orange = Color(0xFFF3A543);
const _red = Color(0xFFED6B78);

Color _inkColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;
Color _mutedColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;
Color _surfaceColor(BuildContext context) =>
    Theme.of(context).colorScheme.surface;
Color _lineColor(BuildContext context) =>
    Theme.of(context).colorScheme.outlineVariant;
Color _themedTint(BuildContext context, Color tint) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.alphaBlend(tint.withValues(alpha: 0.18), _surfaceColor(context))
    : tint;

class StudyFlowApp extends StatefulWidget {
  const StudyFlowApp({super.key});

  @override
  State<StudyFlowApp> createState() => _StudyFlowAppState();
}

class _StudyFlowAppState extends State<StudyFlowApp> {
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: _blue,
              primary: _blue,
              surface: Colors.white,
            ).copyWith(
              onSurface: _ink,
              onSurfaceVariant: _muted,
              outlineVariant: _line,
            ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: _ink),
          bodyMedium: TextStyle(color: _ink),
          titleLarge: TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101522),
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: _blue,
              brightness: Brightness.dark,
            ).copyWith(
              primary: _blue,
              surface: const Color(0xFF1A2232),
              onSurface: const Color(0xFFE8EDF6),
              onSurfaceVariant: const Color(0xFFAAB5C7),
              outlineVariant: const Color(0xFF343E50),
            ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFFE8EDF6)),
          bodyMedium: TextStyle(color: Color(0xFFE8EDF6)),
          titleLarge: TextStyle(
            color: Color(0xFFE8EDF6),
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      home: StudyFlowShell(
        darkMode: _darkMode,
        onDarkModeChanged: (value) => setState(() => _darkMode = value),
      ),
    );
  }
}

class StudyFlowShell extends StatefulWidget {
  const StudyFlowShell({
    super.key,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<StudyFlowShell> createState() => _StudyFlowShellState();
}

class _StudyFlowShellState extends State<StudyFlowShell> {
  final PageController _pageController = PageController();
  final GlobalKey<_TasksPageState> _tasksPageKey = GlobalKey<_TasksPageState>();
  int _currentPage = 0;
  final List<_Task> _tasks = [
    _Task(
      title: 'Read chapter 4 and make notes',
      subject: 'CSE 411 · Computer Networks',
      due: '10:30 AM',
      priority: 'HIGH',
      color: _red,
    ),
    _Task(
      title: 'Prepare database assignment',
      subject: 'CSE 412 · Database Systems',
      due: '2:00 PM',
      priority: 'MEDIUM',
      color: _orange,
    ),
    _Task(
      title: 'Complete weekly problem set',
      subject: 'MATH 220 · Discrete Mathematics',
      due: '5:00 PM',
      priority: 'LOW',
      color: _green,
    ),
    _Task(
      title: 'Review lecture slides',
      subject: 'CSE 415 · Software Engineering',
      due: 'Tomorrow',
      priority: 'MEDIUM',
      color: _orange,
      upcoming: true,
    ),
    _Task(
      title: 'Submit lab report',
      subject: 'CSE 411 · Computer Networks',
      due: 'Friday',
      priority: 'LOW',
      color: _green,
      upcoming: true,
    ),
  ];

  static const _pages = [
    _NavigationItem('Home', Icons.home_rounded),
    _NavigationItem('Tasks', Icons.checklist_rounded),
    _NavigationItem('Profile', Icons.person_rounded),
    _NavigationItem('Progress', Icons.bar_chart_rounded),
  ];

  void _selectPage(int index) {
    setState(() => _currentPage = index);
    _pageController.jumpToPage(index);
  }

  void _toggleTask(_Task task) {
    setState(() => task.completed = !task.completed);
  }

  void _addTask(String title) {
    setState(() {
      _tasks.insert(
        0,
        _Task(
          title: title,
          subject: 'Personal task',
          due: 'Today',
          priority: 'NEW',
          color: _blue,
        ),
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _currentPage = index),
          children: [
            _HomePage(tasks: _tasks, onOpenTasks: () => _selectPage(1)),
            _TasksPage(
              key: _tasksPageKey,
              tasks: _tasks,
              onToggleTask: _toggleTask,
              onAddTask: _addTask,
            ),
            ProfilePage(
              darkMode: widget.darkMode,
              onDarkModeChanged: widget.onDarkModeChanged,
            ),
            ProgressPage(
              completedTaskCount: _tasks.where((task) => task.completed).length,
            ),
          ],
        ),
      ),
      floatingActionButton: _currentPage == 1
          ? FloatingActionButton(
              key: const ValueKey('add-task-button'),
              onPressed: () => _tasksPageKey.currentState!.showAddTaskDialog(),
              backgroundColor: _blue,
              foregroundColor: Colors.white,
              elevation: 4,
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentPage,
        onTap: _selectPage,
        type: BottomNavigationBarType.fixed,
        backgroundColor: _surfaceColor(context),
        selectedItemColor: _blue,
        unselectedItemColor: _mutedColor(context),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        showUnselectedLabels: true,
        items: _pages
            .map(
              (item) => BottomNavigationBarItem(
                icon: Icon(
                  item.icon,
                  key: ValueKey('nav-${item.label.toLowerCase()}'),
                ),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _NavigationItem {
  const _NavigationItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _HomePage extends StatefulWidget {
  const _HomePage({required this.tasks, required this.onOpenTasks});

  final List<_Task> tasks;
  final VoidCallback onOpenTasks;

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  int _selectedDay = 4;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _InitialsAvatar(size: 42),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good morning,',
                      style: TextStyle(
                        color: _mutedColor(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Moin Uddin Chisty',
                      style: TextStyle(
                        color: _blue,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              _IconButton(
                icon: Icons.notifications_none_rounded,
                semanticLabel: 'Notifications',
                onPressed: () =>
                    _showMessage(context, 'You are all caught up.'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _WeekStrip(
            selectedDay: _selectedDay,
            onDaySelected: (index) => setState(() => _selectedDay = index),
          ),
          const SizedBox(height: 19),
          const _FocusCard(),
          const SizedBox(height: 22),
          SectionHeading(
            title: "Today's tasks",
            action: 'See all',
            onAction: widget.onOpenTasks,
          ),
          const SizedBox(height: 10),
          ...widget.tasks
              .where((task) => !task.upcoming)
              .take(2)
              .map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _HomeTaskCard(task: task, onTap: widget.onOpenTasks),
                ),
              ),
          const SizedBox(height: 22),
          SectionHeading(
            title: "Today's classes",
            action: 'Schedule',
            onAction: () => _showScheduleDialog(context),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: _ClassCard(
                  code: 'CSE 411',
                  title: 'Computer Networks',
                  time: '10:00 AM',
                  color: _blue,
                  tint: Color(0xFFEAF1FF),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _ClassCard(
                  code: 'CSE 412',
                  title: 'Database Systems',
                  time: '1:30 PM',
                  color: _green,
                  tint: Color(0xFFE9FAF3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.selectedDay, required this.onDaySelected});

  final int selectedDay;
  final ValueChanged<int> onDaySelected;

  static const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const _dates = ['08', '09', '10', '11', '12', '13', '14'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_days.length, (index) {
        final selected = selectedDay == index;
        return Expanded(
          child: GestureDetector(
            onTap: () => onDaySelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: selected ? _blue : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    _days[index],
                    style: TextStyle(
                      color: selected ? Colors.white70 : _mutedColor(context),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    _dates[index],
                    style: TextStyle(
                      color: selected ? Colors.white : _inkColor(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_blue, _blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.19),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "TODAY'S STUDY FOCUS",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '2h 15m',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 7, bottom: 5),
                child: Text(
                  'of 4h goal',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.56,
              minHeight: 7,
              backgroundColor: Color(0x665B83E8),
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 11),
          const Text(
            'You are making great progress today!',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _HomeTaskCard extends StatelessWidget {
  const _HomeTaskCard({required this.task, required this.onTap});

  final _Task task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('home-task-${task.title}'),
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: _Panel(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 39,
                decoration: BoxDecoration(
                  color: task.color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: task.completed
                            ? _mutedColor(context)
                            : _inkColor(context),
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : null,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${task.subject} · Due ${task.due}',
                      style: TextStyle(
                        color: _mutedColor(context),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              _StatusPill(
                label: task.completed ? 'DONE' : task.priority,
                color: task.completed ? _green : task.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.code,
    required this.title,
    required this.time,
    required this.color,
    required this.tint,
  });

  final String code;
  final String title;
  final String time;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _themedTint(context, tint),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            code,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _inkColor(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            time,
            style: TextStyle(color: _mutedColor(context), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _TasksPage extends StatefulWidget {
  const _TasksPage({
    super.key,
    required this.tasks,
    required this.onToggleTask,
    required this.onAddTask,
  });

  final List<_Task> tasks;
  final ValueChanged<_Task> onToggleTask;
  final ValueChanged<String> onAddTask;

  @override
  State<_TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<_TasksPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _showCompleted = false;
  bool _sortByTitle = false;

  Future<void> showAddTaskDialog() {
    var title = '';
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add a task'),
        content: TextField(
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'What do you need to do?',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => title = value,
          onSubmitted: (value) => _submitNewTask(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => _submitNewTask(dialogContext, title),
            child: const Text('Add task'),
          ),
        ],
      ),
    );
  }

  void _submitNewTask(BuildContext dialogContext, String value) {
    final title = value.trim();
    if (title.isEmpty) {
      _showMessage(dialogContext, 'Enter a task name first.');
      return;
    }
    setState(() {
      _query = '';
      _searchController.clear();
      _showCompleted = false;
    });
    widget.onAddTask(title);
    Navigator.pop(dialogContext);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleTasks = widget.tasks.where((task) {
      final matchesQuery =
          task.title.toLowerCase().contains(_query.toLowerCase()) ||
          task.subject.toLowerCase().contains(_query.toLowerCase());
      return matchesQuery && task.completed == _showCompleted;
    }).toList();
    if (_sortByTitle) {
      visibleTasks.sort((first, second) => first.title.compareTo(second.title));
    }
    final todayTasks = visibleTasks.where((task) => !task.upcoming).toList();
    final upcomingTasks = visibleTasks.where((task) => task.upcoming).toList();
    final completedCount = widget.tasks.where((task) => task.completed).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            title: 'Tasks',
            actionIcon: Icons.sort_rounded,
            actionLabel: 'Sort tasks',
            onAction: () => setState(() => _sortByTitle = !_sortByTitle),
          ),
          const SizedBox(height: 17),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search tasks, subjects...',
              hintStyle: TextStyle(color: _mutedColor(context), fontSize: 13),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: _mutedColor(context),
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      key: const ValueKey('clear-task-search'),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        color: _mutedColor(context),
                      ),
                    ),
              filled: true,
              fillColor: _surfaceColor(context),
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(16),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: _lineColor(context)),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.tasks.length - completedCount} OPEN · $completedCount DONE',
                  style: TextStyle(
                    color: _mutedColor(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _showCompleted = !_showCompleted),
                child: Text(
                  _showCompleted ? 'Show open' : 'Show completed',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_showCompleted && visibleTasks.isEmpty) ...[
            const SizedBox(height: 7),
            const _EmptyTasksMessage(message: 'No completed tasks yet.'),
          ],
          if (todayTasks.isNotEmpty || !_showCompleted) ...[
            const SizedBox(height: 7),
            SectionHeading(
              title: 'Today',
              action: '${todayTasks.length} tasks',
            ),
            const SizedBox(height: 9),
            if (todayTasks.isEmpty)
              const _EmptyTasksMessage()
            else
              ...todayTasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _TaskCard(
                    task: task,
                    onToggle: () => widget.onToggleTask(task),
                  ),
                ),
              ),
          ],
          if (upcomingTasks.isNotEmpty || !_showCompleted) ...[
            const SizedBox(height: 12),
            SectionHeading(
              title: 'Upcoming',
              action: '${upcomingTasks.length} tasks',
            ),
            const SizedBox(height: 9),
            if (upcomingTasks.isEmpty)
              const _EmptyTasksMessage()
            else
              ...upcomingTasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _TaskCard(
                    task: task,
                    onToggle: () => widget.onToggleTask(task),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Task {
  _Task({
    required this.title,
    required this.subject,
    required this.due,
    required this.priority,
    required this.color,
    this.upcoming = false,
  });

  final String title;
  final String subject;
  final String due;
  final String priority;
  final Color color;
  final bool upcoming;
  bool completed = false;
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onToggle});

  final _Task task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      child: Row(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                task.completed
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 23,
                color: task.completed ? _blue : const Color(0xFFC9D2E0),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: task.completed
                        ? _mutedColor(context)
                        : _inkColor(context),
                    decoration: task.completed
                        ? TextDecoration.lineThrough
                        : null,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${task.subject} · ${task.due}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _mutedColor(context), fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          _StatusPill(
            label: task.completed ? 'DONE' : task.priority,
            color: task.completed ? _green : task.color,
          ),
        ],
      ),
    );
  }
}

class _EmptyTasksMessage extends StatelessWidget {
  const _EmptyTasksMessage({this.message = 'No tasks here yet.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: _mutedColor(context), fontSize: 12),
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with AutomaticKeepAliveClientMixin<ProfilePage> {
  bool _notifications = true;
  bool _dailyReminder = true;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            title: 'Profile',
            actionIcon: Icons.settings_outlined,
            actionLabel: 'Profile settings',
            onAction: () => _showProfileSettingsDialog(context),
          ),
          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                _InitialsAvatar(size: 76),
                SizedBox(height: 11),
                Text(
                  'Moin Uddin Chisty',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _blue,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'CSE · 12th Semester',
                  style: TextStyle(
                    color: _mutedColor(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          Text(
            'Personal details',
            style: TextStyle(
              color: _inkColor(context),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const _Panel(
            padding: EdgeInsets.symmetric(horizontal: 13, vertical: 4),
            child: Column(
              children: [
                _ProfileDetail(
                  icon: Icons.badge_outlined,
                  label: 'Student ID',
                  value: '2210238',
                ),
                _DetailDivider(),
                _ProfileDetail(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: '2210238@iub.edu.bd',
                ),
                _DetailDivider(),
                _ProfileDetail(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: '01643676669',
                ),
                _DetailDivider(),
                _ProfileDetail(
                  icon: Icons.apartment_rounded,
                  label: 'Department',
                  value: 'CSE',
                ),
                _DetailDivider(),
                _ProfileDetail(
                  icon: Icons.school_outlined,
                  label: 'Semester',
                  value: '12th',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Preferences',
            style: TextStyle(
              color: _inkColor(context),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _Panel(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
            child: Column(
              children: [
                _PreferenceRow(
                  icon: Icons.notifications_active_outlined,
                  label: 'Notifications',
                  value: _notifications,
                  onChanged: (value) => setState(() => _notifications = value),
                ),
                const _DetailDivider(),
                _PreferenceRow(
                  icon: Icons.alarm_rounded,
                  label: 'Daily reminder',
                  value: _dailyReminder,
                  onChanged: (value) => setState(() => _dailyReminder = value),
                ),
                const _DetailDivider(),
                _PreferenceRow(
                  icon: Icons.dark_mode_outlined,
                  label: 'Dark mode',
                  value: widget.darkMode,
                  onChanged: widget.onDarkModeChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showLogoutDialog(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: _red,
                side: BorderSide(color: _lineColor(context)),
                backgroundColor: _surfaceColor(context),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Log out',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          _SmallIcon(icon: icon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: _inkColor(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _blue,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _SmallIcon(icon: icon),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider();

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: _lineColor(context));
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key, required this.completedTaskCount});

  final int completedTaskCount;

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  bool _showPreviousWeek = false;

  @override
  Widget build(BuildContext context) {
    final studyHours = _showPreviousWeek ? '7h 40m' : '9h 25m';
    final weekLabel = _showPreviousWeek
        ? 'Last week · Nov 1–7'
        : 'This week · Nov 8–14';
    final bars = _showPreviousWeek
        ? const [0.32, 0.55, 0.44, 0.7, 0.48, 0.25, 0.4]
        : const [0.48, 0.72, 0.36, 0.9, 0.62, 0.3, 0.55];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            title: 'Progress',
            actionIcon: Icons.calendar_month_outlined,
            actionLabel: 'Show this week',
            onAction: () => setState(() => _showPreviousWeek = false),
          ),
          const SizedBox(height: 15),
          _Panel(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('previous-week'),
                  tooltip: 'Show previous week',
                  onPressed: _showPreviousWeek
                      ? null
                      : () => setState(() => _showPreviousWeek = true),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    weekLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _inkColor(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('next-week'),
                  tooltip: 'Show this week',
                  onPressed: _showPreviousWeek
                      ? () => setState(() => _showPreviousWeek = false)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.timer_outlined,
                  value: studyHours,
                  label: 'Study time',
                  color: _blue,
                  tint: const Color(0xFFEAF1FF),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _MetricCard(
                  key: ValueKey('completed-task-count-card'),
                  icon: Icons.task_alt_rounded,
                  value: '${widget.completedTaskCount}',
                  label: 'Tasks done',
                  color: _green,
                  tint: Color(0xFFE8FAF3),
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: _MetricCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '6 days',
                  label: 'Streak',
                  color: _orange,
                  tint: Color(0xFFFFF4E3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _Panel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Study time',
                        style: TextStyle(
                          color: _inkColor(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      studyHours,
                      style: const TextStyle(
                        color: _blue,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Your daily study activity',
                  style: TextStyle(color: _mutedColor(context), fontSize: 10),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 85,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(bars.length, (index) {
                      final isToday = index == 4 && !_showPreviousWeek;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: bars[index],
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isToday
                                            ? _blue
                                            : _lineColor(context),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                                style: TextStyle(
                                  color: _mutedColor(context),
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 13),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: 0.78,
                    minHeight: 6,
                    backgroundColor: _lineColor(context),
                    valueColor: AlwaysStoppedAnimation<Color>(_blue),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: _green, size: 15),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '78% of your weekly study goal',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _green,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          SectionHeading(
            title: 'Subjects',
            action: 'View all',
            onAction: () => _showSubjectsDialog(context),
          ),
          const SizedBox(height: 10),
          const _SubjectProgressCard(
            initials: 'CSE',
            title: 'Computer Networks',
            subtitle: 'CSE 411 · 5h 20m',
            progress: 0.76,
            label: '76%',
            color: _blue,
            tint: Color(0xFFEAF1FF),
          ),
          const SizedBox(height: 9),
          const _SubjectProgressCard(
            initials: 'DB',
            title: 'Database Systems',
            subtitle: 'CSE 412 · 3h 10m',
            progress: 0.62,
            label: '62%',
            color: _orange,
            tint: Color(0xFFFFF4E3),
          ),
          const SizedBox(height: 9),
          const _SubjectProgressCard(
            initials: 'SE',
            title: 'Software Engineering',
            subtitle: 'CSE 415 · 4h 05m',
            progress: 0.85,
            label: '85%',
            color: _green,
            tint: Color(0xFFE8FAF3),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.tint,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: _surfaceColor(context),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _lineColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: _themedTint(context, tint),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: _inkColor(context),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: TextStyle(color: _mutedColor(context), fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectProgressCard extends StatelessWidget {
  const _SubjectProgressCard({
    required this.initials,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.label,
    required this.color,
    required this.tint,
  });

  final String initials;
  final String title;
  final String subtitle;
  final double progress;
  final String label;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _themedTint(context, tint),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _inkColor(context),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: _mutedColor(context), fontSize: 9),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: _lineColor(context),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    required this.actionIcon,
    required this.onAction,
    this.actionLabel = 'Calendar',
  });

  final String title;
  final IconData actionIcon;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: _inkColor(context),
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
        ),
        _IconButton(
          icon: actionIcon,
          semanticLabel: actionLabel,
          onPressed: onAction,
        ),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: _inkColor(context),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (action != null)
          if (onAction == null)
            Text(
              action!,
              style: TextStyle(
                color: _mutedColor(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                action!,
                style: const TextStyle(
                  color: _blue,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _surfaceColor(context),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _lineColor(context)),
      ),
      child: child,
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _blue,
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'MC',
        style: TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _surfaceColor(context),
      borderRadius: BorderRadius.circular(14),
      child: Tooltip(
        message: semanticLabel,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 21,
              color: _inkColor(context),
              semanticLabel: semanticLabel,
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallIcon extends StatelessWidget {
  const _SmallIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 27,
      height: 27,
      decoration: BoxDecoration(
        color: _themedTint(context, const Color(0xFFEAF1FF)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 15, color: _blue),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}

void _showScheduleDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text("Today's classes"),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('10:00 AM  ·  CSE 411'),
          SizedBox(height: 8),
          Text('Computer Networks'),
          Divider(height: 20),
          Text('1:30 PM  ·  CSE 412'),
          SizedBox(height: 8),
          Text('Database Systems'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void _showSubjectsDialog(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Subject progress',
              style: TextStyle(
                color: _inkColor(sheetContext),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            const Text('Computer Networks · 76%'),
            const SizedBox(height: 10),
            const Text('Database Systems · 62%'),
            const SizedBox(height: 10),
            const Text('Software Engineering · 85%'),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showProfileSettingsDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Profile settings'),
      content: const Text(
        'Manage notifications, daily reminders, and display preferences '
        'using the switches on this page.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void _showLogoutDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Log out'),
      content: const Text(
        'This study planner demo has no account session to end.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
