local ExpChat = script:FindFirstAncestor("ExpChat")
local createPresetChatStore = require(ExpChat.Stores.GetPresetChatStore.createPresetChatStore)
local Constants = require(ExpChat.PresetChat.Constants)
local whenFirstTrue = require(ExpChat.whenFirstTrue)

local set = {}

local function whenPresetAccessKnown(data, callback)
	local key
	local flag = false
	key = whenFirstTrue(function(p)
		return not data.getIsLoading(p)
	end, function()
		flag = true
		if key then
			set[key] = nil
		end
		local isEnabled = data.getIsEnabled(false) and data.getAccessLevel(false) == Constants.AccessLevel.Enabled

		task.spawn(callback, isEnabled)
	end)
	if not flag and key then
		set[key] = true
	end
end

return whenPresetAccessKnown