# 01-datenbereinigung.R
# Bereinigung des Datensatzes genderdata_raw (ALLBUS 2025)
#
# Dieses Skript wird im Quarto-Dokument mit
#   source(here("scripts", "01-datenbereinigung.R"))
# eingebunden. Es verändert das Objekt genderdata_raw, das bereits geladen sein
# muss.

library(tidyverse)
library(haven)


# =============================================================================
# SCHRITT 1: Fehlende Werte definieren
# =============================================================================
#
# Die Daten stammen aus Stata. Dort werden fehlende Angaben als negative
# Zahlen gespeichert, z. B. -9 (keine Angabe), -42 (Datenfehler),
# -99 (abgebrochen), -32 (nicht generierbar) oder -50 (kein Einkommen).
# R weiß das nicht und würde -9 als echte Zahl behandeln.
#
# Die Value-Labels aller Spalten zeigen: Alle negativen Codes bedeuten
# "fehlende Angabe". Deshalb dürfen wir alle negativen Werte auf NA setzen.
#
# Der Code besteht aus drei Teilen:
#
#   genderdata <- genderdata_raw |>
#     mutate(across(where(is.numeric), ~ if_else(.x < 0, NA, .x)))
#
# (a) genderdata <- ...
#     Das Ergebnis wird unter dem Namen genderdata gespeichert.
#
# (b) genderdata_raw |> mutate(...)
#     Die Pipe |> gibt den Datensatz links an mutate() weiter.
#     mutate() ändert die Spalten, die wir in ... angeben.
#
# (c) across(where(is.numeric), ...)
#     across() wendet dieselbe Funktion auf mehrere Spalten an.
#     - where(is.numeric) wählt alle Spalten aus, deren Werte Zahlen sind.
#       Die Funktion is.numeric() prüft für jede Spalte, ob sie numerisch
#       ist (TRUE/FALSE). where() übernimmt diese Auswahl.
#     - Die Funktion, die auf jede dieser Spalten angewendet wird, folgt
#       nach dem Komma.
#
# (d) ~ if_else(.x < 0, NA, .x)
#     Die Tilde ~ startet eine kurze, anonyme Funktion. Sie wird für jede
#     ausgewählte Spalte einmal ausgeführt.
#     - .x steht für die aktuelle Spalte, z. B. die Spalte "sex".
#     - .x < 0 ist eine Bedingung: Ist der Wert kleiner als 0? Ergebnis
#       ist TRUE oder FALSE für jeden einzelnen Wert der Spalte.
#     - if_else(Bedingung, Wert_wenn_wahr, Wert_wenn_falsch) prüft jede
#       Zeile. Bei TRUE steht NA ("fehlt") in der Zeile, bei FALSE bleibt
#       der ursprüngliche Wert .x erhalten.
#     - NA ist R's Zeichen für einen fehlenden Wert ("Not Available").

genderdata <- genderdata_raw |>
  mutate(across(where(is.numeric), ~ if_else(.x < 0, NA, .x)))


# =============================================================================
# SCHRITT 2: Ausgewählte Variablen als Faktoren definieren
# =============================================================================
#
# Ein Faktor (factor) ist eine Variable mit festen Kategorien (Stufen). Für
# Tabellen und Grafiken ist er praktisch, weil R die Kategorien mit ihrem
# Namen anzeigt, z. B. "MANN" statt der Zahl 1.
#
# Der Code besteht wieder aus drei Teilen:
#
#   genderdata <- genderdata |>
#     mutate(across(
#       c(eastwest, sex, mstat, id07),
#       \(x) droplevels(as_factor(x))
#     ))
#
# (a) c(eastwest, sex, mstat, id07)
#     c() fasst die Namen der vier Spalten zu einer Liste zusammen. Diese
#     Liste sagt across(), auf welche Spalten die Funktion angewendet wird.
#     Die Namen stehen ohne Anführungszeichen, weil R sie als Spaltennamen
#     im Datensatz erkennt.
#
# (b) \(x) ...
#     Das ist eine kurze Schreibweise für eine Funktion. \(x) bedeutet:
#     "Nimm ein Objekt x entgegen und tu damit Folgendes." Im Gegensatz zu
#     Schritt 1 nutzen wir hier \(x) statt ~ .x, weil die Funktion mit einem
#     benannten Argument x klarer ist. Beide Schreibweisen funktionieren.
#     x steht dabei für jede der vier Spalten, die über c() ausgewählt wurden.
#
# (c) droplevels(as_factor(x))
#     Diese Funktion wird von innen nach außen ausgeführt:
#     - as_factor(x) (aus dem Paket haven) wandelt die Spalte in einen
#       Faktor um. Dabei übernimmt die Funktion die Beschriftungen aus
#       Stata: Aus der Zahl 1 bei "sex" wird der Text "MANN".
#     - droplevels() entfernt danach alle Stufen, die gar nicht mehr in den
#       Daten vorkommen. Das betrifft die Missing-Codes wie "KEINE ANGABE",
#       die wir in Schritt 1 bereits durch NA ersetzt haben. Ohne droplevels()
#       würden diese leeren Stufen in Tabellen und Grafiken weiter auftauchen.

genderdata <- genderdata |>
  mutate(across(
    c(eastwest, sex, mstat, id07),
    \(x) droplevels(as_factor(x))
  ))


# =============================================================================
# OPTIONAL (auskommentiert): Stata-Labels von gender_m und gender_f entfernen
# =============================================================================
#
# gender_m und gender_f sind Zahlen mit Stata-Labels. Die Labels sind für
# Tabellen hilfreich, können aber Probleme machen, wenn man beide Spalten
# gemeinsam verarbeitet (siehe Lösung zu "Männliche Männer, weibliche Frauen").
# zap_labels() aus dem Paket haven entfernt die Labels und lässt nur die
# Zahlen übrig. Die Werte selbst bleiben unverändert.
#
# Der Code besteht aus drei Teilen:
#
#   genderdata_raw <- genderdata_raw |>
#     mutate(across(c(gender_m, gender_f), zap_labels))
#
# (a) c(gender_m, gender_f) wählt die beiden Spalten aus.
# (b) across(..., zap_labels) wendet zap_labels() auf jede dieser Spalten an.
#     Die Funktion wird ohne Klammern übergeben, weil across() sie selbst für
#     jede Spalte aufruft.
#
# Zum Ausprobieren: Entfernen Sie die Raute (#) vor den Zeilen.
#
# genderdata_raw <- genderdata_raw |>
#   mutate(across(c(gender_m, gender_f), zap_labels))
