class QuoteService {
  static final List<Map<String, String>> quotes = [
    {
      'quote':
          'The only place where success comes before work is in the dictionary.',
      'author': 'Vidal Sassoon'
    },
    {
      'quote': 'Arise, awake, and stop not until the goal is reached.',
      'author': 'Swami Vivekananda'
    },
    {
      'quote': 'The secret of getting ahead is getting started.',
      'author': 'Mark Twain'
    },
    {
      'quote': 'I never dreamed about success. I worked for it.',
      'author': 'Estée Lauder'
    },
  ];

  static Map<String, String> getRandomQuote() {
    return quotes[DateTime.now().millisecondsSinceEpoch % quotes.length];
  }
}
