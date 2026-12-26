local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AdCampaigns = require(parent.DataHydration.AdCampaigns)
local CampaignStats = require(parent.DataHydration.CampaignStats)
local getAdsManagerUrl = require(script.Parent.getAdsManagerUrl)
local AdsManagerMenuButtonView = require(script.Parent.AdsManagerMenuButtonView)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useOpenWebViewWithResumeRefresh = require(BuildExperience.utils.useOpenWebViewWithResumeRefresh)
local useRefreshAdsData = require(script.Parent.useRefreshAdsData)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local FFlagBuildAdsManagerUniverseUrl = require(BuildExperience.Flags.FFlagBuildAdsManagerUniverseUrl)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)

local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local useScaledValue = Foundation.Hooks.useScaledValue

local defineFastInt = game:DefineFastInt("BuildAdsManagerMenuWidth", 162)

local function useAdsManagerMenuButtonViewModel(data)
	local isMenuOpen, setIsMenuOpen = React.useState(false)
	local menuWidth = useScaledValue(defineFastInt)
	local localization = useLocalization({ adsManager = LocalizationStrings.ADS_STATS_ADS_MANAGER })
	local adsManager = localization.adsManager
	local universeId = data.universeId
	local refreshAdsData = useRefreshAdsData(universeId, {
		adCampaignsStore = data.adCampaignsStore,
		campaignStatsStore = data.campaignStatsStore,
	})

	local openWebViewWithResumeRefresh = if FFlagBuildAdsManagerUniverseUrl
		then useOpenWebViewWithResumeRefresh(
			getAdsManagerUrl.getAdsManagerUrl(universeId),
			adsManager,
			refreshAdsData,
			data.appLifecycleObserverService
		)
		else useOpenWebViewWithResumeRefresh(
			getAdsManagerUrl.getDefaultAdsManagerUrl(),
			adsManager,
			refreshAdsData,
			data.appLifecycleObserverService
		)

	local callback = React.useCallback(function()
		setIsMenuOpen(false)
		if FFlagBuildExperienceAdsAndRobuxTelemetry then
			sendBuildExperienceEvent("ADS_MANAGER_OPEN_CLICK", { universeId = universeId }, {
				context = "get_users_menu",
				isInExperience = game.GameId == 0 and "false" or "true",
			})
		end
		openWebViewWithResumeRefresh()
	end, { openWebViewWithResumeRefresh, if FFlagBuildExperienceAdsAndRobuxTelemetry then universeId else nil })

	local onItemActivated = React.useCallback(function(kind)
		if kind == "ads-manager" then
			callback()
		end
	end, { callback })

	local onToggleMenu = React.useCallback(function()
		setIsMenuOpen(function(flag)
			return not flag
		end)
	end, {})

	local onCloseMenu = React.useCallback(function()
		setIsMenuOpen(false)
	end, {})

	local menuItems = React.useMemo(function()
		local v = {
			id = "ads-manager",
			text = adsManager,
			trailing = { iconName = IconName.ArrowUpRightFromSquare },
		}

		return { v }
	end, { adsManager })

	return {
		layoutOrder = data.layoutOrder,
		testId = data.testId or "AdsManagerMenuButton",
		buttonSize = InputSize.Large,
		isMenuOpen = isMenuOpen,
		menuSize = InputSize.Large,
		menuWidth = menuWidth,
		menuItems = menuItems,
		onToggleMenu = onToggleMenu,
		onCloseMenu = onCloseMenu,
		onItemActivated = onItemActivated,
	}
end

return useAdsManagerMenuButtonViewModel