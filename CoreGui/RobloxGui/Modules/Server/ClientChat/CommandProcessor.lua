local CommandProcessor = {}
local class = {}
class.__index = class

local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local CommandModules = ClientChatModules:WaitForChild("CommandModules")
local Util = require(CommandModules:WaitForChild("Util"))
local parent = script.Parent
local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

function class:SetupCommandProcessors()
	local children = CommandModules:GetChildren()
	for i = 1, #children do
		if children[i]:IsA("ModuleScript") and children[i].Name ~= "Util" then
			local module = require(children[i])
			local entry = module[Util.KEY_COMMAND_PROCESSOR_TYPE]
			local entry2 = module[Util.KEY_PROCESSOR_FUNCTION]
			if entry == Util.IN_PROGRESS_MESSAGE_PROCESSOR then
				table.insert(self.InProgressMessageProcessors, entry2)
			elseif entry == Util.COMPLETED_MESSAGE_PROCESSOR then
				table.insert(self.CompletedMessageProcessors, entry2)
			end
		end
	end
end

function class:ProcessCompletedChatMessage(p, p2): boolean
	for i = 1, #self.CompletedMessageProcessors do
		local result = self.CompletedMessageProcessors[i](p, p2, ChatSettings)
		if result then
			return true
		end
	end
	return false
end

function class:ProcessInProgressChatMessage(p, p2, p3)
	for i = 1, #self.InProgressMessageProcessors do
		local result = self.InProgressMessageProcessors[i](p, p2, p3, ChatSettings)
		if result then
			return result
		end
	end
	return nil
end

function CommandProcessor.new()
	local self = setmetatable({}, class)

	self.CompletedMessageProcessors = {}
	self.InProgressMessageProcessors = {}

	self:SetupCommandProcessors()

	return self
end

return CommandProcessor