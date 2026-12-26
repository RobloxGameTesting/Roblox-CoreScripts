local function createSduiCustomFormVerticalRegistry()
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

local sduiCustomFormVerticalRegistry
local function getSduiCustomFormVerticalRegistry()
	if sduiCustomFormVerticalRegistry == nil then
		sduiCustomFormVerticalRegistry = createSduiCustomFormVerticalRegistry()
	end
	return sduiCustomFormVerticalRegistry
end

return getSduiCustomFormVerticalRegistry