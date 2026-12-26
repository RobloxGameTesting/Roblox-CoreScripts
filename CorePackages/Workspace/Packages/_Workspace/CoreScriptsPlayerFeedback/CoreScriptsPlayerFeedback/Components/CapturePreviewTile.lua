local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local Loading = Foundation.Loading
local IconSize = Foundation.Enums.IconSize

local BuilderIcons = require(parent.BuilderIcons)
local IconVariant = BuilderIcons.IconVariant

local CaptureTypes = require(CoreScriptsPlayerFeedback.CaptureTypes)

local memo = React.memo(function(props)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local isUploading = props.status == "uploading"
	local flag = props.status == "failed" and props.failureReason ~= Enum.UploadCaptureResult.CaptureModerated
	local touchEnabled = game:GetService("UserInputService").TouchEnabled

	return React.createElement("ImageButton", {
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Image = "",
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(0, 80, 0, 80),
		[React.Event.MouseEnter] = function()
			setState(true)
		end,
		[React.Event.MouseLeave] = function()
			setState(false)
		end,
		[React.Event.SelectionGained] = function()
			setState2(true)
		end,
		[React.Event.SelectionLost] = function()
			setState2(false)
		end,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),

		FailedStroke = if flag
			then React.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(220, 50, 50),
				Thickness = 1,
			})
			else nil,

		Thumbnail = React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ImageContent = Content.fromObject(props.capture),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		}),

		UploadingOverlay = if isUploading
			then React.createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				Spinner = React.createElement(Loading, {
					size = IconSize.Medium,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					ZIndex = 3,
				}),
			})
			else nil,

		RemoveButton = if state or touchEnabled or state2
			then React.createElement("ImageButton", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -2, 0, 2),
				Size = UDim2.new(0, 20, 0, 20),
				ZIndex = 4,
				[React.Event.Activated] = props.onRemove,
			}, {
				CircleXIcon = React.createElement(Icon, {
					name = BuilderIcons.Icon.CircleX,
					size = IconSize.Medium,
					variant = IconVariant.Filled,
				}),
			})
			else nil,
	})
end)

return memo