local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local CapturesCommon = require(parent2.CapturesCommon)
local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local Checkbox = Foundation.Checkbox
local View = Foundation.View

local getCropSize = CapturesCommon.Utils.getCropSize
local getFitSize = CapturesCommon.Utils.getFitSize

local FFlagCapturePromptItemUseFit = require(parent.Flags.FFlagCapturePromptItemUseFit)

local function CapturePromptItem(props)
	local state, setState = React.useState(Vector2.new(0, 0))
	local ref = React.useRef(nil)
	local state2, setState2 = React.useState(Vector2.new(0, 0))

	local onActivated = React.useCallback(function()
		props.updateSelected(not props.isSelected)
	end, { props.isSelected, props.updateSelected })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local callback = React.useCallback(function(current)
		ref.current = current
		setState2(current.Resolution)
	end, {})

	React.useEffect(function()
		return function()
			if ref.current then
				ref.current.Video = ""
			end
		end
	end, {})

	local isVideoCapture = typeof(props.content) == "Content"
		and props.content.Object ~= nil
		and props.content.Object:IsA("VideoCapture")

	return React.createElement(View, {
		tag = "clip size-full",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		CheckboxOverlay = if props.showCheckbox
			then React.createElement(View, {
				tag = "size-full padding-small",
				onActivated = onActivated,
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				ZIndex = 2,
			}, {
				Checkbox = React.createElement(Checkbox, {
					AnchorPoint = Vector2.new(1, 0),
					isChecked = props.isSelected,
					label = "",
					onActivated = onActivated,
					Position = UDim2.fromScale(1, 0),
				}),
			})
			else nil,

		Image = if not isVideoCapture
			then React.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ImageContent = props.content,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = if FFlagCapturePromptItemUseFit then Enum.ScaleType.Fit else Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1, 1),
			})
			else nil,

		Video = if isVideoCapture
			then React.createElement("VideoFrame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Looped = true,
				Playing = true,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = if FFlagCapturePromptItemUseFit then getFitSize(state, state2) else getCropSize(state, state2),
				VideoContent = props.content,
				Volume = 0,
				[React.Event.Loaded] = callback,
			})
			else nil,
	})
end

return CapturePromptItem