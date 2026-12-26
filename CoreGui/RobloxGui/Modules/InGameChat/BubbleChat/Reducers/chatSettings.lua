local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)
local UpdateChatSettings = require(script.Parent.Parent.Actions.UpdateChatSettings)
local ChatSettings = require(script.Parent.Parent.ChatSettings)

local function deepCopy(ChatSettings)
	if type(ChatSettings) ~= "table" then
		return ChatSettings
	end

	local result = {}
	for k, chatSetting in pairs(ChatSettings) do
		result[k] = deepCopy(chatSetting)
	end
	return result
end

local function mergeInto(dict, items)
	for k, item in pairs(items) do
		if type(item) ~= "table" then
			dict[k] = item
		elseif dict[k] then
			mergeInto(dict[k], item)
		end
	end
end

local reducer = Rodux.createReducer(ChatSettings, {
	[UpdateChatSettings.name] = function(_, p)
		local copy = deepCopy(ChatSettings)
		mergeInto(copy, p.settings)

		local userSpecificSettings = p.settings.UserSpecificSettings
		if userSpecificSettings then
			for k, userSpecificSetting in pairs(userSpecificSettings) do
				local userSpecificSetting2 = deepCopy(ChatSettings)
				userSpecificSetting2.UserSpecificSettings = nil
				mergeInto(userSpecificSetting2, userSpecificSetting)
				copy.UserSpecificSettings[k] = userSpecificSetting2
			end
		end

		return copy
	end,
})

return reducer