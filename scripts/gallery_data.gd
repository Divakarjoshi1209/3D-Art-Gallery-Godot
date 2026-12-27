class_name GalleryData
extends RefCounted

## Single source of truth for all artwork and sculpture metadata.
## The artwork scene, plaques, info panels and gallery guide all read from here.

const ARTWORKS := {
	"classical-01": {
		"title": "Portrait of a Lady in Blue",
		"artist": "Elise Marchand",
		"year": 1872,
		"description": "A calm society portrait in deep cobalt blue, softly lit from the left.",
		"canvas": Vector2(0.9, 1.3),
	},
	"classical-02": {
		"title": "The Orchard at Dusk",
		"artist": "Henri Beaumont",
		"year": 1858,
		"description": "Golden evening light rests on an orchard path in muted greens and ochre.",
		"canvas": Vector2(1.0, 1.4),
	},
	"classical-03": {
		"title": "Still Life with Peaches",
		"artist": "Clara Fontaine",
		"year": 1847,
		"description": "A quiet study of fruit and linen on a dark wooden table.",
		"canvas": Vector2(0.75, 1.0),
	},
	"classical-04": {
		"title": "Mediterranean Harbor",
		"artist": "Lucien Duval",
		"year": 1865,
		"description": "Sails and stone quays under a warm southern haze.",
		"canvas": Vector2(0.9, 1.3),
	},
	"hall-01": {
		"title": "The Grand Canal, Venice",
		"artist": "Marco Bellini",
		"year": 1720,
		"description": "A sweeping view of palazzos reflected in slow canal water.",
		"canvas": Vector2(1.4, 1.9),
	},
	"hall-02": {
		"title": "Triumph of the Sun",
		"artist": "Amelie Fournier",
		"year": 1898,
		"description": "A radiant late-afternoon sky over a gathering crowd in a public square.",
		"canvas": Vector2(1.4, 1.9),
	},
	"modern-01": {
		"title": "Composition in Red",
		"artist": "Viktor Stein",
		"year": 1954,
		"description": "Bold planes of red and charcoal arranged in careful balance.",
		"canvas": Vector2(1.0, 1.4),
	},
	"modern-02": {
		"title": "City Nocturne",
		"artist": "Marta Lindqvist",
		"year": 1961,
		"description": "A night skyline reduced to strips of blue and sodium light.",
		"canvas": Vector2(0.9, 1.3),
	},
	"modern-03": {
		"title": "Study in Grey",
		"artist": "Jean-Paul Moreau",
		"year": 1948,
		"description": "A restrained exploration of grey tones and soft geometry.",
		"canvas": Vector2(0.75, 1.0),
	},
	"se-01": {
		"title": "Aurora",
		"artist": "Isabella Reyes",
		"year": 2021,
		"description": "A towering wall of light and color inspired by polar skies.",
		"canvas": Vector2(1.8, 2.4),
	},
	"se-02": {
		"title": "Silent Meadow",
		"artist": "Thomas Hart",
		"year": 2004,
		"description": "A wide quiet field where the grass appears to breathe.",
		"canvas": Vector2(1.4, 1.9),
	},
	"se-03": {
		"title": "Blue Currents",
		"artist": "Nadia Volkov",
		"year": 2018,
		"description": "Layered ribbons of blue that seem to move as you pass.",
		"canvas": Vector2(1.0, 1.4),
	},
	"se-04": {
		"title": "Morning Light",
		"artist": "Yuki Tanaka",
		"year": 1955,
		"description": "Soft beams falling across a paper screen at first light.",
		"canvas": Vector2(0.9, 1.3),
	},
}

const SCULPTURES := {
	"scu-01": {
		"title": "Dancing Form",
		"artist": "Sofia Marino",
		"year": 1939,
		"description": "A bronze figure caught mid-turn, its curves suggesting motion and rhythm.",
	},
	"scu-02": {
		"title": "Orbital Study",
		"artist": "A. Keller",
		"year": 1972,
		"description": "A polished steel sphere encircled by a floating ring, calm and precise.",
	},
	"scu-03": {
		"title": "Reclining Figure",
		"artist": "H. Saito",
		"year": 1951,
		"description": "A low stone form at rest, balanced and serene on its round pedestal.",
	},
	"scu-04": {
		"title": "Winged Figure",
		"artist": "G. Fontaine",
		"year": 1927,
		"description": "A slender marble figure rising into two quiet wings of light.",
	},
}
