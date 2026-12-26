local usageGraphKey = newproxy(true)
getmetatable(usageGraphKey).__tostring = function(): string
	return "UsageGraphSentinel"
end

local function getUsageGraph(dict)
	return table.clone(dict[usageGraphKey])
end

return {
	UsageGraphKey = usageGraphKey,
	getUsageGraph = getUsageGraph,
}