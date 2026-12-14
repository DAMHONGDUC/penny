enum CategoryKind { expense, income }

/// How a category counts in the month totals: spending counts in Spent and the charts;
/// savings shows on its own line and still lowers Left.
enum CategoryRole { spending, savings }

/// Which months a new category reaches (PLAN.md §1.2 #15).
enum CategoryScope { thisMonthAndLater, thisMonthOnly }
