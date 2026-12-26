local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)

local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore

local context = ExpChatShared.context
local GlobalCommands = ExpChatShared.GlobalCommands
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

return function(text: string, p: number): boolean
	if not context.translator then
		result:warning("context.translator is nil, cannot execute command")
		return false
	end

	for _, globalEnabledCommand in ipairs(GlobalCommands.getGlobalEnabledCommands()) do
		for _, alia in ipairs(globalEnabledCommand.alias) do
			if text == alia or string.find(text, "^" .. alia .. "%s") ~= nil then
				local clientRun = globalEnabledCommand.clientRun(context.store, p, text, context)

				if clientRun ~= nil then
					local key = clientRun.key
					local v

					if type(key) == "string" and key ~= "" then
						v = context.translator:FormatByKey(key, clientRun.args)
					elseif type(key) == "table" and #key > 0 then
						local list = {}
						for _, v2 in key do
							table.insert(list, context.translator:FormatByKey(v2, clientRun.args))
						end
						v = table.concat(list, "\n")
					end

					if v then
						GetMessagesStore(false).addSystemMessage(v, "RBXGlobal")
						if FFlagExpChatUseChannelTabsStore then
							GetChannelTabsStore(false).markChannelUnread("RBXGlobal")
						end
					end
				end

				return true
			end
		end
	end

	return false
end