-- One hub, many games: runs the module for this PlaceId, then GameId, then
-- Default. Downloaded code is untrusted: only https addresses written in the
-- hub are fetched, only a successful response is compiled, nothing is saved
-- and no other host is tried.

local Env = require("../Core/Env")
local Strings = require("../Core/Strings")

local Games = {}

local function fetch(address)
	if not string.match(address, "^https://") then
		return nil, Strings.get("Only https addresses are loaded")
	end
	local ok, body = Env.http({ Url = address })
	if not ok then
		return nil, tostring(body)
	end
	if not Env.loadstring then
		return nil, Strings.get("This executor can't run downloaded code")
	end
	local compiled, chunk, problem = pcall(Env.loadstring, body)
	if not compiled or type(chunk) ~= "function" then
		return nil, tostring(problem or chunk)
	end
	local ran, module = pcall(chunk)
	if not ran then
		return nil, tostring(module)
	elseif type(module) ~= "function" then
		return nil, "The file must return a function that takes the window"
	end
	return module
end

-- Returns true, or false and the reason. Waits while a module downloads.
function Games.load(window, games)
	if type(games) ~= "table" then
		error("LoadGame expects a table of modules by PlaceId or GameId", 3)
	end
	local function fail(reason, trace)
		window:recordError(Strings.get("Couldn't load this game's features"), reason, trace)
		window:Notify({ Title = Strings.get("Couldn't load this game's features"), Content = reason, Kind = "danger" })
		return false, reason
	end
	local entry = games[game.PlaceId] or games[game.GameId] or games.Default
	if entry == nil then
		local message = Strings.get("No features for this game yet")
		window:Notify({ Title = message, Kind = "info" })
		return false, message
	end
	local module, reason = entry, nil
	if type(entry) == "string" then
		module, reason = fetch(entry)
	end
	if type(module) ~= "function" then
		return fail(reason or "Each game needs a function or an https address")
	end
	local trace
	local ok, problem = xpcall(module, function(message)
		trace = debug.traceback(tostring(message), 2)
		return tostring(message)
	end, window)
	if not ok then
		return fail(problem, trace)
	end
	return true
end

return Games
