local Package = script.Parent.Parent
local parent = Package.Parent

local ContentProvider = game:GetService("ContentProvider")

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Skeleton = Foundation.Skeleton
local View = Foundation.View

local getCropSize = require(Package.Utils.getCropSize)
local getFitSize = require(Package.Utils.getFitSize)
local LoadingState = require(Package.Enums.LoadingState)

local FFlagUseRbxStorageInCapturesCommon = require(Package.Flags.FFlagUseRbxStorageInCapturesCommon)

local function LoadableVideo(props)
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(LoadingState.Loading)
	local state3, setState3 = React.useState(Vector2.new(0, 0))

	React.useEffect(function()
		if props.Video == nil or props.Video == "" then
			return
		end

		local assetFetchStatusChangedSignal = ContentProvider:GetAssetFetchStatusChangedSignal(props.Video)
		local connection = assetFetchStatusChangedSignal:Connect(function(assetFetchStatus)
			if assetFetchStatus == Enum.AssetFetchStatus.Failure then
				setState2(LoadingState.Failed)
			end
		end)

		return function()
			connection:Disconnect()
			setState2(LoadingState.Loading)
		end
	end, { props.Video })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, { setState })

	local callback = React.useCallback(function(p)
		local resolution = p.Resolution
		setState3(resolution)

		if props.onResolutionChanged then
			props.onResolutionChanged(resolution)
		end
	end, { props.onResolutionChanged, setState3 })

	local callback2 = React.useCallback(function(p)
		if state2 == LoadingState.Loading then
			setState2(LoadingState.Finished)
		end

		props.onLoaded(p)
	end, { state2, props.onLoaded })

	if state2 == LoadingState.Failed then
		return props.renderOnFailed()
	end

	return React.createElement(View, {
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = props.BackgroundTransparency,
		ClipsDescendants = true,
		isDisabled = true,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		Position = props.Position,
		Size = props.Size,
		ZIndex = props.ZIndex,
	}, {
		VideoFrame = React.createElement("VideoFrame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Looped = props.Looped == nil or props.Looped,
			Playing = props.Playing,
			Position = UDim2.fromScale(0.5, 0.5),
			ref = props.videoRef,
			Size = if props.scaleType == Enum.ScaleType.Fit
				then getFitSize(state, state3)
				elseif props.scaleType == Enum.ScaleType.Crop then getCropSize(state, state3)
				else UDim2.fromScale(1, 1),
			Video = props.Video,
			VideoContent = if FFlagUseRbxStorageInCapturesCommon then props.VideoContent else nil,
			Visible = state3.X > 0 and state3.Y > 0,
			[React.Change.Resolution] = callback,
			[React.Event.Loaded] = callback2,
		}, {
			Corner = if props.cornerRadius
				then React.createElement("UICorner", {
					CornerRadius = UDim.new(0, props.cornerRadius),
				})
				else nil,
		}),

		Shimmer = if state2 ~= LoadingState.Finished
			then React.createElement(Skeleton, {
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			})
			else nil,
	})
end

return LoadableVideo