# Eunora Web → iOS 同期記録

**最新の同期作業は末尾の「Phase 2 — 2026-12-28」を参照。先行する12月27日の記述は履歴です。** 全画面・認証後・実機性能の完全一致を認定した状態ではありません。

## 状態

2026-12-23 に開始し、2026-12-27 に最新版を再取得した同期作業。**公開・未ログイン部分の実装を進めた段階であり、全機能の同期完了・リリース承認ではない。**

既存 iOS は SwiftData の日時一覧サンプルだった。既存の `Item`、永続ストアの構成、Bundle ID、Deployment Target は維持し、一覧は `LegacyItemsView.swift` とフッターの「Saved items on this device」から利用できる。既存の未コミット `Eunora.xcodeproj/xcuserdata/` は変更・削除していない。

テストアカウントについて、ユーザーから「まだないですあとで作ります」と回答あり。認証後の画面・ユーザーデータ操作は実機能としての確認を保留している。アカウントや本番投稿を作成せず、DB の変更・マイグレーション・デプロイも行っていない。

## 参照リビジョン

| 対象 | デフォルトブランチ | コミット |
|---|---|---|
| Frontend | main | `1cd7601729a81941ea50bc3448c2dc7a09b9656b` |
| Backend | main | `3914ba2503a7fba6ca9f232980f448e5dbd63e3a` |
| iOS 調査開始時 | 現在のローカル HEAD | `11c70db1966f3894af426874dec6efb1655675be` |

- Frontend: https://github.com/cococece2/Eunoia-Frontend
- Backend: https://github.com/cococece2/Eunora-Backend
- 公開サイト: https://eunora-frontend.edococo4.workers.dev/
- 公開サイトのブラウザ確認: **2026-12-23 08:04–08:33 UTC（17:04–17:33 JST）**。
- 初回公開バンドル: `/assets/index-PSKfEc_j.js`、`/assets/index-3t7BJQek.css`。
- 再確認: **2026-12-26 23:26–23:28 UTC（2026-12-27 08:26–08:28 JST）**。最新公開バンドルは `/assets/index-CkGugulA.js`、`/assets/index-D0iJANtE.css`。
- リポジトリは一時ディレクトリへ新規 shallow clone して取得。iOS の作業ツリーは reset/clean していない。

## 2026-12-27 の再同期

初回 Frontend `aff8e3e0c5fc5e4a043fa5f8e659651e18e45148` から上記 main へ更新。Backend は変更なし。公開サイトを2026-12-27 JST（2026-12-26 UTC）にもブラウザで再確認し、手紙検索・手紙本文とハート・クルースライダー・Family & friends・About / Privacy / Terms / Crew rules・新規登録の年齢条件と同意欄を実際に操作した。アカウント作成や送信はしていない。再確認時刻・バンドルは上記に記録。

更新差分を確認後、旧カルーセルを浮遊ボトル＋検索棚へ変更し、公開手紙上限300件・ハート数読み取り・クルースライダー・家族ガイド・情報ダイアログを反映した。ハート更新は認証が必要なためログインへ誘導する。新しい `age_ok` メタデータがないアカウントは、Webで年齢確認するまでネイティブ保存を許可しない。年齢確認済みと推定してメタデータを書き換えない。公開 announcements は未反映。

| 追加・更新画面 | iOS 対応ファイル |
|---|---|
| 浮遊手紙・検索棚・ハート数 | `FloatingLetterGallery.swift`, `LetterShelfView.swift`, `LetterStore.swift`, `LettersView.swift` |
| クルースライダー・保持状態 | `CrewSlider.swift`, `CommunityViews.swift`, `ScreenDrafts.swift` |
| Family & friends・公開規約 | `LighthouseView.swift`, `InformationView.swift`, `Resources/family.json`, `Resources/information.json` |
| sticky / wipe / reveal・海底・雨 | `WebSectionMotion.swift`, `SeabedView.swift`, `ContentView.swift`, `VoyageViews.swift` |

追加の公開API: `letter_heart_counts` RPC の `letter_key / hearts / mine` を読み取る。Webのキーは組込 `s{id}`、投稿 `u{id-1000}`。`toggle_letter_heart(p_key)` の書き込みは未検証・未実装。`/auth/v1/user` の `user_metadata.age_ok` を認証復元時に再確認する。

## 公開版・GitHub・依頼内容の差分と方針

1. **家具は自由ドラッグではない。** `CabinInteriorSVG` の `460 × 200` 座標系に固定され、`placed: string[]` で表示を切り替える。座標・拡大率を保存する API は確認できなかった。iOS でも固定レイヤーと配置切替を採用し、未定義の座標保存やドラッグは追加しない。
2. **キャラクターは衣装 PNG の単純な合成ではなく SVG。** `160 × 195` の SVG を、元の順序・座標を保った透明 PNG レイヤーへ変換。髪型カテゴリは存在せず、Hat / Jacket / Accessory / Aura / Companion の5カテゴリを使用。
3. **公開版は下部タブバーではなくメニュー付きの長いページ。** `Nav.tsx` の Voyage / Community / My ship / Learn & help を採用。iOS でも下部タブバーを追加せず、同じ ScrollView 内の安定した ID へ移動する。
4. **最新版 Frontend の主要保存先は Supabase 直接アクセス。** Backend リポジトリの REST API は別のファサードで、衣装・航路・ノートの保存エンドポイントがない。Frontend の動作に合わせて Supabase Data API / Auth API を使用する。Backend に新規エンドポイントを仮定しない。
5. **Backend に同梱される SQL は Frontend の全データモデルを網羅しない。** Frontend が使う `sailor_look`、航路、ログイン連続日数、ノート、ボーナスクエスト等と REST のモデルに差がある。無断で SQL を適用しない。
6. 公開版で本文・カテゴリ・衣装 ID・家具 ID・色・フォントは Frontend と一致することを目視／Computed Style で確認。ただし公開デプロイがどの Git コミットから作られたかを示す build ID はなく、**デプロイとコミットの完全一致は未証明**。
7. 公開データはビルトイン6通＋承認済みのユーザー手紙1通だった。ユーザー手紙はローカル固定データに含めず、公開読み取り API から取得する。
8. Web の波、グラデーション、カード、影、半透明は実際の CSS に存在するものを参照。SF Symbols や WebView は追加していない。

## ブラウザ調査範囲

操作確認:

- Home、開始ボタン、メニューの開閉・グループ展開・各セクションへの移動。
- 目的地一覧と訪問者向けログイン誘導。
- 日替わりタスク、ガムボールのハンドル → 排出 → ボールを開く → ボーナス表示。
- 手紙のボトル、コルク、スクロールの展開、閉じる操作。
- 衣装カテゴリ、無料の Cozy Beanie 選択、プレビュー変化、家具一覧。
- クルー一覧、Daily Check-ins の未ログインプレビュー（メッセージは空だった）。
- ノートの訪問者表示、コメント欄、Coming soon 表示。
- Lighthouse の Get Help Now / Learn / Self-Check / Resources の切替。
- ログイン、新規登録、パスワード復旧フォームの表示。フォーム送信はしていない。

Web の指定7サイズをブラウザの viewport override で確認:

| viewport | Home 見出し Computed Style | ページ幅 |
|---|---|---|
| 375 × 667 | 40px | 369px（6pxスクロールバー） |
| 375 × 812 | 40px | 369px |
| 390 × 844 | 40px | 384px |
| 393 × 852 | 40px | 387px |
| 402 × 874 | 40px | 396px |
| 430 × 932 | 40px | 424px |
| 440 × 956 | 40px | 434px |

最小サイズは画面移動のアニメーション完了後に再確認。7サイズすべてで全画面の全操作状態を網羅したわけではない。

## 画面と対応ファイル

パスはリポジトリルート基準。

| 画面・責務 | Web | iOS |
|---|---|---|
| 入口・メニュー・言語 | `Nav.tsx`, `i18n.tsx`, `fx.tsx` | `Eunora/ContentView.swift`, `IntroOverlay.swift` |
| 共通デザイン | `index.css`, `App.tsx` | `Eunora/EunoraTheme.swift` |
| Home・目的地 | `HeroSection`, `DestinationSection` | `Eunora/VoyageViews.swift`, `HeroSkyView.swift` |
| クエスト・日替わり | `dailyQuests.ts`, `QuestSection` | `Eunora/VoyageViews.swift`, `WebModels.swift` |
| ボーナス | `GumballMachine.tsx`, `bonusChallenges.ts` | `Eunora/BonusQuestView.swift` |
| Your voyage ahead | `StormSection` | `Eunora/VoyageViews.swift` |
| 手紙 | `BottleCard`, `ScrollModal`, `UserLetters.tsx` | `Eunora/LettersView.swift` |
| 衣装・部屋 | `AvatarSVG`, `CabinInteriorSVG`, `SailorSection` | `Eunora/SailorView.swift` |
| クルー・ノート訪問者・コメント | `CrewRooms.tsx`, `Notebook.tsx`, `CommentBox.tsx` | `Eunora/CommunityViews.swift` |
| Lighthouse | `LighthouseSection` | `Eunora/LighthouseView.swift` |
| 認証 | `AuthPage.tsx`, `useAuth.ts` | `Eunora/AuthenticationView.swift`, `EunoraService.swift` |
| イラスト・画像処理 | `src/imports`, SVG components | `Eunora/Resources`, `WebArtwork.swift` |
| 海の装飾 | `OceanLife`, `Stars`, `Waves` | `Eunora/OceanLifeView.swift`, `HeroSkyView.swift`, `VoyageViews.swift` |
| 既存データ | 元の日時一覧 | `Eunora/Item.swift`, `LegacyItemsView.swift` |

## デザイントークン対応

色は `index.css :root` とブラウザの Computed Style を照合した。フォントは配布された TTF を同梱し、OFL ライセンスも `Resources` に保持。

| Web | 値 | iOS |
|---|---|---|
| `--steel` | `#9AB3CA` | `EunoraTheme.steel` |
| `--sky` | `#C6DDED` | `.sky` |
| `--sand` | `#E0D8D0` | `.sand` |
| `--foam` / body 背景 | `#DFEAEB` | `.foam` |
| `--navy` / body 文字 | `#2C4A5C` | `.navy` |
| `--muted` | `#6A8A98` | `.muted` |
| `--steel-dark` | `#5A7A92` | `.deep` |
| `--gold` | `#C49A42` | `.gold` |
| parchment / dark / ink | `#F8F0E4` / `#EDDEC8` / `#3A2A1A` | `.parchment` / `.parchmentDark` / `.ink` |
| body | Quicksand 400/500/600/700 | `.body(size, weight:)`、Dynamic Type 対応 |
| 見出し | Playfair Display regular / italic | `.display(size, italic:)` |
| モバイル H1 / H2 | 40px / 30px | Hero 40pt / 共通 SectionHeading 30pt |
| 本文 | 16px、line-height 1.7 | 16pt＋行間7pt（レンダラー差は要比較） |
| セクション左右 | 24px | `.pageInset` |
| 一般セクション上下 | 100px / 130px | `.sectionTop` / `.sectionBottom` |
| カード | radius 20px, padding 24px, border 1.5px | `WebCard`, `.cardRadius` |
| 衣装カードの影 | `0 4px 24px rgba(44,74,92,.07)` | navy 7%、y 4、SwiftUI radius 12。blur 解釈差は要画像比較 |
| 訪問者の注意書き | gold 12%、border gold 30%、radius 18 | `VisitorNote` |
| 主ボタン | `#9AB3CA → #7A9AB0`, pill | `WebButtonStyle` |
| 部屋 | `viewBox 0 0 460 200` | 同一比率・全レイヤー同一キャンバス |
| 船員 | `viewBox 0 0 160 195` | 同一比率・Aura → Body → Head → Hat → Accessory → Companion |
| 波 | 10s / 14s / 18s linear | `OceanWaves` |
| コルク | .65s, `(.45,.05,.55,.95)`、各キーフレーム | `BottleView`。時間・座標を移植、補間曲線の完全一致は未検証 |
| ボトル揺れ | .5s、-3.5° → 3° → -2° → 2° → 0° | `KeyframeAnimator` |
| 手紙表示開始 | BottleCard 700ms＋親720ms | 1,420ms 後にスクロールを表示 |
| スクロール展開 | .9s、`(.34,1.1,.64,1)` | `LetterScrollView` の独自3D展開 |
| 本文表示 | 980ms 後、.8s reveal | `LetterScrollView` |
| Intro | logo 1700ms / grow 1700ms | `IntroOverlay`。アンカーの描画順・タイミングは完全一致未検証 |
| ガムボール | dial 1.2s / drop 1300ms後 / .75s / card .5s | `BonusQuestView` |

細部の画面固有値は対応するコンポーネントから移した。共通色、フォント、ページ余白、ボタン、カードは一箇所に集約。別名で役割の重複する Theme ファイルを増やしていない。

## API 対応

`Resources/service.json` は公開 Web バンドルから確認した Supabase URL と **公開 publishable key** のみ。管理者キーや service role key は含めない。ユーザーの認証トークンは Keychain（ThisDeviceOnly）へ保存し、HTTP の永続キャッシュには残さない。

接続設定はローカル専用として `.gitignore` に登録。新しいチェックアウトでは `configuration/service.example.json` を `Eunora/Resources/service.json` へコピーし、対象環境の値を設定してから起動する。既存のローカル設定は削除・変更していない。

| 機能 | Backend REST | 最新 Frontend の実際の接続 | iOS 状態 |
|---|---|---|---|
| ログイン | POST `/auth/login` `{email,password}` → camelCase session | Supabase `signInWithPassword` | `/auth/v1/token?grant_type=password`、船員名→小文字＋`@sailors.eunora.app`、旧 email も維持 |
| 更新・ログアウト | `/auth/refresh`, `/auth/logout` | Supabase Auth session | refresh token、期限前更新、logout、Keychain |
| 新規登録・復旧コード | REST signup は email 前提、復旧 RPC なし | `sailor_name_available`, `create_recovery_code`, `reset_password_with_code` | 未反映。後続のコード表示・復旧まで含めて検証後に実装 |
| プロフィール | GET `/me` → `sailorName,totalXp,...` | `profiles` の snake_case | 型定義・読込実装、認証後未検証 |
| XP・日付 | PUT `/me/progress` | `profiles.total_xp,completed_quests,quests_day` | 表示・日替わり選択、完了時保存は未反映 |
| 航路 | 対応エンドポイントなし | `profiles.destination,voyage_start_xp` | 目的地一覧のみ。選択・航路保存・地図は保留 |
| 船員・部屋 | 対応エンドポイントなし | `profiles.sailor_look = {avatar,placed}` | プレビュー・ID検証・明示保存処理。認証後の保存復元は未検証 |
| クルー一覧 | GET `/rooms` | `rooms`＋`room_members(count)`、`sort_order` | 公開読取・表示 |
| 訪問者メッセージ | GET `/rooms/:id/messages` | RPC `preview_room_messages(p_room)`、最大6件 | 公開プレビューのみ |
| クルー投稿・参加 | `/rooms/:id/membership`, `/messages`, SSE | Supabase tables＋Realtime | 未反映、認証後確認待ち |
| 手紙読取 | GET `/letters?limit=12` | `letters(status=approved)`＋`profiles(sailor_name)`、最大300件 | ビルトイン6通＋公開読取 |
| 手紙のハート | 対応なし | `letter_heart_counts`, `toggle_letter_heart(p_key)` | 公開数の読取。更新は未実装、ログインへ誘導 |
| 年齢確認 | 対応なし | Auth `user_metadata.age_ok` | `/auth/v1/user`で読取。未確認時はWeb確認へ誘導し保存を抑止 |
| 手紙投稿・審査 | POST `/letters` → pending | `letters.insert`, moderation tables/RPC | 未反映、認証後確認待ち |
| 日替わり追加分 | REST なし | `daily_quests`、有効開始／終了日 | 公開読取＋Web同一アルゴリズム |
| ボーナス追加分 | REST なし | `bonus_challenges(active=true)` | ビルトインの抽選。サーバー追加分は未反映 |
| ノート・コメント | REST なし | `planner_items`, journal tables, `submit_comment` 等 | 訪問者表示とログイン誘導のみ |

公開 API の実読取確認（データを書き換えない）:

- rooms: 5件、`id,name,description,emoji`。
- 承認済み letters: 1件、`id,body,translations,profiles`。
- daily_quests: 0件。
- Daily Check-ins の訪問者 preview: 0件。

RLS の回避、管理者 API の呼出、個人情報の取得は行っていない。

## 内部処理の改善

- ImageIO thumbnail デコードを detached task で実行し、表示サイズで32px単位にまとめる。
- `NSCache`: decoded image 40 MiB / 100件。画像実体の bytesPerRow × height でコスト計算。
- 同一画像・同一サイズの同時デコードを1つの Task に統合。
- バンドルのカタログ／手紙／ボーナスを一度だけ読み込む。
- 公開 GET を同時リクエスト統合＋既定60秒キャッシュ（最大100件）。更新系をキャッシュ・自動再送しない。
- 最後の利用画面が不要になったリクエストはキャンセル。ログアウトで通信・メモリキャッシュを無効化。
- キャッシュ世代とアカウント世代で古い応答による上書きを防止。
- 長いアイテム一覧に LazyVGrid / LazyHStack。列挙の ID は Web ID を使用。ページ本体の少数セクションは VStack に配置し、長いセクションへの scrollTo の高さ推定ずれを防ぐ。ドラフトはルートで保持する。
- 背景の乱数データは body 外で一度だけ生成。魚・泡・星は少数の Canvas / TimelineView にまとめる。
- 非表示のセクション、バックグラウンド、モーダル表示中は継続する背景描画を停止。
- Reduce Motion で移動・回転・待機演出を軽減。常時動く通信ポーリングは追加していない。
- 家具を切り替えるたびに保存せず、明示的な保存アクションまでローカルのドラフトを維持。

## 検証記録

ビルド／テストの最終結果と添付画像は `docs/QA_RESULTS.md` に記録する。

- iOS Deployment Target は既存の26.5を維持。`KeyframeAnimator` 等は対象バージョンで利用可能。
- Xcode の Swift マクロと Simulator サービスは制限内実行で失敗したため、通常の Xcode 権限で再実行。
- iOS 26.5 Simulator は接続が切断され、iOS 27.0 の専用 `Eunora Web Sync QA` で検証。
- 7論理サイズの Home スナップショット生成は、同じサイズの実機・Safe Area の実測と同義ではない。
- ユニットテストは元の JavaScript から生成した6日分の正解データと日替わりクエストを照合。
- 性能値は測定したものだけを報告し、Simulator 値を実機性能と読み替えない。

## 未反映／未検証（リリース前に必須）

### アカウント作成後に実施するもの

- 新規登録、パスワード復旧、復旧コード、アカウント設定、通知、オンボーディング。
- クエスト完了・振り返り・XP加算・日付変更時の保存、ログイン連続記録。
- 航路の選択、リセット確認、航海地図、到着演出。
- 船員・家具の本番保存・復元と、複数端末／既存アカウントでの互換性検証。
- 手紙投稿・自分の手紙・審査通知、クルー参加／投稿／返信／通報／Realtime。
- 非公開ノート、日記、コメント送信、関連エラー表示。

ユーザーからテストアカウントは後日作成との回答があり、未確認の認証後画面を推測で描いていない。現状の認証 UI はログインのみで、新規登録／復旧の入口も未反映。

### 公開部分にも残る一致度の確認・実装

- sticky section stacking、斜め wipe、見出し blur reveal、海底の草・珊瑚、雨を実装したが、全スクロール位置での補間と重なりの完全一致は未検証。スクロール船・クラゲは未移植で、同期未完了。
- 最新の announcements 表示、新規登録の年齢確認／同意画面は未反映。ハート数は表示するが認証後の更新操作は未実装。
- 375pxのWeb Home本文幅は321px（24px左右＋6pxスクロールバー）、ネイティブは327pt。Playfair Display 40/46というサイズは一致しても、改行・文字レンダリングは未一致。余白を推測で変更して一致と扱わない。
- Intro とコルク／手紙の各キーフレームの見た目・補間・描画タイミングの完全一致は未確認。
- Web は無料＋有料項目を表示するが、有料解放済みデータのプレビュー・保存確認は未実施。
- ボーナスクエストの管理画面追加分、ユーザー投稿手紙の各言語翻訳、動的な文の全ローカライズは未反映。
- 5言語の文字列は元の辞書を取り込んだが、全画面・全言語の文字組みとマークアップは未検証。
- 7サイズ×全画面×同じデータ・操作状態の画像差分テストは未完了。現在の画面構成は Web の完全なピクセル再現ではない。
- Dynamic Type／VoiceOver の全操作、実機の Safe Area、キーボード表示、バックグラウンド復帰の網羅検証は未完了。
- Release 実機の60fps、CPU、メモリ、タップ応答、スクロール、API回数の前後比較は未実施。既存 iOS は日時サンプルで同等の機能がなく、対応する画面性能の旧版比較対象もない。

ネイティブの44ptタップ領域、Safe Area、Dynamic Type、Keychain、旧データへの導線は意図的な iOS 対応。それ以外の一致不足を意図的なデザイン変更として扱わない。

## 次回同期手順

1. iOS の `git status` を確認し、作業中の変更を保持する。
2. Frontend / Backend のデフォルトブランチを取得し、コミット ID を記録する。公開バンドル名と表示を確認する。
3. 公開版とソースの差を先に記録する。テストアカウントで未確認だった画面を実際に操作する。
4. `scripts` の依存を `npm --prefix scripts ci` で取得する（通常のアプリビルドには不要）。
5. ルートから `node scripts/sync-web-assets.cjs /path/to/frontend-checkout` を実行する。Web ID、SVG レイヤー、辞書、クエストの正解データを再生成する。
6. フォント変更があれば配布 TTF と OFL を更新する。現行 TTF は初回Google Fonts配布物。最新版Webは同じファミリーのWOFF2を自己ホストしているため、次回はフォント版・glyph metricsも照合する。
7. API/RPC/テーブルと RLS、認証更新、互換性を照合する。DB や Backend の変更・デプロイはこの手順に含めない。
8. Debug / Release ビルド、ユニット／UIテストを実施し、`QA_RESULTS.md` を更新する。
9. 7サイズ、同一言語・データ・操作状態の Web / iOS 画像を比較する。欠落演出も埋める。
10. 同じ Release 実機・OS・データ・操作で Instruments の測定を行い、測定条件・生データ・差分を記録する。

## Phase 2 — 2026-12-28 の実装・再検証

### 録画の下部タブバーと実行プロジェクト

ユーザー提供の30.143秒の録画を確認した。Xcodeで実際に実行されていたのは、この作業ツリーとは別の `/Users/kii/Documents/Eunora_ios/Eunora_ios.xcodeproj`、Scheme `Eunora_ios` だった。そのアプリは `MyApp → ContentView → RootTabView` とオンボーディングを持ち、録画の6タブ構成と一致する。

| 対象 | この作業ツリー | 録画のプロジェクト |
|---|---|---|
| Project | `/Users/kii/Desktop/Eunora/Eunora.xcodeproj` | `/Users/kii/Documents/Eunora_ios/Eunora_ios.xcodeproj` |
| Scheme / Target | `Eunora` | `Eunora_ios` |
| Bundle ID | `pudding.inoue.Eunora` | `devplaceholder.N1JM2UN4.Eunora-ios` |
| 通常ルート | `EunoraApp → ContentView`、上部メニュー＋長いScrollView | `MyApp → ContentView → RootTabView` |
| データ | 元のSwiftData `Item`を維持 | 別Bundleの既存データを保持、移行・削除はしていない |

現在のブランチは `codex/eunora-web-sync`、Phase 2開始時HEADは `65d74785456c8df3845f799bd638eb57231f563f`。`origin/main` の `6ff32f9` は別の履歴であり、作業ツリーをmainへresetしたり、別プロジェクトを上書きしたりしていない。旧アプリのアンインストール、Simulator初期化、データベース変更は行っていない。

共有Scheme `Eunora.xcscheme` の通常Launchには `--ui-testing` を設定していない。テスト引数はアカウント自動復元の抑止にのみ使用し、ルートの分岐には使わない。`configuration/AppInfo.plist` に `EunoraUIRoot=NativeWebVoyage`、`EunoraSyncPhase=2` を埋め込み、実際の成果物も検証する。ローカルの `Configuration/Eunora.xcconfig`、`Eunora-Private.xcconfig`、`Eunora-Info.plist`、`service.json` はgitignore対象。

### モバイル幅とフォントの再照合

前回の369px/321pxという値はデスクトップブラウザのスクロールバー予約幅を含む。iOS WebKitのモバイル表示では、375px viewportの `documentElement.clientWidth` も375px、Heroの有効幅は327pxだった。全画面へ6ptの余白を加える変更は行っていない。

`qa/visual-parity/font-audit.json` に自己ホストWOFF2とネイティブTTFの照合結果を保存。Playfair Display 1.203は229共通コードポイントでadvance/bearing差0。Quicksand 3.006は228共通コードポイント、400/500/600/700の差はそれぞれ3/3/1/0件（主にLatin拡張のbearing丸め）。ASCIIの幅は一致。300のメニュー記号用フォントはWebの名前付き可変フォントインスタンスから出力し、共通glyph metrics差0。CJKフォールバックの完全一致を証明した結果ではない。

| Web | iOS反映 | ファイル |
|---|---|---|
| CSS line-height / tracking / roman＋italic | Core Textの行ボックスと文字幅、行間外の斜体描画を保持 | `WebText.swift` |
| 選択可能な手紙・規約本文 | 余分なinsetを除いたUITextView、固定line-height | `SelectableWebText.swift`, `InformationView.swift` |
| H1 40/46、Hero本文18/31.5 | 375×667でH1 y=158/h=92、本文 y=274/h=189 | `VoyageViews.swift` |
| 135deg primary gradient | アスペクト比で角度が変わらない勾配座標 | `EunoraTheme.swift` |
| 各波SVGは幅200%、viewBox 1200×80 | SVG固有の縦横比とWebの縦並びを保持 | `VoyageViews.swift` |
| object-fit:cover / 明示幅高 | fit・cover・stretchを区別し、coverのデコード解像度も算出 | `WebArtwork.swift` |
| flex-wrapの自然幅ピル | 同幅グリッドから自然幅で折返し | `WebFlowLayout.swift`, `SailorView.swift`, `LighthouseView.swift` |

### 画面・演出の追加修正

| 対象 | 主な変更 |
|---|---|
| 入口・Home | Heroの高さ・中央位置・改行、Introのアンカー4パスと1700ms＋1700ms、Heroだけをマスク |
| Header / Menu / Footer | モバイル表示条件、スクロール背景、現在グループ展開、選択リンク、言語、セクションリンク、44ptタップ領域 |
| Scroll effects | 船のspring（mass .6/stiffness70/damping24）、wake、クラゲ、雲、海草・珊瑚・泡のCSS easing |
| Destination / Quests | 見出し・余白、visitor note、ランク・バッジ、カテゴリ色・アイコン・ボタン、初期化保持 |
| Gumball | 15球の座標・各球の遅延・.32秒の揺れ、1.2秒回転、1300ms後の排出と750ms移動、開封の星とトロフィー |
| Letters | コルクの座標・650ms・420msで除去、カード全体の500ms揺れ、1420ms後の表示、900msの3D展開、980ms＋100ms後から800ms本文表示 |
| Sailor / Cabin | 共通160×195・460×200レイヤーを維持、プレビュー枠・自然幅カテゴリ・家具行・ランク・報酬リスト |
| Storm / Notebook / Comments / Shore | ソース固有の左揃え・カード・背景・画像比率・余白、公開モバイルに存在する雲・太陽・魚・波 |
| Lighthouse | 左揃えの導入、折返しタブ、URGENT、家族ガイド、学習とResourcesの展開状態を分離 |
| Auth / Announcements | 公開Signup・月年の年齢条件・同意欄・復旧フォーム、公開announcementの読み取り・非表示 |

各画面の色・サイズはソース固有値を使用。汎用SF Symbolsへの置換やネイティブをWebViewへ置き換える変更はない。テスト内のWKWebViewは公開Webを同じWebKitと論理寸法で比較するためだけに使う。

### 追加の読み取りAPI

| Frontend | iOS | 条件 |
|---|---|---|
| `bonus_challenges.select(id,body,translations).eq(active,true).order(id)` | GET `/rest/v1/bonus_challenges?select=id,body,translations&active=eq.true&order=id.asc` | 公開、既存GETキャッシュ・キャンセルを使用、空/エラーは組込リスト |
| `announcements.select(id,message,kind).order(created_at desc).limit(1)` | 同一Data API GET | アプリactive時のみ120秒周期、セッション内で閉じたIDを保持 |

新規登録・復旧の**公開フォームUIは実装**したが、本番のアカウント作成・復旧コード更新は検証環境がないため実行していない。入力検証後もWeb利用を案内し、未確認の本番更新を成功扱いしない。ログイン・プロフィール・衣装保存の既存コードと認証ガードは維持。認証後のNotebook、投稿、年齢更新、ハート書き込みなどの未実装・未検証項目は、上記の旧記録から解決したと扱わない。

### 再現手順と証跡の読み方

- 再取得したデフォルトブランチ: Frontend `1cd7601729a81941ea50bc3448c2dc7a09b9656b`、Backend `3914ba2503a7fba6ca9f232980f448e5dbd63e3a`。公開サイトの実ブラウザ再確認は2026-12-28 08:57–08:58 UTC。公開JS `index-CkGugulA.js` / CSS `index-D0iJANtE.css`。今回確認した公開範囲で新しいバンドルへの切替は観測していない。
- Safe Area下へのメニュー移動は、各セクションの安定したcontent座標と `ScrollPosition` に修正。ヘッダー直下まで見出しが入ることをUIテストで検証。
- StickyのCSS `brightness(k)` は `contrast(k)` と `brightness((k-1)/2)` の組合せに修正。被覆率に応じた角丸・縮小・暗転を保持し、入ってくるセクションの上角と影を分離。
- Crewの矢印が横長カード列のintrinsic幅に押し出される問題を修正。固定viewportへのoverlayとし、移動後の選択状態も保持。
- Core Textのフォント・typesetter・行レイアウトをキャッシュ。画面外の文字のbitmap内容だけを解放し、再表示時に再描画。sticky中は親の可視状態を使い文字を保持する。往復スクロールの63状態を再撮影。フォント登録も一度に限定。
- 手紙の紙の角はCSSの%/px混在を再現し、罫線は下端基準。Sourceの見出しテンプレートをローカライズ。装飾タイマーは表示状態・scene・Reduce Motionで停止条件を保持。
- 公開Crewプレビューの安全案内はSourceの前後の文とLighthouse導線を使用し、Sourceの地域固有連絡先の直書きは省略している。これは残る文面差分であり、完全なコピー一致ではない。
- 公開Web自身のページ内移動でも停止時のセクション原点に20–40px程度の差が出る状態を観測。撮影時のscrollY、DOM rect、transformをJSONへ保存し、セクション画像の差を全てiOSの余白誤差とは判定しない。

- `scripts/audit-web-fonts.py FRONTEND_CHECKOUT qa/visual-parity/font-audit.json` でフォントのmetricsを比較。
- `scripts/instantiate-web-light-font.py FRONTEND_CHECKOUT` で300インスタンスを再生成。
- `scripts/sync-web-assets.cjs` は次回同期時に `NEXT_REWARDS` も取り込む。
- `VisualParityCaptureTests` は `PARITY_CAPTURE` を指定したときだけ実行する。接続済みUIWindow内の子HostingControllerを指定論理寸法に固定し、端末本来のSafe Areaによる撮影寸法のずれを防ぐ。
- Web/ネイティブのコンポーネント比較画像は、通常アプリ全体のSafe Area付き画面と同一ではない。ヘッダー、OSのコントロール、動的データ、ランダムな装飾やアニメーション位相を、無条件のピクセル一致判定へ含めない。
- 詳細な成功結果・測定値・残る差分は `QA_RESULTS.md` と `qa/visual-parity/report.json` を参照。画像取得成功だけで2pt・50ms・60fpsの達成を認定しない。

### 2026-12-31 最終確認の追記

- 中断後に両リポジトリのorigin HEADを再取得。Frontend/Backendとも上記SHAから変更なし。公開サイトは2026-12-31 00:36:49 UTCに実ブラウザの375×667表示で開き、メニューを操作し、同じJS/CSSバンドルであることを確認した。
- Introの録画で遅延した暗黙アニメーションの初期値が失われる状態を発見。`IntroOverlay`を短時間の`TimelineView`による明示サンプリングへ変更。初回レイアウト後に開始し、アンカー4パス、文字ごとの遅延・移動・blur、サブタイトル、1700ms後の拡大をSourceの値で描画する。64×72へのviewBox拡大に伴うstrokeは4pt。通常Release・引数なしの録画で文字の表示を確認した。
- `EunoraTheme.letterBackdropBlur=12`、`dialogBackdropBlur=6` を追加。手紙・棚・情報表示の背景側へSourceのぼかしを適用。新しいシステムのガラス素材や色味を加えていない。モーダル背後の装飾を一時停止する点はWebとの差として残る。
- Signupの月年表示をSource寸法のラベル＋iOS選択メニューへ変更し、375ptで「Month」が折り返される問題を修正。
- 最終コードで24テスト成功（21回帰＋初回操作可能時間・公開操作計測・実操作録画の3件）。撮影位置を改善した録画と同操作再測定の追加2テストも成功。7サイズの行ボックス/コンポーネント画像は直前の25テスト成功runから保持する。詳細はQA記録とreport.json。
- Debug Simulator、通常Release Simulator、署名なしarm64 iPhone Releaseが成功。製品の通常Releaseにテストプラグインは含まない。iPhone 17 Simulatorへ通常起動し、`NativeWebVoyage` / Phase 2を確認。Xcode GUIの再取得はタイムアウトしたため、12/31のGUI実行先の再確認は未完了。開く対象はこのDesktopプロジェクト、Scheme `Eunora`。
- 更新対象のデータコンテナUUIDはインストール時に変化した。SQLiteストアの作成・更新日時は2026-12-23の既存値、観測したItem件数は0。更新前件数のスナップショットはなく全内容一致の証明ではない。旧6タブBundleのコンテナは同一パスで残る。どちらもアンインストールや初期化はしていない。Bundle間移行は未実装。
- `scripts/record-parity-test.py` は指定テストだけをsimctl録画し、開始・終了時刻を保存する。`build-motion-review.py` は実録画から比較クリップを生成する。区間内の速度変更は行わず、同期方法・区間・背景暗転の観測値をJSONに記録する。
- `build-parity-review.py`、`compare-hero-geometry.py`、`write-parity-report.py` でギャラリー、行ボックス比較、機械可読レポートを再生成できる。撮影用コードは`PARITY_CAPTURE`があるテストターゲットのみ。
- Phase 2の変更は作業ツリーに保持しており、追加のcommit/pushは行っていない。前回のPhase 1 commit/pushは `65d7478`。

### Push時の大容量成果物の扱い

Phase 2の最初の未公開コミットには約1.6GiBのQA成果物と100MiB超の生録画が含まれ、HTTPS pushがHTTP 408で切断された。修正前のコミット997dfd5はローカルの `backup/eunora-push-before-cleanup-997dfd5` に退避。原寸PNGと未編集録画はファイルを削除せずgitignore対象へ変更し、未公開コミットからのみ追跡を外す。公開するのは実装、レポート、1×JPEGプレビュー、差分PNG、軽量比較/CFR動画。ギャラリーの画像リンクもプレビューを開く。元データはローカルに残り、撮影・再生成スクリプトも維持する。退避ブランチを `--all` でpushしないこと。
