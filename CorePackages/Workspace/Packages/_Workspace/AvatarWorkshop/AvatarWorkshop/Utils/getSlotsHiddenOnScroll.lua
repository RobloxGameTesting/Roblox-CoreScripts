local function getInitialState()
	return { isHidden = false, anchorY = nil }
end
local function getNextState(p, anchorY: number, p2: number, p3: number)
	anchorY = math.clamp(anchorY, 0, math.max(p2, 0))

	if anchorY <= p3 then
		if not p.isHidden and p.anchorY == anchorY then
			return p
		end
		return { isHidden = false, anchorY = anchorY }
	end

	local anchorY2 = p.anchorY
	if anchorY2 == nil then
		return { isHidden = p.isHidden, anchorY = anchorY }
	end

	if p.isHidden then
		local anchorY3 = math.max(anchorY2, anchorY)
		if anchorY3 - anchorY >= 8 then
			return { isHidden = false, anchorY = anchorY }
		elseif anchorY3 ~= anchorY2 then
			return { isHidden = true, anchorY = anchorY3 }
		end
		return p
	end

	local anchorY3 = math.min(anchorY2, anchorY)
	if anchorY - anchorY3 >= 8 then
		return { isHidden = true, anchorY = anchorY }
	elseif anchorY3 ~= anchorY2 then
		return { isHidden = false, anchorY = anchorY3 }
	end
	return p
end

return {
	HIDE_DISTANCE = 8,
	SHOW_DISTANCE = 8,
	getInitialState = getInitialState,
	getNextState = getNextState,
}