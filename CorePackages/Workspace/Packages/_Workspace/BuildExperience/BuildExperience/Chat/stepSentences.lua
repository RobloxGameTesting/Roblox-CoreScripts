local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FFlagBuildExperienceTurnWorkTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceTurnWorkTelemetry)
local chatTypes = require(script.Parent.chatTypes)
local thoughtHeading = require(script.Parent.thoughtHeading)

local function normalize(title: string)
	local lowerTitle = string.lower(title)
	local text = string.gsub(lowerTitle, "[%p%c]", " ")
	local text2 = string.gsub(text, "%s+", " ")
	return (string.match(text2, "^%s*(.-)%s*$"))
end

local function sameTitle(title: string, title2: string): boolean -- 1 equivalent call inferred from this helper
	local result = normalize(title)
	return result ~= "" and result == normalize(title2)
end

local function readsAsSameStep(p, item)
	if p.localTool ~= nil or item.localTool ~= nil then
		return false
	end

	if (p.isFailed == true) ~= (item.isFailed == true) then
		return false
	end
	if p.isFallback or item.isFallback then
		return p.isFallback == item.isFallback and p.toolKey == item.toolKey
	end
	return sameTitle(p.title, item.title) -- inferred equivalent call
end

local function mergeRepeats(items)
	local clones = {}
	for _, item in items do
		local clone = clones[#clones]
		if clone ~= nil and readsAsSameStep(clone, item) then
			if item.isFallback then
				clone.title = item.title
			end

			clone.hasActiveCall = clone.hasActiveCall == true or item.hasActiveCall == true
			if item.body ~= nil then
				clone.body = if clone.body ~= nil then `{clone.body}\n\n{item.body}` else item.body
			end
		else
			table.insert(clones, table.clone(item))
		end
	end
	return clones
end

local function isActiveCall(item): boolean -- 2 equivalent calls inferred from this helper
	return item.kind == "tool_call" and (item.status == "pending" or item.status == "in_progress" or item.status == nil)
end

local function joinParagraphs(body: string?, p: string?): string? -- 5 equivalent calls inferred from this helper
	if body == nil or body == "" then
		return p
	end
	if p == nil or p == "" then
		return body
	end
	return `{body}\n\n{p}`
end

local function groupSteps(items, callback, flag: boolean, byToolCallId)
	local result = {}
	local body
	for k, item in items do
		if item.kind == "thought" then
			local splitThought = thoughtHeading.splitThought(item.text)
			local title = splitThought.title
			if title ~= nil then
				table.insert(result, {
					key = `Step{k}`,
					title = title,
					titleSource = FFlagBuildExperienceTurnWorkTelemetry and "heading" or nil,
					body = joinParagraphs(body, if splitThought.body ~= "" then splitThought.body else nil), -- inferred equivalent call
				})
				body = nil
			elseif splitThought.body ~= "" then
				body = joinParagraphs(body, splitThought.body) -- inferred equivalent call
			end
		elseif item.kind == "tool_call" then
			local localTool = if byToolCallId ~= nil then byToolCallId[item.toolCallId] else nil
			if item.status == "failed" then
				table.insert(result, {
					key = `Step{k}`,
					title = callback(item),
					titleSource = FFlagBuildExperienceTurnWorkTelemetry and "failed" or nil,
					isFailed = true,
					localTool = localTool,
				})
			else
				local displaySummary = item.displaySummary
				local entry = result[#result]
				if localTool ~= nil then
					table.insert(result, {
						key = `Step{k}`,
						title = displaySummary or callback(item),
						titleSource = FFlagBuildExperienceTurnWorkTelemetry and "askedUser" or nil,
						body = body,
						hasActiveCall = localTool.isWaiting,
						localTool = localTool,
					})
				elseif
					displaySummary == nil
					and entry ~= nil
					and not entry.isFailed
					and not entry.isFallback
					and entry.localTool == nil
				then
					entry.body = joinParagraphs(entry.body, body) -- inferred equivalent call
					entry.hasActiveCall = entry.hasActiveCall == true or isActiveCall(item) -- inferred equivalent call
				else
					table.insert(result, {
						key = `Step{k}`,
						title = displaySummary or callback(item),
						titleSource = if FFlagBuildExperienceTurnWorkTelemetry
							then displaySummary == nil and "fallback" or "summary"
							else nil,

						body = body,
						isFallback = displaySummary == nil,
						toolKey = if displaySummary == nil then item.title or "" else nil,
						hasActiveCall = isActiveCall(item), -- inferred equivalent call
					})
				end
				body = nil
			end
		end
	end

	local entry
	for i = #result, 1, -1 do
		if result[i].localTool == nil then
			entry = result[i]
			break
		end
	end
	if not flag and body ~= nil and entry ~= nil and not entry.isFailed then
		entry.body = joinParagraphs(entry.body, body) -- inferred equivalent call
	end
	return result
end

local function buildStepRows(items, fn, flag: boolean, flag2: boolean?, p, callback)
	local mergedRepeats = mergeRepeats(groupSteps(items, fn, flag and flag2 ~= true, p))

	local stepRows = {}
	for _, mergedRepeat in mergedRepeats do
		local hasActiveCall = flag and not mergedRepeat.isFailed and mergedRepeat.hasActiveCall == true
		local localTool = mergedRepeat.localTool
		local v = if localTool ~= nil and callback ~= nil then callback(localTool) else nil
		table.insert(stepRows, {
			key = mergedRepeat.key,
			title = mergedRepeat.title,
			titleSource = mergedRepeat.titleSource,
			toolKey = if FFlagBuildExperienceTurnWorkTelemetry then mergedRepeat.toolKey else nil,
			body = joinParagraphs(mergedRepeat.body, if v ~= nil then v.text else nil), -- inferred equivalent call
			markdown = if v ~= nil then v.markdown else nil,
			answers = if localTool ~= nil then localTool.answers else nil,
			isFailed = mergedRepeat.isFailed,
			isRunning = if hasActiveCall then true else nil,
		})
	end
	return stepRows
end

local function hasSteps(items): boolean
	return #buildStepRows(items, function()
		return ""
	end, false) > 0
end

return {
	sameTitle = sameTitle,
	buildStepRows = buildStepRows,
	hasSteps = hasSteps,
	isActiveCall = isActiveCall,
}