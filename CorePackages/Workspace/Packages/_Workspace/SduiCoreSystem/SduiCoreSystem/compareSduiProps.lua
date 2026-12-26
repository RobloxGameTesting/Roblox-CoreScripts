local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local tutils = require(parent.tutils)

local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)

local v = {
	extraLocalProps = true,
	localAnalyticsData = true,
	parentAnalyticsContext = true,
	conditionalProps = true,
	extraLocalPropSignals = true,
}

local function compareSduiProps(a, b)
	if a == b then
		return true
	end

	for k in v do
		local entry = a[k]
		local entry2 = b[k]
		if typeof(entry) == "table" and typeof(entry2) == "table" then
			if not tutils.shallowEqual(entry, entry2) then
				return false
			end
		elseif entry and not entry2 or entry2 and not entry then
			return false
		end
	end

	return tutils.shallowEqual(a, b, v)
end

return compareSduiProps