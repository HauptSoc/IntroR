# 04-hypercis-loesung.R
# Beispiellösung zur Aufgabe "Männliche Männer, weibliche Frauen"
#
# Die Lösung lädt die Daten selbst und nutzt das Bereinigungsskript aus
# scripts/01-datenbereinigung.R, damit sie unabhängig vom Quarto-Dokument läuft.
#
# Drei Zeichen, die in der Lösung vorkommen und leicht verwechselt werden:
#
# - = (ein Gleichheitszeichen) weist einer Funktion ein Argument zu.
#   Beispiel: family = binomial legt fest, welche Verteilung glm() nutzt.
#   Ein Objekt speichert man dagegen mit <- (z. B. modell <- glm(...)).
#
# - == (zwei Gleichheitszeichen) prüft, ob zwei Werte gleich sind. Das Ergebnis
#   ist TRUE oder FALSE. Beispiel: gender_m == 4 fragt, ob der Wert 4 ist.
#
# - ~ (Tilde) ist keine Rechenoperation und kein Vergleich. Sie trennt zwei
#   Seiten, deren Bedeutung von der Funktion abhängt, in der sie steht:
#   - In case_when() steht links eine Bedingung und rechts das Ergebnis, das
#     bei zutreffender Bedingung ausgegeben wird.
#     Beispiel: eigen == 4 & gegen == 0 ~ 1 lautet: "Wenn beides zutrifft,
#     ist das Ergebnis 1."
#   - In glm() steht links die Zielvariable und rechts die Einflussgrößen.
#     Beispiel: hypercis == "Ja" ~ age + incc lautet sinngemäß: "Ob hypercis
#     Ja ist, wird durch Alter und Einkommen erklärt." Die Formel beschreibt
#     das Modell. Gerechnet wird erst, wenn glm() die Formel auswertet.

library(tidyverse)
library(haven)
library(here)

genderdata_raw <- read_rds(here("data", "genderdata.rds"))
# local = TRUE: Das Skript wird in derselben Umgebung ausgeführt, in der die
# Daten gerade liegen. So entsteht das bereinigte Objekt genderdata.
source(here("scripts", "01-datenbereinigung.R"), local = TRUE)


# =============================================================================
# Aufgabe 1: Variable "hypercis" erstellen
# =============================================================================
#
# Die beiden Skalen messen nicht immer dasselbe:
# - gender_m fragt: "Wie männlich fühlen Sie sich?"
# - gender_f fragt: "Wie weiblich fühlen Sie sich?"
# Welche Skala die EIGENE Geschlechtsidentität misst, hängt von "sex" ab:
#   - Männer (sex == "MANN"): eigene Skala = gender_m, Gegengeschlecht = gender_f
#   - Frauen (sex == "FRAU"): eigene Skala = gender_f, Gegengeschlecht = gender_m
#
# Dafür bilden wir zwei Hilfsvariablen. Die Namen sind auf Deutsch, damit sie
# im Unterricht leicht zu lesen sind.
#
# case_when() ohne .default-Zweig: Alle Personen, die keine der genannten
# Bedingungen erfüllen, erhalten NA. Das betrifft die Personen mit sex == "DIVERS".
# Begründung: Bei ihnen ist nicht festgelegt, welche Skala ihre eigene ist. Das
# hängt von der Selbstdefinition ab, die in den Daten nicht vorliegt. Eine
# Zuordnung würde also eine Annahme erzwingen, die wir nicht begründen können.

# gender_m und gender_f sind keine Faktoren, sondern Zahlen mit Stata-Labels
# (die Beschriftungen, z. B. "SEHR MAENNLICH" für 4). Beide Spalten haben
# eigene Beschriftungen, und zwar auch für dieselben Zahlen: Die 0 heißt bei
# gender_m "GAR NICHT MAENNLICH", bei gender_f "GAR NICHT WEIBLICH".
# case_when() versucht, die Beschriftungen der Ergebnisse zusammenzuführen,
# und warnt, weil sie sich widersprechen. as.numeric() entfernt die Labels und
# lässt nur die Zahlen übrig. Die Werte selbst bleiben unverändert.
genderdata <- genderdata |>
  mutate(
    eigen = case_when(
      sex == "MANN" ~ as.numeric(gender_m),
      sex == "FRAU" ~ as.numeric(gender_f)
    ),
    gegen = case_when(
      sex == "MANN" ~ as.numeric(gender_f),
      sex == "FRAU" ~ as.numeric(gender_m)
    )
  )

# Die eigentliche Variable "hypercis":
# Schwelle: Eine Person gilt als "hypercis", wenn sie sich auf der eigenen Skala
# mit 4 ("sehr" ausgeprägt) und auf der Gegengeschlecht-Skala mit 0 ("gar nicht")
# einschätzt.
#
# case_when() prüft die Bedingungen von oben nach unten:
# - Fehlt eine der beiden Angaben (oder ist die Person "DIVERS"), bleibt NA.
#   Wir wissen dann nicht, ob die Person die Bedingung erfüllt. Eine 0 wäre falsch.
# - Trifft die Bedingung zu, ist das Ergebnis 1.
# - .default = 0 vergibt für alle übrigen Personen eine 0.

genderdata <- genderdata |>
  mutate(
    hypercis = case_when(
      is.na(eigen) | is.na(gegen) ~ NA,
      eigen == 4 & gegen == 0     ~ 1,
      .default = 0
    )
  )


# =============================================================================
# Aufgabe 2: "hypercis" als Faktor mit Labels
# =============================================================================
#
# factor() macht aus den Zahlen 0 und 1 einen Faktor. levels = legt die
# Reihenfolge der Ausprägungen fest, labels = vergibt die Beschriftungen in
# derselben Reihenfolge: 0 wird "Nein", 1 wird "Ja".

genderdata <- genderdata |>
  mutate(hypercis = factor(hypercis, levels = c(0, 1), labels = c("Nein", "Ja")))


# =============================================================================
# Aufgabe 3: Verteilung nach Geschlecht
# =============================================================================
#
# count() zählt die Kombinationen aus sex und hypercis. Die Tabelle zeigt
# absolute Häufigkeiten.
#
# Der filter(!is.na(hypercis)) entfernt die Personen mit NA. Dazu gehören alle
# Personen mit sex == "DIVERS", weil für sie keine eigene Skala festgelegt ist
# (siehe Aufgabe 1). Wie viele Personen das sind, zählt der zweite Befehl.

genderdata |>
  filter(!is.na(hypercis)) |>
  count(sex, hypercis)

genderdata |>
  filter(sex == "DIVERS") |>
  nrow()

# Grafik: Anteil der hypercis-Personen je Geschlecht.
# geom_bar(position = "fill") bringt jede Balkengruppe auf die Höhe 100 %,
# damit die Anteile vergleichbar sind, auch wenn die Gruppen unterschiedlich
# groß sind.
genderdata |>
  filter(!is.na(hypercis), !is.na(sex)) |>
  ggplot(aes(x = sex, fill = hypercis)) +
  geom_bar(position = "fill") +
  labs(x = "Geschlecht", y = "Anteil", fill = "hypercis")


# =============================================================================
# Aufgabe 4: Diskriminierung nach hypercis-Status
# =============================================================================
#
# id07 misst, wie oft sich die Person aufgrund des eigenen Geschlechts
# diskriminiert fühlt (SEHR OFT bis NIE).
# count(hypercis, id07) zählt die Kombinationen.
# group_by(hypercis) und mutate(anteil = n / sum(n)) rechnen die Anzahl
# innerhalb jeder hypercis-Gruppe in einen Anteil um. So sind die beiden
# Gruppen vergleichbar, auch wenn sie unterschiedlich groß sind.

genderdata |>
  filter(!is.na(hypercis), !is.na(id07)) |>
  count(hypercis, id07) |>
  group_by(hypercis) |>
  mutate(anteil = n / sum(n)) |>
  ungroup()


# =============================================================================
# Aufgabe 5 (Zusatz): Getrennte Modelle nach Geschlecht
# =============================================================================
#
# Statt eines Modells mit Interaktionen schätzen wir je Geschlecht ein eigenes
# Modell. Dann hat jedes Geschlecht eigene Koeffizienten für Alter und Einkommen.
#
# Pro Geschlecht gibt es zwei Modelltypen:
# - Lineare Modelle: Alter und Einkommen gehen als gerade Linie in das Modell
#   ein. Ein Anstieg um eine Einheit verändert die Wahrscheinlichkeit immer
#   gleich stark (auf der Logit-Skala).
# - Spline-Modelle: ns() aus dem Paket splines baut eine flexible Kurve. Der
#   Verlauf darf sich über den Wertebereich ändern, ohne dass wir ihn vorgeben.
#   df = 3 legt fest, wie viele Freiheitsgrade eine Variable bekommt. Das lässt
#   einige Krümmungen zu, ohne den Verlauf übermäßig wellig zu machen.
#
# family = binomial, weil hypercis eine Ja/Nein-Variable ist. Das Modell schätzt
# die Wahrscheinlichkeit P(Y), dass hypercis "Ja" ist.

library(splines)

# Modelldaten: Nur Personen mit hypercis-Wert. Personen mit "DIVERS" und
# fehlendem Wert fallen dabei heraus (siehe Aufgabe 1). droplevels() entfernt
# die nicht mehr benötigte Stufe "DIVERS".
modelldaten <- genderdata |>
  filter(!is.na(hypercis)) |>
  droplevels()

# Hier teilen wir die Daten nach Geschlecht auf.
mann <- modelldaten |> filter(sex == "MANN")
frau <- modelldaten |> filter(sex == "FRAU")

# Männer: lineares Modell und Spline-Modell
mann_linear <- glm(
  hypercis == "Ja" ~ age + incc,
  data = mann,
  family = binomial
)

mann_spline <- glm(
  hypercis == "Ja" ~ ns(age, df = 3) + ns(incc, df = 3),
  data = mann,
  family = binomial
)

# Frauen: lineares Modell und Spline-Modell
frau_linear <- glm(
  hypercis == "Ja" ~ age + incc,
  data = frau,
  family = binomial
)

frau_spline <- glm(
  hypercis == "Ja" ~ ns(age, df = 3) + ns(incc, df = 3),
  data = frau,
  family = binomial
)

summary(mann_linear)
summary(mann_spline)
summary(frau_linear)
summary(frau_spline)


# -----------------------------------------------------------------------------
# Vorhersagen für die Grafik
# -----------------------------------------------------------------------------
#
# Um den Einfluss einer Variable zu zeigen, lassen wir sie über ihren Bereich
# laufen. Die andere Variable hält den Median, also eine typische Person.
#
# Die Hilfsfunktion raster_alter() erzeugt 100 Werte für das Alter. Der
# Einkommenswert bleibt auf dem Median.
# raster_incc() macht dasselbe für das Einkommen mit dem Alter auf dem Median.
# seq(a, b, length.out = 100) erzeugt 100 gleichmäßig verteilte Werte von a bis b.

raster_alter <- function(daten) {
  tibble(
    age = seq(min(daten$age, na.rm = TRUE), max(daten$age, na.rm = TRUE), length.out = 100),
    incc = median(daten$incc, na.rm = TRUE)
  )
}

raster_incc <- function(daten) {
  tibble(
    age = median(daten$age, na.rm = TRUE),
    incc = seq(min(daten$incc, na.rm = TRUE), max(daten$incc, na.rm = TRUE), length.out = 100)
  )
}

# Die Funktion vorhersage() berechnet für ein Modell die Wahrscheinlichkeit P(Y).
# - predict(..., type = "response") gibt Wahrscheinlichkeiten zurück (0 bis 1).
#   Ohne diese Angabe erhält man Werte auf der Logit-Skala.
# - geschlecht und modelltyp speichern, zu welchem Modell die Werte gehören.
#   So lassen sich alle Vorhersagen in einer Tabelle zusammenfassen.
#
# Konfidenzintervalle (95 %):
# - Die Vorhersage wird zuerst auf der Logit-Skala berechnet (type = "link").
#   Dort sind die Intervalle symmetrisch und gelten für jede Stelle gleich.
#   se.fit = TRUE liefert zusätzlich den Standardfehler je Vorhersage.
# - Das Intervall ist fit +/- 1,96 * Standardfehler. Der Wert 1,96 ist das
#   95-%-Quantil der Normalverteilung.
# - plogis() wandelt die Werte zurück in Wahrscheinlichkeiten (0 bis 1). Dabei
#   bleiben die Intervalle innerhalb von 0 und 1.
vorhersage <- function(modell, daten, geschlecht, modelltyp, variable) {
  raster <- if (variable == "age") raster_alter(daten) else raster_incc(daten)
  vor <- predict(modell, newdata = raster, type = "link", se.fit = TRUE)
  tibble(
    geschlecht = geschlecht,
    modelltyp = modelltyp,
    x = raster[[variable]],
    p = plogis(vor$fit),
    untere = plogis(vor$fit - 1.96 * vor$se.fit),
    obere = plogis(vor$fit + 1.96 * vor$se.fit)
  )
}

# bind_rows() fügt die vier Vorhersage-Tabellen zu einer zusammen.
vorhersagen_alter <- bind_rows(
  vorhersage(mann_linear, mann, "Männer", "linear", "age"),
  vorhersage(mann_spline, mann, "Männer", "Spline", "age"),
  vorhersage(frau_linear, frau, "Frauen", "linear", "age"),
  vorhersage(frau_spline, frau, "Frauen", "Spline", "age")
)

vorhersagen_incc <- bind_rows(
  vorhersage(mann_linear, mann, "Männer", "linear", "incc"),
  vorhersage(mann_spline, mann, "Männer", "Spline", "incc"),
  vorhersage(frau_linear, frau, "Frauen", "linear", "incc"),
  vorhersage(frau_spline, frau, "Frauen", "Spline", "incc")
)


# -----------------------------------------------------------------------------
# Grafiken
# -----------------------------------------------------------------------------
#
# facet_wrap(~geschlecht) erstellt je Geschlecht ein eigenes Teilbild.
# color = modelltyp unterscheidet lineare Modelle und Splines.
# Beide Modelle sind in jedem Teilbild zu sehen, damit man sie vergleichen kann.
# geom_ribbon() zeichnet das 95-%-Konfidenzintervall als hinterlegte Fläche.
# Die Linie zeigt die vorhergesagte Wahrscheinlichkeit.

# Grafik 1: Wahrscheinlichkeit für "Ja" nach Alter
ggplot(vorhersagen_alter, aes(x = x, color = modelltyp, fill = modelltyp)) +
  geom_ribbon(aes(ymin = untere, ymax = obere), alpha = 0.2, color = NA) +
  geom_line(aes(y = p)) +
  facet_wrap(~geschlecht) +
  labs(x = "Alter", y = "P(hypercis = Ja)", color = "Modelltyp")

# Grafik 2: Wahrscheinlichkeit für "Ja" nach Einkommensklasse
ggplot(vorhersagen_incc, aes(x = x, color = modelltyp, fill = modelltyp)) +
  geom_ribbon(aes(ymin = untere, ymax = obere), alpha = 0.2, color = NA) +
  geom_line(aes(y = p)) +
  facet_wrap(~geschlecht) +
  labs(x = "Einkommensklasse (incc)", y = "P(hypercis = Ja)", color = "Modelltyp")
