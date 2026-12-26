local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

v.HydrationStreamMode = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "HYDRATION_STREAM_MODE_INVALID"
		elseif value == 1 then
			return "HYDRATION_STREAM_MODE_SINGLE"
		elseif value == 2 then
			return "HYDRATION_STREAM_MODE_STRUCTURE_THEN_HYDRATION"
		elseif value == 3 then
			return "HYDRATION_STREAM_MODE_ABOVE_FOLD"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "HYDRATION_STREAM_MODE_INVALID" then
			return 0
		elseif kind == "HYDRATION_STREAM_MODE_SINGLE" then
			return 1
		elseif kind == "HYDRATION_STREAM_MODE_STRUCTURE_THEN_HYDRATION" then
			return 2
		elseif kind == "HYDRATION_STREAM_MODE_ABOVE_FOLD" then
			return 3
		end
		return kind
	end,

	fromName = function(kind: string): string?
		if kind == "HYDRATION_STREAM_MODE_INVALID" then
			return "HYDRATION_STREAM_MODE_INVALID"
		elseif kind == "HYDRATION_STREAM_MODE_SINGLE" then
			return "HYDRATION_STREAM_MODE_SINGLE"
		elseif kind == "HYDRATION_STREAM_MODE_STRUCTURE_THEN_HYDRATION" then
			return "HYDRATION_STREAM_MODE_STRUCTURE_THEN_HYDRATION"
		elseif kind == "HYDRATION_STREAM_MODE_ABOVE_FOLD" then
			return "HYDRATION_STREAM_MODE_ABOVE_FOLD"
		end
		return nil
	end,
}

return { HydrationStreamMode = v.HydrationStreamMode }