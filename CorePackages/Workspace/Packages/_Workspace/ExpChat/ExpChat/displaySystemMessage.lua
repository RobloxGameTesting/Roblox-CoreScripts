local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local sanitizeForRichText = require(script.Parent.sanitizeForRichText)

local FFlagEnableClientSummarySystemMessageOnLua = require(parent.SharedFlags).FFlagEnableClientSummarySystemMessageOnLua

local function displaySystemMessage(value, p, p2: string, object, object2, p3: string?, callback)
	result:debug("Display system message: {}", p2)
	local v
	if type(value) == "string" then
		if value ~= "" then
			local success
			success, v = pcall(function()
				return object:FormatByKey(value, p)
			end)

			if not success then
				v = p3
			end
		end
	else
		v = table.concat(
			List.map(value, function(p4)
				return object:FormatByKey(p4, p)
			end),
			"\n"
		)
	end

	if object2 and v then
		if FFlagEnableClientSummarySystemMessageOnLua then
			v = sanitizeForRichText(v)
			if callback then
				v = callback(v)
			end
			object2:DisplaySystemMessage(v, p2)
		else
			object2:DisplaySystemMessage(sanitizeForRichText(v), p2)
		end
	end
end

return displaySystemMessage