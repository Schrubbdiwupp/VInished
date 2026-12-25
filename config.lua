-- VInished – settings
Config = {}

-- Command names (the first one is shown in help texts). Never 'ban': that is VI:MP's own command, VInished uses it.
Config.Commands = {
	ban  = { 'vban', 'vinish' },
	test = { 'vbantest', 'vinishtest' },
}

-- Who may use them (ACE object; admins usually have command.ban already)
Config.Permission = 'command.ban'

-- The server bans after this many seconds at the latest, even if the scene hangs or the player cancels it
Config.MaxSceneSeconds = 20

-- The van, by 64-bit model key; the first one that spawns is used. Speedo, Burrito (1998), Granger
Config.Vans = { '0xFBE64412FD712CE6', '0x6D2E53BDC0867BE1', '0x1226EFAFEE3CCE80' }

-- The men in suits, by model name; the first one that spawns is used
Config.Agents = { 'cs_hitman', 'cs_kenton_rees', 'cs_bret_vogel' }

-- Music during the ride in the van (file inside html/, played by the page). '' = no music.
-- Default: "Meow Polka" by DJ TARS – self-made, MIT like the rest. Put your own .ogg/.mp3 into html/ and name it here
-- (and add it to files { } in fxmanifest.lua).
Config.RideMusic = 'meow_polka.ogg'
Config.RideVolume = 0.5      -- 0.0 to 1.0; annoying through repetition, not through loudness
Config.RideSeconds = 8       -- how long the van drives with the player inside (longer = more of the song)

-- Language: 'auto' (German for a German game, English otherwise), 'de' or 'en'
Config.Language = 'auto'

Config.Texts = {
	en = {
		shout     = 'You there! Come with us. Now.',
		title     = 'PICKED UP',
		reason    = 'Reason: %s',
		permanent = 'Duration: permanent',
		duration  = 'Duration: %d minutes',
		test      = 'Just a test – you stay. 🐾',
		test_done = 'VInished test finished. Meow!',
	},
	de = {
		shout     = 'Sie da! Mitkommen. Sofort.',
		title     = 'ABGEHOLT',
		reason    = 'Grund: %s',
		permanent = 'Dauer: für immer',
		duration  = 'Dauer: %d Minuten',
		test      = 'Nur ein Test – du bleibst hier. 🐾',
		test_done = 'VInished-Test beendet. Miau!',
	},
}
