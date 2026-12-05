--!nocheck
-- Core/Signal.lua: Lightweight synchronous Luau event signal

local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
	if not self._connected then
		return
	end
	self._connected = false
	local sig = self._signal
	if sig and sig._handlers then
		for i, item in ipairs(sig._handlers) do
			if item == self then
				table.remove(sig._handlers, i)
				break
			end
		end
	end
	self._fn = nil
	self._signal = nil
end

function Signal.new()
	return setmetatable({
		_handlers = {},
		_destroyed = false,
	}, Signal)
end

function Signal:Connect(fn)
	assert(type(fn) == "function", "Signal:Connect expects a function")
	if self._destroyed then
		return setmetatable({ _connected = false }, Connection)
	end
	local conn = setmetatable({
		_signal = self,
		_fn = fn,
		_connected = true,
	}, Connection)
	table.insert(self._handlers, conn)
	return conn
end

function Signal:Once(fn)
	assert(type(fn) == "function", "Signal:Once expects a function")
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		fn(...)
	end)
	return conn
end

function Signal:Fire(...)
	if self._destroyed then
		return
	end
	local snapshot = {}
	for i, conn in ipairs(self._handlers) do
		snapshot[i] = conn
	end
	for _, conn in ipairs(snapshot) do
		if conn._connected and conn._fn then
			task.spawn(conn._fn, ...)
		end
	end
end

function Signal:Destroy()
	self._destroyed = true
	for _, conn in ipairs(self._handlers) do
		conn._connected = false
		conn._fn = nil
		conn._signal = nil
	end
	table.clear(self._handlers)
end

return Signal
