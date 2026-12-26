local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui.Modules

local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)

local Flags = require(Modules.Settings.Flags)
local SettingsPageFactory = require(Modules.Settings.SettingsPageFactory)

local FFlagRefactorInExpSettingsInDevelopment = Flags.FFlagRefactorInExpSettingsInDevelopment

local Utils
local Constants
if FFlagRefactorInExpSettingsInDevelopment then
	local Integrations = require(Modules.Settings.Integrations)
	Utils = Integrations.Utils
	Constants = Integrations.Constants
end
local FoundationProvider = Foundation.FoundationProvider
local Migration = BuilderIcons.Migration

local function createGameSettings()
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.TabHeader.Name = Constants.GAMESETTINGS.TAB_HEADER.NAME
	local iconscommonsettings = Migration.uiblox["icons/common/settings"]
	newPage.TabHeader.TabLabel.Icon.Text = iconscommonsettings.name
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[iconscommonsettings.variant]
	newPage.TabHeader.TabLabel.Title.Text = Constants.GAMESETTINGS.TAB_HEADER.TEXT

	newPage.Page:ClearAllChildren()

	newPage.PageOpen = false
	function newPage.OpenSettingsPage()
		newPage.PageOpen = true
	end
	function newPage.CloseSettingsPage()
		newPage.PageOpen = false
	end

	local element = React.createElement(FoundationProvider, {
		colorMode = Foundation.Enums.ColorMode.Dark,
		device = Utils.getDeviceType(),
	}, {})

	local root = ReactRoblox.createRoot(newPage.Page)
	root:render(element)

	return newPage
end

if FFlagRefactorInExpSettingsInDevelopment then
	return createGameSettings()
end
return require(Modules.Settings.Pages.GameSettings)