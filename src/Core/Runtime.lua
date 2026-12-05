--!nocheck
-- Core/Runtime.lua: Isolated lifecycle manager (never touches _G.PH_* or _G.DBV3_*)

local Runtime = {}

local ENV = (type(getgenv) == "function" and getgenv()) or _G
local KEY = "AppleGlassUI_Runtime"

local state = ENV[KEY]
if type(state) ~= "table" then
	state = {
		SessionId = 0,
		Active = false,
		Connections = {},
		Instances = {},
		Callbacks = {},
	}
	ENV[KEY] = state
end

local function cleanupPrevious()
	state.Active = false
	for i = #state.Callbacks, 1, -1 do
		pcall(state.Callbacks[i])
		state.Callbacks[i] = nil
	end
	for i = #state.Connections, 1, -1 do
		local c = state.Connections[i]
		pcall(function()
			if typeof(c) == "RBXScriptConnection" and c.Connected then
				c:Disconnect()
			elseif type(c) == "table" and type(c.Disconnect) == "function" then
				c:Disconnect()
			end
		end)
		state.Connections[i] = nil
	end
	for i = #state.Instances, 1, -1 do
		local inst = state.Instances[i]
		pcall(function()
			if typeof(inst) == "Instance" then
				inst:Destroy()
			end
		end)
		state.Instances[i] = nil
	end
end

function Runtime.StartNewSession()
	cleanupPrevious()
	state.SessionId = (state.SessionId or 0) + 1
	state.Active = true
	return state.SessionId
end

function Runtime.IsAlive(sessionId)
	if sessionId ~= nil then
		return state.Active and state.SessionId == sessionId
	end
	return state.Active
end

function Runtime.GetSessionId()
	return state.SessionId
end

function Runtime.TrackConn(conn)
	if conn ~= nil then
		table.insert(state.Connections, conn)
	end
	return conn
end

function Runtime.RegisterUI(inst)
	if typeof(inst) == "Instance" then
		table.insert(state.Instances, inst)
	end
	return inst
end

function Runtime.RegisterCleanupCallback(fn)
	if type(fn) == "function" then
		table.insert(state.Callbacks, fn)
	end
end

function Runtime.Spawn(sessionId, fn)
	return task.spawn(function()
		if Runtime.IsAlive(sessionId) then
			fn()
		end
	end)
end

function Runtime.Unload()
	cleanupPrevious()
end

return Runtime
