import 'package:flutter/material.dart';

// Data Model for a Vocabulary Word
class VocabularyItem {
  final String native;
  final String reading; // Romaji for Japanese, Standard for Italian
  final String english;

  const VocabularyItem({
    required this.native,
    required this.reading,
    required this.english,
  });
}

enum Language { japanese, italian }

class VocabularyPage extends StatefulWidget {
  const VocabularyPage({super.key});

  @override
  State<VocabularyPage> createState() => _VocabularyPageState();
}

class _VocabularyPageState extends State<VocabularyPage> {
  // Default language selection
  Language _selectedLanguage = Language.japanese;

  // Toggle Language Helper
  void _toggleLanguage(Language lang) {
    setState(() {
      _selectedLanguage = lang;
    });
  }

  // Get current list based on selection
  List<VocabularyItem> get _currentList {
    return _selectedLanguage == Language.japanese
        ? _japaneseVocabulary
        : _italianVocabulary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary'),
        centerTitle: false,
        actions: [
          // Language Switcher in AppBar
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: SegmentedButton<Language>(
              segments: const [
                ButtonSegment<Language>(
                  value: Language.japanese,
                  label: Text('Japanese'),
                  icon: Icon(Icons.translate),
                ),
                ButtonSegment<Language>(
                  value: Language.italian,
                  label: Text('Italian'),
                  icon: Icon(Icons.language),
                ),
              ],
              selected: {_selectedLanguage},
              onSelectionChanged: (Set<Language> newSelection) {
                _toggleLanguage(newSelection.first);
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scrollable List
          Expanded(
            child: ListView.separated(
              itemCount: _currentList.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _currentList[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 12.0,
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Native Word
                      Text(
                        item.native,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Row for Reading and English to keep them close together
                      Row(
                        children: [
                          Text(
                            item.reading,
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(context).colorScheme.primary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const Text('  •  '),
                          Expanded(
                            child: Text(
                              item.english,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- DATA SOURCES ---

  // 100 Japanese Words
  static const List<VocabularyItem> _japaneseVocabulary = [
    // Greetings & Basics
    VocabularyItem(native: 'こんにちは', reading: 'Konnichiwa', english: 'Hello'),
    VocabularyItem(native: 'ありがとう', reading: 'Arigatou', english: 'Thank you'),
    VocabularyItem(native: 'さようなら', reading: 'Sayonara', english: 'Goodbye'),
    VocabularyItem(native: 'はい', reading: 'Hai', english: 'Yes'),
    VocabularyItem(native: 'いいえ', reading: 'Iie', english: 'No'),
    VocabularyItem(native: 'お願いします', reading: 'Onegaishimasu', english: 'Please'),
    VocabularyItem(native: 'ごめんなさい', reading: 'Gomennasai', english: 'Sorry'),
    VocabularyItem(native: 'おはよう', reading: 'Ohayou', english: 'Good morning'),
    VocabularyItem(native: 'こんばんは', reading: 'Konbanwa', english: 'Good evening'),
    VocabularyItem(native: 'おやすみ', reading: 'Oyasumi', english: 'Good night'),
    
    // Pronouns & People
    VocabularyItem(native: '私', reading: 'Watashi', english: 'I / Me'),
    VocabularyItem(native: 'あなた', reading: 'Anata', english: 'You'),
    VocabularyItem(native: '彼', reading: 'Kare', english: 'He'),
    VocabularyItem(native: '彼女', reading: 'Kanojo', english: 'She'),
    VocabularyItem(native: '人', reading: 'Hito', english: 'Person'),
    VocabularyItem(native: '友達', reading: 'Tomodachi', english: 'Friend'),
    VocabularyItem(native: '家族', reading: 'Kazoku', english: 'Family'),
    VocabularyItem(native: '男', reading: 'Otoko', english: 'Man'),
    VocabularyItem(native: '女', reading: 'Onna', english: 'Woman'),
    VocabularyItem(native: '子供', reading: 'Kodomo', english: 'Child'),

    // Time
    VocabularyItem(native: '今', reading: 'Ima', english: 'Now'),
    VocabularyItem(native: '今日', reading: 'Kyou', english: 'Today'),
    VocabularyItem(native: '明日', reading: 'Ashita', english: 'Tomorrow'),
    VocabularyItem(native: '昨日', reading: 'Kinou', english: 'Yesterday'),
    VocabularyItem(native: '時間', reading: 'Jikan', english: 'Time'),
    VocabularyItem(native: '分', reading: 'Fun', english: 'Minute'),
    VocabularyItem(native: '時', reading: 'Ji', english: 'Hour / O\'clock'),
    VocabularyItem(native: '年', reading: 'Toshi', english: 'Year'),
    VocabularyItem(native: '週', reading: 'Shuu', english: 'Week'),
    VocabularyItem(native: '月', reading: 'Tsuki', english: 'Moon / Month'),

    // Common Objects
    VocabularyItem(native: '水', reading: 'Mizu', english: 'Water'),
    VocabularyItem(native: 'お茶', reading: 'Ocha', english: 'Tea'),
    VocabularyItem(native: 'ご飯', reading: 'Gohan', english: 'Rice / Meal'),
    VocabularyItem(native: '肉', reading: 'Niku', english: 'Meat'),
    VocabularyItem(native: '魚', reading: 'Sakana', english: 'Fish'),
    VocabularyItem(native: '野菜', reading: 'Yasai', english: 'Vegetables'),
    VocabularyItem(native: '本', reading: 'Hon', english: 'Book'),
    VocabularyItem(native: '車', reading: 'Kuruma', english: 'Car'),
    VocabularyItem(native: '家', reading: 'Ie', english: 'House'),
    VocabularyItem(native: '学校', reading: 'Gakkou', english: 'School'),

    // Verbs
    VocabularyItem(native: '食べる', reading: 'Taberu', english: 'To eat'),
    VocabularyItem(native: '飲む', reading: 'Nomu', english: 'To drink'),
    VocabularyItem(native: '見る', reading: 'Miru', english: 'To see'),
    VocabularyItem(native: '聞く', reading: 'Kiku', english: 'To hear'),
    VocabularyItem(native: '行く', reading: 'Iku', english: 'To go'),
    VocabularyItem(native: '来る', reading: 'Kuru', english: 'To come'),
    VocabularyItem(native: 'する', reading: 'Suru', english: 'To do'),
    VocabularyItem(native: '話す', reading: 'Hanasu', english: 'To speak'),
    VocabularyItem(native: '買う', reading: 'Kau', english: 'To buy'),
    VocabularyItem(native: '寝る', reading: 'Neru', english: 'To sleep'),

    // Adjectives
    VocabularyItem(native: '大きい', reading: 'Ookii', english: 'Big'),
    VocabularyItem(native: '小さい', reading: 'Chiisai', english: 'Small'),
    VocabularyItem(native: '新しい', reading: 'Atarashii', english: 'New'),
    VocabularyItem(native: '古い', reading: 'Furui', english: 'Old'),
    VocabularyItem(native: '良い', reading: 'Yoi', english: 'Good'),
    VocabularyItem(native: '悪い', reading: 'Warui', english: 'Bad'),
    VocabularyItem(native: '高い', reading: 'Takai', english: 'Expensive / High'),
    VocabularyItem(native: '安い', reading: 'Yasui', english: 'Cheap'),
    VocabularyItem(native: '暑い', reading: 'Atsui', english: 'Hot (weather)'),
    VocabularyItem(native: '寒い', reading: 'Samui', english: 'Cold (weather)'),

    // Colors
    VocabularyItem(native: '赤', reading: 'Aka', english: 'Red'),
    VocabularyItem(native: '青', reading: 'Ao', english: 'Blue'),
    VocabularyItem(native: '白', reading: 'Shiro', english: 'White'),
    VocabularyItem(native: '黒', reading: 'Kuro', english: 'Black'),
    VocabularyItem(native: '緑', reading: 'Midori', english: 'Green'),
    VocabularyItem(native: '黄色', reading: 'Kiiro', english: 'Yellow'),
    
    // Nature & Places
    VocabularyItem(native: '空', reading: 'Sora', english: 'Sky'),
    VocabularyItem(native: '雨', reading: 'Ame', english: 'Rain'),
    VocabularyItem(native: '山', reading: 'Yama', english: 'Mountain'),
    VocabularyItem(native: '川', reading: 'Kawa', english: 'River'),
    VocabularyItem(native: '海', reading: 'Umi', english: 'Sea'),
    VocabularyItem(native: '花', reading: 'Hana', english: 'Flower'),
    VocabularyItem(native: '木', reading: 'Ki', english: 'Tree'),
    VocabularyItem(native: '犬', reading: 'Inu', english: 'Dog'),
    VocabularyItem(native: '猫', reading: 'Neko', english: 'Cat'),
    VocabularyItem(native: '鳥', reading: 'Tori', english: 'Bird'),

    // More Verbs & Concepts
    VocabularyItem(native: '勉強', reading: 'Benkyou', english: 'Study'),
    VocabularyItem(native: '仕事', reading: 'Shigoto', english: 'Work'),
    VocabularyItem(native: '名前', reading: 'Namae', english: 'Name'),
    VocabularyItem(native: '質問', reading: 'Shitsumon', english: 'Question'),
    VocabularyItem(native: '答え', reading: 'Kotae', english: 'Answer'),
    VocabularyItem(native: '誰', reading: 'Dare', english: 'Who'),
    VocabularyItem(native: '何', reading: 'Nani', english: 'What'),
    VocabularyItem(native: 'どこ', reading: 'Doko', english: 'Where'),
    VocabularyItem(native: 'いつ', reading: 'Itsu', english: 'When'),
    VocabularyItem(native: 'なぜ', reading: 'Naze', english: 'Why'),

    // Misc
    VocabularyItem(native: 'お金', reading: 'Okane', english: 'Money'),
    VocabularyItem(native: '電話', reading: 'Denwa', english: 'Telephone'),
    VocabularyItem(native: '電車', reading: 'Densha', english: 'Train'),
    VocabularyItem(native: '駅', reading: 'Eki', english: 'Station'),
    VocabularyItem(native: '道', reading: 'Michi', english: 'Road / Way'),
    VocabularyItem(native: '部屋', reading: 'Heya', english: 'Room'),
    VocabularyItem(native: 'トイレ', reading: 'Toire', english: 'Toilet'),
    VocabularyItem(native: '入口', reading: 'Iriguchi', english: 'Entrance'),
    VocabularyItem(native: '出口', reading: 'Deguchi', english: 'Exit'),
    VocabularyItem(native: '愛', reading: 'Ai', english: 'Love'),
  ];

  // 100 Italian Words
  static const List<VocabularyItem> _italianVocabulary = [
    // Greetings & Basics
    VocabularyItem(native: 'Ciao', reading: 'Ciao', english: 'Hello / Bye'),
    VocabularyItem(native: 'Grazie', reading: 'Grazie', english: 'Thank you'),
    VocabularyItem(native: 'Prego', reading: 'Prego', english: 'You\'re welcome'),
    VocabularyItem(native: 'Sì', reading: 'Sì', english: 'Yes'),
    VocabularyItem(native: 'No', reading: 'No', english: 'No'),
    VocabularyItem(native: 'Per favore', reading: 'Per favore', english: 'Please'),
    VocabularyItem(native: 'Scusa', reading: 'Scusa', english: 'Sorry'),
    VocabularyItem(native: 'Buongiorno', reading: 'Buongiorno', english: 'Good morning'),
    VocabularyItem(native: 'Buonasera', reading: 'Buonasera', english: 'Good evening'),
    VocabularyItem(native: 'Arrivederci', reading: 'Arrivederci', english: 'Goodbye'),

    // Pronouns & People
    VocabularyItem(native: 'Io', reading: 'Io', english: 'I'),
    VocabularyItem(native: 'Tu', reading: 'Tu', english: 'You'),
    VocabularyItem(native: 'Lui', reading: 'Lui', english: 'He'),
    VocabularyItem(native: 'Lei', reading: 'Lei', english: 'She'),
    VocabularyItem(native: 'Noi', reading: 'Noi', english: 'We'),
    VocabularyItem(native: 'Voi', reading: 'Voi', english: 'You (plural)'),
    VocabularyItem(native: 'Loro', reading: 'Loro', english: 'They'),
    VocabularyItem(native: 'Uomo', reading: 'Uomo', english: 'Man'),
    VocabularyItem(native: 'Donna', reading: 'Donna', english: 'Woman'),
    VocabularyItem(native: 'Amico', reading: 'Amico', english: 'Friend'),

    // Family
    VocabularyItem(native: 'Famiglia', reading: 'Famiglia', english: 'Family'),
    VocabularyItem(native: 'Madre', reading: 'Madre', english: 'Mother'),
    VocabularyItem(native: 'Padre', reading: 'Padre', english: 'Father'),
    VocabularyItem(native: 'Sorella', reading: 'Sorella', english: 'Sister'),
    VocabularyItem(native: 'Fratello', reading: 'Fratello', english: 'Brother'),
    VocabularyItem(native: 'Figlio', reading: 'Figlio', english: 'Son'),
    VocabularyItem(native: 'Figlia', reading: 'Figlia', english: 'Daughter'),
    VocabularyItem(native: 'Moglie', reading: 'Moglie', english: 'Wife'),
    VocabularyItem(native: 'Marito', reading: 'Marito', english: 'Husband'),
    VocabularyItem(native: 'Bambino', reading: 'Bambino', english: 'Child'),

    // Time
    VocabularyItem(native: 'Ora', reading: 'Ora', english: 'Now / Hour'),
    VocabularyItem(native: 'Oggi', reading: 'Oggi', english: 'Today'),
    VocabularyItem(native: 'Domani', reading: 'Domani', english: 'Tomorrow'),
    VocabularyItem(native: 'Ieri', reading: 'Ieri', english: 'Yesterday'),
    VocabularyItem(native: 'Giorno', reading: 'Giorno', english: 'Day'),
    VocabularyItem(native: 'Notte', reading: 'Notte', english: 'Night'),
    VocabularyItem(native: 'Settimana', reading: 'Settimana', english: 'Week'),
    VocabularyItem(native: 'Mese', reading: 'Mese', english: 'Month'),
    VocabularyItem(native: 'Anno', reading: 'Anno', english: 'Year'),
    VocabularyItem(native: 'Tempo', reading: 'Tempo', english: 'Time / Weather'),

    // Common Objects
    VocabularyItem(native: 'Acqua', reading: 'Acqua', english: 'Water'),
    VocabularyItem(native: 'Pane', reading: 'Pane', english: 'Bread'),
    VocabularyItem(native: 'Vino', reading: 'Vino', english: 'Wine'),
    VocabularyItem(native: 'Cibo', reading: 'Cibo', english: 'Food'),
    VocabularyItem(native: 'Casa', reading: 'Casa', english: 'House'),
    VocabularyItem(native: 'Macchina', reading: 'Macchina', english: 'Car'),
    VocabularyItem(native: 'Libro', reading: 'Libro', english: 'Book'),
    VocabularyItem(native: 'Tavolo', reading: 'Tavolo', english: 'Table'),
    VocabularyItem(native: 'Sedia', reading: 'Sedia', english: 'Chair'),
    VocabularyItem(native: 'Letto', reading: 'Letto', english: 'Bed'),

    // Verbs
    VocabularyItem(native: 'Essere', reading: 'Essere', english: 'To be'),
    VocabularyItem(native: 'Avere', reading: 'Avere', english: 'To have'),
    VocabularyItem(native: 'Fare', reading: 'Fare', english: 'To do / make'),
    VocabularyItem(native: 'Andare', reading: 'Andare', english: 'To go'),
    VocabularyItem(native: 'Venire', reading: 'Venire', english: 'To come'),
    VocabularyItem(native: 'Mangiare', reading: 'Mangiare', english: 'To eat'),
    VocabularyItem(native: 'Bere', reading: 'Bere', english: 'To drink'),
    VocabularyItem(native: 'Dormire', reading: 'Dormire', english: 'To sleep'),
    VocabularyItem(native: 'Parlare', reading: 'Parlare', english: 'To speak'),
    VocabularyItem(native: 'Capire', reading: 'Capire', english: 'To understand'),

    // Adjectives
    VocabularyItem(native: 'Buono', reading: 'Buono', english: 'Good'),
    VocabularyItem(native: 'Cattivo', reading: 'Cattivo', english: 'Bad'),
    VocabularyItem(native: 'Grande', reading: 'Grande', english: 'Big'),
    VocabularyItem(native: 'Piccolo', reading: 'Piccolo', english: 'Small'),
    VocabularyItem(native: 'Nuovo', reading: 'Nuovo', english: 'New'),
    VocabularyItem(native: 'Vecchio', reading: 'Vecchio', english: 'Old'),
    VocabularyItem(native: 'Bello', reading: 'Bello', english: 'Beautiful'),
    VocabularyItem(native: 'Brutto', reading: 'Brutto', english: 'Ugly'),
    VocabularyItem(native: 'Facile', reading: 'Facile', english: 'Easy'),
    VocabularyItem(native: 'Difficile', reading: 'Difficile', english: 'Difficult'),

    // Colors
    VocabularyItem(native: 'Rosso', reading: 'Rosso', english: 'Red'),
    VocabularyItem(native: 'Blu', reading: 'Blu', english: 'Blue'),
    VocabularyItem(native: 'Verde', reading: 'Verde', english: 'Green'),
    VocabularyItem(native: 'Giallo', reading: 'Giallo', english: 'Yellow'),
    VocabularyItem(native: 'Nero', reading: 'Nero', english: 'Black'),
    VocabularyItem(native: 'Bianco', reading: 'Bianco', english: 'White'),

    // Places & Nature
    VocabularyItem(native: 'Città', reading: 'Città', english: 'City'),
    VocabularyItem(native: 'Strada', reading: 'Strada', english: 'Street'),
    VocabularyItem(native: 'Scuola', reading: 'Scuola', english: 'School'),
    VocabularyItem(native: 'Mare', reading: 'Mare', english: 'Sea'),
    VocabularyItem(native: 'Sole', reading: 'Sole', english: 'Sun'),
    VocabularyItem(native: 'Luna', reading: 'Luna', english: 'Moon'),
    VocabularyItem(native: 'Cielo', reading: 'Cielo', english: 'Sky'),
    VocabularyItem(native: 'Albero', reading: 'Albero', english: 'Tree'),
    VocabularyItem(native: 'Fiore', reading: 'Fiore', english: 'Flower'),
    VocabularyItem(native: 'Mondo', reading: 'Mondo', english: 'World'),

    // Questions & Misc
    VocabularyItem(native: 'Chi', reading: 'Chi', english: 'Who'),
    VocabularyItem(native: 'Cosa', reading: 'Cosa', english: 'What'),
    VocabularyItem(native: 'Dove', reading: 'Dove', english: 'Where'),
    VocabularyItem(native: 'Quando', reading: 'Quando', english: 'When'),
    VocabularyItem(native: 'Perché', reading: 'Perché', english: 'Why'),
    VocabularyItem(native: 'Come', reading: 'Come', english: 'How'),
    VocabularyItem(native: 'Soldi', reading: 'Soldi', english: 'Money'),
    VocabularyItem(native: 'Lavoro', reading: 'Lavoro', english: 'Work'),
    VocabularyItem(native: 'Amore', reading: 'Amore', english: 'Love'),
    VocabularyItem(native: 'Vita', reading: 'Vita', english: 'Life'),
  ];
}