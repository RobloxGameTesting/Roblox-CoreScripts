local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View

local function SduiSubscriptionCell(props)
	return React.createElement(View, {
		tag = if props.tag
			then props.tag
			else "col size-full-0 auto-y gap-medium padding-medium bg-surface-100 radius-medium",
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		ZIndex = props.zIndex,
		Active = props.onActivated ~= nil,
		onActivated = props.onActivated,
		selection = { Selectable = false },
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		testId = props.testId,
	}, {
		ContentRowSlot = if props.contentRowComponent
			then React.createElement(View, {
				LayoutOrder = 1,
				tag = if props.contentRowSlotTag then props.contentRowSlotTag else "size-full-0 auto-y",
			}, props.contentRowComponent)
			else nil,

		ButtonSlot = if props.buttonComponent
			then React.createElement(View, {
				LayoutOrder = 2,
				tag = if props.buttonSlotTag then props.buttonSlotTag else "size-full-0 auto-y",
			}, props.buttonComponent)
			else nil,
	})
end

return React.memo(SduiSubscriptionCell)