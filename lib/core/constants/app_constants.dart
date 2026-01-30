class CategoryData {
  final String id;
  final String name;
  final String icon;
  final int color;

  const CategoryData({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

class AppConstants {
  static const List<CategoryData> expenseCategories = [
    CategoryData(id: 'food', name: 'Food & Dining', icon: '🍽️', color: 0xFFFF6B6B),
    CategoryData(id: 'transport', name: 'Transportation', icon: '🚗', color: 0xFF4ECDC4),
    CategoryData(id: 'shopping', name: 'Shopping', icon: '🛍️', color: 0xFFFFBE0B),
    CategoryData(id: 'entertainment', name: 'Entertainment', icon: '🎬', color: 0xFF8B5CF6),
    CategoryData(id: 'bills', name: 'Bills & Utilities', icon: '💡', color: 0xFFEF4444),
    CategoryData(id: 'health', name: 'Healthcare', icon: '🏥', color: 0xFF10B981),
    CategoryData(id: 'education', name: 'Education', icon: '📚', color: 0xFF3B82F6),
    CategoryData(id: 'other', name: 'Other', icon: '📝', color: 0xFF6B7280),
  ];

  static const List<CategoryData> incomeCategories = [
    CategoryData(id: 'salary', name: 'Salary', icon: '💰', color: 0xFF00C896),
    CategoryData(id: 'freelance', name: 'Freelance', icon: '💼', color: 0xFF00A878),
    CategoryData(id: 'investment', name: 'Investment', icon: '📈', color: 0xFF5FCB7F),
    CategoryData(id: 'gift', name: 'Gift', icon: '🎁', color: 0xFF8B5CF6),
    CategoryData(id: 'other_income', name: 'Other Income', icon: '💵', color: 0xFF6B7280),
  ];

  static CategoryData getCategoryById(String id) {
    try {
      return [...expenseCategories, ...incomeCategories]
          .firstWhere((cat) => cat.id == id);
    } catch (e) {
      return expenseCategories[0];
    }
  }
}
