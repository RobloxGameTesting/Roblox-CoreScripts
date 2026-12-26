local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)

local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Progress = Foundation.Progress
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize

local function ChatImagePreviewList(props)
	local tokens = Foundation.Hooks.useTokens()
	local children = {}
	local testId = props.testId or "ChatImagePreviewList"

	for layoutOrder, image in props.images do
		local isUploading = image.uploadStatus == "uploading"
		local isFailed = image.uploadStatus == "failed"
		children[`Image-{layoutOrder}`] = React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Image = typeof(image.capture) == "Object" and "" or image.uri or "",
			ImageContent = if typeof(image.capture) == "Object" then Content.fromObject(image.capture) else nil,
			LayoutOrder = layoutOrder,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromOffset(tokens.Size.Size_2400, tokens.Size.Size_2400),
			[React.Tag] = `data-testid={testId}.Image.{layoutOrder}`,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Size.Size_200),
			}),
			FailedStroke = if isFailed
				then React.createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = tokens.Color.System.Alert.Color3,
					Thickness = tokens.Stroke.Thick,
				})
				else nil,

			Progress = if isUploading
				then React.createElement(Progress, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					shape = ProgressShape.Circle,
					size = ProgressSize.Medium,
					ZIndex = 2,
					testId = `{testId}.Progress.{layoutOrder}`,
				})
				else nil,

			Error = if isFailed
				then React.createElement(Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					name = IconName.TriangleExclamation,
					Position = UDim2.fromScale(0.5, 0.5),
					size = IconSize.Medium,
					style = tokens.Color.System.Alert,
					tag = "auto-xy",
					ZIndex = 2,
					testId = `{testId}.Error.{layoutOrder}`,
				})
				else nil,

			Retry = if isFailed and props.onRetry ~= nil
				then React.createElement(IconButton, {
					icon = IconName.ArrowSpinClockwise,
					isCircular = true,
					onActivated = function()
						props.onRetry(layoutOrder)
					end,
					Position = UDim2.new(0, 4, 1, -4),
					AnchorPoint = Vector2.new(0, 1),
					size = InputSize.Small,
					variant = ButtonVariant.OverMedia,
					ZIndex = 3,
					testId = `{testId}.Retry.{layoutOrder}`,
				})
				else nil,

			Remove = if props.onRemove ~= nil
				then React.createElement(IconButton, {
					AnchorPoint = Vector2.new(1, 0),
					icon = IconName.X,
					isCircular = true,
					onActivated = function()
						props.onRemove(layoutOrder)
					end,
					Position = UDim2.new(1, -4, 0, 4),
					size = InputSize.Small,
					variant = ButtonVariant.OverMedia,
					ZIndex = 2,
					testId = `{testId}.Remove.{layoutOrder}`,
				})
				else nil,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			["row wrap gap-small size-full-0 auto-y"] = true,
			["align-x-right"] = props.alignRight == true,
		},
		testId = testId,
	}, {
		Images = React.createElement(React.Fragment, nil, children),
	})
end

return React.memo(ChatImagePreviewList)