local class = {}

local parent = script.Parent

local class2 = {}
class2.__index = class2

function class2:SendMessage(p, p2)
	self.SayMessageRequest:FireServer(p, p2)
end

function class2:RegisterSayMessageFunction(sayMessageRequest)
	self.SayMessageRequest = sayMessageRequest
end

function class.new()
	local self = setmetatable({}, class2)
	self.SayMessageRequest = nil

	return self
end

return class.new()