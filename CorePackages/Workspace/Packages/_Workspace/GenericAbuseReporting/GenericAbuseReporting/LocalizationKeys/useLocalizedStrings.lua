local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local React = require(parent.React)

local LocalizationKeysContext = require(script.Parent.LocalizationKeysContext)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function useLocalizedStrings()
	local localizationKeys = React.useContext(LocalizationKeysContext)
	return (useLocalization(localizationKeys))
end

return useLocalizedStrings