/// Every user-visible string lives here, in English and Japanese. The active
/// language is `S.lang`; the store sets it from the saved choice.
library;

const appVersion = '2.1.0';
const sourceUrl = 'https://github.com/riverma/habits';
const siteOrigin = 'https://hibi.riverma.com';

enum Lang { en, ja, romaji }

class S {
  static Lang lang = Lang.en;
  static bool get ja => lang == Lang.ja;
  static bool get romaji => lang == Lang.romaji;
  static String _t(String en, String jp, String ro) => switch (lang) {
    Lang.en => en,
    Lang.ja => jp,
    Lang.romaji => ro,
  };

  /// Japanese readers get the Japanese site; everyone else the English one.
  static String get websiteUrl => ja ? '$siteOrigin/ja/' : '$siteOrigin/';
  static String get privacyUrl =>
      ja ? '$siteOrigin/ja/privacy/' : '$siteOrigin/privacy/';

  static const author = 'Rishi Verma';
  static const license = 'AGPL-3.0';
  static const english = 'English';
  static const japanese = '日本語';
  static const romajiName = 'Rōmaji';
  static const licenseUrl = 'https://www.gnu.org/licenses/agpl-3.0.html';

  static String get appName => _t('Hibi', '日々', 'Hibi');
  static String get statsLabel => _t('Statistics', '統計', 'Tōkei');
  static String get editLabel => _t('Settings', '設定', 'Settei');
  static String get undoLabel =>
      _t('Undo last check', '直前の記録を取り消す', 'Chokuzen no kiroku o torikesu');
  static String get back => _t('Back', '戻る', 'Modoru');
  static String get prevDay => _t('Previous day', '前の日', 'Mae no hi');
  static String get nextDay => _t('Next day', '次の日', 'Tsugi no hi');
  static String get backToToday =>
      _t('Back to today', '今日に戻る', 'Kyō ni modoru');
  static String get colName => _t('Name', '名前', 'Namae');
  static String get colCount => _t('Count', '回数', 'Kaisū');
  static String get sheetHint => _t(
    'Tap to add · long-press to subtract',
    'タップで追加 · 長押しで減らす',
    'Tappu de tsuika · naga-oshi de herasu',
  );
  static String get noHabits =>
      _t('No habits yet.', 'まだ習慣がありません。', 'Mada shūkan ga arimasen.');
  static String get noHabitsHint => _t(
    'Tap Add habit below to start.',
    '下の「習慣を追加」から始めましょう。',
    'Shita no “Shūkan o tsuika” kara hajimemashō.',
  );
  static String get editHabitsTitle =>
      _t('Edit habits', '習慣を編集', 'Shūkan o henshū');
  static String get editHabitsHint => _t(
    'Drag the handle to reorder. Tick habits to do bulk operations. Tap a name to edit it.',
    'ハンドルをドラッグして並べ替えます。習慣にチェックを入れるとまとめて操作できます。名前をタップすると編集できます。',
    'Handoru o doraggu shite narabekaemasu. Shūkan ni chekku o ireru to matomete sōsa dekimasu. Namae o tappu suru to henshū dekimasu.',
  );
  static String get editWord => _t('Edit', '編集', 'Henshū');
  static String goalPerDay(int n) => _t(
    'Goal $n a day',
    '1日$n回',
    'Ichinichi $n-kai',
  );
  static String get editMenuLabel =>
      _t('Edit habits', '習慣を整理', 'Shūkan o seiri');
  static String get removeOption => _t('Remove', '削除', 'Sakujo');
  static String get save => _t('Save', '保存', 'Hozon');
  static String selectedCount(int n) => _t(
    '$n selected',
    '$n件を選択中',
    '$n-ken o sentaku-chū',
  );
  static String moveHandleLabel(String name) =>
      _t('Move $name', '$nameを移動', '$name o idō');
  static String selectLabel(String name, bool on) => _t(
    '${on ? 'Selected' : 'Select'}: $name',
    '${on ? '選択中' : '選択'}: $name',
    '${on ? 'Sentaku-chū' : 'Sentaku'}: $name',
  );
  static String confirmRemove(int n) => _t(
    'Remove ${n == 1 ? '1 habit' : '$n habits'}? Past history will remain in your data file but be hidden from stats.',
    '$n件の習慣を削除しますか？過去の記録はデータに残りますが、統計には表示されません。',
    '$n-ken no shūkan o sakujo shimasu ka? Kako no kiroku wa dēta ni nokorimasu ga, tōkei ni wa hyōji saremasen.',
  );
  static String get editHabitTitle =>
      _t('Edit habit', '習慣を編集', 'Shūkan o henshū');
  static String editHabitLabel(String name) =>
      _t('Edit $name', '$nameを編集', '$name o henshū');
  static String get unnamed => _t('(unnamed)', '（名前なし）', '(namae nashi)');
  static String get editTitle => _t('Settings', '設定', 'Settei');
  static String get habitName => _t('Habit name', '習慣の名前', 'Shūkan no namae');
  static String get habitNote =>
      _t('When or trigger (optional)', 'いつ・きっかけ（任意）', 'Itsu・kikkake (nin’i)');
  static String get goal => _t('Goal per day', '1日の目標', 'Ichinichi no mokuhyō');
  static String get moveUp => _t('Up', '上へ', 'Ue e');
  static String get moveDown => _t('Down', '下へ', 'Shita e');
  static String get delete => _t('Delete', '削除', 'Sakujo');
  static String get keep => _t('Keep', '残す', 'Nokosu');
  static String get addHabit => _t('Add habit', '習慣を追加', 'Shūkan o tsuika');
  static String get decreaseGoal =>
      _t('Decrease goal', '目標を減らす', 'Mokuhyō o herasu');
  static String get increaseGoal =>
      _t('Increase goal', '目標を増やす', 'Mokuhyō o fuyasu');
  static String get subtractOne =>
      _t('Subtract one', '1つ減らす', 'Hitotsu herasu');
  static String get on => _t('On', 'オン', 'On');
  static String get off => _t('Off', 'オフ', 'Ofu');
  static String get backup => _t('Backup', 'バックアップ', 'Bakku appu');
  static String get backupBlurb => _t(
    'Save your habits and history to a file you can keep, or restore from one.',
    '習慣と記録をファイルに保存したり、ファイルから復元したりできます。',
    'Shūkan to kiroku o fairu ni hozon shitari, fairu kara fukugen shitari dekimasu.',
  );
  static String get exportBackup =>
      _t('Export backup', 'バックアップを書き出す', 'Bakku appu o kakidasu');
  static String get importBackup =>
      _t('Import backup', 'バックアップを読み込む', 'Bakku appu o yomikomu');
  static String get exported => _t(
    'Backup exported.',
    'バックアップを書き出しました。',
    'Bakku appu o kakidashimashita.',
  );
  static String get exportFailed => _t(
    'Couldn’t export the backup.',
    'バックアップを書き出せませんでした。',
    'Bakku appu o kakidasemasen deshita.',
  );
  static String get notJson => _t(
    'That file isn’t valid JSON.',
    'このファイルは有効なJSONではありません。',
    'Kono fairu wa yūkō na JSON dewa arimasen.',
  );
  static String get notBackup => _t(
    'That doesn’t look like a Hibi backup file.',
    'Hibiのバックアップファイルではないようです。',
    'Hibi no bakku appu fairu dewa nai yō desu.',
  );
  static String get unreadable => _t(
    'Couldn’t read that file.',
    'ファイルを読み取れませんでした。',
    'Fairu o yomitoremasen deshita.',
  );
  static String get replace => _t('Replace', '置き換える', 'Okikaeru');
  static String get cancel => _t('Cancel', 'キャンセル', 'Kyanseru');
  static String get restored => _t(
    'Backup restored.',
    'バックアップを復元しました。',
    'Bakku appu o fukugen shimashita.',
  );
  static String get appearance => _t('Appearance', '外観', 'Gaikan');
  static String get themeSystem => _t('System', 'システム', 'Shisutemu');
  static String get themePaper => _t('Paper', 'ペーパー', 'Pēpā');
  static String get themeNight => _t('Night', 'ナイト', 'Naito');
  static String get fullRange => _t(
    'Full range (maximum contrast)',
    'フルレンジ（最大コントラスト）',
    'Furu renji (saidai kontorasuto)',
  );
  static String get showGrid => _t(
    'Show history grid under each habit',
    '習慣ごとに履歴グリッドを表示',
    'Shūkan goto ni rireki gurriddo o hyōji',
  );
  static String get language => _t('Language', '言語', 'Gengo');
  static String get information =>
      _t('About', 'このアプリについて', 'Kono apuri ni tsuite');
  static String get appVersionLabel =>
      _t('App version', 'アプリのバージョン', 'Apuri no bājon');
  static String get licenseLabel => _t('License', 'ライセンス', 'Raisensu');
  static String get sourceRow => _t('Source code', 'ソースコード', 'Sōsu kōdo');
  static String get privacyRow =>
      _t('Privacy policy', 'プライバシーポリシー', 'Puraibashī porishī');
  static String get websiteRow => _t('Website', 'ウェブサイト', 'Uebusaito');
  static String get statsTitle => _t('Statistics', '統計', 'Tōkei');
  static String get statsEmpty => _t(
    'No tracked days yet. Tap a count on the checklist to start recording. Only days where you actually log something count toward these stats.',
    'まだ記録された日がありません。チェックリストで回数をタップすると記録が始まります。実際に何かを記録した日だけが統計の対象になります。',
    'Mada kiroku sareta hi ga arimasen. Chekku risuto de kaisū o tappu suru to kiroku ga hajimarimasu. Jissai ni nanika o kiroku shita hi dake ga tōkei no taishō ni narimasu.',
  );
  static String get overallLabel =>
      _t('overall pass rate', '全体の達成率', 'zentai no tasseiritsu');
  static String get noHabitsStats => _t(
    'No habits to show stats for.',
    '統計を表示する習慣がありません。',
    'Tōkei o hyōji suru shūkan ga arimasen.',
  );
  static String get passRate => _t('pass rate', '達成率', 'tasseiritsu');
  static String get currentStreak =>
      _t('current streak', '現在の連続日数', 'genzai no renzoku nissū');
  static String get longestStreak =>
      _t('longest streak', '最長の連続日数', 'saichō no renzoku nissū');
  static String get totalReps => _t('total reps', '合計回数', 'gōkei kaisū');
  static String get avgPerDay => _t('avg / day', '1日平均', '1-nichi heikin');
  static String get trackedDays => _t('tracked days', '記録日数', 'kiroku nissū');
  static String get last10Weeks =>
      _t('last 10 weeks', '過去10週間', 'kako 10-shūkan');
  static String get legendMet => _t('goal met', '目標達成', 'mokuhyō tassei');
  static String get legendMissed =>
      _t('goal missed', '目標未達', 'mokuhyō mitassei');
  static String get legendNone => _t('no entry', '記録なし', 'kiroku nashi');
  static String get statsFootnote => _t(
    'Days with no entries are excluded from these stats.',
    '記録のない日は統計から除外されます。',
    'Kiroku no nai hi wa tōkei kara jogai saremasu.',
  );
  static String get habitWord => _t('habit', '習慣', 'shūkan');

  static String confirmDelete(String name) => _t(
    'Delete "$name"? Past history will remain in your data file but be hidden from stats.',
    '「$name」を削除しますか？過去の記録はデータに残りますが、統計には表示されません。',
    '"$name" o sakujo shimasu ka? Kako no kiroku wa dēta ni nokorimasu ga, tōkei ni wa hyōji saremasen.',
  );

  static String confirmReplace(int ch, int cd, int nh, int nd) => _t(
    'Replace your current data with this backup?\n\n'
        'Current: ${habitsCount(ch)}, ${daysCount(cd)}\n'
        'Imported: ${habitsCount(nh)}, ${daysCount(nd)}\n\n'
        'This cannot be undone (unless you exported a backup first).',
    '現在のデータをこのバックアップで置き換えますか？\n\n'
        '現在: ${habitsCount(ch)}、${daysCount(cd)}\n'
        '読み込み: ${habitsCount(nh)}、${daysCount(nd)}\n\n'
        'この操作は元に戻せません（先にバックアップを書き出していない場合）。',
    'Genzai no dēta o kono bakku appu de okikaemasu ka?\n\n'
        'Genzai: ${habitsCount(ch)}, ${daysCount(cd)}\n'
        'Yomikomi: ${habitsCount(nh)}, ${daysCount(nd)}\n\n'
        'Kono sōsa wa moto ni modosemasen (saki ni bakku appu o kakidashite inai baai).',
  );

  static String habitsCount(int n) =>
      _t('$n habit${n == 1 ? '' : 's'}', '習慣$n件', 'Shūkan $n-ken');
  static String daysCount(int n) =>
      _t('$n tracked day${n == 1 ? '' : 's'}', '記録日$n日', 'Kiroku-bi $n-nichi');

  static String goalSemantics(String name, int n, int min, bool passed) => _t(
    '$name: $n of $min${passed ? '. Goal reached' : ''}. Tap to add one${n > 0 ? '. Long-press to subtract' : ''}.',
    '$name: $n / $min${passed ? '。目標達成' : ''}。タップで1つ追加${n > 0 ? '。長押しで1つ減らす' : ''}。',
    '$name: $n / $min${passed ? '. Mokuhyō tassei' : ''}. Tappu de hitotsu tsuika${n > 0 ? '. Naga-oshi de hitotsu herasu' : ''}.',
  );

  static String heatLabel(int weeks, String name) => _t(
    '$weeks-week activity for $name',
    '過去$weeks週間の記録: $name',
    'Kako $weeks-shūkan no kiroku: $name',
  );

  static String switchSemantics(String label, bool v) =>
      '$label, ${v ? on : off}';
}
