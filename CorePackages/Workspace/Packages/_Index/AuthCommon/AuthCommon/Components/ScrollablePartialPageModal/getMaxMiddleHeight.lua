local function getButtonStackHeight(buttonStackProps) -- 1 equivalent call inferred from this helper
	if buttonStackProps == nil or buttonStackProps.buttons == nil then
		return 0
	end
	local len = #buttonStackProps.buttons
	if len == 0 then
		return 0
	end
	local buttonHeight = buttonStackProps.buttonHeight or 36
	local marginBetween = buttonStackProps.marginBetween or 12

	return len * buttonHeight + (len - 1) * marginBetween
end

local function getMaxMiddleHeight(p, p2: number?): number
	local v = getButtonStackHeight(p.buttonStackProps) + 72 + 24 + 12 -- inferred equivalent call

	return math.max((p2 or p.screenSize.Y) - v, 48)
end

return {
	getMaxMiddleHeight = getMaxMiddleHeight,
	SCROLL_GAP = 12,
}