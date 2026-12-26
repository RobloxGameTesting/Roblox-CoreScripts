local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)

local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local getUiStateStore = require(AvatarWorkshop.Stores.Getters.getUiStateStore)
local SkinColorSwatches = require(AvatarWorkshop.Constants.SkinColorSwatches)
local SkinColorSliderUtils = require(AvatarWorkshop.Components.SkinColor.SkinColorSliderUtils)
local BodyPartColors = require(AvatarWorkshop.Utils.BodyPartColors)
local SkinColorContentTypes = require(script.Parent.SkinColorContentTypes)

local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local defaultRangeStructs = SkinColorSliderUtils.getDefaultRangeStructs()

local fallbackSkinColorSelection, sliderValue = SkinColorSliderUtils.getFallbackSkinColorSelection(defaultRangeStructs)

local function findSelection(color: Color3?)
	if color == nil then
		return { rangeId = fallbackSkinColorSelection, sliderValue = sliderValue }
	end
	local rangeAndSliderValue, sliderValue2 = SkinColorSliderUtils.findRangeAndSliderValueForColor3(
		color,
		defaultRangeStructs
	)
	return { rangeId = rangeAndSliderValue, sliderValue = sliderValue2 }
end

local function useSkinColorContentViewModel(p)
	local tokens = useTokens()
	local bodyParts = p.bodyParts

	local signalState = useSignalState(getAvatarStateStore)
	local signalState2 = useSignalState(signalState.getHumanoidDescription)
	local signalState3 = useSignalState(getUiStateStore)
	local lastMeasuredGridWidth = useSignalState(signalState3.getLastMeasuredGridWidth)

	local color = if signalState2 then BodyPartColors.getColor(signalState2, bodyParts[1]) else nil

	local current = if color then color:ToHex() else nil

	local state, setState = React.useState(function()
		return findSelection(color)
	end)

	local ref = React.useRef(current)

	local ref2 = React.useRef(color)
	ref2.current = color
	React.useEffect(function()
		if current ~= ref.current then
			ref.current = current
			setState(findSelection(ref2.current))
		end
	end, { current })

	local rangeId = state.rangeId

	local callback = React.useCallback(function(p: string?, p2: number)
		local range = if p then SkinColorSliderUtils.getRangeById(p, defaultRangeStructs) else nil
		if range == nil then
			return
		end
		local colorAtValueInRange = SkinColorSliderUtils.getColorAtValueInRange(range, p2)
		ref.current = colorAtValueInRange:ToHex()
		signalState.setBodyPartColors(bodyParts, colorAtValueInRange)
	end, { signalState, bodyParts })

	local colorSequence = React.useMemo(function()
		if rangeId == nil then
			return nil
		end
		local range = SkinColorSliderUtils.getRangeById(rangeId, defaultRangeStructs)
		if range == nil then
			return nil
		end
		return SkinColorSliderUtils.rangeToColorSequence(range)
	end, { rangeId })

	local swatchItems = React.useMemo(function()
		local result = table.create(#SkinColorSwatches)

		for _, skinColorSwatch in SkinColorSwatches do
			local swatchDisplayColor = SkinColorSliderUtils.getSwatchDisplayColorForRangeId(
				skinColorSwatch.rangeId,
				defaultRangeStructs
			)
			if swatchDisplayColor ~= nil then
				table.insert(result, {
					id = skinColorSwatch.id,
					color = swatchDisplayColor,
					isSelected = rangeId == skinColorSwatch.rangeId,
					onActivated = function()
						setState({ rangeId = skinColorSwatch.rangeId, sliderValue = 0.5 })
						callback(skinColorSwatch.rangeId, 0.5)
					end,
				})
			end
		end

		return result
	end, { rangeId, callback })

	local onSliderValueChanged = React.useCallback(function(sliderValue: number)
		setState({ rangeId = rangeId, sliderValue = sliderValue })
	end, { rangeId })

	local onSliderDragEnded = React.useCallback(function(p: number)
		callback(rangeId, p)
	end, { rangeId, callback })

	return {
		swatchItems = swatchItems,
		fallbackNumColumns = 6,

		minItemWidth = tokens.Size.Size_1600,
		minColumns = 3,
		lastMeasuredGridWidth = lastMeasuredGridWidth,
		onGridWidthChanged = signalState3.setLastMeasuredGridWidth,
		columnGap = tokens.Gap.Medium,
		rowGap = tokens.Gap.Medium,
		sliderValue = state.sliderValue,
		colorSequence = colorSequence,
		onSliderValueChanged = onSliderValueChanged,
		onSliderDragEnded = onSliderDragEnded,
	}
end

return useSkinColorContentViewModel