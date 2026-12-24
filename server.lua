-- Van-Ban System – server
--   /vanban <player id> <minutes|0> <reason>   the scene on that player, then VI:MP's built-in `ban`
--   /vanbantest [player id]                    only the scene, no ban (without an id: on yourself)
-- Lift a ban as always with `unban`, list them with `banlist`. server.cfg needs:
--   ensure van-ban
--   add_ace resource.van-ban command.ban allow

local pending = {}   -- [player id] = { minutes, reason, admin, player, uid, license, done }

local function allowed(src)
	return src == 0 or IsPlayerAceAllowed(src, Config.Permission)
end

local function reply(src, text)
	if src == 0 then print('[van-ban] ' .. text)
	else TriggerClientEvent('chat:addMessage', src, { args = { 'Van-Ban', text } }) end
end

local function nameOf(id)
	return GetPlayerName(id) or ('#' .. tostring(id))
end

local function clean(t)
	t = tostring(t or ''):gsub('[%c"\\]', ' '):gsub('%s+', ' ')
	return t ~= '' and t:sub(1, 120) or 'Rule violation'
end

local function ban(id)
	local p = pending[id]
	if not p or p.done then return end
	p.done = true
	-- online: by player id (VI:MP takes all their identifiers); gone: the identifier noted at the start
	local target = GetPlayerName(id) and tostring(id) or p.uid or p.license
	if not target then print('[van-ban] no identifier for ' .. p.player .. ' – NOT banned!') pending[id] = nil return end
	print(('[van-ban] %s | %s picked up by %s | %s min | %s'):format(os.date('%Y-%m-%d %H:%M:%S'), p.player, p.admin, p.minutes, p.reason))
	ExecuteCommand(('ban %s %d Van-Ban: %s'):format(target, p.minutes, p.reason))
	SetTimeout(1500, function()
		if GetPlayerName(id) then DropPlayer(id, 'Picked up by the Van-Ban: ' .. p.reason) end
		pending[id] = nil
	end)
end

RegisterCommand('vanban', function(src, args)
	if not allowed(src) then reply(src, 'Not allowed.') return end
	local id, minutes = tonumber(args[1]), tonumber(args[2])
	if not id or not minutes or minutes < 0 then
		reply(src, 'Usage: /vanban <player id> <minutes, 0 = permanent> <reason>') return
	end
	if not GetPlayerName(id) then reply(src, 'Player ' .. tostring(id) .. ' is not online.') return end
	if pending[id] then reply(src, nameOf(id) .. ' is already being picked up.') return end
	minutes = math.floor(minutes)
	local reason = clean(table.concat(args, ' ', 3))
	pending[id] = {
		minutes = minutes, reason = reason,
		admin = src == 0 and 'console' or nameOf(src), player = nameOf(id),
		uid = GetPlayerIdentifierByType(id, 'uid'), license = GetPlayerIdentifierByType(id, 'license'),
	}
	reply(src, ('%s is being picked up (%s).'):format(nameOf(id), minutes == 0 and 'permanent' or (minutes .. ' min')))
	TriggerClientEvent('vanban:scene', id, { minutes = minutes, reason = reason, test = false })
	SetTimeout(Config.MaxSceneSeconds * 1000, function() ban(id) end)   -- safety net
end, false)

RegisterCommand('vanbantest', function(src, args)
	if src == 0 then print('[van-ban] /vanbantest works in game only') return end
	if not allowed(src) then reply(src, 'Not allowed.') return end
	local id = tonumber(args[1]) or src
	if not GetPlayerName(id) then reply(src, 'Player not online.') return end
	print(('[van-ban] %s | TEST on %s by %s'):format(os.date('%Y-%m-%d %H:%M:%S'), nameOf(id), nameOf(src)))
	TriggerClientEvent('vanban:scene', id, { minutes = 0, reason = 'Test', test = true })
end, false)

-- The scene is over on the player's side: ban right away (only if a pick-up is really pending)
RegisterNetEvent('vanban:done', function()
	local src = source
	if pending[src] then ban(src) end
end)

-- What the client could not do (game functions this build lacks)
RegisterNetEvent('vanban:log', function(text)
	print(('[van-ban] %s reports: %s'):format(nameOf(source), tostring(text):sub(1, 300)))
end)

AddEventHandler('playerDropped', function()
	local src = source
	if pending[src] and not pending[src].done then ban(src) end   -- left during the scene: banned anyway
end)

print('[van-ban] ready. Meow! =^.^=')
