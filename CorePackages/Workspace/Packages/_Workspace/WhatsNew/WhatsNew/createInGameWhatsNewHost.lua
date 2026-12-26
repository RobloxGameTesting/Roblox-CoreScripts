local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local ensureWhatsNewStoreInitialized = require(script.Parent.store.ensureWhatsNewStoreInitialized)
local ScopeActions = require(script.Parent.registry.ScopeActions)
local WhatsNewScreenHost = require(script.Parent.components.WhatsNewScreenHost)

local LocalizationService = game:GetService("LocalizationService")

local inGameWhatsNew = Instance.new("ScreenGui")
inGameWhatsNew.Name = "InGameWhatsNew"
inGameWhatsNew.DisplayOrder = 16
inGameWhatsNew.IgnoreGuiInset = true
inGameWhatsNew.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
inGameWhatsNew.ResetOnSpawn = false
inGameWhatsNew.Parent = game:GetService("CoreGui")

local currentRoot

local function createInGameWhatsNewHost(p)
	if currentRoot ~= nil then
		return currentRoot
	end

	ensureWhatsNewStoreInitialized.ensureWhatsNewStoreInitialized({ scopeActions = p.scopeActions })

	local element = React.createElement(
		Foundation.FoundationProvider,
		{ colorMode = Foundation.Enums.ColorMode.Dark },
		{
			LocalizationProvider = React.createElement(
				LocalizationProvider,
				{
					localization = Localization.new(LocalizationService.RobloxLocaleId),
				},
				{
					Overlay = React.createElement(Foundation.OverlayProvider, {
						gui = inGameWhatsNew,
					}, {
						Host = React.createElement(WhatsNewScreenHost, {
							screenScopeId = "InGame",
							scopeActions = p.scopeActions,
							isEnabled = true,
						}),
					}),
				}
			),
		}
	)

	local root = ReactRoblox.createRoot(inGameWhatsNew)
	local success, result = pcall(function()
		root:render(element)
	end)
	if not success then
		warn(`WhatsNew createInGameWhatsNewHost render failed: {result}`)
	end
	currentRoot = root
	return root
end

return {
	createInGameWhatsNewHost = createInGameWhatsNewHost,
	resetForTests = function()
		currentRoot = nil
	end,
}