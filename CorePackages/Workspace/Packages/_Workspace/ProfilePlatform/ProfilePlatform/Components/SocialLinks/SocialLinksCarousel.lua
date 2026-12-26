local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local TelemetryService = game:GetService("TelemetryService")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local CollectionViews = require(parent.CollectionViews)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppLinking = require(parent.RoactServiceTags).AppLinking
local useLocalization = require(parent.Localization).Hooks.useLocalization

local SocialLinkTile = require(ProfilePlatform.Components.SocialLinks.SocialLinkTile)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local sendSocialLinkClickEvent = require(parent.DiscoveryAnalytics).Events.sendSocialLinkClickEvent

local CollectionCarousel = CollectionViews.CollectionCarousel
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local CollectionItemSize = CollectionViewTypes.CollectionItemSize

local FFlagLuaAppAddSocialLinkClickTelemetryToEdp = require(parent.SharedFlags).FFlagLuaAppAddSocialLinkClickTelemetryToEdp
local FFlagProfileSocialLinkClickNumericId = require(ProfilePlatform.Flags.FFlagProfileSocialLinkClickNumericId)

local throttlingPercentage = if FFlagLuaAppAddSocialLinkClickTelemetryToEdp
	then nil
	else game:DefineFastInt("SocialLinkClickTelemetryThrottlePermyriad", 0)

local function SocialLinksCarousel(p)
	local profileWrapperContext = useProfileWrapperContext()
	local openLeaveRobloxAlertUIBlox = profileWrapperContext.navigateTo.openLeaveRobloxAlertUIBlox
	local closeLeaveRobloxAlert = profileWrapperContext.navigateTo.closeLeaveRobloxAlert
	local roactService = useRoactService(AppLinking)
	local state, containerRef = React.useState(nil)
	local ref = React.useRef(nil)
	local localization = useLocalization({ title = TextKeys.SocialMedia })
	local sideMargin, v = useDynamicSizeMargin()
	local v2 = { sideMargin = sideMargin }
	local collectionLayoutParams = useCollectionLayoutParams(CollectionItemSize.XSmall, state, true, v2)

	local getItemHeight = React.useCallback(function(x: number)
		return x + 36
	end, {})

	local function fn(social_link_type, social_link_url) -- 1 equivalent call inferred from this helper
		return function()
			if FFlagLuaAppAddSocialLinkClickTelemetryToEdp then
				sendSocialLinkClickEvent({
					assignment_id = if FFlagProfileSocialLinkClickNumericId
						then tonumber(profileWrapperContext.profileId) or 0
						else profileWrapperContext.profileId,
					assignment_type = "group",
					social_link_type = social_link_type,
					social_link_url = social_link_url,
					social_link_display_type = "badge",
				})
			else
				local v = {
					eventName = "socialLinkClickEvent",
					backends = { "EventIngest" },
					throttlingPercentage = throttlingPercentage,
					lastUpdated = { 25, 5, 20 },
					description = "Event fired from the client every time a social link is clicked",
					links = "https://github.rbx.com/Roblox/proto-schemas/blob/master/production/eventstream/usercommunities/social_link_click_event.proto",
				}
				TelemetryService:LogEvent(v, {
					customFields = {
						assignment_id = profileWrapperContext.profileId,
						assignment_type = "group",
						social_link_type = social_link_type,
						social_link_url = social_link_url,
						social_link_display_type = "badge",
					},
				})
			end
			if roactService then
				roactService:openURL(social_link_url):andThen(function(p)
					if p == false then
						roactService:openURL(social_link_url)
					end
				end)
			end

			if closeLeaveRobloxAlert then
				closeLeaveRobloxAlert()
			end
		end
	end

	local callback = React.useCallback(function(p)
		return function()
			if openLeaveRobloxAlertUIBlox and roactService and p.url then
				local result = fn(p.key, p.url) -- inferred equivalent call
				openLeaveRobloxAlertUIBlox(result)
			end
		end
	end, { openLeaveRobloxAlertUIBlox, roactService })

	local renderItem = React.useCallback(function(props, layoutOrder, _)
		return React.createElement(SocialLinkTile, {
			name = props.name,
			icon = props.logo,
			tileSize = 80,
			onActivated = callback(props),
			layoutOrder = layoutOrder,
		}), props.key
	end, { callback })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = p.layoutOrder,
		[React.Change.AbsoluteSize] = v,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 0),
			PaddingRight = UDim.new(0, 0),
		}),

		CollectionCarousel = React.createElement(CollectionCarousel, {
			containerRef = containerRef,
			scrollingFrameRef = ref,
			LayoutOrder = 1,
			title = localization.title,
			items = p.items,
			renderItem = renderItem,
			getItemHeight = getItemHeight,
			numColumns = collectionLayoutParams.numColumns,
			fractionalItemAmount = collectionLayoutParams.fractionalItemAmount,
			columnGap = collectionLayoutParams.columnGap,
			sideMargin = collectionLayoutParams.sideMargin,
			maxItemsToShow = collectionLayoutParams.maxTilesToShow,
			thresholdFromEnd = collectionLayoutParams.loadMoreThreshold,
		}),
	})
end

return SocialLinksCarousel