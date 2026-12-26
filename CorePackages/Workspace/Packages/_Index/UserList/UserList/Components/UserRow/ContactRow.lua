local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local Types = require(UserList.Common.Types)
local Enums = require(UserList.Common.Enums)
local BaseRow = require(script.Parent.BaseRow)
local useContactsData = require(UserList.Hooks.useContactsData)

local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local function ContactRow(props)
	local contactsData = useContactsData(props.entityId)
	if contactsData == nil then
		return nil
	end

	local isTitleLoading
	if props.loadingState and props.loadingState.title ~= nil then
		isTitleLoading = props.loadingState.title
	else
		isTitleLoading = contactsData.isLoading
	end
	local contextualInfo = props.loadingState and props.loadingState.contextualInfo

	return React.createElement(BaseRow, {
		avatarThumbnailUrl = contactsData.avatarThumbnailUrl,
		analytics = if FFlagUserRowCtaAnalytics then props.analytics else nil,
		analyticsIndex = if FFlagUserRowCtaAnalytics then props.analyticsIndex else nil,
		analyticsTargetId = if FFlagUserRowCtaAnalytics then props.entityId else nil,
		isSelfProfileCta = if FFlagUserRowCtaAnalytics then props.isSelfProfileCta else nil,
		onCtaActivated = if FFlagUserRowCtaAnalytics then props.onCtaActivated else nil,
		title = contactsData.name,
		layoutMode = props.layoutMode,
		onActivated = props.onActivated,
		isTitleLoading = isTitleLoading,
		isContextualInfoLoading = contextualInfo,
		contextualInfo = props.contextualInfo,
		primaryCta = props.primaryCta,
		secondaryCta = props.secondaryCta,
		trailingContent = props.trailingContent,
		layoutOrder = props.layoutOrder,
		disableRowActivation =
			if FFlagUserListSurfaceExtensions and props.configs then props.configs.disableRowActivation else nil,

		textTruncation = if FFlagProfilePlatformSeededPymk and props.configs then props.configs.textTruncation else nil,
	})
end

return React.memo(ContactRow)