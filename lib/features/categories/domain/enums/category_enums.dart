enum CategoryKind { expense, income }

/// How a category counts in the month totals (PLAN.md §3).
/// - spending: counted in "Đã chi" and the charts
/// - savings / cardPayment: shown on their own lines, still lower "Còn lại"
enum CategoryRole { spending, savings, cardPayment }

/// Which months a new category reaches (PLAN.md §1.2 #15).
enum CategoryScope { thisMonthAndLater, thisMonthOnly }
