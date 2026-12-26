local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent

local React = require(parent.React)

local ContactsSyncWarningCache = require(script.Parent.ContactsSyncWarningCache)
local defineFastInt = game:DefineFastInt("ContactsSyncWarningImpressionsCountCap", 1)

local function isMessageHiddenInitState(): boolean
	local value = ContactsSyncWarningCache.getValue() or 0
	return value < 0 or value >= defineFastInt
end

local function useIsVisibleContactsSyncWarningMessage(): boolean
	local result = React.useState(isMessageHiddenInitState)

	React.useEffect(function()
		if not result then
			ContactsSyncWarningCache.incrementValue()
		end
	end, { result })

	return not result
end

return useIsVisibleContactsSyncWarningMessage