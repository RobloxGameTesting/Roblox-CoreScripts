local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent
local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local abbreviateCount = require(Localization.abbreviateCount)
local LocalizationRoactContext = require(Localization.LocalizationRoactContext)
local useSignal = require(parent.RoactUtils).Hooks.useSignal

local function useAbbreviatedNumberLocalization(p: number?)
	local localizationRoact = React.useContext(LocalizationRoactContext)

	local state, setState = React.useState(LocalizationService.RobloxLocaleId)

	local callback = React.useCallback(function(p)
		p = localizationRoact:GetLocale()
		if p ~= state then
			setState(p)
		end
	end, { localizationRoact })

	useSignal(localizationRoact.changed, callback)

	return React.useMemo(function()
		if p == nil then
			return nil
		end

		return abbreviateCount(p, state)
	end, { p, state })
end

return useAbbreviatedNumberLocalization