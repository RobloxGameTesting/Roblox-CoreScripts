local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local View = require(Foundation.Components.View)
local useScaledValue = require(Foundation.Utility.useScaledValue)

local useBindable = require(Foundation.Utility.useBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ControlState = require(Foundation.Enums.ControlState)
local Radius = require(Foundation.Enums.Radius)

local Types = require(Foundation.Components.Types)

local InputSize = require(Foundation.Enums.InputSize)

local BaseMenuContext = require(script.Parent.BaseMenuContext)
local BaseMenuScrollContainer = require(script.Parent.BaseMenuScrollContainer)
local useSubmenuHover = require(script.Parent.useSubmenuHover)

local DeclarativeBaseMenuContent = require(script.Parent.DeclarativeBaseMenuContent)

local v = { size = InputSize.Medium }

local byRadius = {
	[Radius.Small] = "radius-small",
	[Radius.Medium] = "radius-medium",
}

local function BaseMenu(p, ref)
	local visible, setVisible = React.useBinding(false)
	local clone = table.clone(v)
	clone.Visible = visible

	local result = withDefaults(p, clone)
	local width = useBindable(result.width)
	local maxHeight = useBindable(result.maxHeight)
	local scaledValue = useScaledValue(260)
	local scaledValue2 = useScaledValue(320)
	local hasLeading, setHasLeading = React.useState(false)
	local submenuHover = useSubmenuHover()
	React.useEffect(function()
		task.delay(0, function()
			setVisible(true)
		end)
	end, {})

	local setHasLeading2 = React.useCallback(function()
		setHasLeading(true)
	end, {})

	if Flags.FoundationPopoverPluginSettleRenders then
		local hasOpenPath = #submenuHover.openPath > 0
		React.useEffect(function()
			if result.isOpen == false and hasOpenPath then
				submenuHover.reset()
			end
		end, { result.isOpen, hasOpenPath, submenuHover.reset })
	end

	local result2 = React.useMemo(function()
		return width:map(function(udim: UDim?)
			if udim then
				return udim.Offset
			elseif Flags.FoundationBaseMenuContentSizing then
				return 0
			end
			return scaledValue
		end)
	end, { width, scaledValue })

	local autoSize = React.useMemo(function()
		return width:map(function(udim: UDim?): boolean
			if Flags.FoundationBaseMenuContentSizing then
				return not udim or result.couldGrow == true
			end
			return not udim or result.couldGrow == true and udim.Offset < scaledValue2
		end)
	end, { width, scaledValue2, result.couldGrow })

	local sizeConstraint = React.useMemo(function()
		return {
			MinSize = React.joinBindings({ autoSize, result2 }):map(function(list): Vector2?
				local item = list[1]
				local x = list[2]
				if not item then
					return nil
				end
				if Flags.FoundationBaseMenuContentSizing and x == 0 then
					return nil
				end
				return Vector2.new(x, 0)
			end),
			MaxSize = if Flags.FoundationBaseMenuContentSizing
				then nil
				else autoSize:map(function(value)
					return if value then Vector2.new(scaledValue2, math.huge) else nil
				end),
		}
	end, { autoSize, result2, scaledValue2 })

	local children = result.children
	if not children and result.items then
		children = React.createElement(DeclarativeBaseMenuContent, {
			items = result.items,
			size = result.size,
		})
	end

	local v2 = if result.radius ~= nil then byRadius[result.radius] else ""

	local value = React.useMemo(
		function()
			return {
				onActivated = result.onActivated,
				onNestedLeafActivated = result.onNestedLeafActivated,
				size = result.size,
				hasLeading = hasLeading,
				setHasLeading = setHasLeading2,
				hoverOpenPath = submenuHover.openPath,
				hoverOpenAtDepth = submenuHover.openAtDepth,
				hoverCloseAtDepth = submenuHover.closeAtDepth,
				hoverReset = submenuHover.reset,
				depth = 1,
				maxHeight = result.maxHeight,
			}
		end,
		{
			result.onActivated,
			result.onNestedLeafActivated,
			result.size,
			hasLeading,
			submenuHover.openPath,
			submenuHover.openAtDepth,
			submenuHover.closeAtDepth,
			submenuHover.reset,
			result.maxHeight,
		}
	)

	local children2 = React.createElement(BaseMenuContext.Provider, { value = value }, children)

	if result.maxHeight then
		return React.createElement(BaseMenuScrollContainer, {
			maxHeight = maxHeight,
			autoSize = autoSize,
			width = width,
			scrollViewProps = withCommonProps(result, {
				ref = ref,
				sizeConstraint = sizeConstraint,
				scrollingFrameRef = result.scrollingFrameRef,
				tag = `stroke-standard stroke-default {v2}`,
			}),
		}, children2)
	end
	return React.createElement(
		View,
		withCommonProps(result, {
			tag = `col stroke-standard stroke-default {v2}`,
			AutomaticSize = autoSize:map(function(value)
				return if value then Enum.AutomaticSize.XY else Enum.AutomaticSize.Y
			end),
			Size = React.joinBindings({ autoSize, width }):map(function(list): UDim2?
				local item = list[1]
				local item2 = list[2]
				return if item then nil else UDim2.new(item2, UDim.new())
			end),
			ref = ref,
			sizeConstraint = sizeConstraint,
		}),
		children2
	)
end

return React.memo(React.forwardRef(BaseMenu))