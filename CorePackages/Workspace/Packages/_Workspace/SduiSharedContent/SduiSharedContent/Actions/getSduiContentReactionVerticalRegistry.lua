local function createSduiContentReactionVerticalRegistry()
	local dict = {}

	local function getVertical(key: string)
		return dict[key]
	end

	local function registerVertical(key: string, p)
		dict[key] = p
	end

	local function debug_clear()
		table.clear(dict)
	end

	return {
		getVertical = getVertical,
		registerVertical = registerVertical,
		debug_clear = debug_clear,
	}
end

local sduiContentReactionVerticalRegistry
local function getSduiContentReactionVerticalRegistry()
	if sduiContentReactionVerticalRegistry == nil then
		sduiContentReactionVerticalRegistry = createSduiContentReactionVerticalRegistry()
	end
	return sduiContentReactionVerticalRegistry
end

return getSduiContentReactionVerticalRegistry