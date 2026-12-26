local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ReactOtter = require(parent.ReactOtter)

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)

local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)
local IconTextButton = require(AvatarExperienceControlBar.Components.Buttons.IconTextButton)
local ColorTextButton = require(AvatarExperienceControlBar.Components.Buttons.ColorTextButton)

local defineFastFlag = game:DefineFastFlag("AXDisableControlBarMenuAnimation", false)

local options = {
	dampingRatio = 1,
	frequency = 5,
}

local function IconTextMenu(props)
	local semanticTokens = useSemanticTokens()

	local x, setX = React.useBinding(0)
	local y, fn = ReactOtter.useAnimatedBinding(0)
	local hasItems = #props.items > 0

	local ref = React.useRef(nil)

	local radius = props.radius or semanticTokens.defaultIconTextMenuRadius

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local absoluteSize = guiObject.AbsoluteSize
		setX(absoluteSize.X)
		fn(ReactOtter.spring(if hasItems then absoluteSize.Y else 0, options))
	end, { hasItems })

	local children = React.useMemo(function()
		local children = {}
		for layoutOrder, item in props.items do
			if item.type == "icon" then
				children[`IconTextMenuItem-{item.id}`] = React.createElement(IconTextButton, {
					icon = item.icon,
					text = item.text,
					iconSize = item.iconSize,
					disabled = item.disabled,
					onActivated = function()
						if props.onItemActivated then
							props.onItemActivated(item.id)
						end
						if item.onActivated then
							item.onActivated()
						end
					end,
					Visible = item.visible,
					LayoutOrder = layoutOrder,
				})
			elseif item.type == "color" then
				children[`IconTextMenuItem-{item.id}`] = React.createElement(ColorTextButton, {
					colors = item.colors,
					colorSize = item.colorSize,
					size = item.size,
					text = item.text,
					disabled = item.disabled,
					onActivated = function()
						if props.onItemActivated then
							props.onItemActivated(item.id)
						end
						if item.onActivated then
							item.onActivated()
						end
					end,
					Visible = item.visible,
					LayoutOrder = layoutOrder,
				})
			end
		end
		return children
	end, { props.items, props.onItemActivated })

	return React.createElement(Foundation.View, {
		tag = "clip",
		Name = "IconTextMenu-Animation-Container",
		Size = if defineFastFlag
			then nil
			else React.joinBindings({ X = x, Y = y }):map(function(vector)
				return UDim2.fromOffset(vector.X, math.round(vector.Y))
			end),
		AutomaticSize = if defineFastFlag then Enum.AutomaticSize.XY else nil,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
	}, {
		MenuContent = if #props.items > 0
			then React.createElement(Foundation.View, {
				tag = "auto-xy clip col clip padding-xsmall gap-xsmall",
				backgroundStyle = semanticTokens.menuBackgroundStyle,
				cornerRadius = UDim.new(0, radius),
				ref = ref,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, children)
			else nil,
	})
end

return IconTextMenu