local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactRoblox = require(parent2.ReactRoblox)

local Types = require(parent.Types)
local useWindowController = require(parent.Hooks.useWindowController)

local v = { bottom = 0, left = 0, right = 0, top = 0 }

local function Window(props)
	local boundsInsets = props.boundsInsets or v
	local windowController = useWindowController(props)
	local ref = React.useRef(nil)

	local dragDetector
	if props.draggable ~= false then
		dragDetector = React.createElement("UIDragDetector", {
			[React.Tag] = if props.testId ~= nil then `data-testid={props.testId}-drag-detector` else nil,

			BoundingUI = ref,
			DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
			ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset,
			[React.Event.DragContinue] = windowController.onDragContinue,
			[React.Event.DragEnd] = windowController.onDragEnd,
			[React.Event.DragStart] = windowController.onDragStart,
		})
	end

	local dragDetector2
	if dragDetector ~= nil and props.dragInputTarget ~= nil then
		dragDetector2 = ReactRoblox.createPortal({ DragDetector = dragDetector }, props.dragInputTarget)
	else
		dragDetector2 = dragDetector
	end

	return React.createElement("ScreenGui", {
		[React.Tag] = if props.testId ~= nil then `data-testid={props.testId}-screen` else nil,
		DisplayOrder = props.displayOrder or 0,
		Name = "FloatingWindow",
		ref = ref,
		ResetOnSpawn = false,
		ScreenInsets = props.screenInsets or Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Bounds = React.createElement("Frame", {
			[React.Change.AbsoluteSize] = windowController.refit,
			[React.Tag] = if props.testId ~= nil then `data-testid={props.testId}-bounds` else nil,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,

			Position = UDim2.fromOffset(boundsInsets.left, boundsInsets.top),
			ref = windowController.boundsRef,
			Size = UDim2.new(
				1,
				-(boundsInsets.left + boundsInsets.right),
				1,
				-(boundsInsets.top + boundsInsets.bottom)
			),
		}, {
			Window = React.createElement("Frame", {
				[React.Change.AbsoluteSize] = windowController.refit,
				[React.Tag] = if props.testId ~= nil then `data-testid={props.testId}` else nil,

				Active = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = windowController.position,
				ref = windowController.windowRef,
				Size = props.size,
				Visible = windowController.initialized,
			}, {
				DragDetector = dragDetector2,
				Content = props.children,
			}),
		}),
	})
end

return Window