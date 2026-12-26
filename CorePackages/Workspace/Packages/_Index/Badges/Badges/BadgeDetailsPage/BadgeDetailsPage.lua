local Badges = script:FindFirstAncestor("Badges")
local parent = Badges.Parent

local fetchBadgeDetailsPage = require(script.Parent.fetchBadgeDetailsPage)
local getBadgeDetailsPageKey = require(script.Parent.getBadgeDetailsPageKey)
local BadgeDetailsSheetState = require(script.Parent.BadgeDetailsSheetState)
local Navigation = require(parent.Navigation)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useRouteName = require(parent.Navigation).useRouteName
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local Responsive = require(parent.Responsive)
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local CompositionTags = require(parent.AppComposition).CompositionTags

local setIsBadgeDetailsSheetOpen = BadgeDetailsSheetState.setIsBadgeDetailsSheetOpen
local FFlagSduiPageEntryUseSharedHooks = require(parent.SharedFlags).FFlagSduiPageEntryUseSharedHooks

local function getFromPropsOrNavigationParams(props, key: string) -- 2 equivalent calls inferred from this helper
	local param = props.navigation and props.navigation.getParam("extraProps")
	return props[key] or param and param[key]
end

local function fn(badgeDetailsPageKey: string, p: string): string -- 2 equivalent calls inferred from this helper
	return badgeDetailsPageKey .. "_" .. p
end

local function BadgeDetailsPage(p)
	local tokens = useTokens()
	local badgeId = getFromPropsOrNavigationParams(p, "badgeId") -- inferred equivalent call

	local badgeDetailsPageKey = getBadgeDetailsPageKey(badgeId)

	local pageTimer = React.useMemo(function()
		return getFromPropsOrNavigationParams(p, "pageTimer") or SduiLoadTimer.createLoadTimer("BadgeDetails") -- inferred equivalent call
	end, {})

	local navigation = useNavigation()
	local routeName = useRouteName()
	local isOpen = useNavigationFocus()
	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)

	local onClose = React.useCallback(function()
		if routeName == "BadgeDetails" and isOpen then
			navigation.goBack()
		end
	end, { navigation, routeName, isOpen })

	React.useEffect(function()
		if badgeId then
			fetchBadgeDetailsPage(badgeId, pageTimer)
		end
	end, { badgeId, pageTimer })

	React.useEffect(function()
		setIsBadgeDetailsSheetOpen(not breakpointXOrSmaller and isOpen)

		return function()
			setIsBadgeDetailsSheetOpen(false)
		end
	end, { breakpointXOrSmaller, isOpen })

	local ref = React.useRef(nil)

	local renderUtilities = React.useCallback(function()
		return React.createElement(SduiFeatureEntryPoint, {
			appPage = "BadgeDetails",
			configKey = badgeDetailsPageKey,
			identifier = "badge_details_context_menu",
			AutomaticSize = Enum.AutomaticSize.XY,
			pageTimer = pageTimer,
			shouldDisplayError = false,
			shouldDisplayLoading = false,
		})
	end, { badgeDetailsPageKey, pageTimer })

	if badgeId == nil then
		return nil
	end

	if breakpointXOrSmaller then
		return React.createElement(SduiPageEntryPoint, {
			appPage = "BadgeDetails",
			configKey = badgeDetailsPageKey,
			identifier = FFlagSduiPageEntryUseSharedHooks and "badge_details_feed"
				or fn(badgeDetailsPageKey, "badge_details_feed"), -- inferred equivalent call

			pageTimer = pageTimer,
			renderUtilities = renderUtilities,
			includeNavigationHeaderBar = true,
			contentTag = CompositionTags.ContentRegion.Body,
		})
	end

	return React.createElement(
		Foundation.Sheet.Root,
		{
			snapPoints = { 1 },
			isOpen = isOpen,
			displaySize = Foundation.Enums.DialogSize.Large,
			onClose = onClose,
		},
		{
			Header = React.createElement(
				Foundation.Sheet.Header,
				{ hasCloseAffordance = true },
				{
					ContextMenu = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Right,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						ContextMenuEntryPoint = React.createElement("Frame", {
							LayoutOrder = 1,
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
						}, { EntryPoint = renderUtilities() }),
					}),
				}
			),
			Content = React.createElement(
				Foundation.Sheet.Content,
				{ scrollingFrameRef = ref },
				React.createElement(SduiPageEntryPoint, {
					appPage = "BadgeDetails",
					configKey = badgeDetailsPageKey,
					identifier = FFlagSduiPageEntryUseSharedHooks and "badge_details_feed"
						or fn(badgeDetailsPageKey, "badge_details_feed"), -- inferred equivalent call

					pageTimer = pageTimer,
					includeNavigationHeaderBar = false,
					backgroundStyle = tokens.Color.None,
					disableRootPadding = true,
					scrollingFrameRef = ref,
					snackbarPortalLayoutOrder = 2147483647,
				})
			),
		}
	)
end

return React.memo(BadgeDetailsPage)