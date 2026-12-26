local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local renderWithCoreScriptsStyleProvider = require(script.Parent.Common.renderWithCoreScriptsStyleProvider)

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local PublishAssetPromptApp = require(script.Components.PublishAssetPromptApp)
local Reducer = require(script.Reducer)
local ConnectAssetServiceEvents = require(script.ConnectAssetServiceEvents)
local FFlagUseSignalsForPublishAssetPrompt = require(script.Flags.FFlagUseSignalsForPublishAssetPrompt)

local GetIECPublishPromptStore =
	if FFlagUseSignalsForPublishAssetPrompt then require(script.Stores.GetIECPublishPromptStore) else nil

local class = {}
class.__index = class

function class.new()
	local self = setmetatable({}, class)
	local publishAssetPromptApp = Roact.createElement(PublishAssetPromptApp)

	if FFlagUseSignalsForPublishAssetPrompt then
		self.store = GetIECPublishPromptStore(false)
	else
		self.store = Rodux.Store.new(Reducer, nil, { Rodux.thunkMiddleware })
	end

	local themeProvider = renderWithCoreScriptsStyleProvider({
		LocalizationProvider = Roact.createElement(
			LocalizationProvider,
			{
				localization = Localization.new(LocalizationService.RobloxLocaleId),
			},
			{ PublishAssetPromptApp = publishAssetPromptApp }
		),
	})

	local children
	if FFlagUseSignalsForPublishAssetPrompt then
		children = themeProvider
	else
		children = Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
			ThemeProvider = themeProvider,
		})
	end

	self.root = Roact.createElement(
		"Folder",
		{ Name = "PublishAssetPrompt" },
		children
	)

	self.element = Roact.mount(self.root, CoreGui, "PublishAssetPrompt")

	self.serviceConnections = ConnectAssetServiceEvents(self.store)

	return self
end

return class.new()