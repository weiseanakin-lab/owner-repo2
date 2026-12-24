local WorldCatalog = {}

local worlds = {
	{ Name = "Grüne Wiesen", Theme = "Wiese", Effect = "Laub" },
	{ Name = "Sonniges Dorf", Theme = "Dorf", Effect = "Vögel" },
	{ Name = "Sommerstrand", Theme = "Strand", Effect = "Wellen" },
	{ Name = "Tropeninsel", Theme = "Tropen", Effect = "Blätter" },
	{ Name = "Dschungel", Theme = "Dschungel", Effect = "Nebel" },
	{ Name = "Vulkanland", Theme = "Vulkan", Effect = "Funken" },
	{ Name = "Eiswelt", Theme = "Eis", Effect = "Schnee" },
	{ Name = "Schneedorf", Theme = "Dorf", Effect = "Schnee" },
	{ Name = "Herbstwald", Theme = "Wald", Effect = "Laub" },
	{ Name = "Kirschblütenwelt", Theme = "Blüte", Effect = "Blüten" },
	{ Name = "Wüste", Theme = "Wüste", Effect = "Sand" },
	{ Name = "Dinosaurierwelt", Theme = "Urzeit", Effect = "Farn" },
	{ Name = "Unterwasserwelt", Theme = "Wasser", Effect = "Blasen" },
	{ Name = "Wolkenwelt", Theme = "Wolken", Effect = "Wolkenschaum" },
	{ Name = "Nachtstadt", Theme = "Stadt", Effect = "Lichter" },
	{ Name = "Geisterwald", Theme = "Geister", Effect = "Geisterlicht" },
	{ Name = "Kristallhöhlen", Theme = "Kristall", Effect = "Funken" },
	{ Name = "Süßigkeitenwelt", Theme = "Süßigkeiten", Effect = "Zucker" },
	{ Name = "Spielzeugwelt", Theme = "Spielzeug", Effect = "Konfetti" },
	{ Name = "Weltraum", Theme = "Weltraum", Effect = "Sterne" },
	{ Name = "Mondwelt", Theme = "Mond", Effect = "Staub" },
	{ Name = "Roboterstadt", Theme = "Roboter", Effect = "Funken" },
	{ Name = "Magische Welt", Theme = "Magie", Effect = "Magie" },
	{ Name = "Goldene Stadt", Theme = "Golden", Effect = "Goldener Staub" },
	{ Name = "Verlassene Stadt", Theme = "Ruine", Effect = "Staub" },
	{ Name = "Regenbogenwelt", Theme = "Regenbogen", Effect = "Konfetti" },
	{ Name = "Lavahöhlen", Theme = "Lava", Effect = "Funken" },
	{ Name = "Tiefsee", Theme = "Tiefsee", Effect = "Blasen" },
	{ Name = "Urzeitwelt", Theme = "Urzeit", Effect = "Farn" },
	{ Name = "Wolkenschloss", Theme = "Schloss", Effect = "Wolkenschaum" },
	{ Name = "Neonstadt", Theme = "Neon", Effect = "Lichter" },
	{ Name = "Sternenwelt", Theme = "Sterne", Effect = "Sterne" },
	{ Name = "Kristallplanet", Theme = "Kristall", Effect = "Funken" },
	{ Name = "Eisvulkan", Theme = "Eisvulkan", Effect = "Schnee" },
	{ Name = "Mittelalterwelt", Theme = "Mittelalter", Effect = "Fackeln" },
	{ Name = "Pirateninsel", Theme = "Piraten", Effect = "Wellen" },
	{ Name = "Märchenwald", Theme = "Märchen", Effect = "Magie" },
	{ Name = "Schattenwelt", Theme = "Schatten", Effect = "Geisterlicht" },
	{ Name = "Himmelsinsel", Theme = "Himmel", Effect = "Wolkenschaum" },
	{ Name = "Maschinenwelt", Theme = "Maschinen", Effect = "Funken" },
	{ Name = "Kristallwald", Theme = "Kristall", Effect = "Funken" },
	{ Name = "Goldene Wüste", Theme = "Golden", Effect = "Goldener Staub" },
	{ Name = "Unterirdische Stadt", Theme = "Unterirdisch", Effect = "Lichter" },
	{ Name = "Riesiger Garten", Theme = "Garten", Effect = "Blüten" },
	{ Name = "Verzauberter Wald", Theme = "Verzaubert", Effect = "Magie" },
	{ Name = "Sternennebel", Theme = "Nebel", Effect = "Sterne" },
	{ Name = "Drachenwelt", Theme = "Drache", Effect = "Funken" },
	{ Name = "Zeitwelt", Theme = "Zeit", Effect = "Uhrwerk" },
	{ Name = "Galaxie", Theme = "Galaxie", Effect = "Sterne" },
	{ Name = "Ultimative Taubenwelt", Theme = "Paradies", Effect = "Konfetti" },
	{ Name = "Frühlingsblüten", Theme = "Blüte", Effect = "Blüten" },
	{ Name = "Wasserfalltal", Theme = "Wasserfall", Effect = "Wellen" },
	{ Name = "Korallenriff", Theme = "Riff", Effect = "Blasen" },
	{ Name = "Mangrovensee", Theme = "Mangrove", Effect = "Blätter" },
	{ Name = "Bambushain", Theme = "Bambus", Effect = "Laub" },
	{ Name = "Lavastrand", Theme = "Lava", Effect = "Funken" },
	{ Name = "Gletschersee", Theme = "Gletscher", Effect = "Schnee" },
	{ Name = "Winterfest", Theme = "Winter", Effect = "Schnee" },
	{ Name = "Pilzwald", Theme = "Pilze", Effect = "Sporen" },
	{ Name = "Kirschblütensee", Theme = "Blüte", Effect = "Blüten" },
	{ Name = "Dünenmeer", Theme = "Wüste", Effect = "Sand" },
	{ Name = "Fossiliensteppe", Theme = "Fossilien", Effect = "Staub" },
	{ Name = "Perlentiefsee", Theme = "Tiefsee", Effect = "Blasen" },
	{ Name = "Schwebengarten", Theme = "Schweben", Effect = "Magie" },
	{ Name = "Wolkensiedlung", Theme = "Wolken", Effect = "Wolkenschaum" },
	{ Name = "Neonmarkt", Theme = "Neon", Effect = "Lichter" },
	{ Name = "Kometenhain", Theme = "Komet", Effect = "Sterne" },
	{ Name = "Edelsteinebene", Theme = "Edelstein", Effect = "Funken" },
	{ Name = "Frostfeuer", Theme = "Eisvulkan", Effect = "Funken" },
	{ Name = "Ritterturnier", Theme = "Mittelalter", Effect = "Fackeln" },
	{ Name = "Piratenbucht", Theme = "Piraten", Effect = "Wellen" },
	{ Name = "Elfenlichtung", Theme = "Elfen", Effect = "Magie" },
	{ Name = "Dämmermarks", Theme = "Schatten", Effect = "Geisterlicht" },
	{ Name = "Schwebende Ruinen", Theme = "Schweben", Effect = "Staub" },
	{ Name = "Dampfwerk", Theme = "Dampf", Effect = "Dampf" },
	{ Name = "Mooslabyrinth", Theme = "Moos", Effect = "Sporen" },
	{ Name = "Smaragdstein", Theme = "Edelstein", Effect = "Funken" },
	{ Name = "Sandsturm", Theme = "Wüste", Effect = "Sand" },
	{ Name = "Unterirdischer See", Theme = "Unterirdisch", Effect = "Blasen" },
	{ Name = "Riesenblume", Theme = "Garten", Effect = "Blüten" },
	{ Name = "Feenlichtung", Theme = "Elfen", Effect = "Magie" },
	{ Name = "Astralnebel", Theme = "Nebel", Effect = "Sterne" },
	{ Name = "Drachenhorst", Theme = "Drache", Effect = "Funken" },
	{ Name = "Sekundenpark", Theme = "Zeit", Effect = "Uhrwerk" },
	{ Name = "Spiralgalaxie", Theme = "Galaxie", Effect = "Sterne" },
	{ Name = "Paradiesstadt", Theme = "Paradies", Effect = "Konfetti" },
	{ Name = "Kristallseen", Theme = "Kristall", Effect = "Blasen" },
	{ Name = "Eisfeuerland", Theme = "Eisvulkan", Effect = "Schnee" },
	{ Name = "Sieben-Türme-Burg", Theme = "Schloss", Effect = "Fackeln" },
	{ Name = "Karibikinsel", Theme = "Piraten", Effect = "Wellen" },
	{ Name = "Zauberpilze", Theme = "Pilze", Effect = "Sporen" },
	{ Name = "Schattenmarkt", Theme = "Schatten", Effect = "Lichter" },
	{ Name = "Wolkenruinen", Theme = "Ruine", Effect = "Wolkenschaum" },
	{ Name = "Stahlstadt", Theme = "Maschinen", Effect = "Funken" },
	{ Name = "Wurzelnetz", Theme = "Moos", Effect = "Laub" },
	{ Name = "Sonnensteinwüste", Theme = "Golden", Effect = "Goldener Staub" },
	{ Name = "Krypta der Ahnen", Theme = "Geister", Effect = "Geisterlicht" },
	{ Name = "Riesenblumenfeld", Theme = "Garten", Effect = "Blüten" },
	{ Name = "Feenkirschenhain", Theme = "Elfen", Effect = "Blüten" },
	{ Name = "Taubenparadies", Theme = "Paradies", Effect = "Konfetti" },
}

for index, world in ipairs(worlds) do
	world.Index = index
	world.Hue = (index * 47) % 360
	world.Saturation = 0.35 + ((index * 13) % 30) / 100
	world.Lightness = 0.45 + ((index * 7) % 20) / 100
end

function WorldCatalog.Get(index)
	return worlds[math.floor(tonumber(index) or 1)]
end

function WorldCatalog.GetAll()
	return worlds
end

function WorldCatalog.Count()
	return #worlds
end

return WorldCatalog
