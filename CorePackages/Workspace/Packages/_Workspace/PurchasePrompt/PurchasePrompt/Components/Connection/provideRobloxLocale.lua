local LocalizationService = game:GetService("LocalizationService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local LocalizationContextProvider = require(script.Parent.LocalizationContextProvider)

local RobloxAppLocales = require(parent.RobloxAppLocales)
local Localization = RobloxAppLocales.Localization

return function(callback)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	return Roact.createElement(LocalizationContextProvider, { localizationContext = localization }, {
		PurchasePromptApp = callback(),
	})
end