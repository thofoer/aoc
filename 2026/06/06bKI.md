# Erklärung zu `06bKI.rb`

Das Programm liest den ungerichteten Adjazenzgraphen aus `input.txt`. Es bestimmt zuerst den mittleren Knoten des Gitters und anschließend die Koordinaten von Knoten `2026`, nachdem das Gitter anhand der drei bekannten Knoten ausgerichtet wurde.

## Graph einlesen und Mitte finden

`graph` ist ein Hash, der jedem Knoten eine Menge seiner Nachbarn zuordnet. `Set` verhindert doppelte Kanten. Für jede gelesene Verbindung werden beide Richtungen gespeichert, denn die Verbindungen sind ungerichtet.

Danach enthält `nodes` zunächst alle Knoten. Die Schleife entfernt in jedem Durchlauf alle Knoten, die im verbleibenden Teilgraphen weniger als vier Nachbarn haben. Das sind die Randknoten. Durch wiederholtes Entfernen der Ränder bleibt schließlich der mittlere Knoten übrig, den `puts nodes.first` ausgibt.

## BFS: Abstände vom Startknoten

`distances_from(graph, source)` führt eine Breitensuche (BFS) aus. Sie startet mit Abstand `0` beim Startknoten und besucht die Nachbarn schichtweise. Das Ergebnis ist ein Hash mit dem kürzesten Abstand von `source` zu jedem erreichbaren Knoten.

Die Warteschlange wird mit `head` durchlaufen, statt bei jedem Schritt das erste Element zu entfernen. Das vermeidet wiederholtes Verschieben der Warteschlange. `graph.fetch(node, [])` liefert für einen nicht vorhandenen Knoten eine leere Nachbarliste, ohne den Graphen zu verändern.

`distance(graph, a, b)` ist eine Hilfsfunktion: Sie gibt den BFS-Abstand zwischen `a` und `b` zurück oder `nil`, falls `b` nicht erreichbar ist.

## Lokale Koordinaten aus den Ecken

`Integer.sqrt(graph.size)` bestimmt die Seitenlänge des Gitters. Die Prüfung stellt sicher, dass die Anzahl der Knoten tatsächlich ein Quadrat ist.

In einem vollständigen quadratischen Gitter haben die vier Ecken jeweils genau zwei Nachbarn. Das Programm findet diese Ecken anhand ihres Grades und berechnet mit BFS die Abstände von jeder Ecke zu allen Knoten.

Für eine mögliche Wahl der Achsen werden drei Ecken betrachtet:

- `origin`: lokale Ecke `(0, 0)`
- `x_corner`: Ecke am anderen Ende der lokalen x-Achse, `(N-1, 0)`
- `y_corner`: Ecke am anderen Ende der lokalen y-Achse, `(0, N-1)`

Die Abstände zwischen diesen Ecken prüfen, ob diese Auswahl geometrisch passt. Für einen beliebigen Knoten mit lokalem Ort `(x, y)` gelten:

```text
d_origin = x + y
d_x      = (N - 1 - x) + y
d_y      = x + (N - 1 - y)
```

Daraus folgen die Koordinaten:

```text
x = (d_origin - d_x + N - 1) / 2
y = (d_origin - d_y + N - 1) / 2
```

So erhält `local_coordinates` für jeden Knoten eine Position in einem zunächst beliebig orientierten Gitter.

## Gitter ausrichten

Die lokale Orientierung kann gegenüber dem gesuchten Koordinatensystem gedreht oder gespiegelt sein. `transforms` enthält die acht möglichen Drehungen und Spiegelungen eines Quadrats.

Für jede Transformation wird zunächst ein Versatz so gewählt, dass ID `1` bei `(47, 30)` liegt. Danach prüft `matches_anchors`, ob auch ID `2` bei `(29, 59)` und ID `3` bei `(56, 35)` landet. Nur passende Ausrichtungen werden verwendet.

Die Koordinate von ID `2026` wird mit derselben Transformation und demselben Versatz berechnet. `solutions` sammelt die Ergebnisse in einem `Set`, damit identische Ergebnisse aus äquivalenten Orientierungen nur einmal vorkommen. Das Programm bricht mit einer Fehlermeldung ab, falls es nicht genau eine eindeutige Koordinate gibt.

## Ausgabe

Die erste Ausgabe ist die zuvor gefundene Mitte des Gitters. Die zweite Zeile enthält die Koordinaten von ID `2026` im Format `2026: x,y`.
