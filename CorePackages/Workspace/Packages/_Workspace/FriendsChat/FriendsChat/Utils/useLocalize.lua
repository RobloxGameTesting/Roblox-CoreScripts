local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local LocalizationRoactContext = Localization.LocalizationRoactContext
local localizeStrings = Localization.localizeStrings

local function useLocalize()
	local localizationRoact = React.useContext(LocalizationRoactContext)
	return React.useCallback(function(value)
		if localizationRoact == nil then
			return ""
		end
		local success, result = pcall(function()
			return localizeStrings(localizationRoact, { value = value }).value
		end)
		return if success and typeof(result) == "string" then result else ""
	end, { localizationRoact })
end

return useLocalize