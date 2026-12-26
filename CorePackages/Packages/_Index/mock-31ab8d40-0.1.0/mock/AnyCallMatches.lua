local getCalls = require(script.Parent.getCalls)
local cmpLiteralArgs = require(script.Parent.cmpLiteralArgs)
local cmpPredicateArgs = require(script.Parent.cmpPredicateArgs)
local fmtArgs = require(script.Parent.fmtArgs)

local AnyCallMatches = {}

function AnyCallMatches.args(p, callback)
	local calls = getCalls(p)
	local len = #calls
	if len == 0 then
		return false, "mock was not called"
	end

	local text
	for i = 1, len do
		local v
		v, text = callback(calls[i].args)
		if v then
			return true
		end
	end

	if not text then
		text = fmtArgs(calls[len].args) .. " did not match"
	end
	if len > 1 then
		text ..= " (+" .. len - 1 .. " other calls)"
	end

	return false, text
end

function AnyCallMatches.literals(p, ...)
	local args = table.pack(...)
	return AnyCallMatches.args(p, function(p)
		return cmpLiteralArgs(args, p)
	end)
end

function AnyCallMatches.predicates(p, ...)
	local args = table.pack(...)
	return AnyCallMatches.args(p, function(p)
		return cmpPredicateArgs(args, p)
	end)
end

return AnyCallMatches