local ADDON, ns = ...

-- Reihenfolge der Berufe in der Liste links
ns.order = { "leder", "skin", "kochen", "ersthilfe", "alchemie", "schmied",
             "ingenieur", "schneider", "verzauber", "bergbau", "kraeuter", "angeln" }

-- Kurzbefehle: /lg <wort>
ns.alias = {
  leder = "leder", kuersch = "skin", ["kürschnerei"] = "skin", skin = "skin",
  kochen = "kochen", hilfe = "ersthilfe", ersthilfe = "ersthilfe", erstehilfe = "ersthilfe",
  alchemie = "alchemie", alch = "alchemie", schmied = "schmied", schmiedekunst = "schmied",
  ingenieur = "ingenieur", ing = "ingenieur", schneider = "schneider", schneiderei = "schneider",
  verzauber = "verzauber", verzauberkunst = "verzauber", bergbau = "bergbau",
  kraeuter = "kraeuter", ["kräuter"] = "kraeuter", ["kräuterkunde"] = "kraeuter", angeln = "angeln",
}

-- Berufe mit Rezeptfenster (TradeSkill): Rezepte werden live gelesen.
-- Berufe mit gather = true: reine Skill-Guides (lesen nur deinen Skill).
-- phases = { von, bis, Material, Fundort }; hints = { von, bis, Text }
-- Quelle: Forever-Beta-Guides (Stand Nov 2026), Richtwerte! Abschnitte ab 225 meist ungetestet.
ns.defs = {
  leder = {
    label = "Lederverarbeitung",
    names = { ["Leatherworking"] = true, ["Lederverarbeitung"] = true },
    phases = {
      { 1,   115, "Leichtes Leder",       "Tiere Lvl 1-20, z.B. Durotar, Brachland (auch Leichte Häute)" },
      { 115, 155, "Mittleres Leder", "Tiere Lvl 20-30, z.B. Brachland, Steinkrallengebirge" },
      { 155, 195, "Schweres Leder",       "Tiere Lvl 30-40, z.B. Schlingendorntal, Arathihochland" },
      { 195, 240, "Dickes Leder",         "Tiere Lvl 40-50, z.B. Tanaris, Feralas: Dicke Rüstungssätze 200-210, Nachtschatten-Hose 210-225, Gegerbtes Unverwüstliches Leder 225-230 (6 Rohe Häute, Salz), dann wieder Nachtschatten-Hose bis 240" },
      { 240, 301, "Unverwüstliches Leder & Skorpidschuppen", "Boshafte Lederstulpen 240-255 und 260-270 (Muster: Werg Thickblade, Tirisfal; 15-20 Schwarzer Farbstoff, Runenfaden), Schwere Skorpidarmschienen 255-260 (Skorpidschuppen aus Silithus, Muster: Zannok Hidepiercer), Schwerer Skorpidhelm 270-300 (33x, ca. 400 Skorpidschuppen, 264 Unverwüstliches Leder). Unverwüstliches Leder: Un'Goro, Winterquell, Azshara, Östliche Pestländer, Brennende Steppe" },
    },
    hints = {
      { 50,  75,  "Geselle: Lehrer ab Skill 50 (Lvl 10), z.B. Karolek in Orgrimmar. Ohne Geselle gibt es ab 75 keine Skillpunkte." },
      { 125, 150, "Experte: Skill 125, Lvl 20, 50 Silber, z.B. Una in Donnerfels." },
      { 125, 145, "Gerberrahmen (Hotfix 6.11.): Skillanforderung von 140 auf 125 gesenkt, Skillpunkte dort um 15 reduziert. Muster ab 125 sind damit nicht mehr blockiert." },
      { 200, 225, "Artisan: Skill 200, Lvl 35, Hahrana Ironhide (Camp Mojache, Feralas)." },
      { 1,   300, "Händlergunst: Abgefangene Kisten (Beute von Monstern, seit 13.11. auch in Dungeons, oder AH) mit Material füllen und im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi) abgeben, /sp weg gunst. 2 Gegerbte Leichte/Mittlere/Schwere Häute bringen in der Stoffe-Kiste 10/20/30 Gunst." },
      { 60,  300, "Der Lederhändler im Händlergunst-Lager (Pawani) verkauft 81 Muster (ab Skill 60, 30-90 Gunst, höhere laut Guides zusätzlich mit Ruf). Der Wowhead-Skillweg nutzt sie nicht." },
      { 60, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 225, 300, "Ab 225 laut Guide ungetestet. Muster: Boshafte Lederstulpen (Werg Thickblade, Tirisfal) ab 235, Runenlederstirnband (Jase Farlane, Lichtgrenze) ab 265." },
      { 300, 300, "Mit Skill 300 verkauft der Lagerhändler das Berufszertifikat (accountweiter Titel) für 1.000 Händlergunst." },
    },
  },
  skin = {
    label = "Kürschnerei",
    gather = true,
    names = { ["Skinning"] = true, ["Kürschnerei"] = true },
    phases = {
      { 1,   75,  "Starterzone",        "Gesprenkelte Eber im Tal der Prüfungen / Durotar (Mob-Lvl 1-2)" },
      { 75,  125, "Brachland / Loch Modan", "Brachland nahe Kreuzweg beginnen (Mob-Level steigen nach Süden), Loch Modan im Westen bei Thelsamar beginnen, Alternative: Dunkelküste" },
      { 125, 175, "Eschental / Hügelland",  "Eschental, Dämmerwald, Vorgebirge des Hügellands (Bären und Löwen in der Mitte, ab Tarrens Mühle), Sumpfland; kurz vor 175 weiterziehen, da die Skillpunkte langsamer kommen" },
      { 175, 225, "Arathihochland / Schlingendorntal", "Arathihochland (Raptoren Lvl 30-34 westlich von Refuge Point, Lvl 36-37 südöstlich), Schlingendorntal (Norden Lvl 30-33, nach Süden höher), Tausend Nadeln (Schimmernde Ebenen: Norden Lvl 30-32, Süden Lvl 33-35)" },
      { 225, 280, "Feralas",            "Guide nennt hier keine Zonen; bisheriger Richtwert: Feral-Scar-Tal in Feralas (Yetis Lvl 43-46, ab Camp Mojache). Einige Mobs brauchen über 300 Kürschnerei" },
      { 280, 301, "Krater von Un'Goro",            "Krater von Un'Goro (Westen), Flug ab Marshals Zuflucht (Lvl 50-55)" },
    },
    hints = {
      { 1,   75,  "Lehrer: Kagil im Tal der Prüfungen (nur bis 75), danach Thuwd in Orgrimmar. Häutemesser nicht vergessen." },
      { 50,  75,  "Geselle: Skill 50 beim Lehrer in der Hauptstadt." },
      { 125, 150, "Experte: Skill 125." },
      { 200, 225, "Artisan: Skill 200." },
      { 225, 300, "Ab 225 nennt der Wowhead-Guide (7.11., Patch 1.60.1) keine Zonen. Das Rezept der Trapper's Workbench braucht Skill 300." },
      { 20,  300, "Mobs ab Lvl 20 brauchen Skill = 5 x Mob-Level. Handschuhe mit Kürschnerei-Verzauberung erlauben ein Level mehr." },
      { 1,   300, "Händlergunst: 20 Leichtes/Mittleres/Schweres Leder füllen eine Abgefangene Kiste (Textilien) für 5/10/15 Gunst. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi), /sp weg gunst." },
    },
  },
  kochen = {
    label = "Kochen",
    names = { ["Cooking"] = true, ["Kochkunst"] = true, ["Kochen"] = true },
    phases = {
      { 1,   50,  "Fisch, Eber- & Wolfsfleisch",    "Kleinfisch, Makrele, Eber, Wolf (Durotar, Mulgore, Küsten); Gewürze beim Kochhändler" },
      { 50,  100, "Fisch, Bär, Kojote",            "Fische, Bärenfleisch, Muscheln, Kojotenfleisch; Quellwasser beim Händler" },
      { 100, 150, "Krabben, Rippen, Omelett",      "Krebse, Eberrippen, Katzenwels, Raptoreier, Löwenfleisch; Scharfe Gewürze vom Händler" },
      { 150, 225, "Raptor, Forelle, Schildkröte",  "Raptoreier und -fleisch, Mithril-Forelle, Schildkrötenfleisch" },
      { 225, 275, "Artisan: Fisch, Eier, Wolf",    "Gelbschwanz (Rezept bei Gikkix, Tanaris), Rotkiemer, Riesenei, Wolfsfleisch (Tanaris, Schlingendorntal, Winterquell)" },
      { 275, 301, "Machtfisch-Steak oder Lachs",   "Machtfisch-Steak (25 Großer Roher Machtfisch, Gewürze; Rezept Sheendra Tallgrass) oder Sonnenschuppenlachs / Nachtflossen-Suppe (Rezepte bei Gikkix, Tanaris)" },
    },
    hints = {
      { 1,   50,  "Lerne beim Lehrer das Basis-Lagerfeuer-Set. Gewürze und Wasser dort beim Händler kaufen, nicht im AH." },
      { 50,  75,  "Geselle beim selben Lehrer lernen, sonst gibt es ab 75 keine Skillpunkte." },
      { 75,  140, "Hotfix 10.11.: Das Lagerfeuer des Gesellen (Journeyman Campfire Kit) lässt sich jetzt ab Kochen 90 aufstellen (vorher 140)." },
      { 25,  300, "Händlergunst: Der Kochhändler im Händlergunst-Lager (Aza'bek) verkauft 6 Smoothie-Rezepte (ab Skill 25, 100, 125, 180, 200, 250; 30-90 Gunst). Ob sie Skillpunkte bringen, sagen die Guides nicht. /sp weg gunst" },
      { 25, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 125, 150, "Expertenkochbuch: Wulan (Desolace, Horde) oder Shandrina (Eschental, Allianz)." },
      { 225, 300, "Artisan (Skill 225, Lvl 35): Quest 'Clamlette Surprise', führt zu Dirge Quikcleave in Gadgetzan. Vorher 12 Riesenei, 10 Scharfes Muschelfleisch, 20 Alteraclochkäse besorgen." },
      { 225, 300, "In Gadgetzan beim Artisan-Lehrer und bei Gikkix alle Rezepte kaufen. Dieser Abschnitt ist in der Beta ungetestet." },
    },
  },
  ersthilfe = {
    label = "Erste Hilfe",
    names = { ["First Aid"] = true, ["Erste Hilfe"] = true },
    phases = {
      { 1,   80,  "Leinenstoff",               "Humanoide Lvl 1-20 (Durotar, Brachland, Mulgore): Leinenverband, Schwerer Leinenverband" },
      { 80,  150, "Wollstoff",                 "Humanoide Lvl 15-30 (Brachland, Steinkrallengebirge): Wollverband, Schwerer Wollverband" },
      { 150, 210, "Seidenstoff",               "Humanoide Lvl 30-45 (Schlingendorntal, Arathihochland): Seidenverband, Schwerer Seidenverband" },
      { 210, 225, "Magiestoff (oder Seide)",   "Magiestoffverband 210-225; Ersatz: Schwerer Seidenverband (84 Seide), falls Magiestoff fehlt" },
      { 225, 240, "Überragender Heiltrank",    "16 Sonnengras, 16 Beruhigende Gewürze, 16 Kristallphiole (Handbuch ohne Händler, vermutlich Drop)" },
      { 240, 275, "Magiestoff- & Runenstoffverband", "Schwerer Magiestoffverband 240-260 (ca. 48 Magiestoff), Runenstoffverband 260-290 (ca. 40 Runenstoff); beides lehrt der Triage-Arzt (Gregory Victor, Hammerfall)" },
      { 275, 301, "Schwerer Runenstoffverband", "Schwerer Runenstoffverband 290-300 (ca. 22 Runenstoff); Alternative laut anderem Guide: Mächtiger Heiltrank 275-300 (30 Sansam, 90 Beruhigende Gewürze, 30 Kristallphiole)" },
    },
    hints = {
      { 1,   75,  "Alternative: Kleiner Heiltrank (Friedensblume, Gewürze, leere Phiole)." },
      { 50,  75,  "Geselle bei jedem Erste-Hilfe-Lehrer lernen, sonst gibt es ab 75 keine Skillpunkte." },
      { 125, 150, "Experte: Buch 'Under Wraps' bei Balai Lok'Wein (Düstermarschen, Horde). Dort gibt es auch die Handbücher für schwere Seide und Magiestoff." },
      { 225, 240, "Artisan (Skill 225, Lvl 35): Quest 'Triage' bei Doctor Gregory Victor (Hammerfall, Arathihochland). 15 Patienten retten, dann sofort abgeben." },
      { 225, 300, "Die Heiltrank-Rezepte (Überragend, Mächtig) haben keinen Händler und sind wohl Drops. Dieser Abschnitt ist in der Beta ungetestet." },
      { 1, 300, "Händlergunst: Im Lager gibt es keine Erste-Hilfe-Rezepte. Überzähliger Stoff passt in Abgefangene Kisten (Textilien): Leinenstoff (40) = 5 Gunst, Wollstoff oder Seidenstoff (40) = 10, Magiestoff (40) = 15. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi), /sp weg gunst." },
    },
  },
  alchemie = {
    label = "Alchemie",
    names = { ["Alchemy"] = true, ["Alchemie"] = true },
    phases = {
      { 1,   55,  "Friedensblume, Silberblatt",         "Elixier der schwachen Gewalt bis 12, dann Elixier der schwachen Verteidigung bis 55; Kräuter in Durotar/Brachland, Phiolen beim Alchemiehändler" },
      { 55,  120, "Erdwurzel, Wilddornrose, Maguskönigskraut", "Mana- und Weisheits-Elixiere; Silberwald, Loch Modan, Dunkelküste" },
      { 120, 150, "Würgetang, Feuerflossen-Schnapper",   "Kleiner Manatrank, Feueröl (30 Öle für später aufheben)" },
      { 150, 225, "Königsblut, Würgetang, Beulengras",  "Manatrank, Elixier der Feuerkraft, Naturschutztrank (Rezept in Feralas); Hügelland, Schlingendorntal, Arathihochland" },
      { 225, 301, "Arthas' Tränen, Sonnengras, Blindkraut", "Großer Manatrank 205-240 (Khadgars Schnurrbart, Golddorn; bei 225 einmal den Stein der Weisen herstellen und aufheben, Transmutationen brauchen ihn), Trunk der Untotenentdeckung 240-260 (Arthas' Tränen), Überragender Manatrank 260-270 (Sonnengras, Blindkraut; Rezept Algernon), Erheblicher verfärbter Heiltrank 270-300 (Pestblüte, Murlocauge; Questreihe bei Apotheker Renferrel, Silberwald)" },
    },
    hints = {
      { 1,   300, "Heiltränke stellt in Forever die Erste Hilfe her, nicht mehr die Alchemie." },
      { 1,   300, "Hotfix 17.12.: Kräutervorkommen geben im Schnitt doppelt so viele Kräuter, selbst sammeln lohnt sich mehr als der Kauf im AH." },
      { 50,  75,  "Geselle: Skill 50, Lvl 10, Lehrer in jeder Hauptstadt." },
      { 125, 150, "Experte: Skill 125, Lvl 20, Lehrer in Undercity." },
      { 200, 225, "Artisan: Skill 200, Lvl 35, Lehrer in Stonard (Sümpfe des Elends)." },
      { 225, 300, "Ab 225 ungetestet. Rezepte ab etwa 270 kommen aus dem AH oder gegen Zandalar-Ruf." },
      { 65, 300, "Händlergunst: Der Alchimiehändler im Händlergunst-Lager (Apothekerin Durelle) verkauft 28 Rezepte (10 Tränke, 18 Elixiere; ab Skill 65, 45-240 Gunst, höhere zusätzlich mit Ruf). Ob sie Skillpunkte bringen, sagen die Guides nicht. /sp weg gunst" },
      { 65, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 300, 300, "Mit Skill 300 verkauft der Lagerhändler das Berufszertifikat (accountweiter Titel) für 1.000 Händlergunst." },
    },
  },
  schmied = {
    label = "Schmiedekunst",
    names = { ["Blacksmithing"] = true, ["Schmiedekunst"] = true },
    phases = {
      { 1,   75,  "Rauer & Grober Stein",     "Wetz- und Schleifsteine; Steine abbauen (Bergbau passt perfekt), Schmiedehammer kaufen" },
      { 75,  150, "Kupfer- & Bronzebarren",    "Kupfer-, Bronzebarren, Schwerer Stein, Mittleres Leder; Flussmittel beim Händler" },
      { 150, 215, "Bronze, Eisen, Stahl, Mithril", "Grüner Farbstoff beim Händler; Stahl ab Bergbau 165; wenn Mithril teuer ist: Stahl-Brustplatte" },
      { 215, 240, "Mithrilbarren",            "Schwere Mithril-Brustplatte 215-225 (160 Barren), Verdichteter Wetzstein 225-230, Schwere Mithril-Stiefel bis 240 (224 Barren, 64 Dickes Leder)" },
      { 240, 301, "Thoriumbarren",            "Wowhead (4.11.): Ebon Shiv 257-270 (Magnus Frostwake), Bold Dirk 270-275, Ornate Thorium Handaxe 275-279, Bold Dirk 279-300 (720 Thoriumbarren, 96 Wesen der Luft, 240 Azerothium). Alternative (wow-professions): Kaiserlicher Plattengürtel 240-245, Armschienen 245-270, Stiefel 270-290, Beinschienen 290-300 (Quests evtl. erst ab 265). Beides ungetestet" },
    },
    hints = {
      { 1,   75,  "Schmiedehammer kaufen, er wird ab Skill 67 gebraucht." },
      { 50,  90,  "Hotfix 10.11.: Grober Schleifstein gibt jetzt bis Skill 90 Skillpunkte (vorher 75)." },
      { 50,  75,  "Geselle: Skill 50, Lvl 10, Lehrer in den Hauptstädten." },
      { 125, 150, "Experte: Skill 125, Lvl 20, 50 Silber (Orgrimmar oder Eisenschmiede)." },
      { 200, 225, "Artisan: Skill 200, Lvl 35, Brikk Keencraft in Booty Bay." },
      { 225, 300, "Ab 225 laut Guide ungetestet (Quest für 240-245 evtl. anders als in Classic). Classic-Schwellen gelten nicht." },
      { 1, 300, "Händlergunst: Barren aus dem Skillweg passen in Abgefangene Kisten (Barren): Kupferbarren oder Zinnbarren (20) oder Bronzebarren (10) = 10 Gunst; Silberbarren (10) oder Eisenbarren (20) = 20; Mithrilbarren (20), Stahlbarren (15) oder Goldbarren (10) = 30. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi)." },
      { 45, 300, "Händlergunst: Der Schmiedehändler im Händlergunst-Lager (Gor'mak) verkauft 61 Pläne (Rüstungssätze und 3 Waffen; ab Skill 45, 30-120 Gunst, höhere zusätzlich mit Ruf). Ob sie Skillpunkte bringen, sagen die Guides nicht. /sp weg gunst" },
      { 45, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 300, 300, "Mit Skill 300 verkauft der Lagerhändler das Berufszertifikat (accountweiter Titel) für 1.000 Händlergunst." },
    },
  },
  ingenieur = {
    label = "Ingenieurskunst",
    names = { ["Engineering"] = true, ["Ingenieurskunst"] = true },
    phases = {
      { 1,   50,  "Steine & Kupfer",          "Raues Sprengpulver (1-30), Kupferbolzen (30-50); Bergbau passt gut dazu" },
      { 50,  150, "Kupfer, Bronze, Silber",   "Raue Kupferbomben, Grobes Sprengpulver, Dynamit, Silberkontakte, Bronzerohre, Zielfernrohre, Schweres Sprengpulver" },
      { 150, 200, "Bronze, Eisen, Stein",     "Bronzerahmen, Explosive Schafe, Robustes Sprengpulver (Beta: Eisengranaten), Mithrilrohre" },
      { 200, 301, "Mithril & Thorium",        "Mithrilrohre 195-200, Auslöser 200-215, Mithrilgehäuse 215-238, Hochexplosive Bomben 238-250, Dichtes Sprengpulver 250-260, Thorium-Gadget 260-285 (Schema: Sovik), Thoriumrohr 285-300 (Schema: Xizzer Fizzbolt)" },
    },
    hints = {
      { 1,   50,  "Schmiedehammer kaufen. Flussmittel gibt es beim Ingenieur-Händler beim Lehrer." },
      { 50,  75,  "Geselle: Skill 50, Lvl 10 (Orgrimmar, Undercity, ...)." },
      { 125, 150, "Experte: Skill 125, Lvl 20, 50 Silber, Roxxik in Orgrimmar." },
      { 200, 225, "Artisan: Skill 200, Lvl 35, Buzzek Bracketswing in Tanaris. Spezialisierung (Gnom/Goblin) ab Skill 200 und Lvl 30." },
      { 225, 300, "Ab 225 ungetestet. Schema für Thoriumrohre gibt es in Everlook (Winterquell), bindet beim Aufheben." },
      { 1, 300, "Händlergunst: Bauteile aus dem Skillweg passen in Abgefangene Kisten (Bauteile): Kupferbolzen (16), Kupferrohr (16) oder Kupfermodulator (4) = 10 Gunst; Bronzeröhre (8), Surrendes bronzenes Dingsda (7) oder Bronzegerüst (4) = 20; Eisenstrebe (8), Mithrilrohr (5), Instabiler Auslöser (12) oder Mithrilgehäuse (5) = 30. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi)." },
      { 25, 300, "Händlergunst: Der Ingenieurshändler im Händlergunst-Lager (Fizzlefuse) verkauft 26 Baupläne (Bomben, Brillen, Bauteile; ab Skill 25, 45-360 Gunst, höhere zusätzlich mit Ruf). Ob sie Skillpunkte bringen, sagen die Guides nicht. /sp weg gunst" },
      { 25, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 300, 300, "Mit Skill 300 verkauft der Lagerhändler das Berufszertifikat (accountweiter Titel) für 1.000 Händlergunst." },
    },
  },
  schneider = {
    label = "Schneiderei",
    names = { ["Tailoring"] = true, ["Schneiderei"] = true },
    phases = {
      { 1,   55,  "Leinenstoff",             "Ballen Leinenstoff (1-30), Leinengürtel (30-55); Fäden und Farbstoffe beim Händler" },
      { 55,  125, "Wollstoff & Seide",       "Ballen Wollstoff (55-80), Wollumhänge (80-95), Ballen Seidenstoff (100-120), Handschuhe der Meditation" },
      { 125, 225, "Seide & Magiestoff",      "Purpurseidenwesten/-hosen, Schwarze Magiestoffhandschuhe, Magiestofftaschen; Magiestoff ist in der Beta selten (AH)" },
      { 225, 265, "Runenstoff",              "Runenstoffgürtel bis 234, Runenstoffumhang 234-250 (Muster: Darnall), Runenstoffstiefel 250-260 (Darnall), Runenstoffbündchen 260-280 (Muster: Pexmit); Ironweb-Spinnenseide und Runenfaden nötig" },
      { 265, 301, "Timbermaw & Giftspei",    "Weisheit der Timbermaw 280-285 (Muster: Meilosh), Giftspei-Handschuhe 285-292, -Gürtel 292-299, -Fußpolster 299-300 (Muster: Mishta); Essenzen der Luft/Erde und Kleine Schillernde Splitter nötig" },
    },
    hints = {
      { 50,  75,  "Geselle: Skill 50, Lvl 10, z.B. Magar oder Tepa (Horde). Ohne Geselle gibt es ab 75 keine Skillpunkte." },
      { 125, 150, "Experte: Skill 125, Lvl 20, 50 Silber, Josef Gregorian in Undercity." },
      { 200, 225, "Artisan: Skill 200, Lvl 35, Daryl Stack in Tarrens Mühle." },
      { 140, 225, "Magiestoff ist selten: Ballen im AH kaufen. Handschuhe der Meditation brauchen ein Elixier der Weisheit." },
      { 225, 300, "Classic-Routen taugen nicht: Rezepte werden 25-45 Punkte früher grau." },
      { 1, 300, "Händlergunst: Stoffballen aus dem Skillweg passen in Abgefangene Kisten (Stoffe): Leinenstoffballen (20) = 10 Gunst; Wollstoffballen (6) oder Seidenstoffballen (10) = 20; Magiestoffballen (8) = 30. Roher Stoff geht in die Textilien-Kiste: Leinenstoff (40) = 5, Wollstoff oder Seidenstoff (40) = 10, Magiestoff (40) = 15. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi)." },
      { 60, 300, "Händlergunst: Der Schneiderhändler im Händlergunst-Lager (Jum'bek) verkauft 67 Muster (Stoffsätze und 2 Taschen; Skill 60-235, 30-90 Gunst, höhere zusätzlich mit Ruf). Ob sie Skillpunkte bringen, sagen die Guides nicht. /sp weg gunst" },
      { 60, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 300, 300, "Mit Skill 300 verkauft der Lagerhändler das Berufszertifikat (accountweiter Titel) für 1.000 Händlergunst." },
    },
  },
  verzauber = {
    label = "Verzauberkunst",
    gather = true,
    names = { ["Enchanting"] = true, ["Verzauberkunst"] = true },
    phases = {
      { 1,   70,  "Motes & Essenzen",         "Runenkupferstab, Minderwertige Ausdauer (Armschienen) 2-20; danach Geringe Magieessenz oder Seltsamer Staub" },
      { 70,  150, "Seelenstaub",              "Geringe Absorption (Brust) 70-110, Runensilberstab, Geringe Intelligenz (2H) 110-150" },
      { 150, 225, "Stäbe, Öle, Verteidigung", "Runengoldstab, Kleines Manaöl, Geringe Beweglichkeit, Stärke, Geringes Zauberöl, Große Verteidigung (Umhang)" },
      { 225, 301, "Visionen- & Traumstaub",   "Handschuhe: Beweglichkeit 225-230, Stiefel: Ausdauer 230-235, Brust: Überragende Ausdauer 235-250 (Visionenstaub), Geringes Manaöl 250-265 (Formel: Lokhtos Darkbargainer), Schild: Große Ausdauer 265-294 (Traumstaub, Formel: Daniel Bartlett), Runenarkanitstab 294-295, Umhang: Überragende Verteidigung 295-300 (Trugstaub)" },
    },
    hints = {
      { 1,   300, "Dieser Tab zeigt nur den Weg. Die Verzauberungen selbst liest das Addon nicht aus. Stäbe stellt ein Schmied her." },
      { 50,  75,  "Geselle: Skill 50, Lvl 10, z.B. Godan in Orgrimmar." },
      { 125, 150, "Experte: Skill 125, Lvl 20, 50 Silber, Hgarth (Steinkrallengebirge, Horde)." },
      { 200, 225, "Artisan: Skill 200, Lvl 35, nur Annora in Uldaman (am besten mit Gruppe)." },
      { 1, 300, "Händlergunst: Abgefangene Kisten (Kuriositäten): Seltsamer Staub (20), Große Magieessenz (4), Kleiner gleißender Splitter (6) oder Großer gleißender Splitter (2) = 5 Gunst; Seelenstaub (20) oder Große Astralessenz (4) = 10; Visionenstaub (20) oder Große Mystikeressenz (4) = 15. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi)." },
      { 130, 300, "Händlergunst: Der Verzauberkunsthändler im Händlergunst-Lager (Beneris) verkauft 39 Formeln (ab Skill 130, 45-240 Gunst, höhere zusätzlich mit Ruf). Ob sie Skillpunkte bringen, sagen die Guides nicht. /sp weg gunst" },
      { 130, 300, "Händlergunst-Ruf: Den Ruf für die höheren Rezepte gibt es über Handwerksverfügungen (Drop ab Stufe 10 oder AH): verlangten Gegenstand herstellen oder kaufen und zum Kunden bringen, 175/225/300 Ruf je nach Stufe (Geselle, Experte ab Stufe 20, Artisan ab Stufe 35). Seit 8.12. zählt jede Verfügung nur einmal (nicht mehr täglich), Gunst gibt es dafür nicht. Dazu zwei einmalige Quests im Lager (Dokimi bzw. Marcy Baker): „Ihr seid eingestellt!“ (nach „Versandetikett“; 3 weitere Kisten: 3000 Ruf, 25 Gunst), danach „Speziallieferungen“ (3 Verfügungen: 4000 Ruf, 30 Gunst)." },
      { 300, 300, "Mit Skill 300 verkauft der Lagerhändler das Berufszertifikat (accountweiter Titel) für 1.000 Händlergunst." },
    },
  },
  bergbau = {
    label = "Bergbau",
    gather = true,
    names = { ["Mining"] = true, ["Bergbau"] = true },
    phases = {
      { 1,   65,  "Kupfer",                 "Durotar (Höhle mit 5 Kupfervorkommen), alternativ Mulgore oder Tirisfal; Schmelzen in Razor Hill" },
      { 65,  125, "Zinn & Silber",          "Zinn ab 65, Silber ab 75: Silberwald-Höhle, Vorgebirge des Hügellands, Brachland, Eschental, Steinkrallengebirge" },
      { 125, 175, "Eisen & Gold",           "Eisen ab 125, Gold ab 155: Tausend Nadeln (sicherer), Arathihochland, Desolace" },
      { 175, 245, "Mithril & Echtsilber",   "Mithril ab 175, Echtsilber ab 230: Hinterland, Tanaris; hochstufige Höhlen meiden" },
      { 245, 275, "Thorium",                "Kleines Thoriumvorkommen ab 245: Krater von Un'Goro, Verwüstete Lande (Horde: Garnison-Waffenkammer), Teufelswald" },
      { 275, 301, "Reiches Thorium",        "Ab 275: Krater von Un'Goro, Östliche Pestländer, Winterquell, Brennende Steppe" },
    },
    hints = {
      { 1,   75,  "Bergbauspitzhacke kaufen. Der Starterlehrer bildet nur bis 75 aus, danach Krunn in Razor Hill." },
      { 1,   105, "Schmelzen ist optional und kostet Gold. Ab 120 lieber direkt abbauen." },
      { 50,  75,  "Geselle: Skill 50." },
      { 125, 150, "Experte: Skill 125." },
      { 155, 175, "Gold schmelzen kannst du ab Skill 155 lernen." },
      { 200, 225, "Artisan: Skill 200, vor der Weiterreise lernen." },
      { 230, 300, "Dunkeleisen schmelzen: Die Quest „Der spektrale Kelch“ (ab Skill 230, Lvl 40) nimmst du in den Schwarzfelstiefen am Spektralen Kelch an; Gloom'rel ruft ihn herbei. Gefordert sind Goldbarren, Sternrubine und Echtsilberbarren (Mengen für Forever im Spiel prüfen). Belohnung: Dunkeleisen schmelzen." },
      { 1, 300, "Händlergunst: Abgefangene Kisten (Erz): Kupfererz oder Zinnerz (20) = 5 Gunst; Silbererz (10) oder Eisenerz (20) = 10; Golderz (10) oder Mithrilerz (20) = 15. Geschmolzene Barren bringen in der Barren-Kiste 10/20/30 Gunst. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi), /sp weg gunst." },
    },
  },
  kraeuter = {
    label = "Kräuterkunde",
    gather = true,
    names = { ["Herbalism"] = true, ["Kräuterkunde"] = true },
    phases = {
      { 1,   70,  "Friedensblume, Silberblatt, Erdwurzel", "Durotar (Erdwurzel ab Skill 15)" },
      { 70,  115, "Maguskönigskraut, Wilddornrose, Würgetang",  "Silberwald, Loch Modan, Dunkelküste (Würgetang ab 85)" },
      { 115, 170, "Beulengras, Wildstahlblume, Königsblut, Lebenswurz", "Vorgebirge des Hügellands, Steinkrallengebirge (Königsblut ab 125, Lebenswurz ab 150)" },
      { 170, 205, "Blassblatt, Golddorn, Khadgars Schnurrbart", "Schlingendorntal, Arathihochland (Schnurrbart ab 185)" },
      { 205, 230, "Lila Lotus, Feuerblüte",                "Tanaris, Sengende Schlucht" },
      { 230, 270, "Sonnengras, Geisterpilz, Goldener Sansam", "Hinterland (Geisterpilz ab 245)" },
      { 270, 301, "Gromsblut, Traumblatt, Bergsilberweisling, Pestblüte", "Teufelswald" },
    },
    hints = {
      { 1,   75,  "Lehrer: Mishiki in Sen'jin; Zor'la im Tal der Prüfungen nur bis 75, danach Jandi in Orgrimmar." },
      { 1,   300, "Kräuter finden ist standardmäßig aus: in den Berufseinstellungen einschalten und nach jedem Tod neu aktivieren." },
      { 1,   300, "Hotfix 17.12.: Ein Kräutervorkommen gibt im Schnitt doppelt so viele Kräuter wie vorher (nicht bei knappen oder zonen- bzw. questgebundenen Kräutern). Hochstufige Kräuter geben mit 1–3 % Chance zusätzlich einen Schwarzen Lotus." },
      { 50,  75,  "Geselle: Skill 50 beim Lehrer in der Hauptstadt." },
      { 125, 150, "Experte: Skill 125." },
      { 200, 225, "Artisan: Skill 200. Vor Tanaris oder der Sengenden Schlucht lernen, dort gibt es keinen Lehrer." },
      { 170, 300, "Die Route ab 170 ist in der Beta nicht geprüft." },
      { 1, 300, "Kräutersamen (Gewöhnliche, Ungewöhnliche, Auffällige, Rare) fallen beim Sammeln: aufheben, sie passen in Kräutertaschen. Pflanzen im Gewächshaus (ab Skill 140, Bauplan nötig) am Lagerfeuer, vermehren ab Skill 300 im Saatenkreuzer." },
      { 300, 300, "Saatenkreuzer (Samenhybridisierer): Bauplan: Saatenkreuzer nötig, Fundort laut Guides noch unbekannt. Material: 4 Bergsilberweisling, 1 Kristallphiole, 2 Runenstoff. Neben ein Lagerfeuer stellen und 2 Samen derselben Stufe einlegen: vermehrt sie oder ergibt eine seltenere Stufe, wirkt zusätzlich wie die Räucherkerze. Seit Hotfix 19.11. mit Fehlschlagchance, Rare Kräutersamen gehen nicht mehr hinein." },
      { 1, 300, "Händlergunst: Abgefangene Kisten (Kräuter): Friedensblume oder Silberblatt (20), Erdwurzel, Maguskönigskraut oder Wilddornrose (10) = 5 Gunst; Würgetang, Beulengras, Wildstahlblume, Grabmoos oder Königsblut (10) = 10; Lebenswurz (20), Blassblatt, Golddorn oder Khadgars Schnurrbart (10) = 15; Winterbiss, Feuerblüte oder Arthas' Tränen (10) bzw. Lila Lotus (20) = 15. Abgabe im Lager Versorgung und Logistik Durotar westlich von Kreuzweg (Brachland, Dokimi), /sp weg gunst." },
    },
  },
  angeln = {
    label = "Angeln",
    gather = true,
    names = { ["Fishing"] = true, ["Angeln"] = true },
    phases = {
      { 1,   75,  "Starterzonen",   "Durotar, Mulgore, Tirisfal oder Zephras; Angel und Glänzende Schmuckstücke (Köder) beim Händler" },
      { 75,  150, "Geselle",        "Brachland, Silberwald oder Hauptstädte; Nachtkriecher helfen ab Skill 50, wenn Fische entkommen" },
      { 150, 225, "Experte",        "Düstermarschen (empfohlen), Tausend Nadeln, Schlingendorntal; Helle Schmuckstücke (Köder) in Booty Bay kaufen" },
      { 225, 301, "Artisan",        "Teufelswald, Feralas, Hinterland, Tanaris, Krater von Un'Goro, Westliche Pestländer; Helle Schmuckstücke (Köder) verwenden" },
    },
    hints = {
      { 50,  75,  "Geselle: Skill 50, Lvl 10 beim Lehrer." },
      { 125, 150, "Experte: Skill 125, Lvl 20. Das Buch verkauft Old Man Heming in Booty Bay (oder AH)." },
      { 200, 225, "Artisan (ab 225 nötig): Lvl 35, Quest 'Nat Pagle, Angler Extreme' in den Düstermarschen: 4 Fische aus Feralas, Sümpfe des Elends, Desolace und Schlingendorntal." },
      { 140, 300, "Angelgestell (Lager, ab Angeln 140): Bauplan von Gelihast (Tiefschwarze Grotte); Material 2 Einfaches Holz, 1 Kristallphiole, 2 Rohe Mithrilkopfforelle; ein Lagerfeuer muss in der Nähe sein. Eine Stunde lang beißen ungewöhnliche (aufgeblähte) Fische. Seit Hotfix 16.11. gibt es die Köder des Gestells für alle, und aufgeblähte Fische kommen häufiger." },
    },
  },
}

-- Berufsname (EN + DE) -> Schluessel, nur fuer Berufe mit Rezeptfenster
ns.profs = {}
for key, d in pairs(ns.defs) do
  if not d.gather then
    for n in pairs(d.names) do ns.profs[n] = key end
  end
end

-- Materialien: Gewicht und Fundort kommen aus MaterialData.lua (nach Item-ID, sprachunabhaengig).
-- Gewicht: Haendlerware 0.3, sonst grob nach Seltenheit (1 = billig, 5 = teuer).
local tier = {
  [2318] = 1, [2319] = 2, [4234] = 3, [4304] = 4, [8170] = 5,      -- Leder
  [2589] = 1, [2592] = 2, [4306] = 3, [4338] = 4, [14047] = 5,     -- Stoffe
}
-- Dinge, die die Datenbank nicht kennt (Beute): kurze Hinweise
local extra = {
  [2318] = "Kürschnern (Tiere Lvl 1-20) oder Auktionshaus", [2319] = "Kürschnern (Tiere Lvl 20-30) oder Auktionshaus",
  [4234] = "Kürschnern (Tiere Lvl 30-40) oder Auktionshaus", [4304] = "Kürschnern (Tiere Lvl 40-50) oder Auktionshaus",
  [8170] = "Kürschnern (Tiere Lvl 50-60) oder Auktionshaus",
  [2589] = "Beute von Humanoiden (Lvl 1-20) oder Auktionshaus", [2592] = "Beute von Humanoiden (Lvl 15-30) oder Auktionshaus",
  [4306] = "Beute von Humanoiden (Lvl 30-45) oder Auktionshaus", [4338] = "Beute von Humanoiden (Lvl 40-55), selten - Auktionshaus",
  [14047] = "Beute von Humanoiden (Lvl 50-60) oder Auktionshaus",
}
function ns.WeightOf(id)
  if not id then return 1 end
  if tier[id] then return tier[id] end
  local m = ns.mat and ns.mat[id]
  return m and m[1] or 1
end
function ns.SourceOf(id)
  if not id then return nil end
  local m = ns.mat and ns.mat[id]
  local s = m and m[2] ~= "" and m[2] or nil
  -- Haendler aus den Ortsdaten der eigenen Fraktion, die naechsten zuerst (Vorkommen-Text bleibt)
  local list = s and ns.LocFor and ns.LocFor(id)
  if list and ns.SortedLocs then
    local v = ns.SortedLocs(list, "H")
    if #v > 0 then
      local names = {}
      for i = 1, math.min(2, #v) do names[i] = v[i][4] end
      local txt = "Händler: " .. table.concat(names, ", ")
      if #v > 2 then txt = txt .. string.format(" (+%d weitere Händler)", #v - 2) end
      local rest = {}
      for part in (s .. " | "):gmatch("(.-) | ") do
        if part ~= "" and not part:find("^Händler:") then rest[#rest + 1] = part end
      end
      s = txt .. (#rest > 0 and (" | " .. table.concat(rest, " | ")) or "")
    end
  end
  if extra[id] then s = extra[id] .. (s and (" | " .. s) or "") end
  return s
end
