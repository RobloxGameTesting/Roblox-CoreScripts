local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local View = Foundation.View
local Theme = Foundation.Enums.Theme

local LocalizationService = game:GetService("LocalizationService")
local InExperienceLocales = require(parent.InExperienceLocales)
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local useLegacyVisibilityMirror = require(Package.Hooks.useLegacyVisibilityMirror)
local LeaderboardTabs = require(Package.Components.Presentation.LeaderboardTabs)
local PlatformLeaderboardView = require(Package.Components.Presentation.PlatformLeaderboardView)
local Constants = require(Package.Common.Constants)
local FFlagPlayerListFixPlatformLeaderboardSizing = require(Package.Flags.FFlagPlayerListFixPlatformLeaderboardSizing)
local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local FFlagPlayerListTwoTabsOnLegacyPerformance = require(Package.Flags.FFlagPlayerListTwoTabsOnLegacyPerformance)
local FFlagPlatformLeaderboardsExposure3Enabled = require(Package.Flags.FFlagPlatformLeaderboardsExposure3Enabled)

local function LegacyTwoTabsBody(props)
	local activeTabId, setActiveTabId = React.useState("server")

	local localization
	if FFlagPlayerListLocalizeGameText then
		localization = React.useMemo(function()
			return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
		end, {})
	end

	local onPlatformTabsUnavailable = React.useCallback(function()
		setActiveTabId("server")
	end, {})

	local v

	if FFlagPlayerListTwoTabsOnLegacyPerformance then
		v = props.isVisible
	else
		local legacyVisibilityMirror = useLegacyVisibilityMirror(props.isVisible)
		v = SignalsReact.useSignalState(legacyVisibilityMirror)
	end
	local isServer = activeTabId == "server" or not v
	local flag = props.platformBodyHeight == nil

	local body

	if isServer then
		if flag then
			body = React.createElement("Frame", {
				Name = "LegacyTwoTabsServerBody",
				LayoutOrder = 3,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, { ServerBody = props.serverBody })
		else
			body = props.serverBody
		end
	else
		local tab = activeTabId == "friends" and "Friends" or "Global"
		local platformBodyHeight = props.platformBodyHeight
		if FFlagPlayerListFixPlatformLeaderboardSizing and platformBodyHeight ~= nil then
			platformBodyHeight = math.max(platformBodyHeight, Constants.PLATFORM_BODY_MIN_HEIGHT)
		end

		local udim
		if platformBodyHeight then
			udim = UDim2.new(1, 0, 0, platformBodyHeight)
		else
			udim = UDim2.new(1, 0, 1, 0)
		end
		body = React.createElement("Frame", {
			Name = "LegacyTwoTabsPlatformBody",
			LayoutOrder = 3,
			Size = udim,
			BackgroundColor3 = props.backgroundColor,
			BackgroundTransparency = props.backgroundTransparency,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, {
			FlexRoot = React.createElement(View, {
				Size = UDim2.fromScale(1, 1),
				tag = "col",
			}, {
				PlatformLeaderboardView = React.createElement(PlatformLeaderboardView, {
					tab = tab,
					layoutOrder = 1,

					legacyPanelBackgroundColor = props.backgroundColor,
					legacyPanelBackgroundTransparency = props.backgroundTransparency,
				}),
			}),
		})
	end

	local props2 = {
		LayoutOrder = props.layoutOrder,
		Size = if flag then UDim2.fromScale(1, 1) else UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
	}
	if not flag then
		props2.AutomaticSize = Enum.AutomaticSize.Y
	end

	local column = React.createElement("Frame", props2, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
		TabsRow = React.createElement("Frame", {
			Name = "LegacyTwoTabsTabsRow",
			LayoutOrder = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundColor3 = props.backgroundColor,
			BackgroundTransparency = props.backgroundTransparency,
			BorderSizePixel = 0,
		}, {
			LeaderboardTabs = React.createElement(LeaderboardTabs, {
				activeTabId = activeTabId,
				onActivated = setActiveTabId,
				onPlatformTabsUnavailable = onPlatformTabsUnavailable,
				isVisible = if FFlagPlatformLeaderboardsExposure3Enabled then props.isVisible else nil,
			}),
		}),
		TitleBar = if isServer then props.titleBar else nil,
		Body = body,
	})

	if FFlagPlayerListLocalizeGameText then
		column = React.createElement(LocalizationProvider, { localization = localization }, {
			Column = column,
		})
	end

	return React.createElement(FoundationProvider, { theme = Theme.Dark }, { Column = column })
end

return React.memo(LegacyTwoTabsBody)