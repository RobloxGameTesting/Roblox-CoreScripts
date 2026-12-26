local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local TextService = game:GetService("TextService")

local Constants = require(MomentsCreation.Constants)
local fitTextOverlayFontSize = require(MomentsCreation.Utils.fitTextOverlayFontSize)
local FFlagMomentsTextOverlayNativeTextFit = require(MomentsCreation.Flags.FFlagMomentsTextOverlayNativeTextFit)

local function measureNativeTextGrowth(text: string, font)
	local defaultFontSize = Constants.TextOverlay.DefaultFontSize
	local text2 = string.gsub(text, "\n", "")

	if text2 == "" or utf8.len(text2) == nil then
		text2 = "abcdefghijklmnopqrstuvwxyz"
	end
	local vector2 = Vector2.new(1_000_000, 1_000_000)
	local dict = {}
	local maxValue = 0

	local v = 0
	local count = 0
	for _, code in utf8.codes(text2) do
		local text3 = utf8.char(code)
		local v2 = dict[text3]
		if v2 == nil then
			v2 = TextService:GetTextSize(text3, defaultFontSize, font, vector2).X
			dict[text3] = v2
		end
		if v2 > 0 then
			if v > 0 then
				maxValue = math.max(maxValue, count / v)
			end
			v = v2
			count = 1
		else
			count += 1
		end
	end
	if v > 0 then
		maxValue = math.max(maxValue, count / v)
	end
	local y = TextService:GetTextSize("A", defaultFontSize, font, vector2).Y
	if maxValue <= 0 or y <= 0 then
		return 1, 1
	end
	return 1 + 0.009 * defaultFontSize * maxValue, 1 + 0.1 * defaultFontSize / y
end

local function computeEditorChipLayout(data)
	local max = math.min(data.itemWidth / 2, data.maxChipWidth - data.chipPadding * 2)
	local minFontSize = Constants.TextOverlay.MinFontSize
	local keyboardTop = data.keyboardTop or data.viewportHeight - data.keyboardHeight

	local nativeTextFit = FFlagMomentsTextOverlayNativeTextFit and data.nativeTextFit == true
	local nativeTextGrowth, v = 1, 1
	local x = max
	if nativeTextFit then
		nativeTextGrowth, v = measureNativeTextGrowth(data.text, data.font)
		x = math.floor(max / nativeTextGrowth)
	end

	local max2 = math.max(minFontSize, keyboardTop - data.keyboardGap - data.topMargin - data.chipPadding * 2)
	local fontSize = fitTextOverlayFontSize(
		data.text,
		data.font,
		Constants.TextOverlay.DefaultFontSize,
		x,
		if nativeTextFit then math.max(minFontSize, max2 / v) else max2,
		minFontSize
	)

	local textSize = TextService:GetTextSize(data.text, fontSize, data.font, Vector2.new(x, data.viewportHeight))
	local yOffset = if nativeTextFit then math.ceil(textSize.Y * v) else textSize.Y

	local xOffset = max
	if
		data.growWidthWithText
		and TextService:GetTextSize(data.text, fontSize, data.font, Vector2.new(x, 1_000_000)).Y <= TextService:GetTextSize(
			data.text,
			fontSize,
			data.font,
			Vector2.new(1_000_000, 1_000_000)
		).Y
	then
		local x2 = TextService:GetTextSize(" ", fontSize, data.font, Vector2.new(1_000_000, 1_000_000)).X
		local sum = math.ceil(x2) + math.ceil(fontSize * (data.overhangFraction or 0))
		if nativeTextFit then
			local max3 = math.max(
				TextService:GetTextSize("W", fontSize, data.font, Vector2.new(1_000_000, 1_000_000)).X,
				TextService:GetTextSize("😀", fontSize, data.font, Vector2.new(1_000_000, 1_000_000)).X
			)

			sum = math.ceil(max3 * 2 * nativeTextGrowth) + math.ceil(fontSize * (data.overhangFraction or 0))
		end
		xOffset = math.clamp(math.ceil(textSize.X * nativeTextGrowth) + sum, math.min(fontSize, max), max)
	end

	local difference = keyboardTop - data.layerTopY - data.keyboardGap

	local sum = yOffset + data.chipPadding * 2

	return {
		fontSize = fontSize,
		size = UDim2.fromOffset(xOffset, yOffset),
		position = UDim2.new(0.5, 0, 0, difference - sum / 2),
	}
end

return computeEditorChipLayout