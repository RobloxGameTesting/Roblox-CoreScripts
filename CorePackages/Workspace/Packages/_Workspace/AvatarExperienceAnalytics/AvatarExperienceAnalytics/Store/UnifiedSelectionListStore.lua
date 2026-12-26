local UnifiedEventLogConstants = require(script.Parent.Parent.UnifiedEventLogConstants)

local selectionList = {}

local function addToSelectionList(p)
	table.insert(selectionList, p)
end

local function removeFromSelectionList(dict)
	local text = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemId"
	local text2 = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemType"

	for index, selection in selectionList do
		if selection[text] == dict[text] and selection[text2] == dict[text2] then
			table.remove(selectionList, index)
			return
		end
	end
end

local function getSelectionList()
	return selectionList
end

local function clearSelectionList()
	selectionList = {}
end

return {
	addToSelectionList = addToSelectionList,
	removeFromSelectionList = removeFromSelectionList,
	getSelectionList = getSelectionList,
	clearSelectionList = clearSelectionList,
}