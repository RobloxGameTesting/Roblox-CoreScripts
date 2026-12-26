local UnifiedEventLogConstants = require(script.Parent.UnifiedEventLogConstants)

local function applyClickStampFieldOverrides(state, dict)
	if dict[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "selectedItemIndex"] ~= nil then
		state.selectedItemIndex = nil
	end

	if dict[UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "keyword"] ~= nil then
		state.keyword = nil
	end

	return state
end

return applyClickStampFieldOverrides