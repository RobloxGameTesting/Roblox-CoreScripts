local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserInputService = game:GetService("UserInputService")

local ScrollablePartialPageModalView = require(script.Parent.ScrollablePartialPageModalView)
local getMaxMiddleHeight = require(script.Parent.getMaxMiddleHeight).getMaxMiddleHeight

local function useScrollablePartialPageModalViewModel(data)
	local contentHeight, setContentHeight = React.useState(nil)
	local onContentSizeChanged = React.useCallback(function(guiObject)
		setContentHeight(guiObject.AbsoluteSize.Y)
	end, {})

	local state, setState = React.useState(nil)
	local onHostSizeChanged = React.useCallback(function(guiObject)
		setState(if guiObject.AbsoluteSize.Y > 0 then guiObject.AbsoluteSize.Y else nil)
	end, {})

	local tokens = Foundation.Hooks.useTokens()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local v = { screenSize = data.screenSize, buttonStackProps = data.buttonStackProps }
	local maxMiddleHeight = getMaxMiddleHeight(v, state)

	local position = data.position
	local flag = position ~= nil and data.anchorPoint ~= nil and data.anchorPoint.Y == 1

	local v2 = if position and flag then position.Y.Scale * (state or data.screenSize.Y) + position.Y.Offset else state

	local visibleHeight = if contentHeight ~= nil then math.min(contentHeight, getMaxMiddleHeight(v, v2)) else nil
	local isCapped = visibleHeight ~= nil and contentHeight ~= nil and contentHeight > visibleHeight

	local onMaxMiddleHeightChanged = data.onMaxMiddleHeightChanged
	React.useEffect(function()
		if onMaxMiddleHeightChanged then
			onMaxMiddleHeightChanged(maxMiddleHeight)
		end
	end, { maxMiddleHeight, onMaxMiddleHeightChanged })

	React.useEffect(function()
		local current = ref.current
		local refCurrent = ref2.current
		local focusedTextBox = UserInputService:GetFocusedTextBox()
		if not (flag and isCapped and visibleHeight and contentHeight) then
			return
		end
		if not (current and refCurrent and focusedTextBox and focusedTextBox:IsDescendantOf(refCurrent)) then
			return
		end

		local guiObject = focusedTextBox

		while
			guiObject.Parent
			and guiObject.Parent ~= refCurrent
			and guiObject.Parent.Parent ~= refCurrent
			and guiObject.Parent:IsA("GuiObject")
		do
			guiObject = guiObject.Parent
		end
		local dy = focusedTextBox.AbsolutePosition.Y - refCurrent.AbsolutePosition.Y
		local y = dy + focusedTextBox.AbsoluteSize.Y
		local dy2 = guiObject.AbsolutePosition.Y - refCurrent.AbsolutePosition.Y
		local y2 = dy2 + guiObject.AbsoluteSize.Y
		local value = current.CanvasPosition.Y

		if y2 > value + visibleHeight then
			value = math.min(y2 - visibleHeight, dy)
		elseif value > dy2 then
			value = math.max(dy2, y - visibleHeight)
		end
		current.CanvasPosition = Vector2.new(0, math.clamp(value, 0, contentHeight - visibleHeight))
	end, { flag, isCapped, visibleHeight, contentHeight })

	local scrollResetKey = data.scrollResetKey or data.title
	React.useEffect(function()
		local current = ref.current
		if current then
			current.CanvasPosition = Vector2.zero
		end
	end, { scrollResetKey })

	local clone = table.clone(data)
	clone.children = nil
	clone.onMaxMiddleHeightChanged = nil
	clone.scrollResetKey = nil

	return {
		modalProps = clone,
		children = data.children,
		visibleHeight = visibleHeight,
		contentHeight = contentHeight,
		isCapped = isCapped,
		scrollBarThickness = tokens.Size.Size_150,
		scrollBarColor = tokens.Color.Shift.Shift_400.Color3,
		scrollBarTransparency = tokens.Color.Shift.Shift_400.Transparency,
		scrollingFrameRef = ref,
		contentRef = ref2,
		onHostSizeChanged = onHostSizeChanged,
		onContentSizeChanged = onContentSizeChanged,
	}
end

return useScrollablePartialPageModalViewModel