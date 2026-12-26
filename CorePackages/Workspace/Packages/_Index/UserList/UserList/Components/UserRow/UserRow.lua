local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SocialCommon = require(parent.SocialCommon)
local convertToFoundationPresenceEnum = SocialCommon.Utils.convertToFoundationPresenceEnum
local Types = require(UserList.Common.Types)
local Enums = require(UserList.Common.Enums)
local useUserDataValues = require(UserList.Hooks.useUserDataValues)
local useRowCtaFromClientActions = require(UserList.Hooks.useRowCtaFromClientActions)
local useContextualInfoFromSource = require(UserList.Hooks.useContextualInfoFromSource)
local BaseRow = require(script.Parent.BaseRow)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local UserProfiles = require(parent.UserProfiles)
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber
local useIsVerified = UserProfiles.Hooks.useIsVerified
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local ContextInfoTypes = Enums.ContextInfoTypes

local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk
local FFlagUserListClientRowProps = require(parent.SharedFlags).FFlagUserListClientRowProps

local function fn() end

local function UserRow(props)
	local userDataValues = useUserDataValues(props.entityId)
	local isRobloxSubscriber
	if FFlagEnableBlackbirdCheck then
		isRobloxSubscriber = useIsRobloxSubscriber(if props.entityId then props.entityId else nil)
	end
	local showInsignia = FFlagTrustedFriendStarEnabled and props.configs ~= nil and props.configs.showInsignia == true

	local isVerified
	if FFlagTrustedFriendStarEnabled then
		isVerified = useIsVerified(if showInsignia then props.entityId else nil)
	end

	local combinedName = if userDataValues.combinedName ~= "" then userDataValues.combinedName else nil

	local v = not props.configs or props.configs.showSubtitle == nil or props.configs.showSubtitle

	local text = if userDataValues.username ~= "" then `@{userDataValues.username}` else nil
	local subtitle = if v then text else nil
	local v2 = not props.configs or props.configs.showPresence == nil or props.configs.showPresence

	local userPresenceType = Foundation.Enums.UserPresence.None
	if v2 and props.presence then
		userPresenceType = convertToFoundationPresenceEnum(props.presence)
	end

	local isTitleLoading
	if props.loadingState and props.loadingState.title ~= nil then
		isTitleLoading = props.loadingState.title
	else
		isTitleLoading = userDataValues.isLoading
	end
	local isSubtitleLoading
	if props.loadingState and props.loadingState.subtitle ~= nil then
		isSubtitleLoading = props.loadingState.subtitle
	else
		isSubtitleLoading = userDataValues.isLoading
	end

	local isContextualInfoLoading
	if FFlagUserListClientRowProps then
		isContextualInfoLoading = props.loadingState and props.loadingState.contextualInfo
			or props.contextualInfo == nil
				and props.contextualInfoSource ~= nil
				and props.contextualInfoSource.type == ContextInfoTypes.Loading
	else
		isContextualInfoLoading = props.loadingState and props.loadingState.contextualInfo
	end
	local contextualInfo
	if props.configs and props.configs.showUsernameAsContextualFallback and not props.contextualInfo then
		contextualInfo = { text = text }
	else
		contextualInfo = props.contextualInfo
	end

	return React.createElement(BaseRow, {
		userId = props.entityId,
		analytics = if FFlagUserRowCtaAnalytics then props.analytics else nil,
		analyticsIndex = if FFlagUserRowCtaAnalytics then props.analyticsIndex else nil,
		isSelfProfileCta = if FFlagUserRowCtaAnalytics then props.isSelfProfileCta else nil,
		onCtaActivated = if FFlagUserRowCtaAnalytics then props.onCtaActivated else nil,
		userPresenceType = userPresenceType,
		title = combinedName,
		subtitle = subtitle,
		layoutMode = props.layoutMode,
		rowSize = if FFlagUserListClientRowProps then props.rowSize else nil,
		onActivated = props.onActivated,
		isTitleLoading = isTitleLoading,
		isSubtitleLoading = isSubtitleLoading,
		isContextualInfoLoading = isContextualInfoLoading,
		contextualInfo = contextualInfo,
		primaryCta = props.primaryCta,
		secondaryCta = props.secondaryCta,
		shouldShowNewIndicator = props.shouldShowNewIndicator,
		ctaLoading = if FFlagUserListCtaIntegrationEnabled then props.ctaLoading else nil,
		trailingContent = props.trailingContent,
		layoutOrder = props.layoutOrder,
		trustedConnectionIndicatorEnabled = (
			not FFlagUserListSurfaceExtensions
			or not props.configs
			or props.configs.showTrustedFriendIndicator ~= false
		)
			and props.layoutMode == Enums.RowLayoutMode.Wide,
		isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
		showInsignia = if FFlagTrustedFriendStarEnabled and showInsignia then true else nil,
		isVerified = if FFlagTrustedFriendStarEnabled and showInsignia then isVerified else nil,
		disableRowActivation =
			if FFlagUserListSurfaceExtensions and props.configs then props.configs.disableRowActivation else nil,

		textTruncation = if FFlagProfilePlatformSeededPymk and props.configs then props.configs.textTruncation else nil,
	})
end

local function UserRowWithContextualInfoSource(props)
	local contextualInfo = useContextualInfoFromSource(props.contextualInfoSource)
	if contextualInfo == nil then
		return React.createElement(UserRow, props)
	end
	local clone = table.clone(props)
	clone.contextualInfo = contextualInfo
	return React.createElement(UserRow, clone)
end

local function renderUserRow(props)
	if props.contextualInfo == nil and props.contextualInfoSource ~= nil then
		return React.createElement(UserRowWithContextualInfoSource, props)
	end
	return React.createElement(UserRow, props)
end

local function UserRowWithClientActions(data)
	local rowCtaFromClientActions = useRowCtaFromClientActions({
		userId = data.entityId,
		primaryClientAction = data.primaryClientAction,
		secondaryClientAction = data.secondaryClientAction,
		onClientActionSuccess = data.onClientActionSuccess,
		showToast = data.showToast or fn,
		friendshipOriginSourceType = data.friendshipOriginSourceType,
	})
	local clone = table.clone(data)
	clone.primaryCta = rowCtaFromClientActions.primaryCta
	clone.secondaryCta = rowCtaFromClientActions.secondaryCta
	return renderUserRow(clone)
end

local function UserRowWithOptionalClientProps(props)
	if props.primaryClientAction ~= nil or props.secondaryClientAction ~= nil then
		return React.createElement(UserRowWithClientActions, props)
	end
	return renderUserRow(props)
end

return if FFlagUserListClientRowProps then React.memo(UserRowWithOptionalClientProps) else React.memo(UserRow)