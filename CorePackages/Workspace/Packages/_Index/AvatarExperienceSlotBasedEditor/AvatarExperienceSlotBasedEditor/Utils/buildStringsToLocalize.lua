local Types = require(script.Parent.Parent.Types)

local function buildStringsToLocalize(items)
	local nameTranslationKeys = {}
	for _, item in items do
		nameTranslationKeys[item.nameTranslationKey] = item.nameTranslationKey
	end
	return nameTranslationKeys
end

return buildStringsToLocalize