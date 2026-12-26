local ProfilerDataFormatV2 = require(script.Parent.ProfilerDataFormatV2)

local ProfilerUtil = {}

function ProfilerUtil.getDurations(p, key: number)
	if key > 0 then
		local node = p.Nodes[key]
		assert(node ~= nil)

		local totalDuration = node.TotalDuration
		local duration = node.Duration
		return totalDuration, duration
	end

	local sum = 0

	for _, category in p.Categories do
		sum += p.Nodes[category.NodeId].TotalDuration
	end

	return sum, 0
end

function ProfilerUtil.getName(_, p)
	return p and p.Name
end

function ProfilerUtil.getSourceName(_, p)
	return p and p.Source
end

function ProfilerUtil.getLine(_, p)
	return p and p.Line
end

function ProfilerUtil.getNativeFlag(_, p)
	return p and p.IsNative or false
end

function ProfilerUtil.getPluginFlag(_, p)
	return p and p.IsPlugin or false
end

function ProfilerUtil.standardizeChildren(_, p)
	return p and p.Children
end

function ProfilerUtil.formatSessionLength(p: number?): string?
	if p then
		local v = p / 3_600_000
		local remainder = p / 60000 % 60
		local remainder2 = p / 1000 % 60
		return string.format("%02i:%02i:%02i.%04i", v, remainder, remainder2, p % 1000)
	end

	return nil
end

function ProfilerUtil.formatTimer(p: number?): string
	if p ~= nil then
		if p == 0 then
			return ""
		elseif p >= 60 then
			return string.format("%dm", p / 60)
		end
		return string.format("%ds", p)
	end

	return ""
end

function ProfilerUtil.formatFrequency(p: number): string
	if p < 1000 then
		return tostring(p) .. " Hz"
	end
	return tostring(p / 1000) .. " KHz"
end

function ProfilerUtil.getSourceLocationString(p, p2, p3: string)
	local sourceName = ProfilerUtil.getSourceName(p, p2)
	local v = if not sourceName or #sourceName == 0 then p3 else sourceName

	local sourceLocationString = v
	local line = ProfilerUtil.getLine(p, p2)
	if line and line >= 1 then
		sourceLocationString = string.format("%s:%s", v, tostring(line))
	end
	return sourceLocationString
end

return ProfilerUtil