local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local Promise = require(parent.Promise)

local context = require(ExpChatShared.context)

local Commands = script:FindFirstAncestor("Commands")
local types = require(Commands.types)

local function matchesAlias(autoCastCommand, text: string): boolean
	for _, item in pairs(autoCastCommand) do
		if string.find(text, "^" .. item .. " ") then
			return true
		end
	end

	return false
end

return function(p, p2: number, text: string)
	return Promise.try(function()
		assert(context.store, "Store should exist")

		local autoCastCommand = context.store:getState().AutoCastCommands[p.name]
		if matchesAlias(autoCastCommand, text) then
			local clientRun = p.clientRun(context.store, p2, text)
			if clientRun and string.find(clientRun.metadata, "Success") then
				return Promise.resolve(clientRun)
			end
		end

		return Promise.reject()
	end)
end