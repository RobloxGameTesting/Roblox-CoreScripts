local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local TelemetryService = game:GetService("TelemetryService")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactAnalyticsCommonGameEvents = require(parent.RoactServiceTags).RoactAnalyticsCommonGameEvents

local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local ContentType = require(parent.UnifiedLogging).ContentType
local Cryo = require(parent.Cryo)
local SquareCollectionGridView = require(ProfilePlatform.BaseComponents.CollectionGridViews.SquareCollectionGridView)

local Enums = require(ProfilePlatform.Common.Enums)
local useRenderExperienceTile = require(ProfilePlatform.Hooks.Tiles.useRenderExperienceTile)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local formatExperienceDetailsForImpressions = require(ProfilePlatform.Hooks.formatExperienceDetailsForImpressions)
local useGenerateImpressionsTag = require(ProfilePlatform.Hooks.useGenerateImpressionsTag)
local useSendItemImpressions = require(ProfilePlatform.Hooks.useSendItemImpressions)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local Types = require(ProfilePlatform.Common.Types)
local AppPage = require(parent.RobloxAppEnums).AppPage

local Foundation = require(parent.Foundation)
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset

local throttlingPercentage = game:DefineFastInt("CommunityProfileAffiliatedExperienceTelemetryThrottlePermyriad", 0)

local function getTextSizeAdjustedSquareExperienceTileHeight(textSizeOffset: number) -- 1 equivalent call inferred from this helper
	return function(x: number): number
		return x + 80 + textSizeOffset * 3
	end
end

local function Experiences(props)
	local experienceDetails = props.experienceDetails

	local textSizeOffset = useTextSizeOffset()
	local textSizeAdjustedSquareExperienceTileHeight = React.useMemo(function()
		return getTextSizeAdjustedSquareExperienceTileHeight(textSizeOffset) -- inferred equivalent call
	end, { textSizeOffset })
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local profileWrapperContext = useProfileWrapperContext()
	local roactService = useRoactService(RoactAnalyticsCommonGameEvents)

	local impressionsTag = useGenerateImpressionsTag(Enums.Components.Experiences)
	local formattedExperienceDetails = React.useMemo(function()
		return formatExperienceDetailsForImpressions(experienceDetails)
	end, { experienceDetails })

	local sendImpressions = useSendItemImpressions(
		formattedExperienceDetails,
		3,
		ContentType.Game,
		props.layoutOrder,
		Enums.Components.Experiences
	)

	local callback = React.useCallback(function(p, positionInComponent: number, value: number?)
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ExperienceOpened, {
			experienceId = p.experienceId,
			positionInComponent = positionInComponent,
		})
		local v = {
			eventName = "communityAffiliatedExperienceClick",
			backends = { "EventIngest" },
			throttlingPercentage = throttlingPercentage,
			lastUpdated = { 25, 6, 5 },
			description = "Event fired from the client every time an experience is clicked from a community profile",
			links = "https://github.rbx.com/Roblox/proto-schemas/pull/6250",
		}
		TelemetryService:LogEvent(v, {
			customFields = {
				community_id = profileWrapperContext.profileId,
				affiliationType = "owner",
				place_id = p.rootPlaceId,
				universe_id = p.experienceId,
			},
		})

		local len = 0
		if experienceDetails then
			len = #experienceDetails
		end

		roactService.reportOpenGameDetailFromProfile(
			p.rootPlaceId,
			positionInComponent,
			len,
			p.experienceId,
			AppPage.ProfilePlatform,
			props.layoutOrder,
			value or 1,
			nil
		)
	end, { profileAnalyticsContext, experienceDetails, roactService, props.layoutOrder })

	local renderItem = useRenderExperienceTile(impressionsTag, "ProfileExperienceTile", callback, true)

	local localization = useLocalization({ title = TextKeys.Experiences })

	if experienceDetails and not Cryo.isEmpty(experienceDetails) then
		return (React.createElement(SquareCollectionGridView, {
			getItemHeight = textSizeAdjustedSquareExperienceTileHeight,
			hideHeaderButton = true,
			maxNumRows = 1,
			items = experienceDetails,
			layoutOrder = props.layoutOrder,
			renderItem = renderItem,
			title = localization.title,
			impressionsTag = impressionsTag,
			sendImpressions = sendImpressions,
			overrides = { numColumns = 3 },
		}))
	end
	return nil
end

return Experiences