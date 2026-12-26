local Badges = script:FindFirstAncestor("Badges")
local parent = Badges.Parent

local Navigation = require(parent.Navigation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local AppComposition = require(parent.AppComposition)
local CompositionTags = AppComposition.CompositionTags
local FFlagSplitPaneBadgesSeeAllSupportRegion = require(parent.SharedFlags).FFlagSplitPaneBadgesSeeAllSupportRegion

local paneHostContext =
	if FFlagSplitPaneBadgesSeeAllSupportRegion then require(parent.SplitPane).PaneHostContext else nil

local fetchBadgesSeeAllPageIfNeeded = require(Badges.BadgesSeeAllPage.fetchBadgesSeeAllPageIfNeeded)
local getBadgesSeeAllPageKey = require(Badges.BadgesSeeAllPage.getBadgesSeeAllPageKey)

local function getFromPropsOrNavigationParams(props, key: string) -- 2 equivalent calls inferred from this helper
	return props[key] or props.navigation and props.navigation.getParam(key)
end

local function BadgesSeeAllPage(p)
	local universeId = getFromPropsOrNavigationParams(p, "universeId") -- inferred equivalent call
	local badgesSeeAllPageKey = getBadgesSeeAllPageKey(universeId)
	local localization = useLocalization({ pageTitle = "CommonUI.Features.Label.Badges" })
	local paneHost = if FFlagSplitPaneBadgesSeeAllSupportRegion then React.useContext(paneHostContext) else nil

	local pageTimer = React.useMemo(function()
		return getFromPropsOrNavigationParams(p, "pageTimer") or SduiLoadTimer.createLoadTimer("BadgesSeeAll") -- inferred equivalent call
	end, { badgesSeeAllPageKey })

	React.useEffect(function()
		if universeId then
			fetchBadgesSeeAllPageIfNeeded(universeId, pageTimer)
		end
	end, { universeId, pageTimer })

	local refresh = React.useCallback(function()
		if universeId then
			local loadTimer = SduiLoadTimer.createLoadTimer("BadgesSeeAll")
			loadTimer.start("refresh")
			fetchBadgesSeeAllPageIfNeeded(universeId, loadTimer, true)
		end
	end, { universeId })

	if universeId == nil then
		return nil
	end

	return React.createElement(SduiPageEntryPoint, {
		appPage = "BadgesSeeAll",
		configKey = badgesSeeAllPageKey,
		pageTimer = pageTimer,
		includeNavigationHeaderBar = true,
		navButtonType = FFlagSplitPaneBadgesSeeAllSupportRegion
			and paneHost ~= nil
			and paneHost.isHostCloseVisible
			and "none"
			or nil,

		pageTitle = localization.pageTitle,
		refresh = refresh,
		contentTag = CompositionTags.ContentRegion.Body,
	})
end

return React.memo(BadgesSeeAllPage)