local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local useTokens = Foundation.Hooks.useTokens

local useState = React.useState
local useMemo = React.useMemo
local useCallback = React.useCallback

local resampleWaveformPeaks = require(MomentsCreation.Utils.resampleWaveformPeaks)

local GetFIntMomentsTTSWaveformMinBarHeightPercent = require(MomentsCreation.Flags.GetFIntMomentsTTSWaveformMinBarHeightPercent)

local GetFIntMomentsTTSWaveformMaxBarHeightPercent = require(MomentsCreation.Flags.GetFIntMomentsTTSWaveformMaxBarHeightPercent)
local GetFFlagMomentsTTSStartTimePositioning = require(MomentsCreation.Flags.GetFFlagMomentsTTSStartTimePositioning)

local function AudioWaveformOverlay(props)
	local tokens = useTokens()
	local state, setState = useState(0)

	local callback = useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	local result = useMemo(function(): number
		if state <= 0 then
			return 0
		end

		return math.max(1, math.floor((state - 8) / 4))
	end, { state })

	local samples = props.samples

	local v = #samples
	if GetFFlagMomentsTTSStartTimePositioning and props.audioDuration > 0 and props.videoDuration > 0 then
		local difference = props.videoDuration - (props.startTime or 0)
		local clamped = math.clamp(difference / props.audioDuration, 0, 1)
		v = math.floor(#samples * clamped + 0.5)
	end

	local children = useMemo(function()
		local children = {}

		local v2 = GetFIntMomentsTTSWaveformMinBarHeightPercent() / 100
		local v3 = GetFIntMomentsTTSWaveformMaxBarHeightPercent() / 100
		local v4 = if v >= #samples then samples else table.move(samples, 1, v, 1, {})
		local yScales = resampleWaveformPeaks(v4, result, v2, v3)
		for layoutOrder, yScale in yScales do
			children["bar_" .. layoutOrder] = React.createElement("Frame", {
				Size = UDim2.new(0, 2, yScale, 0),
				BackgroundColor3 = tokens.Color.Content.Emphasis.Color3,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				LayoutOrder = layoutOrder,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 2) }),
			})
		end
		return children
	end, { result, samples, v, tokens })

	if props.videoDuration <= 0 then
		return nil
	end

	local xScale = 0
	local xScale2 = math.clamp(props.audioDuration / props.videoDuration, 0, 1)
	local thickness = 1
	if GetFFlagMomentsTTSStartTimePositioning then
		xScale = math.clamp((props.startTime or 0) / props.videoDuration, 0, 1)

		xScale2 = math.clamp(props.audioDuration / props.videoDuration, 0, 1 - xScale)
		thickness = 2
	end

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(xScale, 0.5),
		Size = UDim2.new(xScale2, 0, 1, 0),
		BackgroundColor3 = tokens.Color.ActionEmphasis.Background.Color3,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ZIndex = 2,
		[React.Change.AbsoluteSize] = callback,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Transparency = if props.isSelected then 0 else 0.6,
			Thickness = thickness,
		}),

		DragDetector = if GetFFlagMomentsTTSStartTimePositioning and props.dragDetectorRef ~= nil
			then React.createElement("UIDragDetector", {
				DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
				ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
				ref = props.dragDetectorRef,
			})
			else nil,

		BarsContainer = React.createElement(View, {
			tag = "size-full-full clip",
			ZIndex = 1,
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 2),
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			padding = {
				left = UDim.new(0, 4),
				right = UDim.new(0, 4),
			},
		}, {
			Bars = React.createElement(React.Fragment, nil, children),
		}),
	})
end

return AudioWaveformOverlay