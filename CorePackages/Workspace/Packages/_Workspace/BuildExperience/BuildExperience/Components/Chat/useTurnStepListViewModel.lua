local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local useStepRows = require(script.Parent.useStepRows).useStepRows

local function useTurnStepListViewModel(data)
	local stepRows = useStepRows(data.segment)
	local len = #stepRows
	local onRowCount = data.onRowCount
	local key = data.segment.key
	local openRows = data.openRows
	local onToggleRow = data.onToggleRow
	local autoOpenRowId = data.autoOpenRowId
	local loadingRowId = data.loadingRowId
	local onNewestSummary = data.onNewestSummary
	React.useLayoutEffect(function()
		if onRowCount ~= nil then
			onRowCount(key, len)
		end
		return nil
	end, { onRowCount, key, len })

	local key2
	for i = len, 1, -1 do
		if stepRows[i].body ~= nil then
			key2 = stepRows[i].key
			break
		end
	end
	React.useLayoutEffect(function()
		if onNewestSummary ~= nil then
			onNewestSummary(key, key2)
		end
		return nil
	end, { onNewestSummary, key, key2 })

	local startIndex = data.startIndex or 0
	local rows = {}
	for i, stepRow in stepRows do
		local text = `{key}:{stepRow.key}`
		local isRunning = stepRow.isRunning == true or text == loadingRowId
		local openRow = if openRows ~= nil then openRows[text] else nil
		local isExpanded = if openRow ~= nil then openRow else text == autoOpenRowId
		table.insert(rows, {
			key = stepRow.key,
			index = startIndex + i,
			title = stepRow.title,
			body = stepRow.body,
			markdown = stepRow.markdown,
			answers = stepRow.answers,
			isRunning = isRunning,
			isFailed = stepRow.isFailed == true,
			isLast = data.isLastList and i == len,
			isExpanded = isExpanded,
			onToggle = function()
				if onToggleRow ~= nil then
					onToggleRow(text, not isExpanded)
				end
			end,
		})
	end
	return { rows = rows }
end

return useTurnStepListViewModel