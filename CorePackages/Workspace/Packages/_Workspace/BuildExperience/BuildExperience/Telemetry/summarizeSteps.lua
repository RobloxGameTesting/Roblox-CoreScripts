local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)

local function createEmptyStats()
	return { count = 0, titleSources = {}, fallbackTools = {} }
end

local function addFallbackTool(fallbackTools, fallbackTool: string) -- 2 equivalent calls inferred from this helper
	if fallbackTool ~= "" and not table.find(fallbackTools, fallbackTool) then
		table.insert(fallbackTools, fallbackTool)
	end
end

local function summarizeSteps(list)
	local emptyStats = createEmptyStats()
	emptyStats.count = #list
	for _, item in list do
		local titleSource = item.titleSource
		emptyStats.titleSources[titleSource] = (emptyStats.titleSources[titleSource] or 0) + 1
		if item.titleSource == "fallback" and item.toolKey ~= nil then
			addFallbackTool(emptyStats.fallbackTools, item.toolKey) -- inferred equivalent call
		end
	end
	return emptyStats
end

local function combineStats(items)
	local emptyStats = createEmptyStats()
	for _, item in items do
		emptyStats.count += item.count
		for k, titleSource in item.titleSources do
			emptyStats.titleSources[k] = (emptyStats.titleSources[k] or 0) + titleSource
		end
		for _, fallbackTool in item.fallbackTools do
			addFallbackTool(emptyStats.fallbackTools, fallbackTool) -- inferred equivalent call
		end
	end
	return emptyStats
end

local function joinFallbackTools(p)
	local clone = table.clone(p)
	table.sort(clone)
	local v = ""
	for _, v2 in clone do
		local v3 = if v == "" then v2 else `{v},{v2}`
		if #v3 > 200 then
			break
		end
		v = v3
	end
	return v
end

return {
	summarizeSteps = summarizeSteps,
	combineStats = combineStats,
	joinFallbackTools = joinFallbackTools,
}