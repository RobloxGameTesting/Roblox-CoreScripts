local ResolveReplaySource = {}

function ResolveReplaySource.resolve(guid: string)
	if string.sub(guid, 1, 4) == "RWS;" then
		return { kind = "rws", dir = string.sub(guid, 5) }
	end
	if string.sub(guid, 1, 5) == "FILE;" then
		local text = string.sub(guid, 6)
		local dir, match = string.match(text, "^(.*);(%-?%d+)$")
		local sliceCount = if match then tonumber(match) else nil
		if dir ~= nil and sliceCount ~= nil then
			return { kind = "file", dir = dir, sliceCount = sliceCount }
		end
		return { kind = "file", dir = dir or text, sliceCount = nil }
	end
	return { kind = "guid", guid = guid }
end

return ResolveReplaySource