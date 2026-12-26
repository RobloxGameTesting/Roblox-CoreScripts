local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local Radius = Foundation.Enums.Radius

local isTapRelease = require(script.Parent.isTapRelease)

local udim = UDim2.new(1, 0, 0, 100_000)
local aspectRatio = { AspectRatio = 16 / 9, DominantAxis = Enum.DominantAxis.Width }

local function useScreenHeight(state)
	local state2, setState = React.useState(0)
	React.useEffect(function()
		local layerCollector = if state ~= nil then state:FindFirstAncestorWhichIsA("LayerCollector") else nil
		if layerCollector == nil then
			return nil
		end
		setState(layerCollector.AbsoluteSize.Y)
		local absoluteSizeChangedConnection = layerCollector:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			setState(layerCollector.AbsoluteSize.Y)
		end)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { state })
	return state2
end

local function LibraryWorldCutoutView(props)
	local tokens = Foundation.Hooks.useTokens()
	local udim_2 = UDim.new(0, props.inset)
	local ref = React.useRef(nil)
	local state, ref2 = React.useState(nil)
	local screenHeight = useScreenHeight(state)
	local v
	if screenHeight > 0 then
		v = math.min(800, math.floor(screenHeight * 0.5 * 16 / 9))
	else
		v = 800
	end

	local onActivated = props.onActivated
	local onActivated2 = React.useCallback(function(_, p)
		local current = ref.current
		ref.current = nil
		if isTapRelease(current, p) then
			onActivated()
		end
	end, { onActivated })
	local callback = React.useCallback(function(_, input)
		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			ref.current = input.Position
		end
	end, {})
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-large size-full-0 auto-y",
		testId = "Library.WorldCutout",
	}, {
		Header = React.createElement(View, {
			LayoutOrder = 1,
			padding = { left = udim_2, right = udim_2 },
			tag = "row align-y-center size-full-600",
			testId = "Library.WorldCutout.Header",
		}, {
			Title = if props.isLoading
				then React.createElement(Skeleton, {
					Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_600),
					radius = Radius.Small,
					testId = "Library.WorldCutout.TitleSkeleton",
				})
				else React.createElement(Text, {
					Text = props.title,
					tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
					testId = "Library.WorldCutout.Title",
				}),
		}),
		Cell = React.createElement(View, {
			LayoutOrder = 2,
			padding = { left = udim_2, right = udim_2 },
			ref = ref2,
			sizeConstraint = { MaxSize = Vector2.new(v + 2 * props.inset, math.huge) },
			tag = "size-full-0 auto-y",
		}, {
			Window = if props.isLoading
				then React.createElement(View, {
					Size = udim,
					aspectRatio = aspectRatio,
					testId = "Library.WorldCutout.Skeleton",
				}, {
					Skeleton = React.createElement(Skeleton, { radius = Radius.Medium }),
				})
				else React.createElement(View, {
					Size = udim,
					aspectRatio = aspectRatio,
					backgroundStyle = { Transparency = 1 },
					onActivated = onActivated2,
					selection = { Selectable = true },
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					ref = props.onRectChanged,
					onAbsolutePositionChanged = props.onRectChanged,
					onAbsoluteSizeChanged = props.onRectChanged,
					tag = "radius-medium",
					testId = "Library.WorldCutout.Window",
				}, {
					PressTracker = React.createElement("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						[React.Event.InputBegan] = callback,
					}),
				}),
		}),
	})
end

return LibraryWorldCutoutView