local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)
local LocalizationRoactContext = require(parent3.Localization).LocalizationRoactContext
local useLocalization = require(parent3.Localization).Hooks.useLocalization
local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local kind = require(NotificationsCommon.type)

local RobloxTranslator = require(parent3.RobloxTranslator)

local function getLocalizedStrings(items)
	local localizationRoact = React.useContext(LocalizationRoactContext)

	if localizationRoact ~= nil then
		return useLocalization(items)
	end

	local result = {}
	for k, item in pairs(items) do
		local success, result2 = pcall(function()
			return RobloxTranslator:FormatByKey(item)
		end)
		if success then
			result[k] = result2
		else
			result[k] = item
		end
	end
	return result
end

return { getLocalizedStrings = getLocalizedStrings }