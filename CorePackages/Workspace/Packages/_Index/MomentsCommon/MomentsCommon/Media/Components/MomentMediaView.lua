local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local MediaSurfaceContext = require(MomentsCommon.Media.Components.MediaSurfaceContext)
local useMomentMediaController = require(MomentsCommon.Media.Components.useMomentMediaController)
local useHasPresentedFrame = require(MomentsCommon.Media.useHasPresentedFrame)
local getSmartFillScaleType = require(MomentsCommon.Utils.getSmartFillScaleType)
local FFlagMomentsSmartVideoFill = require(MomentsCommon.Flags.FFlagMomentsSmartVideoFill)

local Skeleton = Foundation.Skeleton
local View = Foundation.View
local useSignalState = SignalsReact.useSignalState
local useSignalBinding = SignalsReact.useSignalBinding

local v = table.freeze({})

local function MomentMediaView(props)
	local momentId = props.momentId
	local momentMediaController = useMomentMediaController(momentId)

	local signal = React.useMemo(function()
		return (Signals.createSignal(Enum.ScaleType.Crop))
	end, {})

	local getScaleType = props.getScaleType or signal
	local cornerRadius = React.useContext(MediaSurfaceContext).cornerRadius

	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(Vector2.zero)
		return { get = signal, set = set }
	end, {})

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		result.set(guiObject.AbsoluteSize)
	end, { result })

	if FFlagMomentsSmartVideoFill then
		local getScaleType2 = getScaleType

		getScaleType = React.useMemo(function()
			return Signals.createComputed(function(p)
				local scaleType = getScaleType2(p)
				if momentMediaController == nil then
					return scaleType
				end
				return getSmartFillScaleType(scaleType, result.get(p), momentMediaController.getState(p).resolution)
			end)
		end, { getScaleType2, momentMediaController or false, result })
	end
	local scaleType = useSignalBinding(getScaleType)

	local suppressTapToToggle = props.suppressTapToToggle == true
	local callback = React.useCallback(function()
		if momentMediaController ~= nil then
			momentMediaController.toggle()
		end
	end, { momentMediaController })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if momentMediaController == nil then
				return "Idle"
			end
			return momentMediaController.getState(p).readiness
		end)
	end, { momentMediaController })
	local signalState = useSignalState(computed)
	local isReady = signalState == "Ready"

	local hasVideoPreview = momentMediaController ~= nil and momentMediaController.getHasVideoPreview()
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return not hasVideoPreview or computed(p) == "Ready"
		end)
	end, { hasVideoPreview, computed })
	local signalBinding = useSignalBinding(computed2)

	local hasPresentedFrame = useHasPresentedFrame(momentMediaController, props.holdPosterUntilPlaying)
	local visible = if props.holdPosterUntilPlaying then not hasPresentedFrame else not isReady

	local computed3 = React.useMemo(function()
		return Signals.createComputed(function(p)
			if momentMediaController == nil then
				return v
			end
			return momentMediaController.getVisualLayers(p)
		end)
	end, { momentMediaController })
	local signalState2 = useSignalState(computed3)

	local children = React.useMemo(function()
		local children = {}
		if momentMediaController ~= nil then
			for _, state in signalState2 do
				local id = state.id
				local v = {
					getItemSize = result.get,
					getPlaybackPosition = momentMediaController.getPosition,
					getResolution = function(p)
						return momentMediaController.getState(p).resolution
					end,
					setSurface = function(surface)
						momentMediaController.setSurface(id, surface)
					end,
					scaleType = scaleType,
					getScaleType = getScaleType,
					cornerRadius = cornerRadius,
				}
				children[`layer_{id}`] = React.createElement(View, {
					tag = "size-full",
					Visible = if string.sub(id, 1, 5) == "text:" then signalBinding else nil,

					ZIndex = state.zIndex + 2,
				}, { Surface = state.render(v) })
			end
		end
		return children
	end, {
		momentMediaController,
		signalState2,
		result,
		scaleType,
		getScaleType,
		cornerRadius or false,
		signalBinding,
	})

	local flag = props.showLoadingSkeleton == true and signalState ~= "Ready"

	local clone = table.clone(children)
	if flag then
		clone.LoadingSkeleton = React.createElement(
			View,
			{ tag = "size-full", ZIndex = 100 },
			{
				Shimmer = React.createElement(Skeleton, { Size = UDim2.fromScale(1, 1) }),
			}
		)
	elseif props.posterContent ~= nil then
		clone.Poster = React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ScaleType = scaleType,
			ImageContent = props.posterContent,
			Visible = visible,
			ZIndex = 100,
		}, {
			Corner = if props.cornerRadius ~= nil
				then React.createElement("UICorner", {
					CornerRadius = UDim.new(0, props.cornerRadius),
				})
				elseif cornerRadius ~= nil then React.createElement("UICorner", {
					CornerRadius = cornerRadius,
				})
				else nil,
		})
	end

	local flag2 = momentMediaController ~= nil and not suppressTapToToggle
	return React.createElement(View, {
		tag = props.tag or "size-full clip",
		LayoutOrder = props.LayoutOrder,
		onActivated = if flag2 then callback else nil,

		stateLayer = if flag2 then { affordance = Foundation.Enums.StateLayerAffordance.None } else nil,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, clone)
end

return MomentMediaView