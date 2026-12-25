-- VInished – client: the men-in-black scene
-- A van behind the player, two men in suits walk up, the screen goes black, the player sits in the van, it drives
-- off, "PICKED UP". Every game function a build might lack is called guarded (pcall) and reported to the server.
-- The van and the agents exist only on the banned player's PC (VI:MP does not share NPCs).

local lang = Config.Language
if lang == 'auto' then
	local ok, l = pcall(function() return GetPlayerLanguage and GetPlayerLanguage() end)
	lang = (ok and type(l) == 'string' and l:sub(1, 2) == 'de') and 'de' or 'en'
end
local T = Config.Texts[lang] or Config.Texts.en

local running = false
local spawned = {}   -- vehicles and peds to clean up
local missing = {}   -- game functions that did not work

local function try(what, f, ...)
	if type(f) ~= 'function' then missing[#missing + 1] = what .. ' (missing)' return false end
	local ok, r = pcall(f, ...)
	if not ok then missing[#missing + 1] = what .. ': ' .. tostring(r) end
	return ok, r
end

local function ui(t) SendNUIMessage(t) end

-- Black screen: VI:MP has no DoScreenFadeOut/In, so the page draws its own black overlay
local function black(on, ms)
	ui({ type = 'black', on = on, ms = ms or 700 })
	Wait((ms or 700) + 150)
end

local function cleanup()
	for _, e in ipairs(spawned) do
		if e and e ~= 0 and DoesEntityExist(e) then pcall(DeleteEntity, e) end
	end
	spawned = {}
end

local function spawnVan(x, y, z, heading)
	for _, m in ipairs(Config.Vans) do
		local v = CreateVehicle(m, x, y, z, heading)
		if v and v ~= 0 then spawned[#spawned + 1] = v return v end
	end
	missing[#missing + 1] = 'no van model spawned'
	return 0
end

local function spawnAgent(x, y, z, headingRad)
	for _, m in ipairs(Config.Agents) do
		local ok, p = pcall(CreatePed, 4, m, x, y, z, headingRad, false, false)
		if ok and p and p ~= 0 then spawned[#spawned + 1] = p return p end
	end
	missing[#missing + 1] = 'no agent model spawned'
	return 0
end

local function distance(a, b) return #(vector3(a.x, a.y, a.z) - vector3(b.x, b.y, b.z)) end

local function scene(d)
	running = true
	missing = {}
	local ped = PlayerPedId()
	local start = GetEntityCoords(ped)
	local heading = GetEntityHeading(ped)
	local veh = GetVehiclePedIsIn(ped, false)
	if veh and veh ~= 0 then   -- out of the car first
		try('ClearPedTasksImmediately', ClearPedTasksImmediately, ped, false, false)
		try('SetEntityCoords', SetEntityCoords, ped, start.x, start.y, start.z + 1.0)
		Wait(500)
		start = GetEntityCoords(ped)
	end
	FreezeEntityPosition(ped, true)
	try('SetEntityInvincible', SetEntityInvincible, ped, true)

	-- 1) the van 9 m behind the player, two agents beside it
	local ok, behind = pcall(GetOffsetFromEntityInWorldCoords, ped, vector3(0.0, -9.0, 0.0))
	if not ok or not behind then behind = vector3(start.x - 9.0, start.y, start.z) end
	local van = spawnVan(behind.x, behind.y, behind.z + 0.5, heading)
	if van ~= 0 then
		if SetVehicleColours then pcall(SetVehicleColours, van, 0, 0) end   -- black, where the game can
		try('SetVehicleDoorsLocked', SetVehicleDoorsLocked, van, 4)
	end
	local agents = {}
	for i = 1, 2 do
		local side = (i == 1) and 1.8 or -1.8
		local ok2, p = pcall(GetOffsetFromEntityInWorldCoords, ped, vector3(side, -6.0, 0.0))
		if not ok2 or not p then p = vector3(start.x + side, start.y - 6.0, start.z) end
		local a = spawnAgent(p.x, p.y, p.z, math.rad(heading))
		if a ~= 0 then
			agents[#agents + 1] = a
			try('SetBlockingOfNonTemporaryEvents', SetBlockingOfNonTemporaryEvents, a, true)
			try('TaskGoToEntity', TaskGoToEntity, a, ped, -1, 1.2, 1.5, 0, 0)
		end
	end
	ui({ type = 'shout', text = T.shout })

	-- 2) the agents walk up (5 s at most)
	local untilMs = GetGameTimer() + 5000
	while GetGameTimer() < untilMs do
		local near = #agents > 0
		for _, a in ipairs(agents) do
			if DoesEntityExist(a) and distance(GetEntityCoords(a), start) > 2.0 then near = false end
		end
		if near then break end
		Wait(200)
	end
	for _, a in ipairs(agents) do try('TaskTurnPedToFaceEntity', TaskTurnPedToFaceEntity, a, ped, 1500) end
	Wait(1200)

	-- 3) black screen, into the van
	black(true, 700)
	FreezeEntityPosition(ped, false)
	if van ~= 0 then
		try('SetPedIntoVehicle(player)', SetPedIntoVehicle, ped, van, 1)
		if agents[1] then try('SetPedIntoVehicle(driver)', SetPedIntoVehicle, agents[1], van, -1) end
		if agents[2] then try('SetPedIntoVehicle(passenger)', SetPedIntoVehicle, agents[2], van, 0) end
	end
	try('SetGameKeyboardBlocked', SetGameKeyboardBlocked, true)
	Wait(800)
	black(false, 700)

	-- 4) off they go: "PICKED UP"
	if van ~= 0 then
		if agents[1] then try('TaskVehicleDriveWander', TaskVehicleDriveWander, agents[1], van, 22.0, 786603) end
		CreateThread(function()   -- only if the AI still stands after 3 s: one gentle push
			Wait(3000)
			if DoesEntityExist(van) and GetEntitySpeed and (GetEntitySpeed(van) or 0) < 1.0 then
				pcall(SetVehicleForwardSpeed, van, 8.0)
				missing[#missing + 1] = 'the AI did not drive, pushed once'
			end
		end)
	end
	if Config.RideMusic and Config.RideMusic ~= '' then
		ui({ type = 'music', file = Config.RideMusic, volume = Config.RideVolume or 0.5 })
	end
	ui({ type = 'banner', title = T.title,
		reason = T.reason:format(d.reason or '?'),
		duration = (d.minutes or 0) == 0 and T.permanent or T.duration:format(d.minutes),
		test = d.test and T.test or nil })
	Wait(math.max(3, Config.RideSeconds or 6) * 1000)
	black(true, 900)

	if #missing > 0 then TriggerServerEvent('vinished:log', table.concat(missing, ' | ')) end

	if d.test then
		-- 5a) test: back to where the player stood, everything gone
		try('ClearPedTasksImmediately', ClearPedTasksImmediately, ped, false, false)
		try('SetEntityCoords', SetEntityCoords, PlayerPedId(), start.x, start.y, start.z)
		cleanup()
		try('SetGameKeyboardBlocked', SetGameKeyboardBlocked, false)
		try('SetEntityInvincible', SetEntityInvincible, PlayerPedId(), false)
		Wait(500)
		ui({ type = 'music_stop' })
		ui({ type = 'off' })
		black(false, 700)
		ui({ type = 'toast', text = T.test_done })
		running = false
	else
		-- 5b) for real: the screen stays black, the server bans now
		TriggerServerEvent('vinished:done')
	end
end

RegisterNetEvent('vinished:scene', function(d)
	if running then return end
	CreateThread(function()
		local ok, err = pcall(scene, d or {})
		if not ok then
			TriggerServerEvent('vinished:log', 'scene aborted: ' .. tostring(err))
			if d and not d.test then TriggerServerEvent('vinished:done') end
			cleanup()
			pcall(SetGameKeyboardBlocked, false)
			pcall(FreezeEntityPosition, PlayerPedId(), false)
			pcall(SetEntityInvincible, PlayerPedId(), false)
			ui({ type = 'music_stop' })
			ui({ type = 'off' })
			ui({ type = 'black', on = false, ms = 300 })
			running = false
		end
	end)
end)

AddEventHandler('onResourceStop', function(res)
	if res ~= GetCurrentResourceName() then return end
	cleanup()
	if running then
		pcall(SetGameKeyboardBlocked, false)
		pcall(FreezeEntityPosition, PlayerPedId(), false)
		pcall(SetEntityInvincible, PlayerPedId(), false)
		ui({ type = 'black', on = false, ms = 300 })
	end
end)
