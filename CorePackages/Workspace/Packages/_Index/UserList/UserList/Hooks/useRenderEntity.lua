local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Types = require(UserList.Common.Types)
local EntityRow = require(UserList.Components.UserRow).EntityRow

local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagUserListClientRowProps = require(parent.SharedFlags).FFlagUserListClientRowProps

local function useRenderEntity(data)
	local onActivated = data.onActivated
	local renderRow = data.renderRow
	local entitiesMap = data.entitiesMap
	local configs = data.configs
	local layoutMode = data.layoutMode
	local firstRowRef = if FFlagUserListSurfaceExtensions then data.firstRowRef else nil

	local callback = React.useCallback(
		function(key: string, layoutOrder: number, size: UDim2?)
			local entity = entitiesMap[key]

			if not entity then
				return nil
			end

			if renderRow then
				local function fn(props)
					local onActivated2 = if props.onRowActivated
						then function()
							props.onRowActivated(entity.id, entity.type, layoutOrder)
						end
						else onActivated

					return React.createElement(View, {
						tag = "size-full-full",
						Size = size,
						LayoutOrder = layoutOrder,
						ref = if FFlagUserListSurfaceExtensions and layoutOrder == 1 then firstRowRef else nil,
					}, {
						React.createElement(EntityRow, {
							entity = entity,
							analytics = if FFlagUserRowCtaAnalytics then props.analytics else nil,
							analyticsIndex = if FFlagUserRowCtaAnalytics then layoutOrder else nil,
							isSelfProfileCta = if FFlagUserRowCtaAnalytics then props.isSelfProfileCta else nil,

							onCtaActivated = if FFlagUserRowCtaAnalytics then props.onCtaActivated else nil,

							onActivated = onActivated2,
							primaryCta = props.primaryCta,
							secondaryCta = props.secondaryCta,
							ctaLoading = if FFlagUserListCtaIntegrationEnabled then props.ctaLoading else nil,

							contextualInfo = props.contextualInfo,
							loadingState = props.loadingState,
							presence = props.presence,
							shouldShowNewIndicator = props.shouldShowNewIndicator,
							trailingContent = props.trailingContent,
							configs = configs,
							layoutMode = layoutMode,
							primaryClientAction = if FFlagUserListClientRowProps then props.primaryClientAction else nil,

							secondaryClientAction =
								if FFlagUserListClientRowProps then props.secondaryClientAction else nil,

							onClientActionSuccess =
								if FFlagUserListClientRowProps then props.onClientActionSuccess else nil,

							contextualInfoSource =
								if FFlagUserListClientRowProps then props.contextualInfoSource else nil,

							rowSize = if FFlagUserListClientRowProps then props.rowSize else nil,
							showToast = if FFlagUserListClientRowProps then props.showToast else nil,
							friendshipOriginSourceType =
								if FFlagUserListClientRowProps then props.friendshipOriginSourceType else nil,
						}),
					})
				end

				return (renderRow(fn, entity, layoutOrder))
			end

			return (React.createElement(View, {
				tag = "size-full-full",
				Size = size,
				LayoutOrder = layoutOrder,
				ref = if FFlagUserListSurfaceExtensions and layoutOrder == 1 then firstRowRef else nil,
			}, {
				React.createElement(EntityRow, {
					entity = entity,
					onActivated = onActivated,
					configs = configs,
					layoutMode = layoutMode,
				}),
			}))
		end,
		{
			onActivated,
			renderRow,
			entitiesMap,
			configs,
			layoutMode,
			if FFlagUserListSurfaceExtensions then firstRowRef else nil,
		}
	)

	return callback
end

return useRenderEntity