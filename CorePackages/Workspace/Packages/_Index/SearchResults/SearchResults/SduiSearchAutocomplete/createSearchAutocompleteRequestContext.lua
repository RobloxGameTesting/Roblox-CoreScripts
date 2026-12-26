local getSearchAutocompleteConfigKey = require(script.Parent.getSearchAutocompleteConfigKey)

local function createSearchAutocompleteRequestContext(p: string, p2: string, callback)
	local searchAutocompleteConfigKey = getSearchAutocompleteConfigKey(p)
	local function isResponseCurrent()
		local success, v, v2 = callback()

		return success and v == p and v2 == p2 and getSearchAutocompleteConfigKey(p) == searchAutocompleteConfigKey
	end
	return searchAutocompleteConfigKey, isResponseCurrent
end

return createSearchAutocompleteRequestContext