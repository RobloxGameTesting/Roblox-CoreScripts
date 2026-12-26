local Package = script.Parent.Parent
local MagicMock = require(Package.MagicMock)
local Spy = require(Package.Spy)
local AnyCallMatches = require(Package.AnyCallMatches)
local fmtArgs = require(Package.fmtArgs)
local symbols = require(Package.symbols)

local function getLiteralPredicate(arg) -- 1 equivalent call inferred from this helper
	return function(p): boolean
		return p == arg
	end
end

local function isPredicate(arg) -- 1 equivalent call inferred from this helper
	if type(arg) == "table" and arg[symbols.isPredicate] then
		return not MagicMock.is(arg)
	end
end

return function(p, ...)
	local v = MagicMock.is(p) or Spy.is(p)
	if not v then
		return {
			pass = false,
			message = string.format(
				"expect(mock) must be a MagicMock or Spy when .toHaveBeenCalledWith is used. Given %s instead",
				tostring(p)
			),
		}
	end

	local args = table.pack(...)

	local predicates = {}
	for _, arg in ipairs(args) do
		if isPredicate(arg) then -- inferred equivalent call
			table.insert(predicates, arg.predicate)
		else
			table.insert(predicates, getLiteralPredicate(arg)) -- inferred equivalent call
		end
	end

	local pass, v2 = AnyCallMatches.predicates(p, table.unpack(predicates))
	return {
		pass = pass,
		message = pass
			and string.format("Expected %s to never have been called with args: %s", tostring(p), fmtArgs(args))
			or string.format("Expected %s to have been called with args: %s", tostring(p), v2),
	}
end