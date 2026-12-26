local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Cryo = require(parent5.Cryo)
local React = require(parent5.React)
local RoactGamepad = require(parent5.RoactGamepad)
local Focusable = RoactGamepad.Focusable
local FitFrame = require(parent5.FitFrame)
local FitFrameHorizontal = FitFrame.FitFrameHorizontal

local IconSize = require(parent3.ImageSet.Enum.IconSize)
local Images = require(parent3.ImageSet.Images)

local useStyle = require(parent4.Core.Style.useStyle)
local IconButton = require(parent4.App.Button.IconButton)
local useIsGamepad = require(parent4.Utility.useIsGamepad)
local ScrollingListWithArrowsAndGradient = require(parent2.HorizontalNav.ScrollingListWithArrowsAndGradient)
local Pillv2 = require(parent.Pillv2)

local function PillGroup(props)
	local v = props.isRoactGamepadEnabled == nil or props.isRoactGamepadEnabled
	local v2 = useIsGamepad() and v

	local ref = React.useRef(nil)

	local function scrollToStart() -- 1 equivalent call inferred from this helper
		local current = ref.current
		if current then
			current:ScrollToTop()
		end
	end

	local leftPadding = props.leftPadding or 15
	local rightPadding = props.rightPadding or 15

	local selectedPills = props.selectedPills or {}

	local style = useStyle()
	local theme = style.Theme

	local callback = React.useCallback(function(guiObject)
		if ref.current then
			ref.current.CanvasSize = UDim2.new(0, guiObject.AbsoluteSize.X, 1, 0)
		end
	end)

	local ref2 = React.useRef({})
	local v3 = v and RoactGamepad.useRefCache() or ref2.current

	local onActivated2 = React.useCallback(function()
		if props.onSelectionChanged then
			props.onSelectionChanged({})
		end
	end)

	local texts = React.useMemo(function()
		local pills = {}
		for _, pill in props.pills do
			if not Cryo.List.find(selectedPills, pill) then
				table.insert(pills, pill)
			end
		end
		return Cryo.List.join(selectedPills, pills)
	end, { props.pills, selectedPills })

	local flag = #selectedPills > 1

	local children = {
		ClearButton = flag and React.createElement(IconButton, {
			layoutOrder = 1,
			size = UDim2.fromOffset(24, 24),
			iconSize = IconSize.Medium,
			icon = Images["icons/actions/reject"],
			onActivated = onActivated2,
			key = "0",
			buttonRef = v3[0],
			NextSelectionRight = v3[1],
		}) or nil,
	}

	local isLoading = props.isLoading

	for key, text in texts do
		local function onActivated()
			local flag = Cryo.List.find(selectedPills, text) ~= nil

			local v
			if flag then
				v = Cryo.List.removeValue(selectedPills, text)
			else
				v = Cryo.List.join(selectedPills, { text })
			end

			if not flag then
				scrollToStart() -- inferred equivalent call
			end

			if props.onSelectionChanged then
				props.onSelectionChanged(v)
			end
		end

		local isSelected = key <= #selectedPills

		if isSelected then
			isLoading = false
		end

		if not v then
			v3[key] = v3[key] or React.createRef()
		end

		children[key] = React.createElement(if v then Focusable[Pillv2] else Pillv2, {
			layoutOrder = key + 1,
			key = tostring(key),
			text = text,
			isSelected = isSelected,
			isLoading = props.isLoading and not isSelected,
			onActivated = onActivated,
			ref = v3[key],
			NextSelectionLeft = if key > 1 or flag then v3[key - 1] else nil,
			NextSelectionRight = if key < #texts then v3[key + 1] else nil,
		})
	end

	if isLoading and v2 and v then
		children[1] = React.createElement(Focusable[Pillv2], {
			layoutOrder = 2,
			key = "1",
			ref = v3[1],
			text = "",
		})
	end

	local function getScrollingListChildren()
		return {
			SubNavFrame = React.createElement(FitFrameHorizontal, {
				height = UDim.new(1, 0),
				contentPadding = UDim.new(0, 8),
				margin = FitFrame.Rect.quad(0, rightPadding, 0, leftPadding),

				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				BackgroundTransparency = 1,
				[React.Change.AbsoluteSize] = callback,
			}, children),
		}
	end

	local buttonRefs = {}
	for i = 1, #texts do
		buttonRefs[i] = v3[i]
	end

	return React.createElement(if v then Focusable.Frame else "Frame", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = theme.BackgroundDefault.Color,
		BackgroundTransparency = theme.BackgroundDefault.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		ref = props.forwardRef,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionDown = props.NextSelectionDown,
		defaultChild = if v then v3[1] else nil,
	}, {
		ScrollingList = React.createElement(ScrollingListWithArrowsAndGradient, {
			getScollingListContent = getScrollingListChildren,
			listHeight = 52,
			scrollingFrameRef = ref,
			buttonRefs = buttonRefs,
			buttonPadding = 8,
			padOutsideEdges = false,
			hideGradient = true,
		}),
	})
end

return React.forwardRef(function(p, forwardRef)
	return React.createElement(
		PillGroup,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)