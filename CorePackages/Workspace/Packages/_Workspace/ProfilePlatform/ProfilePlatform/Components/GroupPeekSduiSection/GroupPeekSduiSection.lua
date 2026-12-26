local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Promise = require(parent.Promise)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin

local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local useComponentConfig = SduiSharedUtilities.useComponentConfig
local usePublishContainerWidth = SduiSharedUtilities.usePublishContainerWidth

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)

local FFlagGroupPeekEngagementTelemetry = require(parent.SharedFlags).FFlagGroupPeekEngagementTelemetry
local FFlagGroupSduiPublishContainerWidth = require(parent.SharedFlags).FFlagGroupSduiPublishContainerWidth

local GroupPeekSdui
local function getGroupPeekSdui() -- 3 equivalent calls inferred from this helper
	if GroupPeekSdui == nil then
		GroupPeekSdui = require(parent.GroupPeekSdui)
	end
	return GroupPeekSdui
end

local function getIdentifier(groupPeekSdui, section: string) -- 1 equivalent call inferred from this helper
	if section == Enums.Components.Announcements then
		return groupPeekSdui.Identifiers.Announcement
	end
	return groupPeekSdui.Identifiers.ForumsDiscovery
end

local function ContainerWidthFrame(props)
	local ref = usePublishContainerWidth(props.configKey)
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ref = ref,
	}, props.children)
end

local function SectionEntry(props)
	local groupPeekSdui = getGroupPeekSdui() -- inferred equivalent call
	local configKey = groupPeekSdui.getConfigKey(props.groupId)

	local identifier = getIdentifier(groupPeekSdui, props.section) -- inferred equivalent call
	local componentConfig = useComponentConfig(configKey, identifier)

	local additionalAnalyticsData = if FFlagGroupPeekEngagementTelemetry
		then React.useMemo(function()
			return {
				sessionId = props.sessionId,
				groupId = tonumber(props.groupId),
				locationTab = "peek",
				pageRoute = "/peek",
				channel = "communityPeekView",
				collectionPosition = props.layoutOrder,
			}
		end, { props.sessionId, props.groupId, props.layoutOrder })
		else nil

	if componentConfig == nil then
		return nil
	end

	local sdui = React.createElement(SduiFeatureEntryPoint, {
		appPage = groupPeekSdui.AppPage,
		configKey = configKey,
		identifier = identifier,
		shouldDisplayLoading = false,
		shouldDisplayError = false,
		LayoutOrder = 1,
		additionalAnalyticsData = additionalAnalyticsData,
	})

	return React.createElement(HorizontalPageMargin, {
		size = UDim2.new(1, 0, 0, 0),
		backgroundTransparency = 1,
		layoutOrder = props.layoutOrder,
		useAutomaticSizing = true,
	}, {
		Sdui = if FFlagGroupSduiPublishContainerWidth
			then React.createElement(ContainerWidthFrame, { configKey = configKey }, { Sdui = sdui })
			else sdui,
	})
end

local function GroupPeekSduiSection(props)
	local profileWrapperContext = useProfileWrapperContext()

	local profileId = profileWrapperContext.profileId

	local isDirectional = usePreferredInput() == Responsive.Input.Directional

	local flag = not isDirectional and profileId ~= nil and profileId ~= ""

	local callback = React.useCallback(function(flag: boolean)
		Promise.try(function()
			return getGroupPeekSdui().fetchGroupPeekPage(profileId, flag) -- inferred equivalent call
		end):catch(function() end)
	end, { profileId })

	React.useEffect(function()
		if not flag then
			return
		end
		getGroupPeekSdui().registerGroupAnnouncementActions() -- inferred equivalent call
		callback(false)
	end, { flag, callback })

	if not flag then
		return nil
	end

	return React.createElement(React.Fragment, nil, {
		NavEvents = React.createElement(RoactNavigation.NavigationEvents, {
			onDidFocus = function()
				callback(true)
			end,
		}),
		Section = React.createElement(SectionEntry, {
			groupId = profileId,
			layoutOrder = props.layoutOrder,
			section = props.section,
			sessionId = profileWrapperContext.profileSessionId,
		}),
	})
end

return React.memo(GroupPeekSduiSection)