local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local ReactSceneUnderstanding = require(CorePackages.Packages.ReactSceneUnderstanding)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local RobloxAppEnums = require(CorePackages.Workspace.Packages.RobloxAppEnums)
local DesignTokenProvider = require(CorePackages.Workspace.Packages.Style).DesignTokenProvider
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local Package = script.Parent.Parent
local MenuNavigationPromptTokenMapper = require(Package.TokenMappers.MenuNavigationPromptTokenMapper)
local Reducer = require(Package.Reducer)

local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy
local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies

local style = {
	themeName = "dark",
	fontName = "gotham",
	deviceType = RobloxAppEnums.DeviceType.Console,
}

if not CoreGui.RobloxGui:FindFirstChild("SendNotificationInfo") then
	local sendNotificationInfo = Instance.new("BindableEvent")
	sendNotificationInfo.Name = "SendNotificationInfo"
	sendNotificationInfo.Parent = CoreGui.RobloxGui
end

local function renderTopBarApp(p, target)
	local store = Rodux.Store.new(Reducer, nil, { Rodux.thunkMiddleware })

	local element = Roact.createElement(RoactRodux.StoreProvider, { store = store }, {
		PolicyProvider = Roact.createElement(
			RoactAppPolicy.Provider,
			{
				policy = { AppFeaturePolicies },
			},
			{
				LocalizationProvider = Roact.createElement(
					LocalizationProvider,
					{
						localization = Localization.new(LocalizationService.RobloxLocaleId),
					},
					{
						StyleProvider = Roact.createElement(UIBlox.App.Style.AppStyleProvider, {
							style = style,
						}, {
							DesignTokenProvider = Roact.createElement(DesignTokenProvider, {
								tokenMappers = {
									MenuNavigationPrompt = MenuNavigationPromptTokenMapper,
								},
							}, {
								SceneAnalysisProvider = Roact.createElement(
									ReactSceneUnderstanding.SceneAnalysisProvider,
									{},
									{ TopBarApp = Roact.createElement(p) }
								),
							}),
						}),
					}
				),
			}
		),
	})

	return Roact.mount(element, target)
end

return renderTopBarApp