local AppBlox = script:FindFirstAncestor("AppBlox")
local Style = require(AppBlox.Parent.Style)
local getVisibleLineCount = require(script.Parent.getVisibleLineCount)
local composerDebug = require(script.Parent.composerDebug)

local function measureTextLineCount(data)
	local visibleLineCount = getVisibleLineCount(data.text, data.maxLines)
	local count = 1
	if data.text ~= "" then
		for _ in string.gmatch(data.text, "\n") do
			count += 1
		end
	end
	local layoutWidth = data.layoutWidth or 0
	local boundsY
	local wrappedLineCount
	local lineCount = visibleLineCount
	local unclampedLineCount = count

	if data.text == "" then
		composerDebug.log("measure", `empty -> lineCount=1 layoutWidth={layoutWidth}`)
		return {
			lineCount = 1,
			unclampedLineCount = 1,
			newlineLineCount = 1,
			wrappedLineCount = nil,
			layoutWidth = layoutWidth,
			boundsY = nil,
		}
	end

	if layoutWidth > 0 then
		local y = Style.GetTextSize("M", data.fontSize, data.font, Vector2.new(layoutWidth, 100_000), {
			addTemporaryPadding = false,
		}).Y

		local textSize = Style.GetTextSize(data.text, data.fontSize, data.font, Vector2.new(layoutWidth, 100_000), {
			addTemporaryPadding = false,
		})
		local y2 = textSize.Y
		boundsY = y2
		if y2 > 0 and y > 0 then
			local rounded = math.ceil(y2 / y)
			local value = math.max(count, rounded)
			wrappedLineCount = rounded
			lineCount = math.clamp(value, 1, data.maxLines)
			unclampedLineCount = value
			boundsY = value * data.singleLineHeight
		end
	end

	composerDebug.log(
		"measure",
		`lineCount={lineCount} newlines={visibleLineCount} wrapped={wrappedLineCount or "nil"} boundsY={boundsY or "nil"} layoutWidth={layoutWidth} textLen={utf8.len(
			data.text
		) or #data.text}`
	)
	return {
		lineCount = lineCount,
		unclampedLineCount = unclampedLineCount,
		newlineLineCount = visibleLineCount,
		wrappedLineCount = wrappedLineCount,
		layoutWidth = layoutWidth,
		boundsY = boundsY,
	}
end

return measureTextLineCount