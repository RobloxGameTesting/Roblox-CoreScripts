local ConnectionUtil = {}
ConnectionUtil.__index = ConnectionUtil

function ConnectionUtil.new()
	local self = setmetatable({}, ConnectionUtil)
	self.connections = {}
	return self
end

function ConnectionUtil:connect(key, object, p)
	if self.connections[key] then
		self.connections[key]()
	end
	local connection = object:Connect(p)

	self.connections[key] = function()
		connection:Disconnect()
	end
end

function ConnectionUtil:connectManual(key, connection)
	if self.connections[key] then
		self.connections[key]()
	end
	self.connections[key] = connection
end

function ConnectionUtil:disconnect(key)
	if self.connections[key] then
		self.connections[key]()
		self.connections[key] = nil
	end
end

function ConnectionUtil:disconnectAll()
	for _, connection in pairs(self.connections) do
		connection()
	end
	self.connections = {}
end

return ConnectionUtil