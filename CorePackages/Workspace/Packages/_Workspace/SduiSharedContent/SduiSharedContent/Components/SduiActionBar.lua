local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local View = Foundation.View
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local function SduiActionBar(props)
	if props.items == nil or #props.items == 0 then
		return nil
	end

	local children = {}
	for layoutOrder, componentConfig in props.items do
		local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)
		children["item_" .. tostring(layoutOrder)] = React.createElement(sduiComponentWrapper, {
			componentConfig = componentConfig,
			sduiContext = props.sduiContext,
			extraLocalProps = { layoutOrder = layoutOrder },
		})
	end

	if props.footer == nil then
		return React.createElement(View, {
			tag = props.rowTag or "row size-full-0 auto-y gap-small",
			size = props.size,
			anchorPoint = props.anchorPoint,
			position = props.position,
			LayoutOrder = props.layoutOrder,
			testId = props.testId,
		}, children)
	end

	local itemsRow = React.createElement(View, {
		tag = props.rowTag or "row size-full-0 auto-y gap-small",
		layoutOrder = 1,
	}, children)

	return React.createElement(View, {
		tag = props.wrapperTag or "col size-full-0 auto-y gap-small",
		size = props.size,
		anchorPoint = props.anchorPoint,
		position = props.position,
		LayoutOrder = props.layoutOrder,
		testId = props.testId,
	}, {
		ItemsRow = itemsRow,
		Footer = props.footer,
	})
end

return React.memo(SduiActionBar)