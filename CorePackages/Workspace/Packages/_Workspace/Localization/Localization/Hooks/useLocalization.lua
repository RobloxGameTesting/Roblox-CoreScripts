local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent
local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)
local RobloxLocaleIdKey = require(Localization.RobloxLocaleIdKey)
local LocalizationRoactContext = require(Localization.LocalizationRoactContext)
local localizeStrings = require(Localization.localizeStrings)
local useSignal = require(parent.RoactUtils).Hooks.useSignal

local function useLocalization(p)
	local localizationRoact = React.useContext(LocalizationRoactContext)

	local state, setState = React.useState(LocalizationService.RobloxLocaleId)

	local callback = React.useCallback(function(p)
		p = localizationRoact:GetLocale()
		if p ~= state then
			setState(p)
		end
	end, { localizationRoact })

	useSignal(localizationRoact.changed, callback)

	ArgCheck.isType(p, "table", "LocalizationConsumer.props.stringsToBeLocalized")

	local result = localizeStrings(localizationRoact, p)
	result[RobloxLocaleIdKey] = state

	return result
end

return useLocalization