local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local LuaAppNavigationContext = require(AppChat.LuaAppNavigationContext)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local ChatLanding = script:FindFirstAncestor("ChatLanding")
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryEvents = require(ChatLanding.ChatLandingTelemetryEvents)

local getAppChatCommunitiesVisualConfig = require(AppChat.Utils.getAppChatCommunitiesVisualConfig)
local Images = UIBlox.App.ImageSet.Images
local IconName = Foundation.Enums.IconName
local DomLocators = require(AppChat.Utils.DomLocators)

local CustomConversationListEntry = require(script.Parent.CustomConversationListEntry)
local CustomConversationListRow = require(script.Parent.CustomConversationListRow.CustomConversationListRow)

local FFlagAppChatUseFoundationCustomConversationListRow = require(AppChat.Flags.FFlagAppChatUseFoundationCustomConversationListRow)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)

function ConversationGroupsEntryContainer(props)
	local appChatCommunitiesVisualConfig = getAppChatCommunitiesVisualConfig()
	local localization = useLocalization({
		groupsText = appChatCommunitiesVisualConfig.label,
		createAndExploreGroupsText = "Feature.SocialTab.Label.CreateAndExploreGroups",
	})
	local luaAppNavigation = React.useContext(LuaAppNavigationContext)
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local entryIcon = Images[appChatCommunitiesVisualConfig.icon]

	local testId
	if FFlagDebugAppChatEnableDomLocators then
		testId = DomLocators.chatLandingConversationListHeader("communities")
	end

	local onActivated = React.useCallback(function()
		telemetry.emit(ChatLandingTelemetryEvents.ChatLandingGroupsBtnClicked, {})

		luaAppNavigation.navigateToGroups()
	end, { telemetry, luaAppNavigation })

	if FFlagAppChatUseFoundationCustomConversationListRow then
		return React.createElement(CustomConversationListRow, {
			entryHeight = props.entryHeight,
			entryIcon = IconName.ThreePeople,
			key = "ConversationGroupsEntry",
			onActivated = onActivated,
			subTitleText = localization.createAndExploreGroupsText,
			titleText = localization.groupsText,
			testId = testId,
		})
	end

	return React.createElement(CustomConversationListEntry, {
		entryHeight = props.entryHeight,
		entryIcon = entryIcon,
		key = "ConversationGroupsEntry",
		onActivated = onActivated,
		subTitleText = localization.createAndExploreGroupsText,
		titleText = localization.groupsText,
		testId = testId,
	})
end

return ConversationGroupsEntryContainer