local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Enums = require(UserList.Common.Enums)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Types = require(UserList.Common.Types)
local UserListHeader = require(UserList.Components.UserListHeader)

local UserListFooter = require(UserList.Components.UserListFooter)
local VerticalUserList = require(script.Parent.VerticalUserList)

local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagUserListRowSelectionOriginSource = require(UserList.Flags.FFlagUserListRowSelectionOriginSource)

local function VerticalUserListSection(props)
	local element
	if props.header then
		element = React.createElement(View, {
			tag = "size-full-0 auto-y padding-bottom-small",
			LayoutOrder = if not props.isScrollEnabled then 1 else nil,
		}, {
			HeaderContent = React.createElement(UserListHeader, props.header),
		})
	end

	local element2
	if props.hasMore and props.onLoadMore then
		element2 = React.createElement(View, {
			tag = "size-full-0 auto-y padding-top-large",
			LayoutOrder = if not props.isScrollEnabled then 3 else nil,
		}, {
			FooterContent = React.createElement(UserListFooter, {
				hasMore = props.hasMore,
				onLoadMore = props.onLoadMore,
			}),
		})
	end

	if #props.entities == 0 then
		return nil
	end

	if props.isScrollEnabled then
		return React.createElement(VerticalUserList, {
			entities = props.entities,
			initialRowCount = props.initialRowCount,
			onRowSelected = props.onRowSelectedOverride,
			rowSelectionConfig = if FFlagUserListRowSelectionOriginSource then props.rowSelectionConfig else nil,
			ListHeaderComponent = element,
			ListFooterComponent = element2,
			renderRow = props.renderRow,
			ctaConfig = if FFlagUserListCtaIntegrationEnabled then props.ctaConfig else nil,
			layoutOrder = props.layoutOrder,
			configs = props.configs,
			isScrollEnabled = true,
			onEndReached = if FFlagUserListSurfaceExtensions then props.onEndReached else nil,
			firstRowRef = if FFlagUserListSurfaceExtensions then props.firstRowRef else nil,
		})
	end

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		Header = element,
		List = React.createElement(VerticalUserList, {
			entities = props.entities,
			initialRowCount = props.initialRowCount,
			onRowSelected = props.onRowSelectedOverride,
			rowSelectionConfig = if FFlagUserListRowSelectionOriginSource then props.rowSelectionConfig else nil,
			renderRow = props.renderRow,
			ctaConfig = if FFlagUserListCtaIntegrationEnabled then props.ctaConfig else nil,
			layoutOrder = 2,
			configs = props.configs,
			isScrollEnabled = false,
			firstRowRef = if FFlagUserListSurfaceExtensions then props.firstRowRef else nil,
		}),
		Footer = element2,
	})
end

return VerticalUserListSection