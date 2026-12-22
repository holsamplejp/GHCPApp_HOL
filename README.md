# GitHub Copilot appでAzureを調べてみよう！｜60分ハンズオン

GitHub Copilot appでCopilot Fusionを使い、日本語で依頼しながら研修用Azure環境を調査します。

## 全体像

**60分でやること**：研修リポジトリを開く → Azureのリソースとつながりを調べる → Mermaid構成図と運用・セキュリティ確認メモを作る。

**約束**：対象は講師が指定した研修用Azure環境だけです。コマンドは内容と対象を確認してから承認し、Azureリソースの変更は行いません。

**始める前に**：[事前準備](#0-事前準備)でGitHub Copilot app・Git・Azure CLIを準備し、GitHubと研修用Azureにサインインしてください。

## ハンズオンの開始方法

研修資料のZIPダウンロード・展開は不要です。リポジトリはCopilot appから直接Cloneします。

1. **GitHub Copilot app**を起動します。
2. 左側の **「＋ New」** をクリックします。
3. **「Add GitHub repository」** を選択します。
4. **holsamplejp/GHCPApp_HOL** を検索・選択します（[リポジトリはこちら](https://github.com/holsamplejp/GHCPApp_HOL)）。
5. リポジトリを参加者のPCに**Clone**します。登録済みの場合は、もう一度Cloneする必要はありません。
6. Cloneが完了すると **GHCPApp_HOL** のセッションが起動するので、そのセッションでハンズオンを始めます。
7. [ローカルセッションの設定](#0-5-ローカルセッションの設定)に従い、**This computer（ローカル）／Interactive** を確認し、Copilot Fusionをオンにして **Fusion Standard** を選びます。
8. 入力欄に `/` を入力し、`infra-investigate` が表示されることを確認します。

UI表記はアプリのバージョンによって異なる場合があります。リポジトリの信頼確認が表示された場合は、参加者自身が内容を確認して判断してください。

調査スキルはリポジトリに同梱されており、このリポジトリを対象にしたセッションで自動的に読み込まれます。別途インストールは不要です。

## 今日の流れ

| 時間 | 演習 |
|---|---|
| 00:00–00:10 | ① GitHub Copilot appに慣れよう |
| 00:10–00:50 | ② Azureを調べて、図にして、レビューしよう |
| 00:50–00:55 | ③ 追加で聞いてみよう |
| 00:55–01:00 | ④ 振り返り |
| オプション | ToDoアプリ作成・GitHubへのPush |

---

## 0. 事前準備

## 0-1. 必須／任意の整理

| 準備するもの | 区分 | 何に必要か | ダウンロード先・入手方法 |
|---|---|---|---|
| GitHubアカウント・Copilot利用権限 | 必須 | Copilot appにサインインし、日本語で調査や図の作成を依頼するため | [GitHub](https://github.com/)でサインイン。研修で使うアカウントのCopilot利用権限を確認 |
| **GitHub Copilot app** | 必須 | ローカルセッションを開き、Azure CLIのコマンドを確認・承認し、結果を図やメモにまとめるため | [GitHub公式ダウンロード](https://github.com/features/ai/github-app) |
| **Copilot Fusionを利用できる環境** | 必須 | 依頼に応じたモデル選択をFusionに任せて演習するため | アプリのモデル選択画面でFusionを有効にできることを確認。利用できるモデルはプランや組織の設定によって異なるため、事前に講師と確認 |
| **Git** | 必須 | Copilot appの公式前提条件。GitHubへPushしない本編でも必要 | [Git公式ダウンロード](https://git-scm.com/downloads) |
| **Azure CLI** | 必須 | 参加者のPCから`az`コマンドでAzureにログインし、リソースや構成を照会するため | [Microsoft公式インストーラー（64ビット）](https://aka.ms/installazurecliwindowsx64)／[OS別の公式手順](https://learn.microsoft.com/ja-jp/cli/azure/install-azure-cli) |
| 研修用Azureアカウント（MFA対応） | 必須 | `az login`で研修用テナントに本人としてサインインするため | 講師からアカウントの案内を受け取り、MFAが使えることを確認 |
| 研修用Azure環境のReader権限 | 必須 | 対象リソースグループの構成を変更せずに参照するため | 講師が対象範囲に付与。サブスクリプションIDとリソースグループ名も講師から入手 |
| Node.js LTS・npm | オプションA | ToDoアプリの依存パッケージを入れ、ローカルで起動・ビルドするため | [Node.js公式ダウンロード](https://nodejs.org/ja/download)。公式インストーラーにはnpmが同梱 |
| GitHubへのPush権限 | オプションB | 作成したコードを研修用GitHubリポジトリに送るため | 送信先リポジトリの書き込み権限を確認 |

## 0-2. GitHub Copilot appとGitをインストール

1. [GitHub公式Copilot appの導入ガイド](https://docs.github.com/en/copilot/get-started/quickstart-copilot-app)からOSに対応したアプリをダウンロードしてインストールします。
2. アプリを起動して **Sign in to GitHub** でサインインし、Copilotが利用できることを確認します。
3. [Git公式ダウンロード](https://git-scm.com/downloads)からインストールするか、`winget`が使える場合は次のコマンドを**参加者がPowerShellで**実行します。

   ```powershell
   winget install --exact --id Git.Git
   git --version
   ```

4. GitHub Copilot appを一度終了し、必要なら再起動してPATHを反映させます。

## 0-3. Azure CLIをインストール

Windowsでは以下のいずれかを使用します。

- [Microsoft LearnのWindows向けAzure CLIインストール手順](https://learn.microsoft.com/ja-jp/cli/azure/install-azure-cli-windows)に従う。
- `winget`が利用可能なら、PowerShellから以下を実行する。

```powershell
winget install --exact --id Microsoft.AzureCLI
```

新しいPowerShellを開き、次でバージョンを確認します。

```powershell
az version
```

**代替:** 管理者権限がないWindows端末では、公式のAzure CLI ZIP配布（環境によってプレビュー）も検討できます。ただしCopilot appが`az`を見つけられるようPATHの設定が必要です。

**配布版の補助スクリプト:** `handson\scripts\setup-windows.ps1`は、既定ではGitとAzure CLIのインストール有無だけを確認します。`-InstallMissing`を指定すると、不足分のインストールコマンドを表示し、参加者の確認後に`winget`で導入します。実行には端末ポリシーの許可が必要です。ポリシーを回避せず、許可されない場合は上記の手動手順を使ってください。アプリ本体は手動インストールです。

```powershell
.\handson\scripts\setup-windows.ps1
# 不足分をインストールする場合のみ実行
.\handson\scripts\setup-windows.ps1 -InstallMissing
```

スクリプトはAzureへのログイン、サブスクリプション設定、Azureリソースの操作を行いません。インストール後はPowerShellとCopilot appを再起動して、バージョンを確認してください。

## 0-4. Azureへのログイン（参加者が自身で操作）

講師から**テナントID（必要なら）、サブスクリプションID、リソースグループ名**を受け取ってください。講師は対象リソースグループ（RG）に**Reader**を割り当てます。`az login`では、研修用アカウントを選び、求められた場合はMFAを完了してください。

PowerShellで実行：

```powershell
az login --tenant "<tenant-id>"           # テナント指定が不要なら az login
az account set --subscription "<subscription-id>"
az account show --query "{name:name,id:id,tenantId:tenantId}" --output table
az resource list --subscription "<subscription-id>" --resource-group "<resource-group>" --query "[].{name:name,type:type,location:location}" --output table
```

`az account set`は**参加者のローカルCLI既定サブスクリプション変更**であり、Azureリソースの変更ではありません。認証情報は資料やチャットに貼り付けません。上記の最後の一覧取得が成功すれば、Azureへの参照権限はおおむね確認できます（リソースが0件の場合は講師と対象を再確認）。

## 0-5. ローカルセッションの設定

- **Environment: This computer（ローカル）** を選び、モードは **Interactive**、ツール権限は **Assisted** を選択します。UI表記はバージョンによって異なる場合があります。
- Assistedでも、Azure CLIコマンドは実行前に目的・対象・コマンド全文をチャットで確認し、参加者が明示的に承認してから実行します。
- クラウドセッションは使用しません。CloudはPC上の`az`の実行環境や認証情報を共有しないためです。
- **ローカルサンドボックスが有効な場合は、Azure CLIに必要な認証情報やAzure向けHTTPS通信が制限される場合があります。** 許可設定とセキュリティポリシーに従い、講師が検証してください。無条件にサンドボックスを無効化しないでください。

### Copilot Fusionを有効にする

1. チャット入力欄の下にある、現在のモデル名をクリックします。
2. **Copilot Fusion**のスイッチを**オン**にします。
3. 本ハンズオンでは、基本の設定として**Fusion Standard**を選びます。より深い検討が必要な場合は、講師の案内に従って**Fusion High**または**Fusion Max**を選んでください。
4. ダイアログの外をクリックして閉じ、入力欄の下でFusionの選択状態を確認します。

| レベル | 用途の目安 |
|---|---|
| Fusion Standard | 本編の基本設定。日常的な作業向け |
| Fusion High | 複雑な構成の検討など、より深い推論が必要な作業向け |
| Fusion Max | 特に難しいタスクや複雑な推論向け |

モデル設定は現在のセッションに適用され、今後の新しいセッションの既定値にもなります。ただし、すでに開いている別のセッションには反映されないため、演習するセッションごとに確認してください。UI表記はアプリのバージョンによって異なる場合があります。

**Fusionのモデル選択と、実行環境・権限の設定は別です。** Fusionを使う場合も **This computer（ローカル）／Interactive／Assisted** を維持してください。Fusionを選んでもAzure権限が付与されるわけではなく、コマンドは内容を確認してから承認します。

Fusionが表示されない、または選択できない場合は、講師とアプリのバージョン、アカウントの利用プラン、組織の設定を確認してください。利用できない状態を、Fusionで実施できたものとして扱わないでください。

参考：[GitHub公式：Copilot appのモデル選択とFusionの設定](https://docs.github.com/en/enterprise-cloud@latest/copilot/how-tos/github-copilot-app/choose-a-model)

## 0-6. アプリ「内」からCLIをテスト（重要）

以下をGitHub Copilot appのローカルセッションに入力します。

```text
Azure CLIのバージョンと、現在のテナント・サブスクリプションを確認してください。
読み取り専用のコマンドを提示し、承認後に実行してください。設定は変更しないでください。
```

PowerShellで`az version`が成功するだけでは不十分です。**Copilot appのローカルエージェントからもAzure CLIが使え、想定のアカウントで参照できること**が完了条件です。異なるサブスクリプションなら参加者がPowerShellで修正し、アプリから再確認してください。

## 0-7. 調査スキルの確認

Cloneしたリポジトリには、インフラ調査用のスキル（`.github/skills/infra-investigate/SKILL.md`）が含まれています。`GHCPApp_HOL`を対象にしたセッションで自動的に読み込まれるため、手動での配置や追加インストールは不要です。

入力欄に`/`を入れて`infra-investigate`が表示されることを確認してください。表示されない場合は、**開いているセッションがGHCPApp_HOLを対象にしているか**、Clone先に上記のファイルがあるかを確認し、同じリポジトリで新しいセッションを開始して試します。候補の表示や呼び出し方法はアプリのバージョンによって異なります。

候補を使えない場合は、`.github/prompts/infra-investigate.prompt.md` を添付・参照し、普通の文章で調査を依頼できます。

### 事前準備チェック

- [ ] Copilot appにGitHubアカウントでサインインした
- [ ] Gitがインストールされている（`git --version`）
- [ ] Azure CLIがインストールされている（`az version`）
- [ ] PowerShellで`az login`、対象RGのリソース一覧が取得できた
- [ ] ローカルセッション／Interactive／Assistedで開始した
- [ ] 演習するセッションでCopilot Fusionをオンにし、Fusion Standardを選択した
- [ ] **Copilot app内から実行できた**：`az version`、`az account show`
- [ ] 「＋ New」から`holsamplejp/GHCPApp_HOL`をCloneし、起動したセッションで開始した
- [ ] `/infra-investigate`の候補表示、または通常チャットでの代替手順を確認できた

## うまくいかない場合

| 状況 | 確認すること |
|---|---|
| Copilotが`az`を見つけられない | アプリ再起動、PATH、`az version`のPowerShell実行結果 |
| Copilot Fusionが表示されない・選択できない | 講師とアプリのバージョン、利用プラン、組織の設定を確認。別セッションを使う場合は、そのセッションのモデル選択も確認 |
| Azureログインが失敗 | `az login`を参加者が再実行。権限とテナントの確認 |
| Copilot内だけ認証に失敗 | **ローカル実行環境・サンドボックス権限制限**。講師・管理者と調整 |
| Resource Groupが見えない | サブスクリプションID、RG名、Reader付与範囲 |
| 組織ポリシーでコマンド実行不可 | 講師が共有可能な範囲に匿名化したAzure CLIの結果を配布し、その情報だけで図解演習に切り替える。配布データによる演習であり、実環境を確認した結果ではないことを明記する |


---

# ① GitHub Copilot appに慣れよう（10分）

## 1. まずは話しかけてみる（7分）

[ハンズオンの開始方法](#ハンズオンの開始方法)で開いたセッションを使います。まず、以下の依頼を送信してください。

```text
READMEを基に、演習の目的と内容を3行でまとめてください。
```

READMEを読み取った内容になっているか、確認しましょう。

## 2. Azureにつながるか試す（3分）

```text
Azure CLIのバージョンと、現在のテナント・サブスクリプションを確認してください。
読み取り専用のコマンドを提示し、承認後に実行してください。
```

Copilotが提案する`az version`や`az account show`を見て、**読み取り操作であることを確認してから承認**します。アプリ内で正しいAzure CLIとサブスクリプションが見えるか確認します。

> 今日のポイント：**「何を調べるか」を日本語で伝える。** コマンドの組み立てはCopilotに任せ、実行前の確認は自分で行います。


---

# ② Azureを調べて、図にして、レビューしよう（40分）

ここからがメインの演習です。最初にサブスクリプションIDとリソースグループ名を手元に用意してください。

## ②-1 どこにつながっている？（5分）

```text
現在のサブスクリプションIDが <subscription-id> と一致するか確認してください。
読み取り専用のコマンドを提示し、承認後に実行してください。不一致の場合は報告のみで、設定は変更しないでください。
```

対象が違ったらここで止めて、参加者がPowerShellからログイン先を直します。

## ②-2 何があるか見てみよう（10分）

```text
スキルを使わず、対象のリソース一覧と、VM・ネットワークの関連付けをまとめてください。

サブスクリプションID: <subscription-id>
リソースグループ: <resource-group>

読み取り専用のコマンドを提示し、承認後に実行してください。
```

**見るポイント：** VM、VNet、Subnet、NIC、NSG、Bastion、NAT Gateway、Public IP。Copilotが、まずリソース一覧を調べ、つながりを追加確認しているかを見てください。

### `/` 指示で、もう少し詳しく調べてみよう

インフラ調査を、一つの短い指示から呼び出してみます。

1. 入力欄で`/`を入力し、`infra-investigate`が表示されたら選びます。
2. 以下のように対象だけ付け足して送信します。

```text
/infra-investigate
Azureの構成を調べ、確認済みと未確認の情報を分けてください。
サブスクリプションID: <subscription-id>
リソースグループ: <resource-group>
読み取り専用のコマンドを提示し、承認後に実行してください。
```

3. 調査結果に「確認できたこと」「まだ分からないこと」が分かれているか見てみましょう。

> 表示されないときは、研修フォルダーを開いた新しいセッションで確認してください。難しい場合は `.github/prompts/infra-investigate.prompt.md` を参照して、チャットで同じ内容を頼めます。

## ②-3 ネットワークの図を作ってみよう（15分）

```text
VM、VNet、Subnet、NSG、Bastion、NAT Gateway、Public IPの確認済みの関係をMermaid図にしてください。
ファイル名: azure-architecture.md
```

図ができたら、以下のように会話を続けてみましょう。

```text
図を主要なリソースと関係に絞り、初心者向けの説明を添えてください。
更新した handson\outputs\azure-architecture.md をMarkdownプレビューで表示してください。
```

保存先：`handson/outputs/azure-architecture.md`

### Mermaid構成図（サンプル）

```mermaid
flowchart TB
    subgraph RG["Resource Group: rg-demo-copilot"]
        subgraph VNET["Virtual Network: vnet-demo (10.20.0.0/16)"]
            APP["Subnet: snet-app (10.20.1.0/24)"]
            BASSUB["Subnet: AzureBastionSubnet (10.20.255.0/26)"]
        end
        VM["Virtual Machine: vm-app01"]
        NIC["Network Interface: nic-app01"]
        NSG["NSG: nsg-app"]
        NAT["NAT Gateway: nat-demo"]
        PIPNAT["Public IP: pip-nat"]
        BASTION["Azure Bastion: bas-demo"]
        PIPBASTION["Public IP: pip-bastion"]
    end
    VM ---|"接続"| NIC
    NIC ---|"所属"| APP
    NSG -.->|"関連付け"| APP
    NAT -.->|"関連付け"| APP
    NAT ---|"使用"| PIPNAT
    BASTION ---|"配置"| BASSUB
    BASTION ---|"使用"| PIPBASTION
```

**この図は架空の構成例です。** 実際の演習では、自分の環境で確認したリソースと関連付けに置き換えてください。

## ②-4 セキュリティ・運用で気になる点は？（10分）

```text
NSG、インターネット公開、Bastion、監視、バックアップをレビューしてください。
確認済み・未確認を表で分け、優先確認項目を3つ挙げてください。
追加調査では、読み取り専用のコマンドを提示し、承認後に実行してください。
```

気になる箇所が出たら追加で聞いてみます。

```text
対象NSGで許可されている受信・送信通信を一覧にしてください。
読み取り専用のコマンドを提示し、承認後に実行してください。
```

保存先：`handson/outputs/operations-review.md`（保存してほしい場合は、チャットで依頼してください）。

### 運用・セキュリティレビュー（サンプル）

| 観点 | 確認できたこと（サンプル） | 気になる点 | 次に調べたいこと |
|---|---|---|---|
| Public IP | VMのNICに直接Public IPはない | 別の公開経路があるかも | 公開エンドポイントの有無 |
| NSG | `nsg-app`が`snet-app`に関連付け | 許可が広すぎないか | 受信・送信ルール |
| NAT Gateway | `nat-demo`が`snet-app`に関連付け | 外向きの接続先の制御 | 経路や出口制御 |
| Azure Bastion | `bas-demo`が管理用Subnetに配置 | 利用者のアクセス管理 | 権限やログ設定 |
| 監視・バックアップ | 現時点では未確認 | 検知・復旧手段の確認が必要 | Azure Monitorとバックアップ設定 |

**この表は架空のレビュー例です。未確認＝問題ありではありません。** 実際の演習では、取得できた情報と追加確認が必要な事項を区別してください。

## 進めるときの約束

- Copilotが提案するコマンドは、内容と対象を確認してから承認する。
- 研修用環境は読むだけ。作成・変更・削除はしない。
- CLIで分かった事実と、AIの推測を区別する。
- 関連付けを確認できない場合、図に想像で線を引かない。


---

# ③ 気になったことをもう1つ聞いてみよう（5分）

以下から好きなものを1つ選びましょう。

**A：VMの状態を見てみる**

```text
対象のVMの名前と電源状態を一覧にしてください。
サブスクリプションID: <subscription-id>
リソースグループ: <resource-group>
読み取り専用のコマンドを提示し、承認後に実行してください。
```

**B：NSGのルールを見てみる**

```text
NSGの許可・拒否ルールを一覧にし、要確認のルールには理由を添えてください。
サブスクリプションID: <subscription-id>
リソースグループ: <resource-group>
NSG名: <nsg-name>
読み取り専用のコマンドを提示し、承認後に実行してください。
```

**C：リソースグループの料金を見てみる**

```text
対象のリソースグループについて、今月分の実績コストの合計を、集計期間と通貨が分かる形で表示してください。
サブスクリプションID: <subscription-id>
リソースグループ: <resource-group>
指定したリソースグループに限定した読み取り専用の照会コマンドを提示し、承認後に実行してください。
権限不足などで取得できない場合は未確認とし、0円や推定額で置き換えないでください。
```

料金の参照可否は契約や権限によって異なります。参照できない場合は設定や権限を変更せず、AかBを選んでください。

**ひとこと：** コマンドはCopilotが考えます。**実行前の確認・承認**と、結果が実際のAzureから取得できたかどうかをチェックしてください。


---

# ④ 振り返り（5分）

今日やったことを振り返ります。

- いつもの言葉でAzure環境を調べる
- `/infra-investigate`のような短い指示を使う
- 調べた結果からMermaid構成図を作る
- セキュリティや運用の気になるポイントを洗い出す

**今日の成果物**：`handson/outputs/azure-architecture.md`と`handson/outputs/operations-review.md`。

最後に、Copilotへこんなふうに聞いてみてもOKです。

```text
確認済みと未確認の事項を3点ずつまとめてください。
```

調査結果をそのまま信じるのではなく、実行したコマンドと結果を見ながら使うことがポイントです。


---

# オプションA：ToDoアプリを作ってみよう（20～25分）

GitHub Copilot appにお願いして、簡単なToDoアプリを作ります。動作確認にはNode.js LTSとnpmを使います。

```text
ReactとTypeScriptで、追加・完了・削除ができるToDoアプリを作成してください。
実装前に、画面とファイルの構成案を提示してください。
```

必要なファイルの作成内容を確認し、依存パッケージのインストールや実行も承認します。

```powershell
npm install
npm run dev
npm run build
```

ブラウザで動けば完了です。追加で公開したい人は、このREADME内の「オプションB：GitHubにPushしてみよう」へ進んでください。


---

# オプションB：GitHubにPushしてみよう（約10分）

オプションAなどで作成したコードを、研修用のGitHubリポジトリへ登録します。先にGitHubのWeb画面で空のリポジトリを作ってください。

```text
研修用GitHubリポジトリへのPush手順を提示してください。
変更内容と送信先URL・ブランチを確認し、秘密情報や不要なファイルがないか確認してください。
Pushは承認を得てから実行してください。
```

送信先のURL・ブランチ・変更ファイルを確認します。`.env`、トークン、`node_modules`、`dist`などが入っていないかにも注意してください。

新規フォルダーでGit管理を始めるときのコマンド例：

```bash
git init
git add .
git status
git commit -m "Add ToDo app"
git branch -M main
git remote add origin <repository-https-url>
git push -u origin main
```

すでにGitリポジトリの場合は`git init`や`git remote add`をそのまま実行せず、現在の設定を確認してください。

---

## 参考：リポジトリ内のファイル

```text
GHCPApp_HOL\
├─ README.md
├─ AGENTS.md
├─ .gitignore
├─ .github\
│  ├─ prompts\
│  │  └─ infra-investigate.prompt.md
│  └─ skills\
│     └─ infra-investigate\
│        └─ SKILL.md
└─ handson\
   ├─ scripts\
   │  └─ setup-windows.ps1
   └─ outputs\
      └─ .gitkeep
```

`AGENTS.md`はAI向けの操作ルールです。権限を強制する仕組みではないため、AzureのReader権限と実行前承認も併用します。`handson\outputs\`は演習中の成果物の保存先で、完成品は含みません。調査結果はGitの追跡対象から除外しています。
