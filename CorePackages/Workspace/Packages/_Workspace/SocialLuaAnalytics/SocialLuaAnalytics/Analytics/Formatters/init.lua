local function repeatValue(p: number, count: number): string
	return table.concat(table.create(count, tostring(p)), ",")
end

return {
	formatRecommendationContextType = require(script.formatRecommendationContextType),
	formatPresence = require(script.formatPresence),
	createDiagMetricString = require(script.createDiagMetricString),
	repeatValue = repeatValue,
}