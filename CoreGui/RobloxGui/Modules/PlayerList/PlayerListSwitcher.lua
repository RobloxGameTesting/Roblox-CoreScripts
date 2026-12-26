local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local UiModeStyleProvider = require(CorePackages.Workspace.Packages.Style).UiModeStyleProvider

local parent = script.Parent
local connection = parent.Components.Connection

local PlayerListApp = require(parent.Components.Presentation.PlayerListApp)
local PlayerListApp2 = require(parent.Components.PresentationMobile.PlayerListApp)

local LayoutValues = require(connection.LayoutValues)
local Provider = LayoutValues.Provider
local CreateLayoutValues = require(parent.CreateLayoutValues)
local SetPlayerListVisibility = require(parent.Actions.SetPlayerListVisibility)
local PlayerListInitialVisibleState = require(parent.PlayerListInitialVisibleState)

local FFlagPlayerListTwoTabsOnLegacy = PlayerList.Flags.FFlagPlayerListTwoTabsOnLegacy
local FFlagPlayerListKeepModalHiddenOnRemount = require(parent.Flags.FFlagPlayerListKeepModalHiddenOnRemount)
local PlatformLeaderboardContainer = PlayerList.Container.PlatformLeaderboardContainer

local PlayerListSwitcher = Roact.PureComponent:extend("PlayerListSwitcher")

function PlayerListSwitcher:didMount()
	if FFlagPlayerListKeepModalHiddenOnRemount and self.props.isSmallTouchDevice then
		self.props.setPlayerListVisible(false)
	else
		self.props.setPlayerListVisible(PlayerListInitialVisibleState())
	end
end

function PlayerListSwitcher:wrapWithUiModeStyleProvider(children)
	return {
		ThemeProvider = Roact.createElement(UiModeStyleProvider, {
			style = {
				themeName = self.props.appStyleForUiModeStyleProvider.themeName,
				fontName = self.props.appStyleForUiModeStyleProvider.fontName,
			},
		}, children),
	}
end

function PlayerListSwitcher:render()
	local children = Roact.createElement(
		Provider,
		{ layoutValues = CreateLayoutValues(false) },
		self:wrapWithUiModeStyleProvider({
			PlayerListApp = self.props.isSmallTouchDevice
				and Roact.createElement(PlayerListApp2, {
					setLayerCollectorEnabled = self.props.setLayerCollectorEnabled,
				})
				or Roact.createElement(PlayerListApp, {
					setLayerCollectorEnabled = self.props.setLayerCollectorEnabled,
				}),
		})
	)
	if FFlagPlayerListTwoTabsOnLegacy then
		return Roact.createElement(PlatformLeaderboardContainer, {}, children)
	end
	return children
end

function PlayerListSwitcher:didUpdate()
	self.props.setPlayerListVisible(not self.props.isSmallTouchDevice)
end

local function mapStateToProps(props)
	return { isSmallTouchDevice = props.displayOptions.isSmallTouchDevice }
end

local function mapDispatchToProps(callback)
	return {
		setPlayerListVisible = function(playerListVisible)
			return callback(SetPlayerListVisibility(playerListVisible))
		end,
	}
end

return RoactRodux.connect(mapStateToProps, mapDispatchToProps)(PlayerListSwitcher)