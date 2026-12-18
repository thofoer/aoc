# Rückwärtsrechnung mit `sample.txt`

Diese Erklärung verfolgt die Intervallberechnung von `11b.rb` anhand der zwölf Anweisungen aus [`sample.txt`](./sample.txt). Die Reihenfolge ist rückwärts: Gesucht sind die Startwerte, die nach Ausführung des gesamten Programms den Endwert `2026` ergeben.

## Regeln für die Rückwärtsrechnung

Wir schreiben ein Intervall `[a, b]` für alle ganzen Zahlen von `a` bis `b`, jeweils einschließlich. Mehrere Intervalle beschreiben die Vereinigung ihrer Zahlenmengen.

Sei `x` der Wert vor und `y` der Wert nach einer Anweisung.

### Rechenoperationen umkehren

- Für `acc = acc + k` gilt vorwärts `y = x + k`. Rückwärts ist `x = y - k`. Ein Zielintervall `[a, b]` wird zu `[a - k, b - k]`.
- Für `acc = c - acc` gilt vorwärts `y = c - x`. Rückwärts ist `x = c - y`. Ein Zielintervall `[a, b]` wird zu `[c - b, c - a]`; die Grenzen vertauschen sich durch die Spiegelung.

### Bedingungen auf ganze Zahlen anwenden

Bei einer bedingten Anweisung gibt es zwei Fälle:

1. **Ausgeführt:** Die Rechenoperation rückwärts umkehren und anschließend auf Werte einschränken, bei denen die Bedingung wahr ist.
2. **Übersprungen:** Der Wert blieb unverändert. Das Zielintervall selbst nehmen und auf Werte einschränken, bei denen die Bedingung falsch ist.

Da `acc` ganzzahlig ist:

| Bedingung | Bedingung wahr | Bedingung falsch |
|---|---|---|
| `acc < Y` | `acc <= Y - 1` | `acc >= Y` |
| `acc > Y` | `acc >= Y + 1` | `acc <= Y` |

Die beiden Fälle werden vereinigt. Überschneidende und direkt benachbarte Intervalle werden zusammengeführt, weil sie zusammen dieselbe lückenlose Menge ganzer Zahlen beschreiben.

## Start der Rechnung

Das letzte Ergebnis muss `2026` sein. Direkt nach der letzten Anweisung ist die Zielmenge also:

```text
S = [2026, 2026]
```

In jedem Schritt unten ist `S` die Menge möglicher Werte **nach** der gerade rückwärts betrachteten Anweisung. Wir berechnen daraus die Werte **vor** dieser Anweisung.

## Schritt 1 – Zeile 12

```text
acc = acc + -359
```

**Regel:** Unbedingte Addition umkehren: `x = y - k`.

Hier ist `k = -359`, also `x = y + 359`:

```text
S nach der Anweisung: [2026, 2026]
S davor:              [2026 + 359, 2026 + 359] = [2385, 2385]
```

## Schritt 2 – Zeile 11

```text
acc = 4769 - acc if acc < 2385
```

Zielmenge: `S = [2385, 2385]`.

**Regel:** Bedingte Anweisung in „ausgeführt“ und „übersprungen“ aufteilen.

- **Ausgeführt:** `y = 4769 - x`, also `x = 4769 - y = 2384`. Die Bedingung verlangt `x < 2385`; `2384` ist gültig.
- **Übersprungen:** `x = y = 2385`. Der übersprungene Zweig verlangt `x >= 2385`; `2385` ist gültig.

Vereinigung:

```text
S davor: [2384, 2385]
```

## Schritt 3 – Zeile 10

```text
acc = acc + -1 if acc < 2384
```

Zielmenge: `S = [2384, 2385]`.

**Regel:** Für den ausgeführten Zweig die Addition umkehren; danach beide Zweige anhand der Bedingung einschränken.

- **Ausgeführt:** `y = x - 1`, also `x = y + 1`. Das Zielintervall würde zu `[2385, 2386]`. Die Bedingung verlangt aber `x < 2384` beziehungsweise `x <= 2383`. Der Schnitt ist leer.
- **Übersprungen:** `x` bleibt unverändert. Die falsche Bedingung ist `x >= 2384`; damit bleibt `[2384, 2385]`.

```text
S davor: [2384, 2385]
```

## Schritt 4 – Zeile 9

```text
acc = 4765 - acc if acc < 2382
```

Zielmenge: `S = [2384, 2385]`.

**Regel:** Für den ausgeführten Zweig die Spiegelung `x = c - y` anwenden; den übersprungenen Zweig unverändert lassen.

- **Ausgeführt:** `x = 4765 - y`. Das Intervall `[2384, 2385]` wird zu `[4765 - 2385, 4765 - 2384] = [2380, 2381]`. Beide Werte erfüllen `x < 2382`.
- **Übersprungen:** `x` bleibt `[2384, 2385]`. Beide Werte erfüllen die negierte Bedingung `x >= 2382`.

Die Intervalle sind nicht benachbart und bleiben getrennt:

```text
S davor: [2380, 2381] ∪ [2384, 2385]
```

## Schritt 5 – Zeile 8

```text
acc = acc + 1 if acc > 2380
```

Zielmenge: `[2380, 2381] ∪ [2384, 2385]`.

**Regel:** Für `+1` gilt im ausgeführten Zweig `x = y - 1`; dieser Zweig muss zusätzlich `x > 2380` erfüllen. Im übersprungenen Zweig bleibt `x = y` und muss `x <= 2380` erfüllen.

Für `[2380, 2381]`:

- Ausgeführt: `[2379, 2380]`, aber kein Wert ist `> 2380`; leer.
- Übersprungen: Schnitt mit `x <= 2380` ergibt `[2380, 2380]`.

Für `[2384, 2385]`:

- Ausgeführt: `[2383, 2384]`; beide Werte sind `> 2380`.
- Übersprungen: kein Wert ist `<= 2380`; leer.

```text
S davor: [2380, 2380] ∪ [2383, 2384]
```

## Schritt 6 – Zeile 7

```text
acc = 4773 - acc if acc > 2385
```

Zielmenge: `[2380, 2380] ∪ [2383, 2384]`.

**Regel:** Für den ausgeführten Zweig `x = 4773 - y` berechnen und auf `x > 2385` einschränken. Der übersprungene Zweig bleibt unverändert und muss `x <= 2385` erfüllen.

Für `[2380, 2380]`:

- Ausgeführt: `x = 4773 - 2380 = 2393`; gültig, da `2393 > 2385`.
- Übersprungen: `2380 <= 2385`; der Wert bleibt erhalten.

Für `[2383, 2384]`:

- Ausgeführt: `[4773 - 2384, 4773 - 2383] = [2389, 2390]`; beide Werte sind `> 2385`.
- Übersprungen: `[2383, 2384]` bleibt erhalten, weil beide Werte `<= 2385` sind.

```text
S davor: [2380, 2380] ∪ [2383, 2384] ∪ [2389, 2390] ∪ [2393, 2393]
```

## Schritt 7 – Zeile 6

```text
acc = 3937 - acc
```

**Regel:** Unbedingte Spiegelung `x = 3937 - y`. Jedes Intervall `[a, b]` wird zu `[3937 - b, 3937 - a]`.

```text
[2380, 2380] -> [1557, 1557]
[2383, 2384] -> [1553, 1554]
[2389, 2390] -> [1547, 1548]
[2393, 2393] -> [1544, 1544]
```

Sortiert nach der unteren Grenze:

```text
S davor: [1544, 1544] ∪ [1547, 1548] ∪ [1553, 1554] ∪ [1557, 1557]
```

## Schritt 8 – Zeile 5

```text
acc = acc + -8 if acc > 1554
```

Zielmenge: `[1544, 1544] ∪ [1547, 1548] ∪ [1553, 1554] ∪ [1557, 1557]`.

**Regel:** Die ausgeführte Addition ist `x - 8`; rückwärts gilt `x = y + 8`, und der ursprüngliche Wert muss `> 1554` sein. Beim übersprungenen Zweig bleibt `x = y`, mit `x <= 1554`.

| Zielintervall | Ausgeführt: `y + 8`, danach `x > 1554` | Übersprungen: `y`, danach `x <= 1554` |
|---|---|---|
| `[1544, 1544]` | `[1552, 1552]` fällt weg | `[1544, 1544]` |
| `[1547, 1548]` | `[1555, 1556]` | `[1547, 1548]` |
| `[1553, 1554]` | `[1561, 1562]` | `[1553, 1554]` |
| `[1557, 1557]` | `[1565, 1565]` | fällt weg |

`[1553, 1554]` und `[1555, 1556]` sind benachbart und werden vereinigt:

```text
S davor: [1544, 1544] ∪ [1547, 1548] ∪ [1553, 1556]
         ∪ [1561, 1562] ∪ [1565, 1565]
```

## Schritt 9 – Zeile 4

```text
acc = acc + 513
```

**Regel:** Unbedingte Addition umkehren: `x = y - 513`.

```text
[1544, 1544] -> [1031, 1031]
[1547, 1548] -> [1034, 1035]
[1553, 1556] -> [1040, 1043]
[1561, 1562] -> [1048, 1049]
[1565, 1565] -> [1052, 1052]
```

```text
S davor: [1031, 1031] ∪ [1034, 1035] ∪ [1040, 1043]
         ∪ [1048, 1049] ∪ [1052, 1052]
```

## Schritt 10 – Zeile 3

```text
acc = 2109 - acc if acc > 1055
```

Zielmenge:

```text
S = [1031, 1031] ∪ [1034, 1035] ∪ [1040, 1043]
    ∪ [1048, 1049] ∪ [1052, 1052]
```

**Regel:** Der übersprungene Zweig behält jedes Zielintervall bei, sofern es in `x <= 1055` liegt. Für den ausgeführten Zweig gilt `x = 2109 - y`; anschließend muss `x >= 1056` gelten.

Alle bisherigen Zielwerte sind kleiner als `1056`, daher bleiben sie vollständig als übersprungener Zweig erhalten. Die ausgeführten Rückwärtswerte sind:

```text
[1031, 1031] -> [1078, 1078]
[1034, 1035] -> [1074, 1075]
[1040, 1043] -> [1066, 1069]
[1048, 1049] -> [1060, 1061]
[1052, 1052] -> [1057, 1057]
```

Alle diese Werte erfüllen `x > 1055`. Sortiert und vereinigt ergibt sich:

```text
S davor: [1031, 1031] ∪ [1034, 1035] ∪ [1040, 1043]
         ∪ [1048, 1049] ∪ [1052, 1052]
         ∪ [1057, 1057] ∪ [1060, 1061] ∪ [1066, 1069]
         ∪ [1074, 1075] ∪ [1078, 1078]
```

## Schritt 11 – Zeile 2

```text
acc = 1538 - acc
```

**Regel:** Unbedingte Spiegelung `x = 1538 - y`. Für jedes Zielintervall `[a, b]` entsteht `[1538 - b, 1538 - a]`.

Die zehn Intervalle aus dem vorherigen Schritt werden so zurückgerechnet:

```text
[1031, 1031] -> [507, 507]
[1034, 1035] -> [503, 504]
[1040, 1043] -> [495, 498]
[1048, 1049] -> [489, 490]
[1052, 1052] -> [486, 486]
[1057, 1057] -> [481, 481]
[1060, 1061] -> [477, 478]
[1066, 1069] -> [469, 472]
[1074, 1075] -> [463, 464]
[1078, 1078] -> [460, 460]
```

Sortiert:

```text
S davor: [460, 460] ∪ [463, 464] ∪ [469, 472] ∪ [477, 478]
         ∪ [481, 481] ∪ [486, 486] ∪ [489, 490] ∪ [495, 498]
         ∪ [503, 504] ∪ [507, 507]
```

## Schritt 12 – Zeile 1

```text
acc = acc + 48 if acc < 460
```

Das ist die letzte Anweisung im Vorwärtsprogramm und daher die erste im Rückwärtsdurchlauf. Zielmenge:

```text
S = [460, 460] ∪ [463, 464] ∪ [469, 472] ∪ [477, 478]
    ∪ [481, 481] ∪ [486, 486] ∪ [489, 490] ∪ [495, 498]
    ∪ [503, 504] ∪ [507, 507]
```

**Regel:** Im ausgeführten Zweig gilt `y = x + 48`, also `x = y - 48`, und die Bedingung verlangt `x <= 459`. Im übersprungenen Zweig bleibt `x = y` und die Bedingung verlangt `x >= 460`.

### Ausgeführter Zweig

Jedes Zielintervall wird um `48` nach unten verschoben. Alle resultierenden Werte sind kleiner als `460`, also erfüllen sie die Bedingung:

```text
[460, 460] -> [412, 412]
[463, 464] -> [415, 416]
[469, 472] -> [421, 424]
[477, 478] -> [429, 430]
[481, 481] -> [433, 433]
[486, 486] -> [438, 438]
[489, 490] -> [441, 442]
[495, 498] -> [447, 450]
[503, 504] -> [455, 456]
[507, 507] -> [459, 459]
```

### Übersprungener Zweig

Die Werte bleiben unverändert. Alle Zielintervalle erfüllen `x >= 460`, also sind sie gültige Startwerte für diesen Zweig:

```text
[460, 460] ∪ [463, 464] ∪ [469, 472] ∪ [477, 478]
∪ [481, 481] ∪ [486, 486] ∪ [489, 490] ∪ [495, 498]
∪ [503, 504] ∪ [507, 507]
```

Die ausgeführten und übersprungenen Ergebnisse werden vereinigt. `[459, 459]` aus dem ausgeführten Zweig und `[460, 460]` aus dem übersprungenen Zweig sind benachbart und werden zu `[459, 460]` zusammengeführt.

## Endgültige Intervalle und Anzahl

Die möglichen Startwerte sind:

```text
[412, 412] ∪ [415, 416] ∪ [421, 424] ∪ [429, 430]
∪ [433, 433] ∪ [438, 438] ∪ [441, 442] ∪ [447, 450]
∪ [455, 456] ∪ [459, 460] ∪ [463, 464] ∪ [469, 472]
∪ [477, 478] ∪ [481, 481] ∪ [486, 486] ∪ [489, 490]
∪ [495, 498] ∪ [503, 504] ∪ [507, 507]
```

Ein Intervall `[a, b]` enthält `b - a + 1` ganze Zahlen. Die Gesamtzahl ist daher:

```text
1 + 2 + 4 + 2 + 1 + 1 + 2 + 4 + 2 + 2
+ 2 + 4 + 2 + 1 + 1 + 2 + 4 + 2 + 1 = 40
```

Damit gibt es im Beispiel **40 Location-IDs**, die nach Ausführung des Programms den Wert `2026` ergeben. Die Intervalle entsprechen der im Rätsel angegebenen Liste.
