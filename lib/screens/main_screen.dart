import 'package:flutter/material.dart';
import '../services/subscription_service.dart';
import 'onboarding_screen.dart';

/// Главный экран приложения (после подписки)
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String? _subscriptionType;

  @override
  void initState() {
    super.initState();
    _loadSubscriptionInfo();
  }

  Future<void> _loadSubscriptionInfo() async {
    final service = await SubscriptionService.getInstance();
    setState(() {
      _subscriptionType = service.subscriptionType;
    });
  }

  Future<void> _resetApp() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сбросить данные?'),
        content: const Text(
          'Это действие удалит подписку и прогресс онбординга. '
          'Вы вернётесь на экран приветствия.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Сбросить',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final service = await SubscriptionService.getInstance();
      await service.resetAll();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetApp,
            tooltip: 'Сбросить приложение',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Карточка статуса подписки
            _buildSubscriptionCard(),
            const SizedBox(height: 24),

            // Контент
            const Text(
              'Популярные статьи',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Список статей
            ..._buildArticlesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard() {
    final subscriptionName = _subscriptionType == 'monthly'
        ? 'Месячная подписка'
        : 'Годовая подписка';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Premium',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Активна',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            subscriptionName,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildArticlesList() {
    final articles = [
      ArticleItem(
        title: '10 советов для продуктивной работы',
        subtitle: 'Как организовать свой день эффективно',
        icon: Icons.lightbulb_outline,
        color: Colors.amber,
      ),
      ArticleItem(
        title: 'Основы медитации',
        subtitle: 'Начните практиковать уже сегодня',
        icon: Icons.self_improvement,
        color: Colors.teal,
      ),
      ArticleItem(
        title: 'Здоровое питание',
        subtitle: 'Простые рецепты на каждый день',
        icon: Icons.restaurant_menu,
        color: Colors.orange,
      ),
      ArticleItem(
        title: 'Фитнес дома',
        subtitle: 'Тренировки без оборудования',
        icon: Icons.fitness_center,
        color: Colors.red,
      ),
      ArticleItem(
        title: 'Управление финансами',
        subtitle: 'Как начать копить деньги',
        icon: Icons.account_balance_wallet,
        color: Colors.green,
      ),
    ];

    return articles.map((article) => _buildArticleCard(article)).toList();
  }

  Widget _buildArticleCard(ArticleItem article) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Открываем: ${article.title}'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: article.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    article.icon,
                    color: article.color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        article.subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Модель данных для статьи
class ArticleItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  ArticleItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
