--!nocheck
-- Core/Trove.lua: Deterministic resource and connection cleanup container

local Trove = {}
Trove.__index = Trove

local function cleanObject(obj)
	local t = typeof(obj)
	if t == "RBXScriptConnection" then
		if obj.Connected then
			obj:Disconnect()
		end
	elseif t == "Instance" then
		pcall(function()
			obj:Destroy()
		end)
	elseif type(obj) == "function" then
		pcall(obj)
	elseif type(obj) == "table" then
		if type(obj.Destroy) == "function" then
			pcall(function()
				obj:Destroy()
			end)
		elseif type(obj.Disconnect) == "function" then
			pcall(function()
				obj:Disconnect()
			end)
		elseif type(obj.Clean) == "function" then
			pcall(function()
				obj:Clean()
			end)
		end
	end
end

function Trove.new()
	return setmetatable({
		_objects = {},
		_cleaning = false,
	}, Trove)
end

function Trove:Add(obj)
	if obj ~= nil then
		table.insert(self._objects, obj)
	end
	return obj
end

function Trove:Connect(rbxSignal, fn)
	local conn = rbxSignal:Connect(fn)
	table.insert(self._objects, conn)
	return conn
end

function Trove:BindToInstance(instance)
	if typeof(instance) == "Instance" then
		self:Connect(instance.Destroying, function()
			self:Clean()
		end)
	end
	return self
end

function Trove:Clean()
	if self._cleaning then
		return
	end
	self._cleaning = true
	for i = #self._objects, 1, -1 do
		cleanObject(self._objects[i])
		self._objects[i] = nil
	end
	self._cleaning = false
end

function Trove:Destroy()
	self:Clean()
end

return Trove
