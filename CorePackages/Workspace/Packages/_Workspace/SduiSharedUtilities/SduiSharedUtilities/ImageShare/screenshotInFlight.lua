local currentInFlight = false

local function isInFlight()
	return currentInFlight
end

local function setInFlight(inFlight: boolean)
	currentInFlight = inFlight
end

return {
	isInFlight = isInFlight,
	setInFlight = setInFlight,
}