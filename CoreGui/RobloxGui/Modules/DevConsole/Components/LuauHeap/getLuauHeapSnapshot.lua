local HttpService = game:GetService("HttpService")

local LuauHeapTypes = require(script.Parent.LuauHeapTypes)
local requestLuauHeapSnapshot = require(script.Parent.requestLuauHeapSnapshot)

local function getLuauHeapSnapshot(flag: boolean)
	local json = requestLuauHeapSnapshot(flag)

	local decoded = HttpService:JSONDecode(json)

	if type(decoded) ~= "table" or type(decoded.Report) ~= "table" then
		error("The profiler returned an invalid snapshot.", 0)
	end

	local report = decoded.Report

	if
		type(report.Graph) ~= "table"
		or type(report.Graph.Children) ~= "table"
		or type(report.TagBreakdown) ~= "table"
		or type(report.MemcatBreakdown) ~= "table"
		or type(report.UserdataBreakdown) ~= "table"
	then
		error("The profiler returned an invalid snapshot.", 0)
	end

	report.Refs = decoded.Refs
	return report
end

return getLuauHeapSnapshot