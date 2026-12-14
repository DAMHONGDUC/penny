enum CategoryKind { expense, income }

/// How a category counts in the month totals: spending counts in Spent and the charts;
/// savings and cardPayment show on their own lines and still lower Left.
enum CategoryRole { spending, savings, cardPayment }

/// Which months a new category reaches (PLAN.md §1.2 #15).
enum CategoryScope { thisMonthAndLater, thisMonthOnly }
