local LocalizationService = game:GetService("LocalizationService")

local AdPlayer = script:FindFirstAncestor("AdPlayer")
local parent = AdPlayer.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local localization = Localization.new(LocalizationService.RobloxLocaleId)

return function(p)
	return React.createElement(LocalizationProvider, { localization = localization }, {
		foundationProvider = React.createElement(FoundationProvider, {}, p.children),
	})
end