local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui.Modules

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local SettingsPageFactory = require(Modules.Settings.SettingsPageFactory)
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local Utils = require(Modules.Settings.Integrations.Utils)
local GalleryUnavailable = require(Modules.Settings.Components.GalleryUnavailable)
local CloudPlayTelemetry = require(CorePackages.Workspace.Packages.InExperienceCloudPlay).CloudPlayTelemetry

local GetFFlagFixIGMTabTransitions = require(script.Parent.Parent.Flags.GetFFlagFixIGMTabTransitions)
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local CapturesPageWrapper = SettingsPageFactory:CreateNewPage()

CapturesPageWrapper.TabHeader.Name = "CapturesTab"
local v = {
	name = "image",
	variant = Foundation.Enums.IconVariant.Regular,
}
CapturesPageWrapper.TabHeader.TabLabel.Icon.Text = v.name
CapturesPageWrapper.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[v.variant]

CapturesPageWrapper.TabHeader.TabLabel.Title.AutoLocalize = false
CapturesPageWrapper.TabHeader.TabLabel.Title.Text = RobloxTranslator:FormatByKey("Feature.Captures.Title.Gallery")

CapturesPageWrapper.PageListLayout.Parent = nil
CapturesPageWrapper.ShouldShowBottomBar = not isSideSheetEnabled
CapturesPageWrapper.ShouldShowHubBar = true

CapturesPageWrapper.Page.Name = "Captures"
CapturesPageWrapper.Page.Size = UDim2.fromScale(1, 0)

local uiPadding = CapturesPageWrapper.Page:FindFirstChildWhichIsA("UIPadding")
if uiPadding then
	uiPadding:Destroy()
end

function CapturesPageWrapper:ShowUnavailable(hub, instance)
	CapturesPageWrapper:SetHub(hub)

	local yOffset = instance.AbsoluteSize.Y - 20
	CapturesPageWrapper.Page.Size = UDim2.new(1, 0, 0, yOffset)
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		yOffset = instance.AbsoluteSize.Y - 20
		CapturesPageWrapper.Page.Size = UDim2.new(1, 0, 0, yOffset)
	end)

	local root = ReactRoblox.createRoot(CapturesPageWrapper.Page)
	root:render(React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			Foundation = React.createElement(Foundation.FoundationProvider, {
				colorMode = Foundation.Enums.ColorMode.Dark,
				device = Utils.getDeviceType(),
			}, {
				GalleryUnavailable = React.createElement(GalleryUnavailable),
			}),
		}
	))

	local display = CapturesPageWrapper.Display
	function CapturesPageWrapper:Display(...)
		CloudPlayTelemetry.logUnsupportedFeatureShown("gallery")
		display(CapturesPageWrapper, ...)
	end
end

function CapturesPageWrapper:ConnectHubToApp(hub, instance, p)
	CapturesPageWrapper:SetHub(hub)

	local yOffset = instance.AbsoluteSize.Y - 20
	CapturesPageWrapper.Page.Size = UDim2.new(1, 0, 0, yOffset)
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		yOffset = instance.AbsoluteSize.Y - 20
		CapturesPageWrapper.Page.Size = UDim2.new(1, 0, 0, yOffset)
	end)

	local display = CapturesPageWrapper.Display
	function CapturesPageWrapper:Display(...)
		p.openMenu()
		display(CapturesPageWrapper, ...)
	end

	CapturesPageWrapper.Hidden.Event:Connect(function()
		if not GetFFlagFixIGMTabTransitions() then
			p.closeMenu()
		end
	end)

	local hide = CapturesPageWrapper.Hide
	function CapturesPageWrapper:Hide(...)
		if GetFFlagFixIGMTabTransitions() then
			p.closeMenu()
		end
		hide(CapturesPageWrapper, ...)
	end
end

return CapturesPageWrapper