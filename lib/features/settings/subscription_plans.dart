import '../../design_system/molecules/plan_card.dart';

/// One subscription plan of `Card/Subscription` (268:3994).
///
/// The feature widths are exported: the card wraps "4 творческих занятия" and
/// "Обмен баллов на подарки" because their boxes are 112 and 120 wide.
class SubscriptionPlan {
  const SubscriptionPlan({required this.title, required this.features,
      this.price, this.priceRub, this.trial = false});
  final String title;
  final List<PlanFeature> features;
  final String? price, priceRub;
  final bool trial;
}

/// Card/Subscription01: 27 BYN, the current plan of the fixture.
const planStepByStep = SubscriptionPlan(
  title: 'Шаг за шагом',
  price: '27 BYN',
  priceRub: '750 ₽',
  features: [
    PlanFeature('30 дней', width: 63, icon: PlanIcon.calendar),
    PlanFeature('12  занятий', width: 185, icon: PlanIcon.book),
    PlanFeature('4 творческих занятия', width: 112, icon: PlanIcon.star),
    PlanFeature('Обмен баллов на подарки', width: 120, icon: PlanIcon.gift,
        dimmed: true),
  ],
);

/// Card/Subscription02: 53 BYN.
const planForward = SubscriptionPlan(
  title: 'Движение вперед',
  price: '53 BYN',
  priceRub: '1450 ₽',
  features: [
    PlanFeature('30 дней', width: 63, icon: PlanIcon.calendar),
    PlanFeature('22 занятия', width: 185, icon: PlanIcon.book),
    PlanFeature('8 творческих занятия', width: 108, icon: PlanIcon.star),
    PlanFeature('Обмен баллов на подарки', width: 119, icon: PlanIcon.gift),
  ],
);

/// Card/Subscription03: the trial that has already been used.
const planTrial = SubscriptionPlan(
  title: 'Первый шаг',
  trial: true,
  features: [
    PlanFeature('30 дней', width: 63, icon: PlanIcon.calendar),
    PlanFeature('3  занятия', width: 185, icon: PlanIcon.book),
    PlanFeature('1 творческое занятие', width: 112, icon: PlanIcon.star),
    PlanFeature('Обмен баллов на подарки', width: 120, icon: PlanIcon.gift,
        dimmed: true),
  ],
);

/// Order of frames 268:3725 / 604:1740 / 300:4150.
const subscriptionPlans = <SubscriptionPlan>[
  planStepByStep,
  planForward,
  planTrial,
];

/// The plan the fixture account is on (Settings / Subscription, 519:3161).
const currentPlan = planStepByStep;
