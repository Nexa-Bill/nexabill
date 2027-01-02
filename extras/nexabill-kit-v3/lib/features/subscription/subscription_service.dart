enum SubscriptionPlan {
  freeTrial1m('free_trial_1m', 0),
  year1('plan_1y', 1),
  year2('plan_2y', 2),
  year3('plan_3y', 3),
  year4('plan_4y', 4),
  year5('plan_5y', 5);

  final String code;
  final int years;
  const SubscriptionPlan(this.code, this.years);
}
