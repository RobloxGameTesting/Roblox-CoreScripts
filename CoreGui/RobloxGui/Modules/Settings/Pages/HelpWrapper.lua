local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local LocalizationService = game:GetService("LocalizationService")
local Modules = RobloxGui.Modules

local HelpPage = require(CorePackages.Workspace.Packages.HelpPage)
local HelpReactView = HelpPage.HelpReactView
local SettingsPageFactory = require(Modules.Settings.SettingsPageFactory)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local Foundation = require(CorePackages.Packages.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local FFlagRefactorHelpPage = HelpPage.Flags.FFlagRefactorHelpPage
local FFlagHelpPageGamepadScroll = HelpPage.Flags.FFlagHelpPageGamepadScroll
local FFlagRenameHelpToControls = require(CorePackages.Workspace.Packages.SharedFlags).FFlagRenameHelpToControls

local Constants
local Utils
if FFlagRefactorHelpPage then
	local Integrations = require(Modules.Settings.Integrations)
	Utils = Integrations.Utils
	Constants = HelpPage.Constants
end

local root
local signal, fn = Signals.createSignal(false)

local function fn2(p)
	local signalState = SignalsReact.useSignalState(signal)

	if signalState then
		return (React.createElement(FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
			device = Utils.getDeviceType(),
		}, {
			Child = React.createElement(LocalizationProvider, { localization = localization }, {
				Root = React.createElement(
					HelpReactView,
					if FFlagHelpPageGamepadScroll then { scrollingFrame = p.scrollingFrame } else nil
				),
			}),
		}))
	end

	return nil
end

local function createReactTree(page, scrollingFrame) -- 1 equivalent call inferred from this helper
	if root then
		return
	end

	root = ReactRoblox.createRoot(page)
	if root then
		root:render(React.createElement(fn2, { scrollingFrame = scrollingFrame }))
	end
end

local function createHelpPage()
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.TabHeader.Name = Constants.HELP_PAGE.TAB_HEADER.NAME
	newPage.Page.Name = "Help"
	if FFlagRenameHelpToControls then
		newPage.TabHeader.TabLabel.Icon.Text = IconName.Controller
		newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[IconVariant.Regular]
	else
		local entry = uiblox[Constants.HELP_PAGE.TAB_HEADER.ICON]
		newPage.TabHeader.TabLabel.Icon.Text = entry.name
		newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[entry.variant]
	end
	newPage.TabHeader.TabLabel.Title.Text = localization:Format(Constants.HELP_PAGE.TAB_HEADER.TEXT)

	newPage.Page:ClearAllChildren()

	newPage.Displayed.Event:Connect(function()
		createReactTree( -- inferred equivalent call
			newPage.Page,
			if FFlagHelpPageGamepadScroll then newPage.Page:FindFirstAncestorWhichIsA("ScrollingFrame") else nil
		)

		fn(true)

		if newPage.HubRef.VersionContainer then
			newPage.HubRef.VersionContainer.Visible = true
		end
	end)

	newPage.Hidden.Event:Connect(function()
		fn(false)

		if newPage.HubRef.VersionContainer then
			newPage.HubRef.VersionContainer.Visible = false
		end
	end)

	newPage.Page.Size = UDim2.fromScale(1, 0)
	newPage.Page.AutomaticSize = Enum.AutomaticSize.Y

	return newPage
end

if FFlagRefactorHelpPage then
	return createHelpPage()
end
return require(Modules.Settings.Pages.Help)