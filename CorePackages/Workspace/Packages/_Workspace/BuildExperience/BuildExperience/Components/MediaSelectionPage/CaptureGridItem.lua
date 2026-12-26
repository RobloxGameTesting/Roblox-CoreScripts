local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Checkbox = Foundation.Checkbox
local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local function getCaptureContent(capture) -- 1 equivalent call inferred from this helper
	if typeof(capture) == "Object" then
		return Content.fromObject(capture)
	end
	return Content.none
end

local function CaptureGridItem(props)
	local tokens = useTokens()

	local callback = React.useCallback(function()
		props.onActivated(props.capture)
	end, { props.capture, props.onActivated })

	local imageContent = if props.imageContentEnabled ~= false then getCaptureContent(props.capture) else Content.none -- inferred equivalent call

	return React.createElement(
		"ImageButton",
		{
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Image = "",
			ImageContent = imageContent,
			LayoutOrder = props.LayoutOrder,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			[React.Event.Activated] = callback,
			[React.Tag] = if props.testId ~= nil then `bg-shift-200 data-testid={props.testId}` else "bg-shift-200",
		},
		{
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Size.Size_200),
			}),
			SelectedStroke = if props.isSelected
				then React.createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
					Color = tokens.Color.Content.Emphasis.Color3,
					Thickness = tokens.Stroke.Thick,
				})
				else nil,

			SelectionOverlay = if props.isSelected
				then React.createElement(
					View,
					{ tag = "size-full padding-small", ZIndex = 3 },
					{
						SelectedIndicator = React.createElement(Checkbox, {
							AnchorPoint = Vector2.new(1, 0),
							isChecked = true,
							label = "",
							onActivated = function()
								callback()
							end,
							Position = UDim2.fromScale(1, 0),
							size = Foundation.Enums.InputSize.Small,
						}),
					}
				)
				else nil,
		}
	)
end

return React.memo(CaptureGridItem)