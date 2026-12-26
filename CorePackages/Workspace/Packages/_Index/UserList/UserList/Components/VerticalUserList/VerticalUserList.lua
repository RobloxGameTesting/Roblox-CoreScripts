local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local VirtualizedList = require(parent.VirtualizedList)
local FlatList = VirtualizedList.FlatList
local Types = require(UserList.Common.Types)
local Enums = require(UserList.Common.Enums)

local useEntities = require(UserList.Hooks.useEntities)
local useEntitySelectionHandler = require(UserList.Hooks.useEntitySelectionHandler)
local useRenderEntity = require(UserList.Hooks.useRenderEntity)
local useFixedRowLayout = require(UserList.Hooks.useFixedRowLayout)

local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagUserListRowSelectionOriginSource = require(UserList.Flags.FFlagUserListRowSelectionOriginSource)
local FFlagUserListDisableVirtualizationConfig = require(UserList.Flags.FFlagUserListDisableVirtualizationConfig)
local FFlagUserListFixedRowHeightConfig = require(parent.SharedFlags).FFlagUserListFixedRowHeightConfig

local Cta = if FFlagUserListCtaIntegrationEnabled then require(UserList.Cta) else nil

local v = {
	BackgroundTransparency = 1,
	ScrollBarThickness = 0,
	BorderSizePixel = 0,
}

local joined = Cryo.Dictionary.join(v, { Selectable = false })

local contentContainerStyle = { BackgroundTransparency = 1 }

local function keyExtractor(p, _)
	return p
end

local function VerticalUserList(props)
	local entities = useEntities(props.entities)
	local onActivated = useEntitySelectionHandler(
		props.onRowSelected,
		if FFlagUserListRowSelectionOriginSource then props.rowSelectionConfig else nil
	)

	local result = React.useMemo(function()
		if props.initialRowCount and props.initialRowCount < #props.entities then
			local entities = {}
			for i = 1, props.initialRowCount do
				table.insert(entities, props.entities[i])
			end
			return entities
		end
		return props.entities
	end, { props.entities, props.initialRowCount })

	local list = React.useMemo(function()
		local result2 = {}
		for _, v in result do
			table.insert(result2, v.id)
		end
		return result2
	end, { result })

	local renderEntity = useRenderEntity({
		entitiesMap = entities.entitiesMap,
		onActivated = onActivated,
		renderRow = props.renderRow,
		configs = props.configs,
		layoutMode = Enums.LayoutMode.Vertical,
		firstRowRef = if FFlagUserListSurfaceExtensions then props.firstRowRef else nil,
	})

	local fixedRowLayout = if FFlagUserListFixedRowHeightConfig
		then useFixedRowLayout(
			props.configs ~= nil and props.configs.fixedRowHeight == true,
			if props.ListHeaderComponent then true else false
		)
		else nil

	local renderItem = React.useCallback(function(p)
		return renderEntity(
			p.item,
			p.index,
			if FFlagUserListFixedRowHeightConfig and fixedRowLayout then fixedRowLayout.itemSize else nil
		)
	end, { renderEntity, if FFlagUserListFixedRowHeightConfig then fixedRowLayout else nil })

	if #props.entities == 0 then
		return nil
	end

	if props.isScrollEnabled then
		return React.createElement(View, {
			tag = "size-full-0 fill",
			LayoutOrder = props.layoutOrder,
		}, {
			List = React.createElement(FlatList, {
				data = list,
				renderItem = renderItem,
				keyExtractor = keyExtractor,
				windowSize = 3,
				initialNumToRender = 10,
				onEndReachedThreshold = 2,
				disableVirtualization = if FFlagUserListDisableVirtualizationConfig and props.configs and props.configs.disableVirtualization
					then true
					else nil,

				getItemLayout =
					if FFlagUserListFixedRowHeightConfig and fixedRowLayout then fixedRowLayout.getItemLayout else nil,

				onEndReached = if FFlagUserListSurfaceExtensions then props.onEndReached else nil,
				style = if FFlagUserListSurfaceExtensions and props.configs and props.configs.disableRowActivation
					then joined
					else v,

				contentContainerStyle = contentContainerStyle,
				ListHeaderComponent = if FFlagUserListFixedRowHeightConfig and fixedRowLayout and props.ListHeaderComponent
					then React.createElement(View, {
						tag = "size-full-0 auto-y",
						onAbsoluteSizeChanged = fixedRowLayout.onHeaderSizeChanged,
					}, { Header = props.ListHeaderComponent })
					else props.ListHeaderComponent,
				ListFooterComponent = props.ListFooterComponent,
			}),
		})
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y col gap-xxsmall",
		LayoutOrder = props.layoutOrder,
	}, {
		EntityRows = React.createElement(
			React.Fragment,
			{},
			unpack(React.useMemo(function()
				local children = {}
				for layoutOrder, key in ipairs(list) do
					children[layoutOrder] = React.createElement(View, {
						key = key,
						tag = "size-full-0 auto-y",
						LayoutOrder = layoutOrder,
					}, { Content = renderEntity(key, layoutOrder) })
				end
				return children
			end, { list, renderEntity }))
		),
	})
end

local function VerticalUserListWithCta(props)
	if Cta ~= nil and props.ctaConfig ~= nil then
		return React.createElement(Cta.CtaRenderRowBridge, {
			ctaConfig = props.ctaConfig,
			renderRow = props.renderRow,
			render = function(renderRow)
				local clone = table.clone(props)
				clone.renderRow = renderRow
				return React.createElement(VerticalUserList, clone)
			end,
		})
	end

	return React.createElement(VerticalUserList, props)
end

return if FFlagUserListCtaIntegrationEnabled then VerticalUserListWithCta else VerticalUserList