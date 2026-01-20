# SGP30 TVOC & eCO2 Sensor Reader for MSX0

## 説明

このプログラムは、MSX IoT Basicで書かれたSGP30ガスセンサーの読み取りプログラムです。eCO2（二酸化炭素当量）とTVOC（総揮発性有機化合物）の値をリアルタイムで測定・表示します。

## ハードウェア要件

- MSX0 Stack
- SGP30 I2Cセンサー（M5STACK TVOC/eCO2 Gas Sensor Unit）
- I2C接続（Port A）

## センサー仕様

- **I2Cスレーブアドレス**: 0x58
- **測定パラメータ**:
  - eCO2: 二酸化炭素相当値（ppm）
  - TVOC: 総揮発性有機化合物（ppb）

## 使用方法

1. SGP30センサーをMSX0のI2Cポートに接続します
2. プログラムを実行します：
   ```
   run
   ```

## プログラムの流れ

### 初期化フェーズ（1000-1120行）
- I2Cデバイスの検出
- SGP30初期化コマンド（0x2003）の送信
- 15秒間のベースライン学習期間

### メインループ（140-360行）
- 継続的にセンサーデータを読み取ります
- 0x2008コマンドでIA-QAQ測定を実行
- 9バイトのデータを読み込みます

### データ処理（2000-2340行）
- **2000行**: 有効なデータ処理（9バイト以上）
  - eCO2値とTVOC値を計算
  - ステータス値を取得
  - 結果を表示

- **2300行**: エラー処理（9バイト未満）
  - 読み取りエラーメッセージを表示

## 出力例

```
Found devices:  1
SGP30 detected at address: 58
Initializing SGP30...
Initialization complete.
Waiting 15s for baseline...
Read length:  16
eCO2: 400 ppm
TVOC: 0 ppb
Status: 65535
```

## 変数一覧

- `C`: デバイス検出用カウンタ
- `A$()`: デバイスアドレス配列
- `I`: ループカウンタ
- `N$`: I2Cデバイスパス
- `C$`: I2C通信バッファ
- `S$`: センサーデータバッファ
- `J`, `K`: ループカウンタ
- `E1-E3`: eCO2データバイト（H, L, CRC）
- `T1-T3`: TVOCデータバイト（H, L, CRC）
- `S1-S3`: ステータスバイト（H, L, CRC）
- `EV`: eCO2値（ppm）
- `TV`: TVOC値（ppb）

## 技術仕様

### I2Cコマンド
- **初期化**: 0x20 0x03
- **測定**: 0x20 0x08

### データフォーマット
9バイト構成:
```
Byte 0-2: eCO2 (MSB, LSB, CRC)
Byte 3-5: TVOC (MSB, LSB, CRC)
Byte 6-8: Status (MSB, LSB, CRC)
```

## 参照

- [SGP30データシート](https://m5stack.oss-cn-shenzhen.aliyuncs.com/resource/docs/datasheet/unit/Sensirion_Gas_Sensors_SGP30_Datasheet.pdf)を参考に実装
- MSX IoT Basic仕様に準拠
