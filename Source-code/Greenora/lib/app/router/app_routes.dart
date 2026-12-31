/// Centralized route paths and names for Greenora.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String homeName = 'home';
  static const String events = '/home/events';
  static const String eventsSegment = 'events';
  static const String eventsName = 'events';
  static const String search = '/home/search';
  static const String searchSegment = 'search';
  static const String searchName = 'globalSearch';
  static const String notifications = '/home/notifications';
  static const String notificationsSegment = 'notifications';
  static const String notificationsName = 'notifications';

  static const String explore = '/explore';
  static const String exploreName = 'explore';
  static const String gardensMap = '/explore/map';
  static const String gardensMapSegment = 'map';
  static const String gardensMapName = 'gardensMap';
  static const String gardenDetailSegment = ':gardenId';
  static const String gardenDetailName = 'gardenDetail';

  static String gardenDetailPath(String gardenId) => '/explore/$gardenId';

  static const String community = '/community';
  static const String communityName = 'community';
  static const String createPost = '/community/new';
  static const String createPostSegment = 'new';
  static const String createPostName = 'createPost';

  static const String learn = '/learn';
  static const String learnName = 'learn';
  static const String learningTopicSegment = ':topicId';
  static const String learningTopicName = 'learningTopic';

  static String learningTopicPath(String topicId) => '/learn/$topicId';

  static const String profile = '/profile';
  static const String profileName = 'profile';
  static const String myProgress = '/profile/progress';
  static const String myProgressSegment = 'progress';
  static const String myProgressName = 'myProgress';
  static const String tasks = '/profile/tasks';
  static const String tasksSegment = 'tasks';
  static const String tasksName = 'gardeningTasks';
}
