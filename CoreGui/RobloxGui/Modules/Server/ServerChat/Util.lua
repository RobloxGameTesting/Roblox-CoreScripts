local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local ChatConstants = require(ClientChatModules:WaitForChild("ChatConstants"))

local standardPriority = ChatConstants.StandardPriority
if standardPriority == nil then
	standardPriority = 10
end

local Util = {}
Util.__index = Util

local class = {}

local class2 = {}
class2.__index = class2

function class2:RebuildProcessCommandsPriorities()
	self.RegisteredPriorites = {}
	for registeredPriorite, v in pairs(self.FunctionMap) do
		local flag = true
		for _, _ in pairs(v) do
			flag = false
			break
		end
		if not flag then
			table.insert(self.RegisteredPriorites, registeredPriorite)
		end
	end
	table.sort(self.RegisteredPriorites, function(a, b)
		return a > b
	end)
end

function class2:HasFunction(key): boolean
	return self.RegisteredFunctions[key] ~= nil
end

function class2:RemoveFunction(key)
	local registeredFunction = self.RegisteredFunctions[key]
	self.RegisteredFunctions[key] = nil
	self.FunctionMap[registeredFunction][key] = nil
	self:RebuildProcessCommandsPriorities()
end

function class2:AddFunction(key, p, registeredFunction)
	if registeredFunction == nil then
		registeredFunction = standardPriority
	end

	if self.RegisteredFunctions[key] then
		error(key .. " is already in use!")
	end

	self.RegisteredFunctions[key] = registeredFunction

	if self.FunctionMap[registeredFunction] == nil then
		self.FunctionMap[registeredFunction] = {}
	end

	self.FunctionMap[registeredFunction][key] = p
	self:RebuildProcessCommandsPriorities()
end

function class2:GetIterator()
	local i = 1
	local key
	local value

	return function()
		while true do
			if i > #self.RegisteredPriorites then
				return
			end
			local registeredPriorite = self.RegisteredPriorites[i]
			key, value = next(self.FunctionMap[registeredPriorite], key)
			if key == nil then
				i += 1
			else
				return key, value, registeredPriorite
			end
		end
	end
end

function class.new()
	local self = setmetatable({}, class2)

	self.RegisteredFunctions = {}
	self.RegisteredPriorites = {}
	self.FunctionMap = {}

	return self
end

function Util:NewSortedFunctionContainer()
	return class.new()
end

return Util