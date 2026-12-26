local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Otter = require(parent.Otter)
local tutils = require(parent.tutils)
local useTokens = require(parent.Foundation).Hooks.useTokens
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)

local getIconSize = UIBlox.App.ImageSet.getIconSize
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Interactable = UIBlox.Core.Control.Interactable
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Images = UIBlox.App.ImageSet.Images

local iconsactionscycleLeft = Images["icons/actions/cycleLeft"]
local iconsactionscycleRight = Images["icons/actions/cycleRight"]

local options = {
	frequency = 2,
	dampingRatio = 0.9,
	restingPositionLimit = 0.5,
	restingVelocityLimit = 0.1,
}

function getMaxNumOfItemsVisible(data): number
	local sum = data.itemWidth + data.itemPadding
	return math.floor((data.absoluteWidth + data.itemPadding) / sum)
end

function CarouselScrollButton(props)
	local tokens = useTokens()

	return React.createElement(Interactable, {
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = tokens.Color.OverMedia.OverMedia_0.Color3,
		BackgroundTransparency = tokens.Color.OverMedia.OverMedia_0.Transparency,
		BorderSizePixel = 0,
		[React.Event.Activated] = props.onActivate,
	}, {
		CarouselScrollButtonIcon = React.createElement(ImageSetLabel, {
			Size = UDim2.fromOffset(getIconSize(IconSize.Medium), getIconSize(IconSize.Medium)),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.icon,
			ImageColor3 = tokens.Color.ActionStandard.Foreground.Color3,
			ImageTransparency = tokens.Color.ActionStandard.Foreground.Transparency,
		}),
	})
end

function Carousel(state)
	local tokens = useTokens()
	local lastInput = Responsive.useLastInput()

	local state2, setState = React.useState(false)
	local state3, setState2 = React.useState(false)
	local absoluteWidth, setAbsoluteWidth = React.useState(0)
	local state4, setState3 = React.useState(0)

	local itemWidth, setItemWidth = React.useState(0)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(Otter.createSingleMotor(0))

	local callback = React.useCallback(function(guiObject)
		setItemWidth(guiObject.AbsoluteSize.X)
	end, {})

	local children = React.useMemo(function()
		local children = state.children or {}
		local children2 = {}
		local flag = false
		for k, children3 in children do
			if flag then
				children2[k] = children3
			else
				children2[k] = React.createElement("Frame", {
					Size = UDim2.fromOffset(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					[React.Change.AbsoluteSize] = callback,
					LayoutOrder =
						if children3.props and children3.props.LayoutOrder then children3.props.LayoutOrder else 1,
				}, children3)
				flag = true
			end
		end

		return children2
	end, { state.children, callback })

	local callback2 = React.useCallback(function()
		local current = ref2.current
		local v = 1
		if current and current.CanvasPosition.X > 0 then
			v = math.floor(current.CanvasPosition.X / (itemWidth + state.itemPadding)) + 1
		end
		return v
	end, { itemWidth, state.itemPadding })

	local callback3 = React.useCallback(function(x: number)
		local product = (x - 1) * itemWidth
		local product2 = (x - 1) * state.itemPadding
		return product + product2
	end, { itemWidth, state.itemPadding })

	local callback4 = React.useCallback(function(p: number)
		if state.isScrollingDisabled or state3 or not ref2.current then
			return
		end

		local current = ref2.current
		local x = current.CanvasPosition.X
		local x2 = callback3(p)

		if UserGameSettings.ReducedMotion then
			current.CanvasPosition = Vector2.new(x2, 0)
			setState2(false)
		else
			if ref3.current then
				ref3.current:destroy()
			end
			ref3.current = Otter.createSingleMotor(x)
			ref3.current:onStep(function(x)
				setState2(true)
				current.CanvasPosition = Vector2.new(x, 0)
			end)
			ref3.current:onComplete(function()
				setState2(false)
			end)
			ref3.current:setGoal(Otter.spring(x2, options))
		end
	end, { state.isScrollingDisabled, state3, callback3 })

	local callback5 = React.useCallback(function(x: number)
		if state3 then
			return
		end
		local fieldCount = tutils.fieldCount(children)
		local clamped = math.max(1, math.min(x, fieldCount))
		callback4(clamped)
	end, { state3, callback4, children })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setAbsoluteWidth(guiObject.AbsoluteSize.X)
		setState3(getMaxNumOfItemsVisible({
			itemWidth = itemWidth,
			itemPadding = state.itemPadding,
			absoluteWidth = guiObject.AbsoluteSize.X,
		}))
	end, { itemWidth, state.itemPadding })

	local onActivate = React.useCallback(function()
		local result = callback2()
		callback5(result - state4)
	end, { callback5, callback2, state4 })

	local onActivate2 = React.useCallback(function()
		local result = callback2()
		callback5(result + state4)
	end, { callback5, callback2, state4 })

	local onStateChanged = React.useCallback(function(p)
		if lastInput == Responsive.Input.Pointer then
			if p == Foundation.Enums.ControlState.Default then
				setState(false)
			elseif p == Foundation.Enums.ControlState.Hover then
				setState(true)
			end
		end
	end, { lastInput })

	React.useEffect(function()
		return function()
			if ref3.current then
				ref3.current:destroy()
			end
		end
	end, {})

	React.useEffect(function()
		setState3(getMaxNumOfItemsVisible({
			itemWidth = itemWidth,
			itemPadding = state.itemPadding,
			absoluteWidth = absoluteWidth,
		}))
	end, { absoluteWidth, itemWidth, state.itemPadding })

	local result = React.useMemo(function()
		local current = ref2.current
		if current then
			return state2 and current.CanvasPosition.X > 0
		end
		return false
	end, { state2, state3 })

	local result2 = React.useMemo(function()
		local current = ref2.current
		if current then
			local flag = current.CanvasPosition.X + absoluteWidth >= current.AbsoluteCanvasSize.X
			return state2 and not flag
		end
		return false
	end, { state2, absoluteWidth, state3 })

	return React.createElement(Foundation.View, {
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "size-full-0 auto-y clip position-top-left",
		backgroundStyle = tokens.Color.None,
		ref = ref,
		onStateChanged = onStateChanged,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		CarouselLeftMargin = React.createElement("Frame", {
			Position = UDim2.fromScale(0, 0),
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.new(0, tokens.Size.Size_1000, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			ScrollLeftButton = if result
				then React.createElement(CarouselScrollButton, {
					icon = iconsactionscycleLeft,
					onActivate = onActivate,
				})
				else nil,
		}),

		CarouselScrollingFrame = React.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 0,
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ScrollingEnabled = not state.isScrollingDisabled and not state3,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ElasticBehavior = Enum.ElasticBehavior.Always,
			Selectable = false,
			[React.Change.CanvasPosition] = state.onChangeCanvasPosition,
			ref = function(p)
				if p then
					ref2.current = p
					state.scrollingFrameRef = p
				end
			end,
		}, {
			React.createElement(React.Fragment, nil, {
				CarouselListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, state.itemPadding),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				CarouselPadding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, state.carouselMargin),
					PaddingRight = UDim.new(0, state.carouselMargin),
				}),
				CarouselContent = React.createElement(React.Fragment, nil, children),
			}),
		}),
		CarouselRightMargin = React.createElement("Frame", {
			Position = UDim2.fromScale(1, 0),
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.new(0, tokens.Size.Size_1000, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			ScrollRightButton = if result2
				then React.createElement(CarouselScrollButton, {
					icon = iconsactionscycleRight,
					onActivate = onActivate2,
				})
				else nil,
		}),
	})
end

return Carousel