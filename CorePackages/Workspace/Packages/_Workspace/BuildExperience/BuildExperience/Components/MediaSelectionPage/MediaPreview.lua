local RunService = game:GetService("RunService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Progress = Foundation.Progress

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize

local useTokens = Foundation.Hooks.useTokens

local types = require(script.Parent.types)

local function MediaPreview(props)
	local tokens = useTokens()
	local playing, setPlaying = React.useState(true)
	local ref = React.useRef(nil)
	local state, setState = React.useBinding(0)

	local aspectRatio = if props.isIcon then 1 else 16 / 9

	local onActivated = React.useCallback(function()
		setPlaying(not playing)
	end, { playing })

	React.useEffect(function()
		if props.mediaType ~= "video" then
			return nil
		end

		local current = ref.current
		if not current then
			return nil
		end

		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local current = ref.current
			if current and current.TimeLength > 0 then
				setState(100 * current.TimePosition / current.TimeLength)
			end
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { props.mediaType })

	if props.isLoading then
		return React.createElement(View, {
			Size = UDim2.fromScale(1, 1),
			LayoutOrder = props.LayoutOrder,
			aspectRatio = {
				AspectRatio = aspectRatio,
				AspectType = Enum.AspectType.FitWithinMaxSize,
				DominantAxis = Enum.DominantAxis.Width,
			},
		}, {
			LoadingSkeleton = React.createElement(Skeleton, {
				radius = Foundation.Enums.Radius.Medium,
				Size = UDim2.fromScale(1, 1),
			}),
		})
	end

	if not props.assetSource and not props.imageContent then
		return React.createElement(View, {
			tag = "align-x-center align-y-center radius-large clip bg-surface-200",
			Size = UDim2.fromScale(1, 1),
			LayoutOrder = props.LayoutOrder,
			aspectRatio = {
				AspectRatio = aspectRatio,
				AspectType = Enum.AspectType.FitWithinMaxSize,
				DominantAxis = Enum.DominantAxis.Width,
			},
		}, {
			PlaceholderIcon = React.createElement(Icon, {
				name = IconName.Image,
				size = IconSize.XLarge,
				tag = "auto-xy content-default",
			}),
		})
	end

	if props.mediaType == "video" then
		return React.createElement(View, {
			Size = UDim2.fromScale(1, 1),
			aspectRatio = {
				AspectRatio = aspectRatio,
				AspectType = Enum.AspectType.FitWithinMaxSize,
				DominantAxis = Enum.DominantAxis.Width,
			},
			LayoutOrder = props.LayoutOrder,
		}, {
			Video = React.createElement("VideoFrame", {
				Size = UDim2.fromScale(1, 1),
				Video = props.assetSource,
				VideoContent = props.imageContent,
				Playing = playing,
				Looped = true,
				Volume = 0,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ref = ref,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
				PlayPauseButton = React.createElement(IconButton, {
					Position = UDim2.new(0, 0, 1, -tokens.Gap.XSmall),
					AnchorPoint = Vector2.new(0, 1),
					icon = if playing then IconName.PauseSmall else IconName.PlaySmall,
					size = InputSize.Small,
					onActivated = onActivated,
				}),
			}),
			ProgressBar = React.createElement(Progress, {
				Position = UDim2.new(0, 0, 1, tokens.Gap.Medium),
				value = state,
				shape = ProgressShape.Bar,
				size = ProgressSize.Medium,
			}),
		})
	end

	return React.createElement(View, {
		tag = "align-x-center align-y-center radius-large clip bg-surface-200",
		Size = UDim2.fromScale(1, 1),
		LayoutOrder = props.LayoutOrder,
		aspectRatio = {
			AspectRatio = aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width,
		},
	}, {
		PreviewImage = if props.imageContent
			then React.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				ImageContent = props.imageContent,
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1, 1),
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
			})
			else React.createElement(Image, {
				Image = props.assetSource,
				tag = "size-full radius-large",
				ScaleType = Enum.ScaleType.Crop,
			}),
	})
end

return MediaPreview