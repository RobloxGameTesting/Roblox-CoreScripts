local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ActionText = require(Package.Components.Common.ActionText)
local ControlActionRow = require(Package.Components.Common.ControlActionRow)
local TouchControlIcon = require(script.Parent.TouchControlIcon)

local function TouchControlList(props)
	local tokens = Foundation.Hooks.useTokens()
	local showIconBackground = props.showIconBackground ~= false
	local children = {}
	for layoutOrder, control in ipairs(props.controls) do
		children[control.id] = React.createElement(ControlActionRow, {
			textVariant = props.textVariant or "label-small",
			actionLabels = {
				{ label = control.label, disabled = control.disabled },
			},
			layoutOrderReversed = props.layoutOrderReversed,
			layoutOrder = layoutOrder,
			iconWidth = tokens.Size.Size_500,
			testId = "TouchActionText-" .. control.id,
			icon = React.createElement(TouchControlIcon, {
				name = control.icon,
				assetId = control.assetId,
				diameter = tokens.Size.Size_500,
				iconDiameter = if showIconBackground then tokens.Size.Size_300 else tokens.Size.Size_500,
				disabled = control.disabled,
				showBackground = showIconBackground,
				LayoutOrder = if props.layoutOrderReversed then 1 else 2,
				testId = "TouchActionIcon-" .. control.id,
			}),
		})
	end

	return React.createElement(Foundation.View, { tag = "col gap-small size-full-0 auto-y" }, children)
end
return React.memo(TouchControlList)