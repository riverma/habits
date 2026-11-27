#!/usr/bin/env python3
"""Generates the marketing site into site/ (dependency-free).

  site/index.html          English landing page
  site/ja/index.html       Japanese landing page
  site/privacy/index.html  English privacy policy
  site/ja/privacy/index.html
  site/fonts, site/icons   copied from the app

Every page is self-contained: strict CSP, a style hash, one tiny script hash
(landing pages only, to forward old #install/#edit/#stats links to /play/),
no third-party requests. Re-run after editing this file:
    python3 tool/build_site.py
"""
import base64, hashlib, os, shutil, struct

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'site')
SITE = 'https://hibi.riverma.com'
REPO = 'https://github.com/riverma/habits'
# Published once the Android release key exists (tool/android_cert_sha256.txt).
# Until then the Android button stays dashed and the verification FAQ is omitted.
_fp = os.path.join(ROOT, 'tool', 'android_cert_sha256.txt')
APK_FP = (open(_fp).read().replace(':', '').strip().lower() if os.path.exists(_fp) else '')
APK_URL = REPO + '/releases/latest/download/Hibi.apk'

UPDATED = {'en': '26 November 2026', 'ja': '2026年11月26日'}

CSS = """
:root{--bg:#eee;--sunk:#ddd;--fg:#111;--fg2:#444;--rule:#999;--ok:#2e6b3a}
@media(prefers-color-scheme:dark){:root:not([data-theme=light]){--bg:#111;--sunk:#222;--fg:#eee;--fg2:#bbb;--rule:#555;--ok:#8fd49c}}
:root[data-theme=dark]{--bg:#111;--sunk:#222;--fg:#eee;--fg2:#bbb;--rule:#555;--ok:#8fd49c}
:root[data-theme=light]{--bg:#eee;--sunk:#ddd;--fg:#111;--fg2:#444;--rule:#999;--ok:#2e6b3a}
@font-face{font-family:Lora;src:url(/fonts/Lora.ttf);font-weight:400 700}
@font-face{font-family:Atkinson;src:url(/fonts/AtkinsonHyperlegibleNext.ttf);font-weight:200 800}
*{box-sizing:border-box}
html{background:var(--bg);color:var(--fg);scroll-behavior:auto}
body{margin:0;font:450 18px/1.65 Lora,Georgia,'Hiragino Mincho ProN','Noto Serif JP',serif}
:lang(ja) body{font-family:Lora,'Hiragino Sans','Noto Sans JP',sans-serif}
.wrap{max-width:58rem;margin:0 auto;padding:0 1.25rem}
a{color:var(--fg);text-decoration:underline;text-underline-offset:3px}
a:focus-visible,button:focus-visible{outline:3px solid var(--fg);outline-offset:2px}
h1,h2,h3{font-weight:650;line-height:1.2;margin:0}
h1{font-size:2.6rem}h2{font-size:1.6rem;margin-bottom:.75rem}h3{font-size:1.15rem;margin-bottom:.25rem}
header.top{border-bottom:2px solid var(--fg)}
header.top .wrap{display:flex;flex-wrap:wrap;align-items:center;gap:.25rem 1.25rem;min-height:56px}
header.top .brand{font-weight:650;font-size:1.3rem;text-decoration:none;margin-right:auto}
nav{display:flex;flex-wrap:wrap;gap:0 .25rem;font:500 16px/1 Atkinson,system-ui,sans-serif}
nav a{display:inline-flex;align-items:center;min-height:48px;padding:0 .6rem;text-decoration:none}
nav a:hover{text-decoration:underline}
nav a[aria-current]{text-decoration:underline;font-weight:700}
section p,section li{max-width:44rem}
section{padding:2.5rem 0;border-bottom:1px solid var(--rule)}
.hero{padding:3rem 0 2.5rem}
.hero p.lead{font-size:1.3rem;margin:.75rem 0 1.25rem}
.claims{display:flex;flex-wrap:wrap;gap:.25rem 1.25rem;list-style:none;padding:0;margin:0 0 1.5rem;font:700 17px/1.3 Atkinson,system-ui,sans-serif}
.claims li{display:flex;align-items:center;gap:.4rem;margin:0}
.claims svg{width:20px;height:20px;fill:none;stroke:currentColor;stroke-width:2.5;stroke-linecap:round;stroke-linejoin:round}
.hero-grid{display:grid;gap:2rem;align-items:center}
@media(min-width:48rem){.hero-grid{grid-template-columns:1fr 16rem}}
.hero-note{font:500 15px/1.4 Atkinson,system-ui,sans-serif;color:var(--fg2);margin:.75rem 0 0}
.kicker{font-size:1.5rem;font-weight:650;margin:.5rem 0 0;line-height:1.25}
.btns{display:flex;flex-wrap:wrap;gap:.75rem}
.btn{display:inline-flex;align-items:center;gap:.6rem;min-height:56px;padding:.4rem 1.1rem;border:2px solid var(--fg);border-radius:6px;font:700 17px/1 Atkinson,system-ui,sans-serif;text-decoration:none;background:var(--fg);color:var(--bg)}
.btn svg{width:24px;height:24px;flex:none}.btn span{display:flex;flex-direction:column;line-height:1.2}.btn small{font:500 13px/1.2 Atkinson,system-ui,sans-serif;opacity:.85}
.btn[aria-disabled=true]{background:transparent;color:var(--fg2);border-style:dashed;border-color:var(--fg2);cursor:not-allowed}
.btn.alt{background:transparent;color:var(--fg)}
ul.plain{padding-left:1.2rem}ul.plain li{margin:.35rem 0}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(15rem,1fr));gap:1rem}
.card{border:2px solid var(--fg);border-radius:10px;padding:1rem}
.card p{margin:.25rem 0 0;color:var(--fg2)}
.shots{display:flex;flex-wrap:wrap;gap:1.25rem;justify-content:center}
figure{margin:0;width:16rem;max-width:100%}
.shot{position:relative;display:block;width:100%;border:2px solid var(--fg);border-radius:10px;overflow:hidden;background:var(--sunk)}
.shot img{display:block;width:100%;height:auto;}
figcaption{font:500 15px/1.4 Atkinson,system-ui,sans-serif;color:var(--fg2);margin-top:.5rem}
ol.steps{padding-left:1.3rem}ol.steps li{margin:.5rem 0}
details{border-top:1px solid var(--rule);padding:.25rem 0}
details:last-of-type{border-bottom:1px solid var(--rule)}
summary{cursor:pointer;min-height:48px;display:flex;align-items:center;font:700 17px/1.3 Atkinson,system-ui,sans-serif}
details p{margin:.25rem 0 1rem}
code{font:500 14px/1.4 ui-monospace,Menlo,monospace;word-break:break-all}
footer{padding:2rem 0 3rem;font:500 15px/1.6 Atkinson,system-ui,sans-serif;color:var(--fg2)}
footer a{color:var(--fg)}
.small{font:500 15px/1.5 Atkinson,system-ui,sans-serif;color:var(--fg2)}
.theme{display:inline-flex;border:2px solid var(--fg);border-radius:6px;overflow:hidden;margin-left:.25rem}
.theme button{min-height:44px;min-width:44px;padding:0 .6rem;font:700 14px/1 Atkinson,system-ui,sans-serif;background:transparent;color:var(--fg);border:0;cursor:pointer}
.theme button+button{border-left:2px solid var(--fg)}
.theme button[aria-pressed=true]{background:var(--fg);color:var(--bg)}
.skip{position:absolute;left:-999px}.skip:focus{left:8px;top:8px;background:var(--bg);padding:.5rem;z-index:9}
.center{text-align:center}.pad{padding-top:2rem;padding-bottom:1rem}.last{border-bottom:0}
@media(max-width:34rem){h1{font-size:2.1rem}}
"""
REDIRECT = ("var h=location.hash;if(h==='#install'||h==='#edit'||h==='#stats')"
            "location.replace('/play/'+h);")


def sha(s):
    return 'sha256-' + base64.b64encode(hashlib.sha256(s.encode()).digest()).decode()


def png_size(path):
    with open(path, 'rb') as f:
        d = f.read(24)
    return struct.unpack('>II', d[16:24])


ICON = {
    'globe': '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><g fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9.2"/><ellipse cx="12" cy="12" rx="4" ry="9.2"/><path d="M3 12h18"/></g></svg>',
    'apple': '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false" fill="currentColor"><path d="M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 1.636-3.325 1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701"/></svg>',
    'android': '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path fill="currentColor" fill-rule="evenodd" d="M5.5 17a6.5 6.5 0 0 1 13 0Z M10.5 13.6a.9.9 0 1 0-1.8 0 .9.9 0 0 0 1.8 0Z M15.3 13.6a.9.9 0 1 0-1.8 0 .9.9 0 0 0 1.8 0Z"/><path d="M8 6.4l1.5 2.3M16 6.4l-1.5 2.3" fill="none" stroke="currentColor" stroke-width="1.3" stroke-linecap="round"/></svg>',
    'check': '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M4 12l5 5L20 6"/></svg>',
}

T = {
    'en': dict(
        lang='en', hreflang='en', code='EN', other='日本語', name='Hibi',
        title='Hibi: your quiet habit checklist',
        desc='Hibi is a habit checklist you tally by tapping. Stats, streaks and a 10-week grid, all on your device. Free, offline and open source.',
        nav=[('why', 'Why'), ('features', 'Features'), ('download', 'Download'), ('faq', 'FAQ')],
        kicker='Your quiet habit checklist',
        lead='Build new habits every day to last a lifetime.',
        claims=['Free', 'No ads', 'No tracking', 'No accounts'],
        hero_note='Free and open source under the <a href="https://www.gnu.org/licenses/agpl-3.0.html">AGPL-3.0 license</a>.',
        why_h='Why Hibi?',
        why=['Habit tracking should be simple, private and yours. Hibi has unique features that other apps don’t, and because it is free and open source, you can customize it however you like. Hibi (日々) means “day by day” in Japanese, a gentle nudge to build habits over time, for a lifetime.',
             'What makes Hibi different from other habit apps? Tally marks, for one, not just checkmarks. Most trackers give a habit one check per day. Hibi lets a habit happen as often as it does: six glasses of water, two rounds of stretching. Each tap adds a tally mark, grouped in fives like counting on paper, and when you reach your daily goal the box turns green. For other features Hibi provides, see the <a href="#features">features list</a> below.',
             'Hibi is a full app for the web, iPhone and Android, built on the philosophy of the <a href="https://ink-design.riverma.com/">Ink design system</a>: plain grays, large touch targets, no animation, and a single green to mark a goal met.'],
        feat_h='Features',
        feats=[('Tally every time', 'Tap a habit each time you do it and a tally mark appears, grouped in fives. Long-press, or use Undo, to take one back.'),
               ('Daily goals', 'Give each habit a count to reach. The box turns green when you do.'),
               ('Statistics', 'Pass rate, current and longest streaks, totals and averages per habit.'),
               ('10-week grid', 'A grid for each habit showing how the last ten weeks went, in Statistics or under every habit if you turn it on.'),
               ('Look back', 'Step to earlier days and fix or fill in what you missed.'),
               ('Backup and restore', 'Export everything to a file and import it anywhere. Your data is yours.'),],
        shots_h='Screenshots',
        shot_alt=['Hibi checklist with four habits, tally marks and two goals reached in green',
                  'Hibi statistics page with overall pass rate and per-habit figures'],
        shot_cap=['Ten-week grid under each habit', 'Statistics'],
        shot_note='These are screenshots. Try the real thing in your browser:',
        shot_link='open the web app',
        how_h='How it works',
        how=['Add your habits in Settings and give each a daily goal.',
             'Each time you do one, tap it. Tally marks build up; reach the goal and the box turns green.',
             'Open Statistics to see streaks and the 10-week grid. Export a backup whenever you like.'],
        dl_h='Download',
        dl_p='Open it right in your browser, or download the iOS or Android apps.',
        play='Web', play_sub='Launch online', ios='iOS', ios_sub='App Store', android='Android', android_sub='Download APK',
        faq_h='FAQ',
        faq=[('Does Hibi collect any data?', 'No. There is no account, analytics or tracking. Your habits and history stay on your device. See the <a href="/privacy/">privacy policy</a>, or <a href="'+REPO+'">view the code for yourself</a>.'),
             ('Does it work offline?', 'Yes. After the first load the web app runs without a connection, and the phone apps never need one.'),
             ('Is it open source?', f'Yes, under the AGPL-3.0. The code is at <a href="{REPO}">github.com/riverma/habits</a>.'),
             ('Can I use the web app and the phone apps together? How do I sync my data?', 'Yes. Hibi doesn’t host any data, so there is no account to sync through. Choose Export backup in Settings on one device, send the file across, and choose Import backup on the other. Repeat whenever you want them to match.')],
        play_q='Why isn’t Hibi on Google Play?',
        play_a='Hibi is a free, open-source project, and I haven’t published it through Google Play. Instead the signed APK is attached to each release on GitHub, and you can check it yourself (see below). To install it, Android will ask you to allow installs from your browser or file manager. If Hibi comes to Google Play later, this page will say so.',
        verify_q='How do I verify the Android download?',
        verify_a='Check the file: run <code>shasum -a 256 Hibi.apk</code> and compare it with the checksum in the release notes. Check who signed it: run <code>apksigner verify --print-certs Hibi.apk</code> and confirm the SHA-256 digest is <code>{fp}</code>. This signer never changes between releases.',
        foot_by='Made by <a href="https://github.com/riverma">Rishi Verma</a>',
        foot_lic='Licensed under the <a href="https://www.gnu.org/licenses/agpl-3.0.html">AGPL-3.0</a>',
        foot_src='Source on <a href="' + REPO + '">GitHub</a>',
        foot_priv='<a href="/privacy/">Privacy policy</a>',
        foot_upd='Last updated',
        skip='Skip to content', theme='Theme', th=('Auto', 'Light', 'Dark'),
    ),
    'ja': dict(
        lang='ja', hreflang='ja', code='JA', other='English', name='Hibi 日々',
        title='Hibi（日々）: あなたの静かな習慣チェックリスト',
        desc='Hibi は、タップして数える習慣チェックリストです。統計、連続日数、10週間のグリッドをすべて端末内で。無料、オフライン対応、オープンソース。',
        nav=[('why', '特長'), ('features', '機能'), ('download', 'ダウンロード'), ('faq', 'よくある質問')],
        kicker='あなたの静かな習慣チェックリスト',
        lead='毎日の新しい習慣が、一生の力になる。',
        claims=['無料', '広告なし', 'トラッキングなし', 'アカウント不要'],
        hero_note='無料のオープンソース（<a href="https://www.gnu.org/licenses/agpl-3.0.html">AGPL-3.0 ライセンス</a>）。',
        why_h='なぜ Hibi？',
        why=['習慣の記録は、シンプルで、プライベートで、あなた自身のものであるべきです。Hibi には他のアプリにない独自の機能があり、無料のオープンソースなので、好きなようにカスタマイズできます。Hibi（日々）は日本語で「一日一日」。時間をかけて、一生続く習慣を育てるための、やさしい後押しです。',
             'Hibi が他の習慣アプリと違う点は何でしょうか。まず、チェックだけでなく、正の字のように数えることです。多くのアプリは習慣に1日1回のチェックしかつけられません。Hibi は、水を6杯、ストレッチを2回といった「回数」をそのまま記録できます。タップするたびに印が増え、5つごとにまとまります。1日の目標に届くと、枠が緑になります。その他の機能は、下の<a href="#features">機能一覧</a>をご覧ください。',
             'Hibi は、ウェブ・iPhone・Android に対応するアプリです。<a href="https://ink-design.riverma.com/">Ink デザインシステム</a>の考え方に沿って、グレーを基調に、大きなタップ領域、アニメーションなし、目標達成を示す緑だけを使っています。'],
        feat_h='機能',
        feats=[('やるたびに数える', '習慣をやるたびにタップすると、5つごとにまとまる印が増えます。長押しか「取り消し」で戻せます。'),
               ('毎日の目標', '習慣ごとに回数の目標を設定。達成すると枠が緑になります。'),
               ('統計', '達成率、現在と最長の連続日数、合計と平均を習慣ごとに表示。'),
               ('10週間のグリッド', '習慣ごとに、過去10週間の様子をひと目で。統計画面のほか、設定で各習慣の下にも表示できます。'),
               ('過去の日を見る', '前の日に戻って、記録の修正や入力ができます。'),
               ('バックアップと復元', 'すべてをファイルに書き出して、どこにでも読み込めます。データはあなたのものです。'),],
        shots_h='スクリーンショット',
        shot_alt=['4つの習慣と、目標を達成した2つが緑になっている Hibi のチェックリスト',
                  '全体の達成率と習慣ごとの数値を表示した Hibi の統計画面'],
        shot_cap=['習慣ごとの10週間グリッド', '統計'],
        shot_note='これはスクリーンショットです。実際のアプリはブラウザで試せます:',
        shot_link='ウェブアプリを開く',
        how_h='使い方',
        how=['設定で習慣を追加し、1日の目標を決めます。',
             'やるたびにタップします。印が増え、目標に届くと枠が緑になります。',
             '統計で連続日数と10週間のグリッドを確認。バックアップはいつでも書き出せます。'],
        dl_h='ダウンロード',
        dl_p='ブラウザですぐに開くか、iOS・Android アプリをダウンロードしてください。',
        play='Web', play_sub='オンラインで起動', ios='iOS', ios_sub='App Store', android='Android', android_sub='APK をダウンロード',
        faq_h='よくある質問',
        faq=[('データは収集されますか？', 'いいえ。アカウント、解析、トラッキングはありません。習慣と記録は端末の中だけに保存されます。<a href="/ja/privacy/">プライバシーポリシー</a>をご覧になるか、<a href="'+REPO+'">コードをご自身で確認</a>できます。'),
             ('オフラインで使えますか？', 'はい。ウェブ版は初回の読み込み後は接続なしで動作し、スマートフォン版は接続を必要としません。'),
             ('オープンソースですか？', f'はい。AGPL-3.0 で公開しています。コードは <a href="{REPO}">github.com/riverma/habits</a> にあります。'),
             ('ウェブ版とスマートフォン版を併用できますか？データはどう同期しますか？', 'はい。Hibi はデータを保管しないため、同期用のアカウントはありません。片方の端末で設定の「バックアップを書き出す」を選び、ファイルをもう一方に送って「バックアップを読み込む」を選んでください。揃えたいときに繰り返します。')],
        play_q='Google Play で配布しないのはなぜですか？',
        play_a='Hibi は無料のオープンソースプロジェクトで、Google Play では公開していません。代わりに、署名済みの APK を GitHub の各リリースに添付しています。本物かどうかはご自身で確認できます（下記参照）。インストールの際、Android がブラウザやファイル管理アプリからのインストールを許可するか尋ねます。今後 Google Play で公開する場合は、このページでお知らせします。',
        verify_q='Android 版が本物か確認するには？',
        verify_a='ファイルの確認: <code>shasum -a 256 Hibi.apk</code> を実行し、リリースノートのチェックサムと比べます。署名者の確認: <code>apksigner verify --print-certs Hibi.apk</code> を実行し、SHA-256 ダイジェストが <code>{fp}</code> であることを確かめます。この署名者はリリースが変わっても同じです。',
        foot_by='作者: <a href="https://github.com/riverma">Rishi Verma</a>',
        foot_lic='ライセンス: <a href="https://www.gnu.org/licenses/agpl-3.0.html">AGPL-3.0</a>',
        foot_src='ソース: <a href="' + REPO + '">GitHub</a>',
        foot_priv='<a href="/ja/privacy/">プライバシーポリシー</a>',
        foot_upd='最終更新',
        skip='本文へ移動', theme='テーマ', th=('自動', 'ライト', 'ダーク'),
    ),
}

PRIVACY = {
    'en': dict(
        title='Hibi: privacy policy', h1='Privacy policy', eff='Effective 26 November 2026.',
        secs=[('What we collect', '<p>Nothing. Hibi has no account, no analytics, no advertising and no tracking. It does not send any data anywhere.</p>'),
              ('What stays on your device', '<p>Your habits, your daily counts and your appearance and language choices are stored only on your device (in the app’s local storage, or in your browser’s local storage on the web version). Deleting the app or clearing your browser data removes them.</p>'),
              ('Backups', '<p>If you choose Export backup, the app creates a file on your device or hands it to the share sheet or downloads folder you pick. We never see it. Import backup reads a file you choose.</p>'),
              ('Third parties', '<p>The app uses no third-party services or SDKs that receive your data. Fonts are bundled with the app and the app works offline. The only network action is opening a link, such as the source code or this policy, in your browser if you tap it.</p>'),
              ('This website', '<p>This site sets no cookies, runs no analytics and loads nothing from other sites. It remembers your light or dark choice in your browser only. Like any web server, the host may keep standard access logs.</p>'),
              ('Children', '<p>Because nothing is collected, nothing is collected from children either.</p>'),
              ('Changes', '<p>If this policy changes, the new version will be posted here with a new effective date.</p>'),
              ('Contact', f'<p>Questions or concerns: <a href="{REPO}/issues">open an issue</a>.</p>')],
        back='← Back to Hibi', home='/',
    ),
    'ja': dict(
        title='Hibi: プライバシーポリシー', h1='プライバシーポリシー', eff='施行日: 2026年11月26日',
        secs=[('収集する情報', '<p>何も収集しません。Hibi にはアカウント、解析、広告、トラッキングがありません。データをどこにも送信しません。</p>'),
              ('端末に保存されるもの', '<p>習慣、毎日の回数、外観と言語の設定は、お使いの端末の中だけに保存されます（アプリのローカルストレージ、またはウェブ版ではブラウザのローカルストレージ）。アプリを削除するかブラウザのデータを消去すると、これらも削除されます。</p>'),
              ('バックアップ', '<p>「バックアップを書き出す」を選ぶと、アプリは端末上にファイルを作成するか、選んだ共有先やダウンロードフォルダに渡します。私たちがそのファイルを見ることはありません。「バックアップを読み込む」は、選んだファイルを読み取ります。</p>'),
              ('第三者', '<p>アプリは、データを受け取る第三者のサービスや SDK を使用していません。フォントはアプリに同梱され、オフラインで動作します。ネットワークを使うのは、ソースコードやこのポリシーなどのリンクをタップしてブラウザで開くときだけです。</p>'),
              ('このウェブサイト', '<p>このサイトは Cookie を設定せず、解析も行わず、他のサイトから何も読み込みません。ライト／ダークの選択はブラウザ内にのみ保存されます。一般的なウェブサーバーと同様に、ホスティング側が標準的なアクセスログを保持することがあります。</p>'),
              ('お子さまについて', '<p>何も収集しないため、お子さまの情報も収集しません。</p>'),
              ('変更', '<p>このポリシーを変更する場合は、新しい施行日とともにここに掲載します。</p>'),
              ('お問い合わせ', f'<p>ご質問やご懸念は <a href="{REPO}/issues">issue</a> でお知らせください。</p>')],
        back='← Hibi に戻る', home='/ja/',
    ),
}

THEME_JS = ("(function(){var K='hibi.site.theme',r=document.documentElement;"
            "function get(){try{var v=localStorage.getItem(K);return v==='light'||v==='dark'?v:'auto'}catch(e){return 'auto'}}"
            "function apply(v){if(v==='auto')r.removeAttribute('data-theme');else r.setAttribute('data-theme',v)}"
            "apply(get());"
            "document.addEventListener('DOMContentLoaded',function(){"
            "var bs=document.querySelectorAll('.theme button');"
            "function mark(){var v=get();for(var i=0;i<bs.length;i++)bs[i].setAttribute('aria-pressed',bs[i].dataset.v===v?'true':'false')}"
            "for(var i=0;i<bs.length;i++)bs[i].addEventListener('click',function(){var v=this.dataset.v;"
            "try{if(v==='auto')localStorage.removeItem(K);else localStorage.setItem(K,v)}catch(e){}apply(v);mark()});"
            "mark()})})();")


def page(lang, path, title, desc, body, alt_path, script=False):
    """Wraps body in a full document with the CSP, hreflang and icons."""
    other = 'ja' if lang == 'en' else 'en'
    hashes = [sha(THEME_JS)] + ([sha(REDIRECT)] if script else [])
    csp_script = ' script-src ' + ' '.join(f"'{h}'" for h in hashes) + ';'
    return f"""<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src '{sha(CSS)}'; font-src 'self'; img-src 'self'; base-uri 'none'; form-action 'none';{csp_script}">
<title>{title}</title>
<meta name="description" content="{desc}">
<meta name="theme-color" content="#eeeeee" media="(prefers-color-scheme: light)">
<meta name="theme-color" content="#111111" media="(prefers-color-scheme: dark)">
<link rel="canonical" href="{SITE}{path}">
<link rel="alternate" hreflang="{lang}" href="{SITE}{path}">
<link rel="alternate" hreflang="{other}" href="{SITE}{alt_path}">
<link rel="alternate" hreflang="x-default" href="{SITE}{path if lang == 'en' else alt_path}">
<link rel="icon" type="image/png" href="/favicon.png">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:type" content="website">
<style>{CSS}</style>
<script>{THEME_JS}</script>
{('<script>' + REDIRECT + '</script>') if script else ''}
</head>
<body>
{body}
</body>
</html>
"""


def header(t, lang, here):
    base = '' if lang == 'en' else '/ja'
    links = ''.join(f'<a href="{base}/#{k}">{v}</a>' for k, v in t['nav'])
    other_href = '/ja/' if lang == 'en' else '/'
    if here == 'privacy':
        other_href = '/ja/privacy/' if lang == 'en' else '/privacy/'
    other_lang = 'ja' if lang == 'en' else 'en'
    return (f'<a href="#main" class="skip">{t["skip"]}</a>'
            f'<header class="top"><div class="wrap"><a class="brand" href="{base or "/"}">{t["name"]}</a>'
            f'<nav aria-label="Main">{links}'
            f'<a href="{other_href}" hreflang="{other_lang}" lang="{other_lang}">{t["other"]}</a>'
            f'<span class="theme" role="group" aria-label="{t["theme"]}">'
            + ''.join(f'<button type="button" data-v="{v}" aria-pressed="false">{n}</button>'
                      for v, n in zip(('auto', 'light', 'dark'), t['th']))
            + '</span></nav></div></header>')


def footer(t):
    return (f'<footer><div class="wrap"><p>{t["foot_by"]} · {t["foot_lic"]} · {t["foot_src"]} · {t["foot_priv"]}</p>'
            f'<p>{t["foot_upd"]}: {UPDATED[t["lang"]]}</p></div></footer>')


def buttons(t):
    def inner(icon, name, sub):
        return f'{ICON[icon]}<span>{name}<small>{sub}</small></span>'
    return ('<div class="btns">'
            f'<a class="btn" href="/play/">{inner("globe", t["play"], t["play_sub"])}</a>'
            f'<span class="btn" aria-disabled="true" role="link">{inner("apple", t["ios"], t["ios_sub"])}</span>'
            + (f'<a class="btn" href="{APK_URL}">{inner("android", t["android"], t["android_sub"])}</a>' if APK_FP else
               f'<span class="btn" aria-disabled="true" role="link">{inner("android", t["android"], t["android_sub"])}</span>')
            +
            '</div>')


def shot_fig(t, name, i, mark=True):
    p = os.path.join(OUT, 'img', name)
    if not os.path.exists(p):
        return ''
    w, h = png_size(p)
    return (f'<figure><span class="shot"><img src="/img/{name}" width="{w}" height="{h}" alt="{t["shot_alt"][i]}"></span>'
            f'<figcaption>{t["shot_cap"][i]}</figcaption></figure>')


def landing(lang):
    t = T[lang]
    hero_shot = shot_fig(t, 'shot-checklist.png', 0).replace(f'<figcaption>{t["shot_cap"][0]}</figcaption>', '')
    shots = shot_fig(t, 'shot-grid.png', 0) + shot_fig(t, 'shot-stats.png', 1)
    feats = ''.join(f'<div class="card"><h3>{a}</h3><p>{b}</p></div>' for a, b in t['feats'])
    how = ''.join(f'<li>{x}</li>' for x in t['how'])
    faq_items = list(t['faq'])
    if APK_FP:
        faq_items.append((t['play_q'], t['play_a']))
        faq_items.append((t['verify_q'], t['verify_a'].replace('{fp}', APK_FP)))
    faq = ''.join(f'<details><summary>{q}</summary><p>{a}</p></details>' for q, a in faq_items)
    why = ''.join(f'<p>{p}</p>' for p in t['why'])
    claims = ''.join(f'<li>{ICON["check"]}{c}</li>' for c in t['claims'])
    body = f"""{header(t, lang, 'home')}
<main id="main"><div class="wrap">
<section class="hero"><div class="hero-grid"><div>
<h1>{t['name']}</h1><p class="kicker">{t['kicker']}</p><p class="lead">{t['lead']}</p>
<ul class="claims">{claims}</ul>
{buttons(t)}<p class="hero-note">{t['hero_note']}</p></div>{hero_shot}</div></section>
<section id="why"><h2>{t['why_h']}</h2>{why}</section>
<section id="features"><h2>{t['feat_h']}</h2><div class="grid">{feats}</div></section>
<section id="screens"><h2>{t['shots_h']}</h2><div class="shots">{shots}</div>
<p class="small center">{t['shot_note']} <a href="/play/">{t['shot_link']}</a></p></section>
<section id="how"><h2>{t['how_h']}</h2><ol class="steps">{how}</ol></section>
<section id="download"><h2>{t['dl_h']}</h2><p>{t['dl_p']}</p>{buttons(t)}</section>
<section id="faq" class="last"><h2>{t['faq_h']}</h2>{faq}</section>
</div></main>
{footer(t)}"""
    path = '/' if lang == 'en' else '/ja/'
    alt = '/ja/' if lang == 'en' else '/'
    return page(lang, path, t['title'], t['desc'], body, alt, script=True)


def privacy(lang):
    t, p = T[lang], PRIVACY[lang]
    secs = ''.join(f'<h2>{h}</h2>{b}' for h, b in p['secs'])
    body = f"""{header(t, lang, 'privacy')}
<main id="main"><div class="wrap pad">
<h1>{p['h1']}</h1><p class="small">{p['eff']}</p>{secs}
<p><a href="{p['home']}">{p['back']}</a></p></div></main>
{footer(t)}"""
    path = '/privacy/' if lang == 'en' else '/ja/privacy/'
    alt = '/ja/privacy/' if lang == 'en' else '/privacy/'
    return page(lang, path, p['title'], p['title'], body, alt)


def write(rel, text):
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as f:
        f.write(text)


def copy(src, rel):
    dst = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copyfile(os.path.join(ROOT, src), dst)


if __name__ == '__main__':
    write('index.html', landing('en'))
    write('ja/index.html', landing('ja'))
    write('privacy/index.html', privacy('en'))
    write('ja/privacy/index.html', privacy('ja'))
    copy('assets/fonts/Lora.ttf', 'fonts/Lora.ttf')
    copy('assets/fonts/AtkinsonHyperlegibleNext.ttf', 'fonts/AtkinsonHyperlegibleNext.ttf')
    copy('assets/fonts/OFL-Lora.txt', 'fonts/OFL-Lora.txt')
    copy('assets/fonts/OFL-AtkinsonHyperlegibleNext.txt', 'fonts/OFL-AtkinsonHyperlegibleNext.txt')
    copy('web/favicon.png', 'favicon.png')
    copy('web/apple-touch-icon.png', 'apple-touch-icon.png')
    copy('web/icons/Icon-192.png', 'icons/Icon-192.png')
    write('CNAME', 'habits.riverma.com\n')
    write('robots.txt', f'User-agent: *\nAllow: /\nSitemap: {SITE}/sitemap.xml\n')
    urls = ['/', '/ja/', '/privacy/', '/ja/privacy/', '/play/']
    write('sitemap.xml', '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
          + ''.join(f'<url><loc>{SITE}{u}</loc></url>\n' for u in urls) + '</urlset>\n')
    print('site written to', OUT)
