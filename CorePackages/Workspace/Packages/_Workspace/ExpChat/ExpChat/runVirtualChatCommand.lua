local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)

local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore

local Analytics = ExpChatShared.Analytics
local FFlagExpChatReportVirtualCommandTelemetry = ExpChatShared.Flags.FFlagExpChatReportVirtualCommandTelemetry
local context = ExpChatShared.context
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

return function(text: string, p: number, list, p2: string): boolean
	if not context.translator then
		result:warning("context.translator is nil, cannot execute command")
		return false
	end

	for _, item in ipairs(list) do
		for _, alia in ipairs(item.alias) do
			if text == alia or string.find(text, "^" .. alia .. "%s") ~= nil then
				if FFlagExpChatReportVirtualCommandTelemetry then
					Analytics:reportTextChatCommandClientSent(item.name)
				end

				task.spawn(function()
					local clientRun = item.clientRun(context.store, p, text, context)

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
							GetMessagesStore(false).addSystemMessage(v, p2, clientRun.metadata)
							if FFlagExpChatUseChannelTabsStore then
								GetChannelTabsStore(false).markChannelUnread(p2)
							end
						end
					end
				end)

				return true
			end
		end
	end

	return false
end