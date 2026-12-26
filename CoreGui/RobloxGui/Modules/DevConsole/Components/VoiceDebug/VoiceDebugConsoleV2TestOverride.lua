local currentForTesting

local function get()
	return currentForTesting
end

local function setForTesting(forTesting: boolean?)
	local previousForTesting = currentForTesting
	currentForTesting = forTesting
	return previousForTesting
end

return {
	get = get,
	setForTesting = setForTesting,
}