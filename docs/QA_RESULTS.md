# 検証結果

**最新の検証は末尾の「2026-12-31 最終結果」を参照。先行する12月27日・28日の結果は履歴です。** 375px時のWeb本文幅321pxという旧記録は、モバイルWebKitで327pxと再確認して訂正しました。

2026-12-27 JST。対象は公開・未ログインのネイティブ実装。認証後を含む全同期・リリース品質の確認は完了していない。未反映項目と画面/API対応は [WEB_SYNC.md](WEB_SYNC.md) を参照。

## 条件

- Xcode の iOS 27.3 SDK、専用 iPhone 17 Simulator「Eunora Web Sync QA」、iOS 27.0。
- 既存の iOS Deployment Target 26.5、Bundle ID、SwiftData モデルを維持。
- 実機未使用。コード署名なし。Release のテストは `ENABLE_TESTABILITY=YES`。
- `--ui-testing` は既存アカウントの自動復元を抑止し、訪問者としてテストする。公開読み取りAPIの実行結果はネットワーク状態に依存する。

## 検証の範囲

- 日替わりクエストをWebのJavaScriptで生成した6日分の正解と照合。
- 無効な衣装IDの互換処理、透明レイヤーの存在、画像デコード共有、訪問者ドラフトの保持、旧形式プロフィールのデコード。
- 公開手紙の検索・開閉、検索結果なし、Privacyの表示、ログイン未入力時のボタン無効化、衣装選択後のページ内移動と復元。
- Home単体を375×667 / 375×812 / 390×844 / 393×852 / 402×874 / 430×932 / 440×956ptで描画。画像サイズと非黒画素を検査。これは全画面のUI一致・実機のSafe Area・Dynamic Typeの網羅テストではない。
- 公開Webはモバイルで実際に操作した。375×667でHomeの見出し40px/46px・本文18px/31.5px・本文幅321pxをComputed Styleと実描画で確認。iOSの同幅画面ではスクロールバーの幅予約がなく本文327ptとなり、見出しの改行に未一致が残る。7サイズ×全画面の同一データ画像差分・アニメーションのフレーム単位比較は未完了。

## 中間テストで発見・修正した問題

- Introの画面全体マスクがヘッダのタップを妨げていたため、Heroだけのクリップと独立したロゴ演出に修正。
- スナップショットの旧手法で黒画像が生成されたため、接続済みUIWindowでdrawHierarchyを使用し非黒画素の検査を追加。黒画像は成果物として採用しない。
- セクション再生成でドラフトが消える問題に対し、ルートで専用ドラフトを保持。
- 長い遅延レイアウトへのscrollToが移動先からずれたため、ページ本体をVStackへ変更。長いアイテム一覧は遅延コンテナを維持。高速なテスト用スワイプでも衣装を通り越していたため、低速スワイプに変更し、各段階の画像を添付。選択→別セクション→復帰→Equippedの単独テストは最終コードで成功。
- 背景アニメーションの稼働条件をスクロール上の可視状態・アプリ状態・モーダル状態・Reduce Motionに限定。

## 最終実行結果

| 検証 | 結果 |
|---|---|
| Debug / iOS Simulator ビルド | 成功（衣装状態保持の単独UIテストも成功） |
| Release / iOS Simulator ビルド | 成功 |
| Release / generic iOS ビルド | 成功、署名なし・実機での起動は未実施 |
| Release 全テスト | **13件成功、失敗0、スキップ0** |
| git diff --check | 成功 |

全テストの結果: `/private/tmp/eunora-final-release-tests.xcresult`。保存用の[要約JSON](qa/release-test-summary.json)も同梱。全テスト完了は2026-12-27 08:35 JST。アプリ本体の変更後に実行した結果である。

手紙・Launchの初回添付はアニメーション途中だったため、既知のWeb演出時間を待つよう撮影テストを修正し、この2テストだけ再実行して**2件とも成功**。本文の表示・Heroクリップの解除を画像でも確認。アプリ本体は全13件成功時から変更していない。結果は `/private/tmp/eunora-final-screenshots.xcresult`。途中画像を静止状態のUI比較には使用しない。

保存画像: [375×667 Home単体](qa/home-375x667.png)、[440×956 Home単体](qa/home-440x956.png)、[衣装選択を保持](qa/sailor-beanie.png)。他の指定5サイズも同じディレクトリに保存。[ヘッダを含む起動完了画面](qa/home-with-navigation.png)、[本文を開いた手紙](qa/letters-open.png)も保存。

## パフォーマンス

同一Simulator・Release・XCTApplicationLaunchMetricで起動を5回測定。元のHEADは別Bundle ID `app.eunora.SyncBaseline` の一時コピーで測定し、既存アプリのデータ領域を共有しない。

| 対象 | 起動秒の生データ | 平均 | 相対標準偏差 |
|---|---|---|---|
| 変更前の日時サンプル | 4.681277, 5.447610, 4.867381, 4.892988, 9.546636 | 5.887秒 | 31.383% |
| 更新後の公開UI | 7.170972, 4.612534, 4.514541, 4.411130, 4.492430 | 5.040秒 | 21.174% |

変更前と更新後では画面・機能・画像量が大きく異なり、Simulatorのばらつきも大きい。この比較から最適化による速度向上を主張しない。XCTest起動指標を厳密なコールドスタート時間や初回操作可能時間と読み替えない。

FPS、CPU、メモリ、タップ応答、スクロール、画面遷移、API回数の同条件での前後比較は未測定。60fps達成を報告しない。Release実機でInstrumentsによる測定が必要。

## Phase 2 — 2026-12-28

以下はPhase 2で実際に変更・検証した範囲。公開画面の更新は進んだが、全機能・全演出の完全一致を認定していない。

### 1. 参照と実行対象

Frontend `1cd7601729a81941ea50bc3448c2dc7a09b9656b`、Backend `3914ba2503a7fba6ca9f232980f448e5dbd63e3a`。12月28日08:57–08:58 UTCに公開サイトを実ブラウザで再操作。公開JS/CSSのバンドル名は変わっていなかった。モバイルWKWebViewの撮影は参照専用テストであり、製品アプリはSwiftUI/UIKit/CoreTextのネイティブ実装。

### 2. 録画と旧報告の相違

Xcodeで実行されていたのはDocumentsの `Eunora_ios.xcodeproj` / Bundle `devplaceholder.N1JM2UN4.Eunora-ios`。今回更新するDesktopの `Eunora.xcodeproj` / Bundle `pudding.inoue.Eunora` とは別だった。前者のRootTabViewが録画の6タブと一致。後者の通常起動とテスト起動は同じContentViewで、上部メニューと長いScrollViewを使う。共有Schemeの通常Launchにテスト引数はない。両アプリのアンインストールやデータ削除はしていない。**別Bundleの旧データの自動移行は未実装**。

### 3. 修正したファイル・関数

| 主なファイル | 変更した責務 |
|---|---|
| `ContentView.swift` / `VoyageLayout` / `VoyageHeader.swift` | 通常ルート、状態保持、Safe Area下へのセクション移動、メニュー、Footer、認証理由 |
| `WebText.swift` / `SelectableWebText.swift` | CSS行ボックス、mixed italic、文字幅、描画領域、typesetter/行/フォント設定キャッシュ、画面外bitmap解放 |
| `EunoraTheme.swift` / `WebArtwork.swift` | 色・line-height・135度勾配、フォント登録一度、fit/cover/stretch、表示サイズに応じた画像デコード |
| `VoyageViews.swift` / `HeroSkyView.swift` / `OceanLifeView.swift` / `SeabedView.swift` | Homeと各セクション、星・雲・月・クラゲ・魚・泡・海草・珊瑚・波 |
| `WebSectionMotion.swift` / `ScrollBoatView.swift` | sticky、CSS brightnessの色行列、角丸・影、wipe、船springとwake |
| `LettersView.swift` / `FloatingLetterGallery.swift` / `WebMotionSampling.swift` | コルク・揺れ・浮遊・3D展開・本文フェード、紙の%/px角丸と罫線 |
| `BonusQuestView.swift` / `SailorView.swift` / `CrewSlider.swift` | ガムボール、Sourceの報酬・ランク・衣装/家具レイヤー、矢印のviewport内配置 |
| `CommunityViews.swift` / `LighthouseView.swift` / `AuthenticationView.swift` | 公開Notebook/Comments/Crew preview、学習/Resources展開、Signup/復旧の公開フォーム |
| `EunoraService.swift` / `AnnouncementBanner.swift` / `LetterStore.swift` | 公開bonus/announcement読み取り、診断用匿名回数、公開手紙の取得とdelay |

詳細トークン・画面/API対応・次回同期手順は `WEB_SYNC.md`。`Item.swift` の元データモデルは維持。

### 4. 画面ごとのUI差分

Homeの中央位置・改行・月/雲/波、Destinationのカードとvisitor note、Questsのカテゴリ色・ランク・報酬・ガムボール、Stormの左揃え、Lettersのボトルと紙、Sailor/Cabinのカテゴリとプレビュー、Crewのスライダーと公開プレビュー、Notebook/Comments/Shoreの背景と装飾、Lighthouseの左揃え・折返しタブ・公開パネル、メニュー/規約/認証の余白と行高を更新した。

Webモバイル375pxの有効本文幅は327px。過去の321pxはデスクトップのスクロールバー予約幅を含む値だった。独立したDOMとCoreTextの測定を7サイズで比較した `hero-geometry.json` は、Homeの見出し/本文14組の位置・サイズ差が最大約0.182pt。これは他の要素・画面やglyphのラスタライズまでの合格証明ではない。

### 5. 前後画像

`qa/visual-parity/index.html` を開くと画面・サイズを選び、Web / 変更前 / 変更後 / 3倍強調差分を比較できる。原PNGは `web/`、`ios-before/`、`ios-after/` に保持。Display P3のネイティブ画像とsRGBのWeb画像は、レビュー表示と差分生成時だけsRGBへ変換する。変更前に未実装のSignup/復旧などは、存在しなかった同状態の画像を捏造せず欠落として表示する。

全体の平均RGB差は参考値。固定ヘッダー、Web自身のページ内ジャンプ残差、動的データ、装飾の乱数と位相は未補正であり、2pt一致の合否に使わない。Web自身のアンカー移動で20–40pxの原点残差を観測し、scrollY・rect・transformをJSONで保存した。

### 6. アニメーション証跡

`motion/` に7サイズ各63状態のWeb/ネイティブ往復スクロール画像と実際のscrollYを保存。0/25/50/75/100%と逆方向75/50/25/0%。この比較では無限アニメーション時刻を0に固定し、ネイティブは製品のHero/Destinationとstickyの組合せを撮影する（全体Headerは含まない）。

コルク650ms、カード揺れ500ms、1420msで開く、900ms展開、1080msから800ms本文フェード、ガムボール1200ms回転/1300ms排出/750ms移動はソース値を反映。単体テストで境界条件も照合。実際の録画ファイルとイベントは `report.json` のmotion一覧を参照。録画の符号化フレームレートはアプリの描画FPSではなく、全演出50ms以内の一致を認定していない。

### 7. トーンと残る視覚差

Playfair Display 1.203 / Quicksand 3.006とSourceの色を使用。フォントmetricsの照合は `font-audit.json`。新しいガラス効果・任意の装飾・SF Symbolsへの置換は加えていない。44ptのタップ領域、Safe Area、選択可能な本文、OS選択メニューは意図的なiOS対応。

Lighthouseの一部パネル余白/背景ぼかし、Footerのぼかし、見出し文字間隔のreveal、CJKフォールバックは完全一致未認定。Crewの公開安全案内は地域固有番号の直書きを省きLighthouseへ案内する文面差が残る。小型画面の手紙本文はSafe Areaに合わせて上限高を設けており、最大Dynamic Typeや全長文状態の網羅は未完了。

### 8. 操作と回帰

`/private/tmp/eunora-phase2-verified-all.xcresult` は25テスト成功・失敗0（XCTest19＋Swift Testing6）。従来13テスト、追加の回帰8テスト、撮影4テストを含む。通常ルート、月末基準の13歳境界、CoreText行高、motion境界、ビルドmarker、公開Signup/復旧を送信せずに往復、Safe Area下への移動、Crew矢印と位置保持、衣装ドラフト、検索・手紙・規約・画像キャッシュ等を確認した。

性能再測定で文字キャッシュ/本文高さが周囲のアニメーションへ参加する待機を検出。キャッシュ可視状態と本文高さ更新をアニメーションなしのtransactionへ分離し、本文高さの微小変化を抑止した。その後の同操作計測は完走。演出の展開・フェードは維持している。中断した測定結果は有効値へ含めない。

### 9. 性能の読み方

Release / ENABLE_TESTABILITY=YES、iPhone 17 Simulator、iOS27.0、Xcode27.3。操作一巡は「Menu→Letters→棚→Maya検索→開く→2秒待つ→閉じる→Home」を3回。自動操作と待ち時間を含むため、タップ応答時間や純粋な画面遷移時間ではない。生の反復値をperformance JSONへ保存する。

| 測定 | 変更前・初回 | 変更前・再測定 | 変更後・初回 | 文字キャッシュ修正後 |
|---|---:|---:|---:|---:|
| 操作一巡平均 秒 | 12.975 | 11.030 | 10.424 | 9.855 |
| CPU時間平均 秒 | 5.914 | 3.359 | 3.781 | 3.602 |
| ピークメモリ平均 kB | 82,059.189 | 83,703.035 | 102,053.211 | 93,265.997 |

操作一巡は短縮した一方、ピークメモリは変更前より増加。CPUは前の初回比では減り、前の再測定比では増える。都合のよい初回だけを選んで全面改善と判断しない。追加の公開機能もあるため機能量は完全同一ではない。再測定の前にSimulator起動待ちを伴う不成立runもあり、ホスト/ランタイムの変動を無視しない。

APIは変更前4回、変更後6回。新しいbonus_challengesとannouncementsが各1回増え、他の公開読み取り4経路も各1回。画面移動ごとの再取得はこの操作では観測しない。診断にはクエリ文字列・token・本文を保存しない。

`XCTHitchMetric` はサンプルを返さなかったため「hitch 0」ではなく未測定。実機のコールドスタート・CPU使用率・タップ応答・スクロール/アニメーションFPS・60fps達成は未測定。起動metricとAX初回操作可能時間はperformance JSONの別フィールド。AXにはXCTest起動/照会のオーバーヘッドが入る。

### 10. 未反映・未検証

テストアカウント未提供のため認証後の画面を推測で再現していない。公開Signup/復旧フォームは実装したが、本番アカウント作成/復旧更新は未接続・未検証。既存ログイン/プロフィール経路は維持。私的Notebook、投稿、ハート更新、認証済み衣装/家具の実データ保存・復元、管理画面などは完全な動作確認ができていない。

旧6タブアプリとのBundle間データ移行、実機のInstruments、全Dynamic Type、全言語/CJK、全画面2pt/全演出50msの認定は残る。Backend/本番DBの変更やデプロイは行っていない。原画像・測定生値・既知差分を `report.json` にまとめる。

## 2026-12-31 最終結果

### 最終ビルド・テスト

- `eunora-phase2-delivery.xcresult`: **24成功・失敗0**。21回帰（元の13を含む）＋初回操作可能時間・操作一巡の測定・通常ルート実操作録画の3件。
- `eunora-phase2-aligned-review.xcresult`: **追加2成功・失敗0**。同操作再測定と、ボトル進行位置/ガムボール全体の表示位置を揃えた録画。変更は撮影用テストだけで、製品コードは同じ。
- `eunora-phase2-complete.xcresult`: **25成功・失敗0**。7サイズ×27コンポーネント状態、Hero往復63状態の最新静止画を含む。最終Introと背景ぼかしはその後の通常起動/実操作動画で別途確認した。
- 最終Debug Simulator、通常Release Simulator、署名なしarm64 iPhone Releaseは全て成功。Xcode GUIのAX取得はタイムアウトし、GUI上の12/31の実行先再確認はできていない。CLIと通常起動画面はDesktopプロジェクトのBundle `pudding.inoue.Eunora` / `NativeWebVoyage` / Phase 2。製品Releaseにテストプラグインなし。

### 本日の同条件測定

同じiPhone 17 Simulator / OS / Release条件・同じ操作を使用。最終版→変更前→最終版の順で測定し、その間に初期化や再起動をしていない。コンパイル中の測定値は比較から除外し、生値を `after-performance-concurrent-builds.json` に残す。

| 指標 | 変更前（12/31） | 最終版（12/31） | 最終版の再測定 |
|---|---:|---:|---:|
| 操作一巡平均 秒 | 11.140 | 9.776 | 9.624 |
| CPU時間平均 秒 | 4.487 | 3.970 | 3.821 |
| ピークメモリ平均 kB | 82,026.405 | 91,785.904 | 89,923.565 |
| XCTest AppLaunch平均 秒 | 4.392 | 4.743 | 今回は対象外 |

操作一巡とCPU時間は短縮したが、メモリは増加し、起動時間の改善も達成していない。各操作測定は3反復、起動は5反復。実機コールドスタートや純粋なタップ遅延ではなく、XCTestの待機・照会・2秒の本文待ちを含む。少ないSimulator標本から統計的な保証や実機性能へ一般化しない。過去の測定値も削除せずreport.jsonへ保持している。

公開APIは変更前4回、最終版6回。追加のbonus_challengesとannouncementsが各1回で、他4経路も各1回。トークン・本文・query stringは収集しない。

`XCTHitchMetric`に加え、`xctrace`のAnimation Hitchesでも15秒の取得を試したが、**The Hitches instrument is not supported on iOS Simulator** と明示され、不成立。空の値を0と報告しない。FPS・hitch数・CPU使用率・実機の測定は未完了。試行ログは `/private/tmp/eunora-phase2-hitches.log`、traceは同ディレクトリに保持。

### 最終動画と比較範囲

`motion/compare-intro.mp4`、`compare-letters.mp4`、`compare-gumball.mp4` は左Web・右iOS。音声なし、30fpsのレビュー形式でありアプリの描画FPSではない。Introはテスト引数なしの通常Release。手紙とガムボールは通常ルートの実操作。ガムボールは回転/排出と開封を各タップに合わせた2区間として連結し、操作の間隔を演出時間と混同しない。手紙は背景が暗くなる実フレームを基準に同期し、タップ応答は測定しない。区間内の再生速度は変更していない。

編集区間・同期方法・背景の観測値は `motion/comparison-edits.json`、録画開始/終了と成功結果は `ios-public-motion-aligned.recording.json`。Webの実録画は12/28、最終iOSは12/31で、公開バンドルは不変。日替わりクエスト、ランダムな報酬/候補名、装飾位相、スクロール停止位置は差がある。50ms一致の認定はしていない。

静止画は27状態×7サイズ=189組。各状態の最初のviewportを比較するもので、長いセクションの全スクロール位置、全言語・キーボード・エラー・Dynamic Typeを網羅していない。Homeの見出し/本文の14組だけは独立したDOM/CTの行ボックス比較で最大0.182pt。全画面2pt合格とは扱わない。

### データ保持と残る制約

ユーザー用iPhone 17で、引数なしの製品Releaseを更新起動した画像を `ios-after/main-normal-root.png` に保存。データコンテナUUIDは更新時に変化したが、SwiftDataのdefault.storeは作成・更新日時とも12/23の既存ファイルが残り、読み取り件数は0。更新前件数は未取得で、全内容一致の証明ではない。旧6タブBundleのデータコンテナは同一。アンインストール、Simulator初期化、DB/Backendデプロイは行っていない。Bundle間のデータ移行は未実装。

未反映/未認定には、認証後の画面と書き込み、Signup/復旧の成功後フロー、全言語/CJKと地域別help、全長文・全スクロール・最大Dynamic Type、見出し字間の演出、一部カード/Footerの背景ぼかしが含まれる。モーダル背後の装飾を一時停止する動作もWebとの差。完全同一やリリース品質の認定ではない。テストアカウントは未提供のため、認証後の見た目は推測で作っていない。

比較動画の最終編集ではVFR録画を先に30fpsへ再サンプリングし、CFR上で区間を選択した。XCTestの壁時計と録画PTSは一致しなかったため、同期値には壁時計換算を使わず、CFRの実フレームを確認した時刻を使う。手紙の暗転同期もそのCFR上で観測している。これは実時間のアニメーション測定や50ms認定の代用ではない。
