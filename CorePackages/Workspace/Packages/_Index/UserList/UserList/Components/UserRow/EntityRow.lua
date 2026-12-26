local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local UserRow = require(script.Parent.UserRow)
local ContactRow = require(script.Parent.ContactRow)

local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled
local FFlagUserListClientRowProps = require(parent.SharedFlags).FFlagUserListClientRowProps

local function EntityRow(props)
	local entity = props.entity

	local onActivated = React.useCallback(function()
		if props.onActivated then
			props.onActivated(entity.id, entity.type)
		end
	end, { props.onActivated, entity.id, entity.type })

	local layoutMode
	if props.layoutMode == Enums.LayoutMode.Horizontal then
		layoutMode = Enums.RowLayoutMode.Compact
	else
		layoutMode = Enums.RowLayoutMode.Wide
	end

	if entity.type == Enums.EntityType.Contact then
		return React.createElement(ContactRow, {
			entityId = entity.id,
			analytics = if FFlagUserRowCtaAnalytics then props.analytics else nil,
			analyticsIndex = if FFlagUserRowCtaAnalytics then props.analyticsIndex else nil,
			isSelfProfileCta = if FFlagUserRowCtaAnalytics then props.isSelfProfileCta else nil,
			onCtaActivated = if FFlagUserRowCtaAnalytics then props.onCtaActivated else nil,
			layoutMode = layoutMode,
			onActivated = onActivated,
			layoutOrder = props.layoutOrder,
			primaryCta = props.primaryCta,
			secondaryCta = props.secondaryCta,
			contextualInfo = props.contextualInfo,
			loadingState = props.loadingState,
			trailingContent = props.trailingContent,
			configs = props.configs,
		})
	end
	return React.createElement(UserRow, {
		entityId = entity.id,
		analytics = if FFlagUserRowCtaAnalytics then props.analytics else nil,
		analyticsIndex = if FFlagUserRowCtaAnalytics then props.analyticsIndex else nil,
		isSelfProfileCta = if FFlagUserRowCtaAnalytics then props.isSelfProfileCta else nil,
		onCtaActivated = if FFlagUserRowCtaAnalytics then props.onCtaActivated else nil,
		layoutMode = layoutMode,
		onActivated = onActivated,
		primaryCta = props.primaryCta,
		secondaryCta = props.secondaryCta,
		ctaLoading = if FFlagUserListCtaIntegrationEnabled then props.ctaLoading else nil,
		contextualInfo = props.contextualInfo,
		layoutOrder = props.layoutOrder,
		loadingState = props.loadingState,
		presence = props.presence,
		shouldShowNewIndicator = props.shouldShowNewIndicator,
		trailingContent = props.trailingContent,
		configs = props.configs,
		primaryClientAction = if FFlagUserListClientRowProps then props.primaryClientAction else nil,
		secondaryClientAction = if FFlagUserListClientRowProps then props.secondaryClientAction else nil,
		onClientActionSuccess = if FFlagUserListClientRowProps then props.onClientActionSuccess else nil,
		contextualInfoSource = if FFlagUserListClientRowProps then props.contextualInfoSource else nil,
		rowSize = if FFlagUserListClientRowProps then props.rowSize else nil,
		showToast = if FFlagUserListClientRowProps then props.showToast else nil,
		friendshipOriginSourceType = if FFlagUserListClientRowProps then props.friendshipOriginSourceType else nil,
	})
end

return React.memo(EntityRow)