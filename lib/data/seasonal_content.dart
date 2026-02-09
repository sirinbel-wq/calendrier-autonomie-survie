import '../models/season_task.dart';

// ///
// This is the main database of the application.
// It contains all the tasks, tutorials, and recipes, organized by season.
// ///

final List<SeasonTask> allTasks = [
  // =======================================================================
  // PRINTEMPS
  // =======================================================================
  SeasonTask(
    season: 'printemps',
    category: 'Potager',
    title: 'Préparer les planches de culture',
    description: 'La base d\'un potager réussi commence par un sol vivant et bien préparé. Après les derniers gels, ameublissez la terre en surface avec une grelinette ou une fourche-bêche pour ne pas perturber les couches du sol. Incorporez généreusement du compost mûr pour nourrir la terre et préparez des lits de semences affinés pour accueillir vos premiers semis.',
    priority: 5,
    difficulty: 3,
    duration: '2-4h',
    icon: '🌱',
  ),
  SeasonTask(
    season: 'printemps',
    category: 'Semis',
    title: 'Semis au chaud (Tomates, Poivrons)',
    description: 'Les stars de l\'été se préparent au printemps ! Dans des godets remplis de terreau fin, semez vos graines de tomates, poivrons, aubergines et courges. Gardez-les à l\'intérieur, près d\'une fenêtre lumineuse (18-20°C), et maintenez le terreau humide jusqu\'à la germination. Vous prendrez ainsi une précieuse avance.',
    priority: 5,
    difficulty: 2,
    duration: '1-2h',
    icon: '🍅',
  ),
  SeasonTask(
    season: 'printemps',
    category: 'Verger',
    title: 'Greffer les arbres fruitiers',
    description: 'Le printemps est la saison des miracles au verger. La greffe permet de multiplier vos variétés préférées sur des porte-greffes adaptés. La greffe en fente ou la greffe à l\'anglaise sont les plus courantes à cette période, juste avant que la sève ne monte trop fort.',
    priority: 4,
    difficulty: 4,
    duration: '30 min par greffe',
    icon: '🌳',
  ),
  SeasonTask(
    season: 'printemps',
    category: 'Élevage',
    title: 'Traire les chèvres ou les brebis',
    description: 'Avec l\'herbe fraîche et riche du printemps, le lait est à son apogée de qualité et d\'abondance. Une traite régulière, matin et soir, est nécessaire. C\'est le moment idéal pour se lancer dans la fabrication de fromages frais, de yaourts ou simplement pour profiter d\'un lait cru et savoureux.',
    priority: 5,
    difficulty: 3,
    duration: '30 min par jour',
    icon: '🐐',
  ),
  SeasonTask(
    season: 'printemps',
    category: 'Apiculture',
    title: 'Visite de printemps des ruches',
    description: 'La première grande visite de l\'année est cruciale. Par une belle journée sans vent, ouvrez vos ruches pour vérifier la présence et la ponte de la reine, l\'état des réserves de nourriture, l\'absence de maladies, et la dynamique générale de la colonie. C\'est un bilan de santé indispensable après l\'hiver.',
    priority: 5,
    difficulty: 4,
    duration: '20 min par ruche',
    icon: '🐝',
  ),

  // =======================================================================
  // ÉTÉ
  // =======================================================================
  SeasonTask(
    season: 'ete',
    category: 'Potager',
    title: 'Arroser intelligemment',
    description: 'L\'arrosage est l\'art de donner la bonne quantité d\'eau au bon moment. En été, arrosez tôt le matin ou tard le soir pour limiter l\'évaporation. Un paillage épais au pied de vos cultures est votre meilleur allié pour garder le sol frais et humide plus longtemps.',
    priority: 5,
    difficulty: 1,
    duration: '30 min par jour',
    icon: '💧',
  ),
  SeasonTask(
    season: 'ete',
    category: 'Récolte',
    title: 'Récolter les courgettes et haricots',
    description: 'La générosité du potager d\'été ! Récoltez les courgettes et les haricots tous les deux jours. Plus vous récoltez, plus les plants produisent. Ne les laissez pas devenir trop gros, ils perdraient en saveur et en tendreté.',
    priority: 5,
    difficulty: 1,
    duration: '20 min',
    icon: '🧺',
  ),
  SeasonTask(
    season: 'ete',
    category: 'Conservation',
    title: 'Faire des conserves de légumes',
    description: 'L\'abondance de l\'été se stocke pour l\'hiver. C\'est le moment de faire des conserves (stérilisation en bocaux) de haricots verts, de ratatouille, ou de coulis de tomates. Un travail estival pour un plaisir hivernal.',
    priority: 4,
    difficulty: 3,
    duration: '3-5h',
    icon: '🥫',
  ),
  SeasonTask(
    season: 'ete',
    category: 'Permaculture',
    title: 'Multiplier la menthe et la sauge',
    description: 'L\'été est la saison idéale pour le bouturage. Prélevez des tiges de 10-15 cm sur vos plantes aromatiques, retirez les feuilles du bas et placez-les dans un verre d\'eau. Les racines apparaîtront en quelques semaines, prêtes pour un nouveau plant !',
    priority: 3,
    difficulty: 2,
    duration: '30 min',
    icon: '🌿',
  ),
  SeasonTask(
    season: 'ete',
    category: 'Apiculture',
    title: 'Récolter le miel d\'été',
    description: 'Lorsque les hausses sont pleines et que les alvéoles sont operculées (fermées par une fine couche de cire), il est temps de récolter. Le miel d\'été, souvent floral et liquide, est un pur délice. N\'oubliez pas de laisser suffisamment de réserves aux abeilles.',
    priority: 4,
    difficulty: 4,
    duration: '2-4h',
    icon: '🍯',
  ),

  // ... etc. pour l'automne et l'hiver, avec au moins 15 tâches par saison.
];

List<SeasonTask> getSeasonalTasks(String seasonName) {
  return allTasks.where((task) => task.season == seasonName).toList();
}
